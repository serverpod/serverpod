import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:serverpod_cli/src/commands/messages.dart';
import 'package:serverpod_cli/src/commands/start/file_watcher.dart';
import 'package:serverpod_cli/src/commands/start/flutter_app_manager.dart';
import 'package:serverpod_cli/src/commands/start/jaspr/jaspr_apps.dart';
import 'package:serverpod_cli/src/commands/start/kernel_compiler.dart';
import 'package:serverpod_cli/src/commands/start/native_assets_builder.dart';
import 'package:serverpod_cli/src/commands/start/package_dependency_tracker.dart';
import 'package:serverpod_cli/src/commands/start/server_process.dart';
import 'package:serverpod_cli/src/generator/analyzers.dart';
import 'package:serverpod_cli/src/util/serverpod_cli_logger.dart';

/// Runs code generation for the given affected file paths.
///
/// The function should update analyzer contexts and generate code as needed.
/// Returns a [GenerateResult] with success status and the set of files
/// written by code generation.
typedef GenerateAction = Future<GenerateResult> Function(
  Set<String> affectedPaths,
);

/// Reloads the companion Flutter app configuration from the server's pubspec.
typedef FlutterAppsLoader = Future<void> Function();

/// Creates a new server process, starts it, connects VM service,
/// and returns it ready for use.
///
/// [dillPath] is the compiled kernel file to boot from. Pass `null`
/// when no Frontend Server is configured. The factory then starts the
/// server via `dart run` and the VM's own kernel service drives reloads.
typedef ServerProcessFactory = Future<ServerProcess> Function(String? dillPath);

/// Runs a full code generation across the whole project (not just the changed
/// paths), returning the result.
///
/// Used to recover from a degraded start via [WatchSession.retryStart], where
/// there is no incremental change event to drive generation.
typedef FullGenerateAction = Future<GenerateResult> Function();

/// The lifecycle state of a [WatchSession].
///
/// Used to suppress spurious crash detection during intentional server
/// restarts and to guard against reentrancy.
enum SessionState {
  /// Normal operation. Server exit in this state is treated as a crash.
  idle,

  /// The server is being restarted due to a hot reload failure.
  restarting,

  /// Migrations are being applied against the live database.
  applyingMigration,

  /// The session has been disposed. No further operations are expected.
  disposed,
}

/// Action invoked by [WatchSession.applyMigration].
typedef ApplyMigrationsAction = Future<void> Function();

bool _alwaysServesWeb() => true;

/// Orchestrates the watch-mode reload cycle.
///
/// Handles file change events by determining whether code generation,
/// compilation (incremental or full restart), and hot reload or server
/// restart are needed.
///
/// Generated directory paths ([generatedDirPaths]) are used to split
/// incoming `.dart` file changes into source files (which trigger generation)
/// and generated files (which only need compilation). This ensures the
/// incremental compiler sees all `.dart` changes, including those produced
/// by code generation.
///
/// When [compiler] is `null`, the session runs code generation and triggers
/// VM service reloads via the VM's built-in kernel service rather than the
/// Frontend Server. Static file change handling is unaffected.
///
/// When [initialServer] is `null`, the session starts in a *degraded* state:
/// the project failed to generate or compile at launch, so no server is
/// running yet. The session keeps watching. The first file change that makes
/// generation and compilation succeed boots the server (in watch mode), and
/// [retryStart] does the same on demand (used by `--no-watch`, which has no
/// file watcher to recover automatically).
class WatchSession {
  final KernelCompiler? _compiler;
  final NativeAssetsApplier? _nativeAssetsBuilder;
  final GenerateAction _generate;
  final FullGenerateAction? _fullGenerate;
  final ServerProcessFactory? _createServer;
  final Set<String> _generatedDirPaths;
  final ApplyMigrationsAction _applyMigrationsAction;

  /// Tracks the server package's own dependency closure so a shared-resolution
  /// (workspace) `package_config.json` change only drives a server reload when
  /// the server's closure actually changed. `null` disables the gate (no
  /// compiler / unresolved resolution), preserving the always-reload behavior.
  final PackageDependencyTracker? _serverDependencyTracker;

  final FlutterAppManager? _flutterManager;
  final FlutterAppsLoader? _flutterAppsLoader;

  /// The Jaspr apps whose browser code the session compiles, if any.
  final JasprApps? _jasprApps;

  /// Whether the pod serves web pages, read on each reload since it can change.
  final bool Function() _servesWeb;

  /// Whether a Flutter app process is currently running. Used e.g. to label
  /// the Ctrl+R action as a start or a restart.
  bool get isFlutterAppRunning =>
      _flutterManager?.runningAppIds.isNotEmpty ?? false;

