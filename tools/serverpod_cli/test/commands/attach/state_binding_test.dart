import 'dart:io';

import 'package:serverpod_cli/src/commands/attach/state_binding.dart';
import 'package:serverpod_cli/src/commands/start/tui/app.dart';
import 'package:serverpod_cli/src/commands/start/tui/state.dart';
import 'package:serverpod_cli/src/commands/start/tui/tab_model.dart';
import 'package:serverpod_cli/src/runner/migration_result.dart';
import 'package:serverpod_cli/src/runner/runner_client.dart';
import 'package:serverpod_cli/src/runner/runner_event.dart';
import 'package:serverpod_cli/src/runner/runner_snapshot.dart';
import 'package:serverpod_cli/src/runner/runner_socket_server.dart';
import 'package:serverpod_cli/src/util/serverpod_cli_logger.dart';
import 'package:serverpod_logging_cli/serverpod_logging_cli.dart';
import 'package:serverpod_shared/log_io.dart' show TestLogWriter;
import 'package:test/test.dart';

import '../../test_util/fake_runner_api.dart';
import '../../test_util/serve_replacement.dart';
import '../../test_util/short_temp_dir.dart';
import '../../test_util/wait_for.dart';

void main() {
  late Directory tempDir;
  late RunnerSocketServer server;

  setUp(() async {
    tempDir = await createShortTempDir('rsb');
    server = RunnerSocketServer(serverDir: tempDir.path);
    await server.start();
  });

  tearDown(() async {
    await server.close();
    try {
      tempDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('Given a UI attached while the runner is still starting,', () {
    late FakeRunnerApi startingRunner;
    late _CapturingHolder holder;
    late RunnerClient client;

    setUp(() async {
      startingRunner = FakeRunnerApi()
        ..stage = RunnerStage.starting
        ..isRunning = false;
      server.connect(startingRunner);

      holder = _CapturingHolder(ServerWatchState());
      client = RunnerClient(
        socketPath: server.socketPath,
        history: holder.state.history,
      );
      await client.attach();
      addTearDown(client.close);
    });

    tearDown(() async {
      if (!startingRunner.eventController.isClosed) {
        await startingRunner.eventController.close();
      }
    });

    test(
      'when an app starts launching while the launch panel is showing, '
      'then its log tab takes focus',
      () async {
        final binding = RunnerStateBinding(
          client: client,
          holder: holder,
          onStopRequested: () {},
        )..bind();
        addTearDown(binding.dispose);
        startingRunner
          ..flutterAppIds = ['admin']
          ..emit(FlutterAppsChangedEvent(startingRunner.flutterApps));
        await waitFor(() => holder.state.canLaunchApps);
        holder.state.showLaunchPanel = true;

        startingRunner.emit(
          const FlutterAppStateEvent(
            appId: 'admin',
            running: false,
            launching: true,
          ),
        );

        await waitFor(() {
          final focused = holder.state.tabs.focusedTab;
          return focused is AppLogTab && focused.appId == 'admin';
        });
      },
    );

    test(
      'when the runner reports its apps before its stack is up, '
      'then the launch panel is offered for them',
      () async {
        final binding = RunnerStateBinding(
          client: client,
          holder: holder,
          onStopRequested: () {},
        )..bind();
        addTearDown(binding.dispose);

        expect(holder.state.canLaunchApps, isFalse);

        startingRunner
          ..flutterAppIds = ['admin']
          ..emit(FlutterAppsChangedEvent(startingRunner.flutterApps));

        await waitFor(() => holder.state.canLaunchApps);
        expect(holder.state.launchableApps.single.id, 'admin');
      },
    );

    test(
      'when the runner announces it is stopping, '
      'then the UI is asked to leave with the exit code it named',
      () async {
        int? exitCode;
        final binding = RunnerStateBinding(
          client: client,
          holder: holder,
          onStopRequested: () {},
          onRunnerStopped: (code) => exitCode = code,
        )..bind();
        addTearDown(binding.dispose);

        startingRunner.emit(
          const StageChangedEvent(
            RunnerStage.stopping,
            exitCode: 3,
          ),
        );
        await waitFor(() => exitCode != null);

        expect(exitCode, 3);
      },
    );

    test(
      'when the UI asks to stop the stack, '
      'then it leaves with the code the runner announces, not at once',
      () async {
        var leftOnItsOwn = false;
        int? exitCode;
        startingRunner.onStop = () async {
          startingRunner.emit(
            const StageChangedEvent(RunnerStage.stopping, exitCode: 3),
          );
        };
        final binding = RunnerStateBinding(
          client: client,
          holder: holder,
          onStopRequested: () => leftOnItsOwn = true,
          onRunnerStopped: (code) => exitCode = code,
        )..bind();
        addTearDown(binding.dispose);

        holder.stopStack!();
        await waitFor(() => exitCode != null);

        expect(exitCode, 3);
        expect(leftOnItsOwn, isFalse);
      },
    );

    test(
      'when the UI asks to stop the stack and the runner refuses, '
      'then it leaves on its own, since no announcement will end the session',
      () async {
        var leftOnItsOwn = false;
        startingRunner.onStop = () async => throw StateError('busy');
        final binding = RunnerStateBinding(
          client: client,
          holder: holder,
          onStopRequested: () => leftOnItsOwn = true,
          onRunnerStopped: (_) => fail('The runner announced nothing.'),
        )..bind();
        addTearDown(binding.dispose);

        holder.stopStack!();
        await waitFor(() => leftOnItsOwn);
      },
    );

    test(
      'when the runner drops without announcing a stop, '
      'then the UI no longer owns it, as a reconnect reaches another one',
      () async {
        final binding = RunnerStateBinding(
          client: client,
          holder: holder,
          onStopRequested: () {},
        )..bind();
        addTearDown(binding.dispose);
        holder.state.ownsRunner = true;

        final lost = client.connectionChanges.firstWhere((up) => !up);
        await server.close();
        await lost;

        expect(holder.state.ownsRunner, isFalse);
      },
    );

    test(
      'when the UI asks to stop the stack again before the runner stops, '
      'then it leaves on its own without asking the runner twice',
      () async {
        var leftOnItsOwn = false;
        var stops = 0;
        startingRunner.onStop = () async => stops++;
        final binding = RunnerStateBinding(
          client: client,
          holder: holder,
          onStopRequested: () => leftOnItsOwn = true,
        )..bind();
        addTearDown(binding.dispose);

        holder.stopStack!();
        await waitFor(() => stops == 1);
        holder.stopStack!();

        expect(leftOnItsOwn, isTrue);
        expect(stops, 1);
      },
    );

    test(
      'when an app is still launching and the UI asks to stop it, '
      'then the stop reaches the runner, the key being offered while launching',
      () async {
        final stopped = <String>[];
        startingRunner.onStopFlutterApp = (id) async => stopped.add(id);
        startingRunner
          ..flutterAppIds = ['admin']
          ..emit(const StageChangedEvent(RunnerStage.running))
          ..emit(FlutterAppsChangedEvent(startingRunner.flutterApps))
          ..emit(
            const FlutterAppStateEvent(
              appId: 'admin',
              running: false,
              launching: true,
            ),
          );
        await waitFor(() => client.isFlutterAppLaunching('admin'));

        final binding = RunnerStateBinding(
          client: client,
          holder: holder,
          onStopRequested: () {},
        )..bind();
        addTearDown(binding.dispose);

        holder.stopApp!(0);

        await waitFor(() => stopped.isNotEmpty);
        expect(stopped, ['admin']);
      },
    );

    test(
      'when a migration is created, '
      'then its outcome is reported',
      () async {
        final writer = TestLogWriter();
        initializeLoggerWith(ServerpodCliLogger(writer));
        addTearDown(closeLogger);

        startingRunner.onCreateMigration = ({
          String? tag,
          bool force = false,
        }) async => const MigrationResult(message: 'Server migration skipped.');

        final binding = RunnerStateBinding(
          client: client,
          holder: holder,
          onStopRequested: () {},
        )..bind();
        addTearDown(binding.dispose);

        holder.state.serverReady = true;
        holder.createMigration!();

        await waitFor(
          () => writer.entries.any(
            (e) => e.message.contains('Server migration skipped.'),
          ),
        );
      },
    );

    test(
      'when an app is launching, '
      'then its tab reads as launching rather than as stopped',
      () async {
        final binding = RunnerStateBinding(
          client: client,
          holder: holder,
          onStopRequested: () {},
        )..bind();
        addTearDown(binding.dispose);

        startingRunner
          ..flutterAppIds = ['admin']
          ..emit(FlutterAppsChangedEvent(startingRunner.flutterApps))
          ..emit(
            const FlutterAppStateEvent(
              appId: 'admin',
              running: false,
              launching: true,
            ),
          );

        await waitFor(() => _appTab(holder) != null);
        expect(_appTab(holder)!.runState, AppRunState.launching);

        startingRunner.emit(
          const FlutterAppStateEvent(
            appId: 'admin',
            running: false,
            launching: true,
            launchStage: 'Running pub get',
          ),
        );

        await waitFor(() => _appTab(holder)!.startupStage != null);
        expect(_appTab(holder)!.startupStage, 'Running pub get');

        startingRunner.emit(
          const FlutterAppStateEvent(
            appId: 'admin',
            running: true,
            launching: false,
            url: 'http://localhost:5000',
          ),
        );

        await waitFor(() => _appTab(holder)?.ready ?? false);
        expect(_appTab(holder)!.runState, AppRunState.ready);

        startingRunner.emit(
          const FlutterAppStateEvent(
            appId: 'admin',
            running: false,
            launching: false,
          ),
        );

        await waitFor(() => _appTab(holder)?.stopped ?? false);
        expect(_appTab(holder)!.runState, AppRunState.stopped);
      },
    );
  });

  group('Given a UI whose runner has gone away,', () {
    late _CapturingHolder holder;
    late TestLogWriter writer;

    setUp(() async {
      final runner = FakeRunnerApi()..stage = RunnerStage.running;
      addTearDown(runner.eventController.close);
      server.connect(runner);
      writer = TestLogWriter();
      initializeLoggerWith(ServerpodCliLogger(writer));
      addTearDown(closeLogger);

      holder = _CapturingHolder(ServerWatchState());
      final client = RunnerClient(
        socketPath: server.socketPath,
        history: holder.state.history,
        reconnectDelay: const Duration(seconds: 30),
      );
      await client.attach();
      addTearDown(client.close);
      final binding = RunnerStateBinding(
        client: client,
        holder: holder,
        onStopRequested: () {},
      )..bind();
      addTearDown(binding.dispose);

      final lost = client.connectionChanges.firstWhere((up) => !up);
      await server.close();
      await lost;
    });

    test(
      'when the UI asks for a hot reload, '
      'then it is told the runner is unreachable, nothing else recording it',
      () async {
        holder.hotReload!();

        await waitFor(() => writer.entries.isNotEmpty);
        expect(
          writer.entries.single.message,
          startsWith('No serverpod runner is listening at '),
        );
        expect(holder.state.actionBusy, isFalse);
      },
    );
  });

  group('Given a runner that is already stopping with exit code 3,', () {
    late FakeRunnerApi stoppingRunner;

    setUp(() {
      stoppingRunner = FakeRunnerApi()
        ..stage = RunnerStage.stopping
        ..isRunning = false
        ..exitCode = 3;
      server.connect(stoppingRunner);
      addTearDown(stoppingRunner.eventController.close);
    });

    test(
      'when a UI attaches, '
      'then it is asked to leave with the code the stopping runner named',
      () async {
        int? exitCode;
        await _attachAndBind(
          server,
          onRunnerStopped: (code) => exitCode = code,
        );

        await waitFor(() => exitCode != null);
        expect(exitCode, 3);
      },
    );
  });

  group('Given a UI whose app tab reads ready,', () {
    late _CapturingHolder holder;

    setUp(() async {
      final runner = FakeRunnerApi()..flutterAppIds = ['admin'];
      addTearDown(runner.eventController.close);
      server.connect(runner);

      holder = await _attachAndBind(server);

      runner
        ..emit(FlutterAppsChangedEvent(runner.flutterApps))
        ..emit(
          const FlutterAppStateEvent(
            appId: 'admin',
            running: true,
            launching: false,
            url: 'http://localhost:5000',
          ),
        );
      await waitFor(() => _appTab(holder)?.ready ?? false);
    });

    test(
      'when the client reconnects to a runner whose app has stopped, '
      'then its tab is corrected rather than left reading ready',
      () async {
        await server.close();
        await serveReplacement(
          tempDir,
          FakeRunnerApi()
            ..stage = RunnerStage.running
            ..flutterAppIds = ['admin'],
        );

        await waitFor(() => _appTab(holder)?.stopped ?? false);
        expect(_appTab(holder)!.url, isNull);
      },
    );
  });

  group('Given a UI whose app tab shows what the app printed,', () {
    late _CapturingHolder holder;

    setUp(() async {
      final runner = FakeRunnerApi()
        ..stage = RunnerStage.running
        ..flutterAppIds = ['admin']
        ..runningFlutterApps = {'admin'}
        ..flutterLogs = {
          'admin': ['old'],
        };
      addTearDown(runner.eventController.close);
      server.connect(runner);

      holder = await _attachAndBind(server);
      await waitFor(() => _appTab(holder)?.logHistory.isNotEmpty ?? false);
    });

    test(
      'when the client reconnects to a runner that retained other output, '
      'then the tab shows that output rather than what it showed before',
      () async {
        await server.close();
        await serveReplacement(
          tempDir,
          FakeRunnerApi()
            ..stage = RunnerStage.running
            ..flutterAppIds = ['admin']
            ..runningFlutterApps = {'admin'}
            ..flutterLogs = {
              'admin': ['new'],
            },
        );

        await waitFor(() => _appTab(holder)!.logHistory.contains('new'));
        expect(_appTab(holder)!.logHistory, ['new']);
      },
    );
  });

  group(
    'Given a stack whose app is already running and has printed a line,',
    () {
      setUp(() {
        final runningRunner = FakeRunnerApi()
          ..stage = RunnerStage.running
          ..flutterAppIds = ['admin']
          ..runningFlutterApps = {'admin'}
          ..flutterAppUrls = {'admin': 'http://localhost:5000'}
          ..flutterLogs = {
            'admin': ['Launching lib/main.dart on Chrome...'],
          };
        addTearDown(runningRunner.eventController.close);
        server.connect(runningRunner);
      });

      test(
        'when a client attaches, '
        'then the snapshot tells it where the app is serving',
        () async {
          final holder = await _attachAndBind(server);

          await waitFor(() => _appTab(holder)?.ready ?? false);
          expect(_appTab(holder)!.url, 'http://localhost:5000');
        },
      );

      test(
        'when a client attaches, '
        'then its tab opens on what the app has printed',
        () async {
          final holder = await _attachAndBind(server);

          await waitFor(() => _appTab(holder)?.ready ?? false);
          expect(_appTab(holder)!.logHistory, [
            'Launching lib/main.dart on Chrome...',
          ]);
        },
      );
    },
  );

  group('Given a stack whose app has never run,', () {
    setUp(() {
      final idleRunner = FakeRunnerApi()
        ..stage = RunnerStage.running
        ..flutterAppIds = ['admin'];
      addTearDown(idleRunner.eventController.close);
      server.connect(idleRunner);
    });

    test(
      'when a client attaches, '
      'then no tab is opened for it',
      () async {
        final holder = await _attachAndBind(server);

        await waitFor(() => holder.state.launchableApps.isNotEmpty);
        expect(_appTab(holder), isNull);
      },
    );
  });
}

/// Attaches a UI to [server] and binds its state, ignoring stop requests.
Future<_CapturingHolder> _attachAndBind(
  RunnerSocketServer server, {
  void Function(int)? onRunnerStopped,
}) async {
  final holder = _CapturingHolder(ServerWatchState());
  final client = RunnerClient(
    socketPath: server.socketPath,
    history: holder.state.history,
  );
  await client.attach();
  addTearDown(client.close);

  final binding = RunnerStateBinding(
    client: client,
    holder: holder,
    onStopRequested: () {},
    onRunnerStopped: onRunnerStopped,
  )..bind();
  addTearDown(binding.dispose);
  return holder;
}

/// Records the binding's callbacks, which the production holder hides.
class _CapturingHolder extends StartAppStateHolder {
  _CapturingHolder(super.state);

  void Function({bool force})? createMigration;

  void Function(int index)? stopApp;

  void Function()? stopStack;

  void Function()? hotReload;

  @override
  set onHotReload(void Function()? cb) {
    hotReload = cb;
    super.onHotReload = cb;
  }

  @override
  set onStopStack(void Function()? cb) {
    stopStack = cb;
    super.onStopStack = cb;
  }

  @override
  set onStopApp(void Function(int index)? cb) {
    stopApp = cb;
    super.onStopApp = cb;
  }

  @override
  set onCreateMigration(void Function({bool force})? cb) {
    createMigration = cb;
    super.onCreateMigration = cb;
  }
}

/// The Flutter app tab for `admin`, or null before it is opened.
AppLogTab? _appTab(StartAppStateHolder holder) =>
    holder.state.appLogTabFor('admin');
