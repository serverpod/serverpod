import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:serverpod_cli/src/commands/start/flutter_log_event.dart';
import 'package:serverpod_cli/src/runner/line_sink.dart';
import 'package:serverpod_cli/src/runner/runner_event.dart';
import 'package:serverpod_cli/src/runner/runner_snapshot.dart';
import 'package:serverpod_cli/src/util/strip_ansi.dart';
import 'package:serverpod_shared/development_notifications.dart';
import 'package:serverpod_shared/log.dart';
import 'package:serverpod_tui/serverpod_tui.dart'
    show BoundedQueueList, CompletedOperation, TrackedOperation;
import 'package:vm_service/vm_service.dart' show Event;

/// In-memory log retention for one `serverpod start` session.
///
/// The watch loop fills these buffers regardless of how the session was
/// started, so the MCP `tail_server_logs` and `tail_flutter_logs` tools return
/// the same content with and without the TUI. The TUI renders the very same
/// buffers - it observes them through [onChanged], [onServerEntry] and
/// [onFlutterEntry] instead of owning them.
class StartLogHistory {
  /// Maximum number of structured server entries kept.
  static const maxServerEntries = 10000;

  /// Maximum number of raw output lines kept per Flutter app.
  static const maxFlutterLines = 10000;

  /// Maximum number of raw server output lines kept.
  static const maxServerLines = 10000;

  /// The pod's raw stdout and stderr, oldest first, ANSI-free.
  final BoundedQueueList<String> serverLines = BoundedQueueList<String>(
    maxServerLines,
  );

  /// Structured server history, oldest first: [LogEntry] from the pod's
  /// `ext.serverpod.log` events, [CompletedOperation] for finished server
  /// scopes and CLI actions.
  final BoundedQueueList<Object> serverEntries = BoundedQueueList<Object>(
    maxServerEntries,
  );

  /// Server scopes and CLI actions that have started but not completed, keyed
  /// by scope id.
  final Map<String, TrackedOperation> activeOperations = {};

  /// IDs of operations opened by the current server process.
  ///
  /// These distinguish server scopes from CLI-driven operations when the
  /// process exits before it can emit matching `scope_end` events.
  final Set<String> _activeServerScopeIds = {};

  final Map<String, BoundedQueueList<String>> _flutterLines = {};

  /// Called after every mutation so a presentation layer can schedule a
  /// repaint. Null when nothing renders the buffers (`--no-tui`).
  void Function()? onChanged;

  /// Called for each [LogEntry] appended to [serverEntries], after it has been
  /// added.
  void Function(LogEntry entry)? onServerEntry;

  /// Called for each structured entry decoded from a Flutter app's VM service
  /// extension events, after its flattened text has been added to the app's
  /// line buffer.
  void Function(String appId, LogEntry entry)? onFlutterEntry;

  /// When each of [activeOperations] began, for clients attaching mid-flight.
  final Map<String, DateTime> operationStartTimes = {};

  final StreamController<RunnerEvent> _events =
      StreamController<RunnerEvent>.broadcast();

  /// The changes to this history, as a broadcast of attach-protocol events.
  Stream<RunnerEvent> get events => _events.stream;

  void _emit(RunnerEvent event) {
    if (!_events.isClosed) _events.add(event);
  }

  /// Stops emitting events, leaving the buffers readable.
  Future<void> close() => _events.close();

  /// The retained output of each Flutter app, by id.
  Map<String, List<String>> get flutterLines =>
      UnmodifiableMapView(_flutterLines);

  /// The raw output lines of the Flutter app [appId], oldest first.
  ///
  /// Created on first use, so output is retained even when nothing displays
  /// the app (there are no log tabs without the TUI).
  BoundedQueueList<String> flutterLinesFor(String appId) =>
      _flutterLines.putIfAbsent(
        appId,
        () => BoundedQueueList<String>(maxFlutterLines),
      );