  final Completer<int> _done = Completer<int>();

  /// Dart file paths from prior cycles that the FES has not accepted: their
  /// compile was rejected, or code generation failed before they were compiled.
  /// These must be invalidated on the next compile attempt since the FES
  /// rolled back to its last accepted state or never heard about them.
  final Set<String> _pendingPaths = {};

  /// Whether a prior `package_config.json` change still needs to be invalidated
  /// because the compile that carried it failed (and was rolled back) or never
  /// ran because code generation failed. Without this, a dependency change that
  /// races a transient error would be dropped, and the new package would stay
  /// unresolved until the next `package_config.json` write.
  bool _pendingPackageConfig = false;

  /// The running server, or `null` while the session is degraded (no server
  /// has booted yet because the project failed to build at launch).
  ServerProcess? _server;

  SessionState _state = SessionState.idle;

  /// Serializes restart and migration operations. Each operation chains onto
  /// the previous one via [_pending], so concurrent calls execute in order.
  /// Always use [_chain] to update.
  Future<void> _pending = Future.value();

  /// Queues [body] behind [_pending].
  Future<T> _chain<T>(Future<T> Function() body) {
    final task = _pending.then((_) => body());
    _pending = task.then((_) {}, onError: (_) {}); // errors don't block queue
    return task; // .. but raise to caller
  }

  /// Queues [body] via [_chain], guarding the disposed state on both edges:
  /// throws a [StateError] synchronously if the session is already disposed
  /// when called, and - because the session may be disposed while the call
  /// sits queued - returns [whenDisposed] without running [body] if disposal
  /// happens before it reaches the front of the queue.
  Future<T> _chainGuarded<T>(
    Future<T> Function() body, {
    required T Function() whenDisposed,
  }) {
    if (_state == SessionState.disposed) {
      throw StateError('Session has been disposed.');
    }
    return _chain(() async {
      if (_state == SessionState.disposed) return whenDisposed();
      return body();
    });
  }

  /// Runs [body] after any in-flight work, or throws [StateError] if disposed.
  Future<T> runSerialized<T>(Future<T> Function() body) {
    if (_state == SessionState.disposed) {
      throw StateError('Session has been disposed.');
    }
    return _chain(() async {
      if (_state == SessionState.disposed) {
        throw StateError('Session has been disposed.');
      }
      return body();
    });
  }

  final StreamController<void> _vmServiceUriChangesController =
      StreamController<void>.broadcast();

  WatchSession({
    KernelCompiler? compiler,
    NativeAssetsApplier? nativeAssetsBuilder,
    required GenerateAction generate,
    FullGenerateAction? fullGenerate,
    ServerProcessFactory? createServer,
    ServerProcess? initialServer,
    required Set<String> generatedDirPaths,
    required ApplyMigrationsAction applyMigrationsAction,
    PackageDependencyTracker? serverDependencyTracker,
    FlutterAppManager? flutterManager,
    FlutterAppsLoader? flutterAppsLoader,
    JasprApps? jasprApps,
    bool Function() servesWeb = _alwaysServesWeb,
  }) : _compiler = compiler,
       _jasprApps = jasprApps,
       _servesWeb = servesWeb,
       _nativeAssetsBuilder = nativeAssetsBuilder,
       _generate = generate,
       _fullGenerate = fullGenerate,
       _createServer = createServer,
       _server = initialServer,
       _generatedDirPaths = generatedDirPaths,
       _applyMigrationsAction = applyMigrationsAction,
       _serverDependencyTracker = serverDependencyTracker,
       _flutterManager = flutterManager,
       _flutterAppsLoader = flutterAppsLoader {
    assert(
      nativeAssetsBuilder == null || compiler != null,
      'nativeAssetsBuilder requires a compiler.',
    );
    assert(
      initialServer != null || createServer != null,
      'A degraded session (null initialServer) needs a createServer to boot.',
    );
    if (initialServer != null) {
      _monitorExit(initialServer);
      _trackVmServiceUri(initialServer);
    }
  }

  /// Completes when the server exits unexpectedly (crash).
  Future<int> get done => _done.future;

  /// Returns `true` if a server process is currently running. `false` while the
  /// session is degraded (no server booted yet) or after it has shut down.
  bool get isRunning => _server != null && !_done.isCompleted;

  /// The current HTTP VM service URI of the running server, or `null` if not
  /// yet available (including while degraded).
  String? get vmServiceUri => _server?.vmServiceUri;

