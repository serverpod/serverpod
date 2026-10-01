import 'dart:async';
import 'dart:io';

import 'package:async/async.dart';
import 'package:collection/collection.dart';
import 'package:path/path.dart' as p;
import 'package:serverpod_cli/src/util/model_helper.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:watcher/watcher.dart' as w;

/// Result of a file change batch from the watcher.
class FileChangeEvent {
  /// Changed (created/modified/removed) .dart file paths.
  final Set<String> dartFiles;

  /// Changed model file paths (.spy.yaml, .spy, .spy.yml).
  final Set<String> modelFiles;

  /// Whether package_config.json was modified in this batch.
  final bool packageConfigChanged;

  /// Whether the Flutter app's dependency graph (`package_graph.json`) was
  /// modified in this batch. Signals that the Flutter app may need a full
  /// relaunch to pick up new dependencies; the actual decision is made by
  /// comparing the dependency fingerprint (see `FlutterDependencyTracker`).
  final bool flutterDependenciesChanged;

  /// Whether any `pubspec.yaml` was modified in this batch (any watched
  /// pubspec, including the server's and each companion Flutter app's).
  /// Consumers use fingerprinting to decide what action, if any, is needed.
  final bool pubspecChanged;

  /// Changed files that are neither Dart, models nor pubspecs (HTML, JS,
  /// CSS). They need no compilation, only a browser refresh.
  final Set<String> staticFiles;

  bool get staticFilesChanged => staticFiles.isNotEmpty;

  FileChangeEvent({
    required this.dartFiles,
    this.modelFiles = const {},
    this.packageConfigChanged = false,
    this.flutterDependenciesChanged = false,
    this.pubspecChanged = false,
    this.staticFiles = const {},
  });
}

bool _isWithinDartTool(String filePath) {
  return p.split(filePath).contains('.dart_tool');
}

/// Watches one file across initial absence, deletion, and recreation.
///
/// While the file exists, a [w.FileWatcher] reports changes to it. If it is
/// absent, only that exact path is polled until it appears, avoiding a
/// recursive watch of its potentially large and frequently changing parent.
class _PersistentFileWatcher implements w.Watcher {
  @override
  final String path;

  final Duration pollingDelay;

  var _readyCompleter = Completer<void>();
  StreamSubscription<w.WatchEvent>? _fileSubscription;
  Timer? _pollTimer;
  bool _isListening = false;
  bool _isCheckingForFile = false;

  late final StreamController<w.WatchEvent> _eventsController =
      StreamController<w.WatchEvent>.broadcast(
        onListen: _start,
        onCancel: _stop,
      );

  _PersistentFileWatcher(
    this.path, {
    required this.pollingDelay,
  });

  @override
  Stream<w.WatchEvent> get events => _eventsController.stream;

  @override
  bool get isReady => _readyCompleter.isCompleted;

  @override
  Future<void> get ready => _readyCompleter.future;

  Future<void> _start() async {
    _isListening = true;
    await _watchOrPoll();
    if (!_readyCompleter.isCompleted) _readyCompleter.complete();
  }

  Future<void> _watchOrPoll() async {
    if (!_isListening) return;
    final fileExists = await File(path).exists();
    if (!_isListening) return;
    if (!fileExists) {
      _startPolling();
      return;
    }

    try {
      final fileWatcher = w.FileWatcher(path, pollingDelay: pollingDelay);
      late final StreamSubscription<w.WatchEvent> subscription;
      subscription = fileWatcher.events.listen(
        (event) {
          if (_isListening) _eventsController.add(event);
        },
        onError: (Object _, StackTrace _) {
          if (_fileSubscription == subscription) {
            _fileSubscription = null;
          }
          unawaited(subscription.cancel());
          _startPolling();
        },
        onDone: () {
          if (_fileSubscription == subscription) {
            _fileSubscription = null;
          }
          _startPolling();
        },
      );
      _fileSubscription = subscription;
      await fileWatcher.ready;
    } on FileSystemException {
      _fileSubscription = null;
      _startPolling();
    }
  }

  void _startPolling() {
    if (!_isListening || _pollTimer != null) return;
    _pollTimer = Timer.periodic(
      pollingDelay,
      (_) => unawaited(_checkForFile()),
    );
    unawaited(_checkForFile());
  }

