import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:serverpod_cli/src/util/serverpod_cli_logger.dart';
import 'package:serverpod_shared/process_io.dart';
import 'package:serverpod_shared/serverpod_shared.dart';
import 'package:vm_service/vm_service.dart';
import 'package:vm_service/vm_service_io.dart';

/// Converts a VM service HTTP URI to a WebSocket URI.
String vmServiceWsUri(String httpUri) {
  final uri = Uri.parse(httpUri);
  final wsScheme = uri.isScheme('https') ? 'wss' : 'ws';
  final base = uri.replace(scheme: wsScheme).toString();
  return base.endsWith('/') ? '${base}ws' : '$base/ws';
}

/// Manages the server subprocess lifecycle.
///
/// Handles spawning, signal forwarding, output streaming, graceful shutdown,
/// and optional VM service connection for hot reload.
class ServerProcess {
  final String _serverDir;
  final String _target;
  final List<String> _serverArgs;
  final String _dartExecutable;
  final bool _enableVmService;
  final IOSink _stdout;
  final IOSink _stderr;

  /// Called at most once as a started process is discarded.
  ///
  /// Fires before teardown. Told later, a listener would read the last output
  /// as coming from a live process.
  final void Function()? _onDispose;

  /// Path to write the VM service info JSON file to. When set, passed
  /// to the child via `--write-service-info` and the URI is read from
  /// the file instead of parsing stdout. IDEs use this path in their
  /// `vmServiceInfoFile` launch configuration to auto-attach.
  final String? _vmServiceInfoFile;

  Process? _process;
  StreamSubscription? _sigtermSub;
  StreamSubscription? _stdoutSub;
  StreamSubscription? _stderrSub;

  Future<void> _outputDrained = Future.value();

  VmService? _vmService;
  String? _mainIsolateId;

  /// The HTTP VM service URI, set once [connectToVmService] has read it from
  /// the service info file. `null` before the child has published it (or if
  /// publication failed). Used by the `vm_proxy` to point its upstream at
  /// the live pod.
  String? _vmServiceUri;

  final Completer<int> _exitCodeCompleter = Completer<int>();
  final Completer<void> _vmServiceReady = Completer<void>();

  ServerProcess({
    required String serverDir,
    String target = 'bin/main.dart',
    required List<String> serverArgs,
    String? dartExecutable,
    bool enableVmService = false,
    String? vmServiceInfoFile,
    IOSink? stdoutSink,
    IOSink? stderrSink,
    void Function()? onDispose,
    Map<String, String>? environment,
  }) : _serverDir = serverDir,
       _target = target,
       _environment = environment,
       _serverArgs = serverArgs,
       _dartExecutable =
           dartExecutable ??
           p.join(
             getSdkPath(),
             'bin',
             Platform.isWindows ? 'dart.exe' : 'dart',
           ),
       _enableVmService = enableVmService,
       _vmServiceInfoFile = vmServiceInfoFile,
       _stdout = stdoutSink ?? stdout,
       _stderr = stderrSink ?? stderr,
       _onDispose = onDispose;

  /// Extra environment for the pod, merged over the inherited one.
  final Map<String, String>? _environment;

  /// Whether the server process is currently running.
  bool get isRunning => _process != null;

  /// Whether the VM service is connected.
  bool get isVmServiceConnected => _vmService != null;

  /// The VM service connection, if connected.
  VmService? get vmService => _vmService;

  /// The HTTP VM service URI for this process, or `null` if not yet available.
  String? get vmServiceUri => _vmServiceUri;

  /// Completes after [connectToVmService] successfully reads the VM service
  /// URI and connects. Never completes if the URI never resolves.
  Future<void> get vmServiceReady => _vmServiceReady.future;

  /// Completes with the process exit code when the server exits.
  Future<int> get exitCode => _exitCodeCompleter.future;