  /// Fires each time a new server process publishes its VM service URI. The
  /// URI itself is read via [vmServiceUri]; the stream just signals "changed".
  Stream<void> get vmServiceUriChanges => _vmServiceUriChangesController.stream;

  /// Processes a single (merged) file change event.
  Future<void> handleFileChange(FileChangeEvent event) =>
      _chain(() => _handleFileChange(event));

  Future<void> _handleFileChange(FileChangeEvent event) async {
    // Scope a package_config.json change to the SERVER's own dependency closure.
    // In a pub workspace the resolution is shared, so a Flutter-only (or
    // dev/test-only) dependency change rewrites package_config.json without
    // touching the server's closure - and must not reload the server. Always
    // call refreshClosure() when the file changed so the tracker's baseline
    // advances even when we suppress. Only a `none` result downgrades, and a
    // pending invalidation from a prior failed cycle still rides along
    // independently (see _pendingPackageConfig in _compileAndReload).
    var serverDepsChanged = event.packageConfigChanged;
    if (event.packageConfigChanged &&
        _serverDependencyTracker?.refreshClosure() ==
            PackageDependencyChange.none) {
      serverDepsChanged = false;
    }

    // Jaspr's generated files, compiled in the cycle that generated them.
    final dartFiles = {...event.dartFiles}
      ..removeWhere((f) => _jasprApps?.isSettledGenerated(f) ?? false);

    final hasDartChanges =
        dartFiles.isNotEmpty ||
        event.modelFiles.isNotEmpty ||
        serverDepsChanged;

    // Pubspec changes could be for the server.
    // In which case, the flutter apps should be reloaded if necessary.
    if (event.pubspecChanged) await _reloadFlutterAppsIfChanged();

    // Static-only changes (HTML, JS, CSS, templates) and dependency-only
    // changes: no compilation needed. The browser refresh is tied to static
    // files specifically - a dependency-only change doesn't affect
    // server-rendered pages.
    if (!hasDartChanges) {
      if (event.flutterDependenciesChanged || event.pubspecChanged) {
        await _reloadOrRestartFlutterApps(changedPaths: const []);
      }
      if (event.staticFilesChanged) {
        await _notifyBrowserRefresh();
        if (_jasprApps case final apps?
            when event.staticFiles.any(apps.isStaticFile)) {
          await _reloadJasprClients(JasprClientUpdate.restart);
        }
      }
      return;
    }

    // Split .dart files into source (triggers generation) and generated
    // (only needs compilation).
    final sourceDartFiles = <String>{};
    final generatedDartFiles = <String>{};
    for (final f in dartFiles) {
      if (_isGenerated(f)) {
        generatedDartFiles.add(f);
      } else {
        sourceDartFiles.add(f);
      }
    }

    log.info('Files changed');
    if (sourceDartFiles.isNotEmpty) log.debug('  .dart: $sourceDartFiles');
    if (generatedDartFiles.isNotEmpty) {
      log.debug('  .dart (generated): $generatedDartFiles');
    }
    if (event.modelFiles.isNotEmpty) log.debug('  .spy: ${event.modelFiles}');
    if (serverDepsChanged) log.debug('  package_config.json changed');

    // Hand every changed source file to generation. Its analysis of the
    // files decides whether they affect the generated code: helper files and
    // pure business logic that don't declare endpoints or future calls
    // generate nothing - compile alone picks up their changes.
    final affectedPaths = {
      ...sourceDartFiles,
      ...event.modelFiles,
    };

    Set<String> genOutputFiles = const {};
    if (affectedPaths.isNotEmpty) {
      final genResult = await _generate(affectedPaths);
      if (!genResult.success) {
        log.error('Code generation failed. Server not reloaded.');
        // Nothing is compiled this cycle, so carry its changes over to the
        // next compile. Otherwise the FES is never told about them and keeps
        // compiling their previous content.
        _pendingPaths.addAll({
          ...sourceDartFiles,
          ...genResult.generatedFiles,
          ...generatedDartFiles,
        });
        if (serverDepsChanged) {
          _pendingPackageConfig = true;
          // The skipped compile would also have made the hook runner re-read
          // package_config.json.
          _nativeAssetsBuilder?.reset();
        }
        return;
      }
      genOutputFiles = genResult.generatedFiles;
    }

    final jasprApps = _jasprApps;
    if (jasprApps != null) {
      genOutputFiles = {
        ...genOutputFiles,
        ...await jasprApps.generate(sourceDartFiles),
      };
    }

    // Paths a failed server compile parked are the browser code's too: its
    // compiler does not see them until this cycle's recompile.
    final jasprChanges = {
      ..._pendingPaths,
      ...sourceDartFiles,
      ...genOutputFiles,
      ...generatedDartFiles,
    };

    // Degraded start: no server is running yet because the project failed to
    // build at launch. Generation just succeeded (or was unnecessary), so try
    // a full compile and boot the server from scratch. A still-failing compile
    // leaves the session degraded for the next change to retry. The browser
    // code compiles meanwhile, and the new server process makes the pages
    // load again.
    if (_server == null) {
      final (booted, _) = await (
        _fullCompileAndRestart(),
        jasprApps?.recompile(jasprChanges) ??
            Future.value(JasprClientUpdate.none),
      ).wait;
      if (booted) {
        await _restartAllFlutterApps();
        await _notifyBrowserRefresh();
      }
      return;
    }

    // Without a compiler, drive a reload through the VM's own kernel
    // service instead of the FES pipeline.
    if (_compiler == null) {
      final reloaded = await _reloadOrRestart(null);
      await _reloadOrRestartFlutterApps(
        changedPaths: {...sourceDartFiles, ...generatedDartFiles},
      );
      if (reloaded) await _notifyBrowserRefresh();
      return;
    }

    // Merge all .dart paths for the compiler: source files, generated files
    // from generation output, and generated files detected by the watcher.
    final allDartChanges = {
      ...sourceDartFiles,
      ...genOutputFiles,
      ...generatedDartFiles,
    };

    // The browser code compiles alongside the server. Browsers reload only
    // after both, so a hot reload never meets server HTML from older code.
    final (reloaded, clientUpdate) = await (
      _compileAndReload(
        dartFiles: allDartChanges,
        packageConfigChanged: serverDepsChanged,
      ),
      jasprApps?.recompile(jasprChanges) ??
          Future.value(JasprClientUpdate.none),
    ).wait;
    // Always refresh Flutter: flutter/lib-only changes short-circuit the server
    // compile but still need a Flutter refresh (escalated when dependencies
    // changed, otherwise a hot reload).
    await _reloadOrRestartFlutterApps(changedPaths: allDartChanges);
    if (reloaded) await _notifyBrowserRefresh();
    await _reloadJasprClientsAfterCycle(
      serverReloaded: reloaded,
      serverFailed: _pendingPaths.isNotEmpty || _pendingPackageConfig,
      clientUpdate: clientUpdate,
    );
  }