  Future<void> _checkForFile() async {
    if (!_isListening || _isCheckingForFile) return;
    _isCheckingForFile = true;
    try {
      final fileExists = await File(path).exists();
      if (!_isListening || !fileExists) return;

      _pollTimer?.cancel();
      _pollTimer = null;

      // Reattach before announcing the reappearance, so the new watcher's
      // baseline is the file as it is now. Emitting first would leave a window
      // in which a listener reacts to the event and writes to the file before
      // the watcher has read its baseline, folding that write into the
      // baseline instead of reporting it as a change.
      await _watchOrPoll();

      // The underlying watcher cannot report a creation that happened while
      // the path was absent, so synthesize it here.
      if (_isListening) {
        _eventsController.add(w.WatchEvent(w.ChangeType.MODIFY, path));
      }
    } finally {
      _isCheckingForFile = false;
    }
  }

  Future<void> _stop() async {
    _isListening = false;
    _pollTimer?.cancel();
    _pollTimer = null;
    await _fileSubscription?.cancel();
    _fileSubscription = null;
    _readyCompleter = Completer<void>();
  }
}

/// Merges multiple buffered [FileChangeEvent]s into a single event.
extension FileChangeEventMerge on List<FileChangeEvent> {
  /// Combines all events into one, unioning their file sets and flags.
  FileChangeEvent merge() {
    if (length == 1) return first;

    final dartFiles = <String>{};
    final modelFiles = <String>{};
    var packageConfigChanged = false;
    var flutterDependenciesChanged = false;
    var pubspecChanged = false;
    final staticFiles = <String>{};

    for (final event in this) {
      dartFiles.addAll(event.dartFiles);
      modelFiles.addAll(event.modelFiles);
      packageConfigChanged |= event.packageConfigChanged;
      flutterDependenciesChanged |= event.flutterDependenciesChanged;
      pubspecChanged |= event.pubspecChanged;
      staticFiles.addAll(event.staticFiles);
    }

    return FileChangeEvent(
      dartFiles: dartFiles,
      modelFiles: modelFiles,
      packageConfigChanged: packageConfigChanged,
      flutterDependenciesChanged: flutterDependenciesChanged,
      pubspecChanged: pubspecChanged,
      staticFiles: staticFiles,
    );
  }
}

/// Watches project directories for file changes.
///
/// Debounces raw file system events into batched [FileChangeEvent]s,
/// categorized by file type.
class FileWatcher {
  final Set<String> _watchPaths;

  /// The exact `package_config.json` whose change sets `packageConfigChanged`
  /// (the server's resolution), or `null` if not tracked. Matched by full path
  /// rather than basename so that, in a non-workspace layout where the server
  /// and Flutter app have separate `.dart_tool` dirs, only the server's file
  /// drives a server reload.
  final String? _packageConfigPath;

  /// The exact `package_graph.json` files whose change sets
  /// `flutterDependenciesChanged` (one per Flutter app's resolution). Empty when
  /// no Flutter dependency closures are tracked. A workspace layout collapses to
  /// a single entry shared with the server's resolution.
  final Set<String> _packageGraphPaths;

  final Set<String> _persistentFilePaths;

  final Duration debounceDelay;
  final Duration missingFilePollingDelay;

  /// Creates a file watcher.
  ///
  /// [watchPaths] is the set of directories or files to watch.
  /// [persistentFilePaths] adds exact files to watch across initial absence,
  /// deletion, and recreation, such as a server entrypoint outside `lib/`.
  /// [packageConfigPath] and [packageGraphPaths] are the exact pub-artifact
  /// files whose changes map to `packageConfigChanged` / `flutterDependenciesChanged`.
  /// Missing pub artifacts are checked every [missingFilePollingDelay] until
  /// they appear, then watched directly. The same delay is the polling cadence
  /// on platforms without native single-file watching.
  FileWatcher({
    required Iterable<String> watchPaths,
    String? packageConfigPath,
    Iterable<String> packageGraphPaths = const [],
    Iterable<String> persistentFilePaths = const [],
    this.debounceDelay = const Duration(milliseconds: 100),
    this.missingFilePollingDelay = const Duration(milliseconds: 500),
  }) : _watchPaths = {
         ...watchPaths.map(p.canonicalize),
         ...persistentFilePaths.map(p.canonicalize),
       },
       _packageConfigPath = packageConfigPath == null
           ? null
           : p.canonicalize(packageConfigPath),
       _packageGraphPaths = packageGraphPaths.map(p.canonicalize).toSet(),
       _persistentFilePaths = {
         ...persistentFilePaths.map(p.canonicalize),
         if (packageConfigPath != null) p.canonicalize(packageConfigPath),
         ...packageGraphPaths.map(p.canonicalize),
       };