  /// Replaces every buffer with the one in [snapshot], dropping the rest.
  ///
  /// Emits nothing and leaves [onChanged] to the caller, a client mirroring
  /// its runner.
  void applySnapshot(RunnerSnapshot snapshot) {
    serverEntries
      ..clear()
      ..addAll(snapshot.serverEntries);
    serverLines
      ..clear()
      ..addAll(snapshot.serverLines);
    activeOperations.clear();
    operationStartTimes.clear();
    for (final (:operation, :startedAt) in snapshot.activeOperations) {
      activeOperations[operation.id] = operation;
      operationStartTimes[operation.id] = startedAt;
    }
    _flutterLines.removeWhere(
      (appId, _) => !snapshot.flutterLines.containsKey(appId),
    );
    for (final MapEntry(key: appId, value: lines)
        in snapshot.flutterLines.entries) {
      flutterLinesFor(appId)
        ..clear()
        ..addAll(lines);
    }
  }

  /// Applies [event] the runner's history emitted, ignoring runner state.
  ///
  /// Emits nothing and leaves [onChanged] to the caller, as [applySnapshot].
  void applyEvent(RunnerEvent event) {
    switch (event) {
      case ServerLogEvent(:final entry):
        serverEntries.add(entry);
        onServerEntry?.call(entry);

      case OperationStartedEvent(:final operation, :final startedAt):
        activeOperations[operation.id] = operation;
        operationStartTimes[operation.id] = startedAt;

      case OperationCompletedEvent(:final operation, :final id):
        activeOperations.remove(id);
        operationStartTimes.remove(id);
        serverEntries.add(operation);

      case OperationsDiscardedEvent(:final ids):
        for (final id in ids) {
          activeOperations.remove(id);
          operationStartTimes.remove(id);
        }

      case ServerLineEvent(:final line):
        serverLines.add(line);

      case FlutterLineEvent(:final appId, :final line):
        flutterLinesFor(appId).add(line);

      case FlutterLogEntryEvent(
        :final appId,
        :final entry,
        :final appendedToLines,
      ):
        if (appendedToLines) addFlutterEntryLines(appId, entry);
        onFlutterEntry?.call(appId, entry);

      case StageChangedEvent() ||
          FlutterAppsChangedEvent() ||
          FlutterAppStateEvent() ||
          ManifestChangedEvent():
        break;
    }
  }

  /// Appends [line] to the raw output of the Flutter app [appId].
  void addFlutterLine(String appId, String line) {
    flutterLinesFor(appId).add(line);
    _emit(FlutterLineEvent(appId: appId, line: line));
    onChanged?.call();
  }

  /// Appends [line] to the pod's raw output.
  void addServerLine(String line) {
    serverLines.add(line);
    _emit(ServerLineEvent(line));
    onChanged?.call();
  }

  /// An [IOSink] that records what is written to it as the pod's raw output.
  ///
  /// [forwardTo] gets the writes verbatim, [echoLine] each ANSI-free line.
  IOSink serverOutputSink({
    IOSink? forwardTo,
    void Function(String line)? echoLine,
  }) => LineSink((line) {
    addServerLine(line);
    echoLine?.call(line);
  }, forwardTo);

  /// An [IOSink] that records everything written to it as raw output lines of
  /// the Flutter app [appId].
  ///
  /// [forwardTo] and [echoLine] work as in [serverOutputSink].
  IOSink flutterOutputSink(
    String appId, {
    IOSink? forwardTo,
    void Function(String line)? echoLine,
  }) => LineSink((line) {
    addFlutterLine(appId, line);
    echoLine?.call(line);
  }, forwardTo);