  /// The browser update held back while the server failed to compile.
  JasprClientUpdate _pendingClientUpdate = JasprClientUpdate.none;

  /// Reloads the Jaspr pages once the server runs code that matches the
  /// browser code.
  ///
  /// New browser code against the old server's markup would hydrate the
  /// wrong components, so the update waits in [_pendingClientUpdate] until a
  /// cycle compiles the server. A failed browser compile keeps the old code
  /// in the pages and leaves the pending update as it is.
  ///
  /// Meanwhile the server learns the generation on disk. A page that loads
  /// the new code then matches it and waits for the reload, instead of
  /// reloading itself every second.
  Future<void> _reloadJasprClientsAfterCycle({
    required bool serverReloaded,
    required bool serverFailed,
    required JasprClientUpdate clientUpdate,
  }) async {
    if (clientUpdate == JasprClientUpdate.failed) return;
    if (clientUpdate.index > _pendingClientUpdate.index) {
      _pendingClientUpdate = clientUpdate;
    }
    if (serverFailed) {
      if (clientUpdate != JasprClientUpdate.none) {
        await _reportJasprGenerations();
      }
      return;
    }
    final update = _pendingClientUpdate;
    if (!serverReloaded && update == JasprClientUpdate.none) return;
    _pendingClientUpdate = JasprClientUpdate.none;
    await _reloadJasprClients(update);
  }

  /// Asks the browsers of the Jaspr apps to show the new code.
  ///
  /// The page is fetched again from the server in every case, so server
  /// rendered parts update too. [update] says what happens to the browser
  /// code first.
  Future<void> _reloadJasprClients(JasprClientUpdate update) async {
    if (_jasprApps == null) return;
    final server = _server;
    if (server == null || !server.isVmServiceConnected) return;
    try {
      await server.reloadJasprClients(
        hotReload: update == JasprClientUpdate.hotReload,
        restart: update == JasprClientUpdate.restart,
        generations: _jasprApps.generations,
      );
      log.info('Reloaded Jaspr pages (${update.name}).');
    } catch (e) {
      log.warning('Reloading Jaspr pages failed: $e');
    }
  }