  late final List<w.Watcher> _watchers = [
    for (final watchPath in _watchPaths)
      if (_persistentFilePaths.contains(watchPath))
        _PersistentFileWatcher(
          watchPath,
          pollingDelay: missingFilePollingDelay,
        )
      else if (Directory(watchPath).existsSync())
        w.DirectoryWatcher(watchPath)
      else if (File(watchPath).existsSync())
        w.FileWatcher(watchPath),
  ];

  /// An immutable view of the paths being watched.
  Set<String> get watchPaths => UnmodifiableSetView(_watchPaths);

  /// Completes when all underlying watchers are initialized.
  ///
  /// Subscribers must be listening to [onFilesChanged] before awaiting this,
  /// since watcher initialization only begins when the stream has subscribers.
  Future<void> get ready => Future.wait(_watchers.map((w) => w.ready));

  /// Stream of debounced, categorized file change events.
  late final Stream<FileChangeEvent> onFilesChanged = _buildStream();

  Stream<FileChangeEvent> _buildStream() {
    if (_watchers.isEmpty) return const Stream.empty();

    final mergedStream = _watchers.length == 1
        ? _watchers.first.events
        : StreamGroup.merge(_watchers.map((w) => w.events));

    return mergedStream
        .debounceBuffer(debounceDelay)
        .map((events) {
          final dartFiles = <String>{};
          final modelFiles = <String>{};
          var packageConfigChanged = false;
          var flutterDependenciesChanged = false;
          var pubspecChanged = false;
          final staticFiles = <String>{};

          for (final event in events) {
            final filePath = event.path;
            final canonical = p.canonicalize(filePath);
            // Two pub artifacts matter, each matched by its EXACT path (not
            // just basename):
            //
            // - package_config.json (the server's resolution): makes the
            //   server's Frontend Server reload its package map in place, no
            //   restart (KernelCompiler.invalidatePackageConfig).
            // - package_graph.json (each Flutter app's resolution): drives the
            //   Flutter dependency-closure check (hot reload vs restart vs
            //   relaunch).
            //
            // Exact-path matching means that in a non-workspace layout, where
            // the server and Flutter apps have separate .dart_tool dirs, the
            // *other* resolution's same-named file does not cross-trigger.
            // pub writes both back-to-back on `pub get`, but they are flagged
            // separately so a debounce window that splits them still triggers
            // each action - at worst as two reload steps instead of one.
            if (_packageConfigPath != null && canonical == _packageConfigPath) {
              packageConfigChanged = true;
            } else if (_packageGraphPaths.contains(canonical)) {
              flutterDependenciesChanged = true;
            } else if (_isWithinDartTool(filePath)) {
              // Any other .dart_tool churn (build artifacts, the output dill,
              // a sibling resolution's pub artifacts) is ignored.
            } else if (ModelHelper.isModelFile(filePath)) {
              modelFiles.add(filePath);
            } else if (p.extension(filePath) == '.dart') {
              dartFiles.add(filePath);
            } else if (p.basename(filePath) == 'pubspec.yaml') {
              pubspecChanged = true;
            } else {
              staticFiles.add(filePath);
            }
          }

          return FileChangeEvent(
            dartFiles: dartFiles,
            modelFiles: modelFiles,
            packageConfigChanged: packageConfigChanged,
            flutterDependenciesChanged: flutterDependenciesChanged,
            pubspecChanged: pubspecChanged,
            staticFiles: staticFiles,
          );
        })
        .where(
          (e) =>
              e.dartFiles.isNotEmpty ||
              e.modelFiles.isNotEmpty ||
              e.packageConfigChanged ||
              e.flutterDependenciesChanged ||
              e.pubspecChanged ||
              e.staticFilesChanged,
        );
  }
}