  /// Starts the server subprocess.
  ///
  /// If [dillPath] is provided, the server is started from the compiled
  /// kernel file. Otherwise, `dart run` uses the configured target.
  ///
  /// Use [exitCode] to wait for the process to exit.
  Future<void> start({String? dillPath}) async {
    if (_process != null) {
      throw StateError('Server process is already running.');
    }

    final args = <String>[];

    // Enable VM service for hot reload support.
    if (_enableVmService) {
      args.add('--enable-vm-service=0');
      if (_vmServiceInfoFile != null) {
        args.add('--write-service-info=$_vmServiceInfoFile');
      }
    }

    if (dillPath != null) {
      args.addAll([dillPath, ..._serverArgs]);
    } else {
      args.addAll(['run', _target, ..._serverArgs]);
    }

    // Delete any stale service info file from a previous run so that
    // connectToVmService reads the freshly written URI, not an old one.
    if (_vmServiceInfoFile != null) {
      await File(_vmServiceInfoFile).deleteIfExists();
    }

    final process = await Process.start(
      _dartExecutable,
      args,
      workingDirectory: _serverDir,
      environment: _environment,
    );
    _process = process;

    // Forward SIGTERM as SIGINT to the child for graceful shutdown.
    // SIGINT is used because it works cross-platform (CTRL_C_EVENT on Windows).
    // We don't forward SIGINT itself: the child inherits the process group,
    // so terminal SIGINT is already delivered to both processes by the OS.
    // SIGTERM is not supported on Windows, so skip forwarding there.
    // TODO: On Windows the child process is not terminated when the parent
    // exits. Consider using a Job Object (via FFI) to tie child lifetime
    // to the parent.
    if (!Platform.isWindows) {
      _sigtermSub = ProcessSignal.sigterm.watch().listen(
        (_) => process.kill(ProcessSignal.sigint),
      );
    }

    // Forward process output without exclusively binding the sinks,
    // so that the CLI logger can still write to stdout/stderr.
    final stdoutSub = process.stdout.listen(_stdout.add);
    final stderrSub = process.stderr.listen(_stderr.add);
    _stdoutSub = stdoutSub;
    _stderrSub = stderrSub;
    _outputDrained = Future.wait<void>([
      stdoutSub.asFuture<void>().catchError((_) {}),
      stderrSub.asFuture<void>().catchError((_) {}),
    ]).then((_) {});

    // Handle process exit asynchronously.
    unawaited(
      process.exitCode.then((code) async {
        _exitCodeCompleter.complete(code);
        await _cleanup();
      }),
    );
  }