  /// Tells the server the generation of each app's browser code.
  Future<void> _reportJasprGenerations() async {
    final jasprApps = _jasprApps;
    final server = _server;
    if (jasprApps == null || server == null || !server.isVmServiceConnected) {
      return;
    }
    try {
      await server.reportJasprGenerations(jasprApps.generations);
    } catch (e) {
      log.warning('Reporting Jaspr generations failed: $e');
    }
  }

  /// Reloads the companion Flutter app config from the server's `pubspec.yaml`.
  Future<void> _reloadFlutterAppsIfChanged() async {
    final reloadApps = _flutterAppsLoader;
    if (reloadApps == null) return;

    final manager = _flutterManager;
    if (manager == null) return;

    try {
      if (!manager.hasServerFlutterAppsChanged()) return;
      await reloadApps();
      log.info(flutterAppsConfigChanged);
    } catch (e) {
      log.warning('Failed to reload Flutter app config: $e');
    }
  }

  /// Refreshes affected running Flutter apps after a file change.
  Future<void> _reloadOrRestartFlutterApps({
    required Iterable<String> changedPaths,
  }) async {
    final manager = _flutterManager;
    if (manager == null) return;

    final appIds = manager.appIdsForChangedPaths(changedPaths);
    await appIds.map((appId) async {
      final change = manager.checkDependencyChange(appId);
      if (changedPaths.isEmpty && change == PackageDependencyChange.none) {
        return;
      }
      await _reloadOrRestartFlutterApp(change, appId: appId);
    }).wait;
  }

  /// Refreshes a Flutter app after a file change with the lightest step that
  /// picks the change up: a hot reload by default, a hot restart when
  /// pure-Dart dependencies changed, or a full process relaunch when native
  /// code changed. The relaunch calls the action directly rather than via
  /// [restartFlutterApp] since we are already running inside [_chain].
  Future<void> _reloadOrRestartFlutterApp(
    PackageDependencyChange change, {
    required String appId,
  }) async {
    switch (change) {
      case PackageDependencyChange.assets:
        log.info(flutterAssetsFontsChanged);
        await _flutterManager?.restart(appId);
      case PackageDependencyChange.native:
        log.info(flutterDependenciesChangedNative);
        await _flutterManager!.restart(appId);
      case PackageDependencyChange.dartOnly:
        log.info(flutterDependenciesChangedDart);
        await _restartFlutter(appId);
      case PackageDependencyChange.none:
        await _reloadFlutter(appId);
    }
  }

  /// Returns `true` if [path] is inside a generated directory.
  bool _isGenerated(String path) =>
      _generatedDirPaths.any((prefix) => p.isWithin(prefix, path));

  /// Triggers a refresh of any connected browsers by bumping the server's
  /// static change counter, which the dev auto-refresh script polls. Called
  /// both for static file changes and after the server reloads new Dart code,
  /// so server-rendered web pages stay in sync.
  Future<void> _notifyBrowserRefresh() async {
    if (!_servesWeb()) return;
    final server = _server;
    if (server == null || !server.isVmServiceConnected) {
      log.debug('Server VM service not connected; skipping browser refresh.');
      return;
    }
    try {
      await server.notifyStaticChange();
      log.info(browserRefreshTriggered);
    } catch (e) {
      log.warning('Browser refresh failed: $e');
    }
  }