  /// Records a [serverpodLogEvent] the pod posted over its VM service.
  void recordServerLogEvent(Event event) {
    if (event.extensionKind != serverpodLogEvent) return;
    final data = event.extensionData?.data;
    if (data == null) return;

    switch (data['type'] as String?) {
      case 'log':
        // Keep the eligibility capability out of history, attach snapshots,
        // and runner log files. Delivery consumes the original live event.
        final metadata = data['metadata'];
        final entry = decodeLogEntry({
          ...data,
          if (metadata is Map)
            'metadata': {
              for (final key in metadata.keys)
                if (key != developmentNotificationTokenMetadata)
                  key: metadata[key],
            },
        }, fallbackScopeLabel: 'server');
        serverEntries.add(entry);
        _emit(ServerLogEvent(entry, duplicatesLine: true));
        onServerEntry?.call(entry);

      case 'scope_start':
        final label = data['label'] as String? ?? '';
        // Don't track internal scopes as operations.
        if (label == 'INTERNAL') break;
        final id = data['id'] as String? ?? '';
        final operation = TrackedOperation(id: id, label: label);
        final startedAt = DateTime.now();
        activeOperations[id] = operation;
        _activeServerScopeIds.add(id);
        operationStartTimes[id] = startedAt;
        _emit(OperationStartedEvent(operation, startedAt: startedAt));

      case 'scope_end':
        final id = data['id'] as String? ?? '';
        // Ignore events from a process whose scopes have already been
        // discarded. This also prevents a delayed event from removing a
        // non-server operation that later reused the same id.
        if (!_activeServerScopeIds.remove(id)) break;
        final operation = activeOperations.remove(id);
        operationStartTimes.remove(id);
        if (operation == null) break;
        operation.stopwatch.stop();
        final serverDuration = (data['duration'] as num?)?.toDouble();
        final completed = CompletedOperation(
          label: operation.label,
          success: data['success'] as bool? ?? true,
          duration: serverDuration != null
              ? Duration(microseconds: (serverDuration * 1000000).round())
              : operation.stopwatch.elapsed,
        );
        serverEntries.add(completed);
        _emit(OperationCompletedEvent(completed, id: id));
    }
    onChanged?.call();
  }

  /// Discards the open scopes of a pod process that will send no `scope_end`.
  void discardActiveServerScopes() {
    if (_activeServerScopeIds.isEmpty) return;

    final discarded = <String>[];
    for (final id in _activeServerScopeIds) {
      if (activeOperations.remove(id) == null) continue;
      operationStartTimes.remove(id);
      discarded.add(id);
    }
    _activeServerScopeIds.clear();
    if (discarded.isEmpty) return;
    _emit(OperationsDiscardedEvent(discarded));
    onChanged?.call();
  }

  /// Records a structured log [event] from the Flutter app [appId], as
  /// reported by its process.
  ///
  /// Adds no raw lines: the process writes the same text to its output sink,
  /// which is already recorded. Only the structured entry is decoded and
  /// handed to [onFlutterEntry].
  void recordFlutterLogEvent(String appId, FlutterLogEvent event) {
    final entry = _flutterLogEntry(appId, event);
    _emit(FlutterLogEntryEvent(appId: appId, entry: entry));
    onFlutterEntry?.call(appId, entry);
    onChanged?.call();
  }

  /// Records a VM service extension event from the Flutter app [appId].
  ///
  /// Framework assertions arrive as `Flutter.Error` events. With structured
  /// errors enabled Flutter deliberately does not repeat them on stderr, so
  /// this stream is the only source for them. Apps built on Serverpod's
  /// logging also post `ext.serverpod.log` events. Both are flattened into the
  /// app's raw line buffer and handed to [onFlutterEntry] as one entry.
  void recordFlutterExtensionEvent(String appId, Event event) {
    final data = event.extensionData?.data;
    if (data == null) return;

    final LogEntry entry;
    switch (event.extensionKind) {
      case 'Flutter.Error':
        final message = data['renderedErrorText'];
        if (message is! String || message.isEmpty) return;
        final timestamp = event.timestamp;
        final hasTimestamp = timestamp != null && timestamp >= 0;
        entry = _flutterLogEntry(
          appId,
          FlutterLogEvent(
            time: hasTimestamp
                ? DateTime.fromMillisecondsSinceEpoch(timestamp)
                : DateTime.now(),
            level: LogLevel.error,
            message: message,
            source: FlutterLogSource.flutterError,
            metadata: {'errorsSinceReload': ?data['errorsSinceReload']},
            timestampIsInferred: !hasTimestamp,
          ),
        );

      case serverpodLogEvent:
        if (data['type'] != 'log') return;
        entry = decodeLogEntry(data, fallbackScopeLabel: appId);

      default:
        return;
    }

    addFlutterEntryLines(appId, entry);
    _emit(
      FlutterLogEntryEvent(appId: appId, entry: entry, appendedToLines: true),
    );
    onFlutterEntry?.call(appId, entry);
    onChanged?.call();
  }

  /// Records a log entry the CLI produced, in order with the pod's entries.
  void recordCliLogEntry(LogEntry entry) {
    serverEntries.add(entry);
    _emit(ServerLogEvent(entry));
    onServerEntry?.call(entry);
    onChanged?.call();
  }