  /// Connects to the server's VM service.
  ///
  /// Must be called after [start] and only when `enableVmService` is true.
  /// Reads the VM service URI from the service info file written by the
  /// child process via `--write-service-info`.
  Future<void> connectToVmService() async {
    final infoPath = _vmServiceInfoFile;
    if (infoPath == null) {
      throw StateError(
        'Cannot connect to VM service: vmServiceInfoFile was not set.',
      );
    }

    final httpUri = await _readVmServiceUri(infoPath);
    if (httpUri == null) {
      log.warning('VM service URI not found in $infoPath');
      return;
    }
    _vmServiceUri = httpUri;

    // The VM service may not be fully ready immediately after printing
    // its URI. Retry a few times with a short delay.
    final wsUri = vmServiceWsUri(httpUri);
    const maxRetries = 5;
    for (var attempt = 0; attempt < maxRetries; attempt++) {
      try {
        _vmService = await vmServiceConnectUri(wsUri);
        break;
      } on Exception {
        if (attempt == maxRetries - 1) {
          log.warning('Could not connect to VM service at $wsUri');
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
    }

    log.info('The Dart VM service is listening on $httpUri');

    // The pod may exit between connect and getVM (crash during init,
    // race with our exit listener disposing the connection). Treat that
    // as "no VM service available" so the watch session can keep running.
    final vmService = _vmService;
    if (vmService == null) {
      log.warning('VM service connection lost before initialisation.');
      return;
    }
    try {
      final vm = await vmService.getVM();
      _mainIsolateId = vm.isolates!.first.id!;
    } on RPCError catch (e) {
      log.warning('VM service connection lost during initialisation: $e');
      return;
    }

    if (!_vmServiceReady.isCompleted) _vmServiceReady.complete();
  }

  /// Hot reloads the server with a new kernel file at [dillPath].
  ///
  /// Pass `null` if VmService handles compile internally, ie.
  /// when not using watcher and incremental compilation.
  ///
  /// Returns `true` if the reload was successful.
  Future<bool> reload(String? dillPath) async {
    final vmService = _vmService;
    final isolateId = _mainIsolateId;
    if (vmService == null || isolateId == null) {
      return false;
    }

    final dillUri = dillPath == null
        ? null
        : Uri.file(p.absolute(dillPath)).toString();
    final report = await vmService.reloadSources(
      isolateId,
      rootLibUri: dillUri,
    );
    return report.success == true;
  }

  /// Notifies the server that static files have changed.
  ///
  /// Calls the `ext.relic.notifyStaticChange` VM service extension, which
  /// increments the static change counter. The browser polls this counter
  /// and refreshes when it changes.
  Future<void> notifyStaticChange() async {
    final vmService = _vmService;
    final isolateId = _mainIsolateId;
    if (vmService == null || isolateId == null) return;

    await vmService.callServiceExtension(
      'ext.relic.notifyStaticChange',
      isolateId: isolateId,
    );
  }

  /// Asks the browsers of the server's Jaspr apps to reload.
  ///
  /// Calls the `ext.serverpod.jaspr.reloadClients` VM service extension that
  /// `serverpod_jaspr` registers. [hotReload] loads new browser code into the
  /// running page first, and [restart] loads the page from scratch.
  /// [generations] is the generation of each app's browser code by app id,
  /// which the server writes into the pages it renders from now on.
  Future<void> reloadJasprClients({
    bool hotReload = false,
    bool restart = false,
    Map<String, int> generations = const {},
  }) => _callJasprReloadClients({
    'hotReload': '$hotReload',
    'restart': '$restart',
    'generations': jsonEncode(generations),
  });

  /// Tells the server the generation of each app's browser code by app id,
  /// without reloading the pages.
  Future<void> reportJasprGenerations(Map<String, int> generations) =>
      _callJasprReloadClients({
        'reload': 'false',
        'generations': jsonEncode(generations),
      });

  Future<void> _callJasprReloadClients(Map<String, String> args) async {
    final vmService = _vmService;
    final isolateId = _mainIsolateId;
    if (vmService == null || isolateId == null) return;

    await vmService.callServiceExtension(
      'ext.serverpod.jaspr.reloadClients',
      isolateId: isolateId,
      args: args,
    );
  }

  /// Stops the server process gracefully with SIGTERM.
  ///
  /// Cancels signal forwarding first to prevent double-delivery (e.g. the
  /// CLI receiving SIGINT and both the forwarder and [stop] sending signals).
  ///
  /// Returns the exit code. Falls back to SIGKILL after [timeout].
  Future<int> stop({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final process = _process;
    if (process == null) return 0;

    // Cancel signal forwarding before sending our own signal.
    await _sigtermSub?.cancel();
    _sigtermSub = null;

    // Use SIGINT rather than SIGTERM: on Windows SIGTERM maps to
    // TerminateProcess (immediate kill), while SIGINT sends CTRL_C_EVENT
    // which allows the server to shut down gracefully.
    process.kill(ProcessSignal.sigint);

    final exitCode = await process.exitCode.timeout(
      timeout,
      onTimeout: () {
        log.warning(
          'Server did not stop within ${timeout.inSeconds}s, '
          'sending SIGKILL.',
        );
        process.kill(ProcessSignal.sigkill);
        return process.exitCode;
      },
    );

    await _cleanup();
    return exitCode;
  }

  /// Reads the VM service URI from the service info JSON file.
  ///
  /// The file is written by the child process via `--write-service-info`
  /// and may not appear immediately. Polls with a short delay.
  Future<String?> _readVmServiceUri(String path) async {
    final file = File(path);
    log.debug('Polling VM service info file: ${file.absolute.path}');
    const maxAttempts = 300;
    const delay = Duration(milliseconds: 100);

    for (var i = 0; i < maxAttempts; i++) {
      if (!isRunning) return null;
      if (file.existsSync()) {
        try {
          final contents = file.readAsStringSync();
          final json = jsonDecode(contents) as Map<String, dynamic>;
          final uri = json['uri'] as String?;
          if (uri != null) return uri;
        } on FormatException {
          // File may be partially written, so retry.
        }
      }
      await Future<void>.delayed(delay);
    }

    return null;
  }

  Completer<void>? _cleanupCompleter;

  Future<void> _cleanup() async {
    // Guard: both start()'s exit listener and stop() may call _cleanup().
    // Use a completer so the second caller awaits the first cleanup.
    if (_cleanupCompleter != null) return _cleanupCompleter!.future;
    if (_process == null) return;

    final completer = Completer<void>();
    _cleanupCompleter = completer;

    _onDispose?.call();

    try {
      _process = null;
      await _vmService?.dispose();
      _vmService = null;
      _mainIsolateId = null;
      // Bounded, since a grandchild that inherited a pipe keeps it open.
      await _outputDrained.timeout(
        const Duration(seconds: 2),
        onTimeout: () {},
      );
      await _stdoutSub?.cancel();
      await _stderrSub?.cancel();
      await _sigtermSub?.cancel();
      _stdoutSub = null;
      _stderrSub = null;
      _sigtermSub = null;
      // The sinks outlive this process, so end its unfinished line here.
      await _stdout.flush();
      await _stderr.flush();

      // Clean up the service info file so stale URIs are not picked up.
      if (_vmServiceInfoFile != null) {
        await File(_vmServiceInfoFile).deleteIfExists();
      }
    } finally {
      completer.complete();
    }
  }
}