  /// Compiles changed files and hot-reloads or restarts the server.
  ///
  /// Returns `true` if the server is now running the new code, `false` if
  /// generation, native build hooks, or compilation failed (or there was
  /// nothing to compile).
  Future<bool> _compileAndReload({
    required Set<String> dartFiles,
    required bool packageConfigChanged,
    bool forceFullCompile = false,
  }) async {
    final compiler = _compiler!;

    // Compile changes. Merge any paths carried over from prior cycles whose
    // compile was rejected or skipped, so the FES invalidates them (reject
    // rolls back its state).
    final changedPaths = {..._pendingPaths, ...dartFiles};
    // Likewise carry a package_config change forward if a prior compile that
    // should have invalidated it failed or was skipped.
    final invalidatePackageConfig =
        packageConfigChanged || _pendingPackageConfig;

    // 1. Run native build hooks (if configured). The hook runner caches on
    //    input hashes, so this is cheap when nothing changed. A manifest
    //    content change requires a fresh FES because `--native-assets` is
    //    only read at startup. The apply step restarts in that case and
    //    reports back so we don't double-restart below.
    var compilerRestartedByHooks = false;
    final builder = _nativeAssetsBuilder;
    if (builder != null) {
      if (packageConfigChanged) builder.reset();
      switch (await builder.applyTo(compiler)) {
        case NativeAssetsApplyFailure(:final message):
          log.error('$message Server not reloaded.');
          if (changedPaths.isNotEmpty) _pendingPaths.addAll(changedPaths);
          if (invalidatePackageConfig) _pendingPackageConfig = true;
          return false;
        case NativeAssetsApplySuccess(:final restarted):
          if (restarted) {
            compilerRestartedByHooks = true;
            _pendingPaths.clear();
          }
      }
    }

    // 2. Bring the FES into the right state for this cycle.
    CompileResult? result;
    if (forceFullCompile) {
      _pendingPaths.clear();
      if (!compilerRestartedByHooks) await compiler.reset();
      result = await compileWithProgress(
        'Compiling server',
        compiler,
        rejectOnFailure: true,
      );
    } else if (changedPaths.isNotEmpty ||
        invalidatePackageConfig ||
        compilerRestartedByHooks) {
      // A package_config.json change is picked up incrementally: passing its
      // URI in the invalidated set makes the Frontend Server reload the
      // package map in place, so no process restart is needed. (When the
      // hooks already restarted the FES it's in initial state, so the next
      // compile is full and reads package_config.json fresh anyway.)
      result = await compileWithProgress(
        'Compiling server',
        compiler,
        changedPaths: changedPaths,
        invalidatePackageConfig: invalidatePackageConfig,
        rejectOnFailure: true,
      );
    } else {
      // No changes to compile.
      return false;
    }

    if (result == null) {
      // Compilation failed - remember what needs re-invalidation next time.
      _pendingPaths.addAll(changedPaths);
      if (invalidatePackageConfig) _pendingPackageConfig = true;
      return false;
    }

    _pendingPaths.clear();
    _pendingPackageConfig = false;
    await compiler.accept();

    if (compilerRestartedByHooks) {
      // The FES restart inside applyTo put it back in initial state, so the
      // compile above was a FULL one (see the `|| compilerRestartedByHooks`
      // branch) and result.dillOutput is a bootable full kernel here - unlike a
      // normal accepted increment. The running isolate linked the OLD native
      // assets at startup, and a hot reload never re-resolves them, so the pod
      // must be process-restarted to pick up the rebuilt dylibs. Mirrors the
      // Flutter `native` -> relaunch escalation.
      if (_state == SessionState.disposed) return false;
      log.info(serverNativeAssetsChanged);
      await _restartServer(result.dillOutput!);
      return true;
    }

    return _reloadOrRestart(result);
  }

  /// Attempts hot reload, falling back to a server restart if reload fails.
  ///
  /// Returns `true` if the server is now running the new code (via a
  /// successful hot reload or restart), `false` otherwise.
  Future<bool> _reloadOrRestart(CompileResult? result) async {
    if (await _reload(result?.dillOutput)) return true;
    return _fullCompileAndRestart();
  }

  /// Resets the compiler, produces a fresh full dill, and restarts the server.
  ///
  /// The full compile is required because the FES `outputDill` after accepted
  /// increments is not generally bootable.
  ///
  /// Returns `true` if the server was restarted, `false` if compile failed or
  /// the session was disposed before restart.
  Future<bool> _fullCompileAndRestart() async {
    String? dillPath;
    final compiler = _compiler;
    if (compiler != null) {
      _pendingPaths.clear();
      _pendingPackageConfig = false;
      await compiler.reset();
      final fullResult = await compileWithProgress(
        'Compiling server',
        compiler,
        rejectOnFailure: true,
      );
      if (fullResult == null) return false;
      await compiler.accept();
      dillPath = fullResult.dillOutput!;
    }

    // dispose() isn't queued onto [_chain], so it can race the compile above.
    if (_state == SessionState.disposed) return false;

    await _restartServer(dillPath);
    return true;
  }

  /// Forces a hot reload.
  ///
  /// Forces a full recompile and hot reload (or restart).
  ///
  /// Useful when the user explicitly requests a reload via a button press.
  Future<void> forceReload() {
    if (_state == SessionState.disposed) {
      throw StateError('Session has been disposed.');
    }
    return _chain(() async {
      final bool reloaded;
      if (_compiler == null) {
        // forceReload doesn't fall through to restart. The file-change
        // path does (via _reloadOrRestart). Different intents.
        reloaded = await _reload(null);
      } else {
        reloaded = await _compileAndReload(
          dartFiles: const {},
          packageConfigChanged: false,
          forceFullCompile: true,
        );
      }
      await _reloadAllFlutterApps();
      if (reloaded) await _notifyBrowserRefresh();
    });
  }