  /// Records the start of a CLI operation, a `log.progress` scope.
  void startCliOperation(String id, String label) {
    final operation = TrackedOperation(id: id, label: label);
    final startedAt = DateTime.now();
    activeOperations[id] = operation;
    operationStartTimes[id] = startedAt;
    _emit(OperationStartedEvent(operation, startedAt: startedAt));
    onChanged?.call();
  }

  /// Records the end of the CLI operation [id], with [error] as its own entry.
  ///
  /// [duration] defaults to the time since the operation started.
  void completeCliOperation(
    String id, {
    required bool success,
    Duration? duration,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final operation = activeOperations.remove(id);
    final startedAt = operationStartTimes.remove(id);
    if (operation == null) return;
    operation.stopwatch.stop();
    final completed = CompletedOperation(
      label: operation.label,
      success: success,
      duration: duration ?? operation.stopwatch.elapsed,
    );
    serverEntries.add(completed);
    _emit(OperationCompletedEvent(completed, id: id));
    if (error != null) {
      recordCliLogEntry(
        LogEntry(
          time: DateTime.now(),
          level: LogLevel.error,
          message: operation.label,
          scope: LogScope(
            id: id,
            label: operation.label,
            startTime: startedAt ?? DateTime.now(),
          ),
          error: error.toString(),
          stackTrace: stackTrace,
        ),
      );
    }
    onChanged?.call();
  }

  /// Drops every retained server entry and Flutter line.
  ///
  /// In-progress [activeOperations] are kept so a running hot reload or
  /// migration still completes into the cleared history.
  void clear() {
    serverEntries.clear();
    serverLines.clear();
    for (final lines in _flutterLines.values) {
      lines.clear();
    }
    onChanged?.call();
  }

  /// Appends [entry]'s message, error and stack trace as raw lines of the
  /// Flutter app [appId], mirroring how the app would have printed them.
  ///
  /// Emits no line events. A client repeats this on its own buffer when the
  /// entry's [FlutterLogEntryEvent.appendedToLines] is set.
  void addFlutterEntryLines(String appId, LogEntry entry) {
    final raw = StringBuffer(entry.message);
    if (entry.error != null) {
      if (raw.isNotEmpty) raw.writeln();
      raw.write(entry.error);
    }
    if (entry.stackTrace != null) {
      if (raw.isNotEmpty) raw.writeln();
      raw.write(entry.stackTrace);
    }
    flutterLinesFor(appId).addAll(stripAnsi(raw.toString()).split('\n'));
  }
}

/// The [LogEntry] for a Flutter app's structured log [event], scoped to
/// [appId]. ANSI styling is stripped. The source's own severity, timestamp and
/// logger name are preserved in the message and metadata.
LogEntry _flutterLogEntry(String appId, FlutterLogEvent event) {
  final loggerName = event.loggerName;
  final message = loggerName == null
      ? event.message
      : '[$loggerName] ${event.message}';
  final error = event.error;
  final stackTrace = event.stackTrace;
  return LogEntry(
    level: event.level,
    time: event.time,
    message: stripAnsi(message),
    scope: LogScope.root(appId),
    error: error == null ? null : stripAnsi(error),
    stackTrace: stackTrace == null || stackTrace.isEmpty
        ? null
        : StackTrace.fromString(stripAnsi(stackTrace)),
    metadata: {
      ...?event.metadata,
      'source': event.source.name,
      'loggerName': ?loggerName,
      'levelIsInferred': event.levelIsInferred,
      'timestampIsInferred': event.timestampIsInferred,
    },
  );
}

/// A [LogWriter] that folds the CLI's own logging into a [StartLogHistory].
class StartLogHistoryWriter extends LogWriter {
  StartLogHistoryWriter(this._history);

  final StartLogHistory _history;

  @override
  Future<void> log(LogEntry entry) async => _history.recordCliLogEntry(entry);

  @override
  Future<void> openScope(LogScope scope) async =>
      _history.startCliOperation(scope.id, scope.label);

  @override
  Future<void> closeScope(
    LogScope scope, {
    required bool success,
    required Duration duration,
    Object? error,
    StackTrace? stackTrace,
  }) async => _history.completeCliOperation(
    scope.id,
    success: success,
    duration: duration,
    error: error,
    stackTrace: stackTrace,
  );
}