  /// Forces a full server process restart (clears singletons, pools, and
  /// caches that survive a hot reload). More expensive than [forceReload];
  /// recompiles from scratch. Hot-restarts the Flutter app afterwards so it
  /// reconnects to the fresh server. To fully relaunch the Flutter process
  /// (e.g. to pick up new dependencies), use [restartFlutterApp].
  Future<void> forceRestart() {
    if (_state == SessionState.disposed) {
      throw StateError('Session has been disposed.');
    }
    if (_createServer == null) {
      throw StateError('Restart is not supported in this session.');
    }
    return _chain(() async {
      if (await _fullCompileAndRestart()) {
        await _restartAllFlutterApps();
        await _notifyBrowserRefresh();
      }
    });
  }

  /// Launches [appId] when not already running. Returns `true` when the app
  /// was already running (no launch attempted), `false` when a launch was
  /// attempted. Serialized behind any in-flight reload, restart, or migration
  /// via [_chainGuarded] (which also reports `true` if the session is disposed
  /// while queued). Throws a [StateError] if the session has been disposed.
  Future<bool> spawnFlutterApp(String appId) {
    return _chainGuarded(() async {
      final manager = _flutterManager;
      if (manager == null) return false;

      final alreadyRunning = manager.isRunning(appId);
      if (!alreadyRunning) await manager.launch(appId);
      return alreadyRunning;
    }, whenDisposed: () => true);
  }

  /// Relaunches [appId]: stops and restarts when running, launches when
  /// stopped. Serialized via [_chainGuarded]. Throws a [StateError] if the
  /// session has been disposed.
  Future<void> relaunchFlutterApp(String appId) {
    return _chainGuarded(() async {
      final manager = _flutterManager;
      if (manager == null) return;

      if (manager.isRunning(appId)) {
        await manager.restart(appId);
      } else {
        await manager.launch(appId);
      }
    }, whenDisposed: () {});
  }

  /// Stops [appId] without relaunching. No-op when [appId] is unknown or not
  /// running. Serialized via [_chainGuarded]. Throws a [StateError] if the
  /// session has been disposed.
  Future<void> stopFlutterApp(String appId) {
    return _chainGuarded(() async {
      final manager = _flutterManager;
      if (manager == null) return;
      if (!manager.isRunning(appId)) return;
      await manager.stop(appId);
    }, whenDisposed: () {});
  }

  /// Queues [FlutterAppManager.launchAutoLaunchApps] behind in-flight work.
  ///
  /// A session disposed while this waits launches nothing.
  Future<void> launchAutoLaunchApps() {
    return _chainGuarded(() async {
      await _flutterManager?.launchAutoLaunchApps();
    }, whenDisposed: () {});
  }

  /// Recovers from a degraded start by regenerating, compiling and booting.
  ///
  /// A no-op while a server runs. Throws a [StateError] after [dispose].
  Future<void> retryStart() {
    if (_state == SessionState.disposed) {
      throw StateError('Session has been disposed.');
    }
    if (_createServer == null) {
      throw StateError('Restart is not supported in this session.');
    }
    return _chain(() async {
      // The session may have been disposed while this call was queued, or a
      // concurrent change may have already booted the server.
      if (_state == SessionState.disposed || _server != null) return;

      final fullGenerate = _fullGenerate;
      if (fullGenerate != null) {
        final genResult = await fullGenerate();
        if (!genResult.success) {
          log.error('Code generation failed. Server not started.');
          return;
        }
      }

      if (await _fullCompileAndRestart()) {
        await _restartAllFlutterApps();
        await _notifyBrowserRefresh();
      }
    });
  }

  /// Fully (re)launches the Flutter app: kills the running `flutter run`
  /// process (if any) and launches a fresh one - including launching it from
  /// scratch when none is running, e.g. after a `--no-flutter` start. Unlike
  /// the Flutter hot restart bundled into [forceRestart], this only drives the
  /// Flutter process and is independent of the server's compiler, so it works
  /// in both watch and non-watch mode.
  ///
  /// No-op when the project has no Flutter package. Serialized behind any
  /// in-flight reload, restart, or migration via [_chainGuarded]. Throws a
  /// [StateError] if the session has been disposed. If disposal happens while
  /// the call is queued it bails without respawning a process we'd leak.
  Future<void> restartFlutterApp() {
    return _chainGuarded(() async {
      final manager = _flutterManager;
      if (manager == null) return;

      final running = manager.runningAppIds.toList();
      if (running.isEmpty) {
        if (manager.apps.isNotEmpty) {
          await manager.launch(manager.apps.first.id);
        }
        return;
      }
      await running.map(manager.restart).wait;
    }, whenDisposed: () {});
  }

  /// Applies pending database migrations.
  ///
  /// Migrations are applied via the [ApplyMigrationsAction] supplied at
  /// construction time (typically a CLI-side runner that connects to
  /// the database directly).
  ///
  /// If another restart or migration is in progress, this call waits
  /// for it to finish before proceeding. Throws a [StateError] if the
  /// session has been disposed.
  Future<void> applyMigration() {
    if (_state == SessionState.disposed) {
      throw StateError('Session has been disposed.');
    }
    return _chain(() async {
      // The session may have been disposed while this call was queued.
      if (_state == SessionState.disposed) {
        throw StateError('Session has been disposed.');
      }
      _state = SessionState.applyingMigration;
      try {
        await _applyMigrationsAction();
        // Migrations regen the client lib, so refresh Flutter.
        await _reloadAllFlutterApps();
      } finally {
        if (_state == SessionState.applyingMigration) {
          _state = SessionState.idle;
        }
      }
    });
  }

  /// Hot-reloads via `vmService.reloadSources`. With a non-null [dillPath],
  /// the VM loads the pre-compiled dill. With `null`, the VM's own kernel
  /// service compiles changed sources. Logs success or failure.
  ///
  /// Returns `true` on success, `false` if the VM service is not connected
  /// or the reload itself reports failure.
  Future<bool> _reload(String? dillPath) async {
    final server = _server;
    if (server == null || !server.isVmServiceConnected) {
      log.warning('Cannot reload: VM service not connected.');
      return false;
    }
    final reloaded = await server.reload(dillPath);
    if (reloaded) {
      log.info(serverReloaded);
    } else {
      log.warning('Hot reload failed.');
    }
    return reloaded;
  }

  Future<void> _restartServer(String? dillPath) async {
    _state = SessionState.restarting;
    try {
      // Null while degraded: this is the first boot, not a restart.
      final wasRunning = _server != null;
      await _server?.stop();
      final server = await _createServer!(dillPath);
      _server = server;
      if (_state == SessionState.restarting) _state = SessionState.idle;
      _monitorExit(server);
      _trackVmServiceUri(server);
      log.info(wasRunning ? serverRestarted : serverStarted);
    } finally {
      if (_state == SessionState.restarting) {
        _state = SessionState.idle;
      }
    }
  }

  /// Stops server + Flutter, disposes compiler. Completes [done].
  Future<void> dispose() async {
    _state = SessionState.disposed;
    await _vmServiceUriChangesController.close();
    // `_server` is null when disposing a degraded session that never booted.
    final code = await _server?.stop() ?? 0;
    // Stop Flutter after the server: an in-flight Flutter reload
    // mustn't see a half-shut-down server VM service.
    await _flutterManager?.stopAll();
    await _compiler?.dispose();
    await _jasprApps?.dispose();
    if (!_done.isCompleted) _done.complete(code);
  }

  Future<void> _restartAllFlutterApps() async {
    await _flutterManager?.runningAppIds.map(_restartFlutter).wait;
  }

  Future<void> _reloadAllFlutterApps() async {
    await _flutterManager?.runningAppIds.map(_reloadFlutter).wait;
  }

  /// Reloads a Flutter app and logs the outcome. Never throws.
  Future<void> _reloadFlutter(String appId) async {
    final flutter = _flutterManager?.processFor(appId);
    if (flutter == null) return;
    if (!flutter.isVmServiceConnected) {
      log.debug('Flutter app $appId not ready; skipping reload.');
      return;
    }
    final ok = await flutter.reload();
    if (ok) {
      log.info(flutterAppReloaded);
    } else {
      log.warning('Flutter app $appId reload failed.');
    }
  }

  /// Hot-restarts a Flutter app and logs the outcome. Never throws.
  Future<void> _restartFlutter(String appId) async {
    final flutter = _flutterManager?.processFor(appId);
    if (flutter == null) return;
    if (!flutter.isVmServiceConnected) {
      log.debug('Flutter app $appId not ready; skipping restart.');
      return;
    }
    final ok = await flutter.restart();
    if (ok) {
      log.info(flutterAppRestarted);
    } else {
      log.warning('Flutter app $appId restart failed.');
    }
  }

  void _monitorExit(ServerProcess server) {
    unawaited(
      server.exitCode.then((code) {
        if (_state == SessionState.idle && !_done.isCompleted) {
          _done.complete(code);
        }
      }),
    );
  }

  void _trackVmServiceUri(ServerProcess server) {
    unawaited(
      server.vmServiceReady.then((_) {
        if (_server == server && !_vmServiceUriChangesController.isClosed) {
          _vmServiceUriChangesController.add(null);
        }
      }),
    );
  }
}
