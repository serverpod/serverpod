import 'dart:async';
import 'dart:io';

import 'package:serverpod_cli/src/runner/migration_result.dart';
import 'package:serverpod_cli/src/runner/runner_client.dart';
import 'package:serverpod_cli/src/runner/runner_event.dart';
import 'package:serverpod_cli/src/runner/runner_snapshot.dart';
import 'package:serverpod_cli/src/runner/runner_socket_server.dart';
import 'package:serverpod_shared/log.dart';
import 'package:serverpod_shared/serverpod_shared.dart' show bindUnixSocket;
import 'package:serverpod_tui/serverpod_tui.dart' show TrackedOperation;
import 'package:test/test.dart';

import '../test_util/fake_runner_api.dart';
import '../test_util/serve_replacement.dart';
import '../test_util/short_temp_dir.dart';
import '../test_util/wait_for.dart';

void main() {
  group('Given a runner serving the attach socket,', () {
    late Directory tempDir;
    late RunnerSocketServer server;
    late FakeRunnerApi runner;

    setUp(() async {
      tempDir = await createShortTempDir('rct');
      server = RunnerSocketServer(serverDir: tempDir.path);
      await server.start();
      runner = FakeRunnerApi();
      server.connect(runner);
    });

    tearDown(() async {
      await server.close();
      if (!runner.eventController.isClosed) {
        await runner.eventController.close();
      }
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {}
    });

    test(
      'when a client attaches, '
      'then the snapshot is materialized into its history',
      () async {
        runner
          ..stage = RunnerStage.running
          ..logHistory = [
            LogEntry(
              time: DateTime.utc(2026, 8, 25),
              level: LogLevel.info,
              message: 'Server running.',
              scope: LogScope.root('server'),
            ),
          ]
          ..flutterAppIds = ['admin']
          ..flutterLogs = {
            'admin': ['app line'],
          };

        final client = RunnerClient(socketPath: server.socketPath);
        addTearDown(client.close);
        await client.attach();

        expect(client.stage, RunnerStage.running);
        expect(client.history.serverEntries, hasLength(1));
        expect(
          (client.history.serverEntries.first as LogEntry).message,
          'Server running.',
        );
        expect(client.history.flutterLinesFor('admin'), ['app line']);
        expect(client.flutterApps.single.id, 'admin');
      },
    );

    test(
      'when the runner emits a log entry, '
      'then it lands in the client history',
      () async {
        final client = RunnerClient(socketPath: server.socketPath);
        addTearDown(client.close);
        await client.attach();

        runner.emit(
          ServerLogEvent(
            LogEntry(
              time: DateTime.utc(2026, 8, 25),
              level: LogLevel.error,
              message: 'Something broke.',
              scope: LogScope.root('server'),
            ),
          ),
        );
        await waitFor(() => client.history.serverEntries.isNotEmpty);

        expect(
          (client.history.serverEntries.single as LogEntry).message,
          'Something broke.',
        );
      },
    );

    test(
      'when the runner reports a Flutter entry it flattened into the lines, '
      'then the client holds the same lines without waiting for a snapshot',
      () async {
        final client = RunnerClient(socketPath: server.socketPath);
        addTearDown(client.close);
        await client.attach();

        runner.emit(
          FlutterLogEntryEvent(
            appId: 'admin',
            entry: LogEntry(
              time: DateTime.utc(2026, 8, 25),
              level: LogLevel.error,
              message: 'A RenderFlex overflowed.',
              scope: LogScope.root('admin'),
            ),
            appendedToLines: true,
          ),
        );
        await waitFor(
          () => client.history.flutterLinesFor('admin').isNotEmpty,
        );

        expect(client.history.flutterLinesFor('admin'), [
          'A RenderFlex overflowed.',
        ]);
      },
    );

    test(
      'when the runner reports a Flutter entry the app also printed, '
      'then the client leaves the lines to the output it already carries',
      () async {
        final client = RunnerClient(socketPath: server.socketPath);
        addTearDown(client.close);
        await client.attach();

        runner.emit(
          FlutterLogEntryEvent(
            appId: 'admin',
            entry: LogEntry(
              time: DateTime.utc(2026, 8, 25),
              level: LogLevel.info,
              message: 'Reloaded 1 of 500 libraries.',
              scope: LogScope.root('admin'),
            ),
          ),
        );
        runner.emit(
          const StageChangedEvent(RunnerStage.running),
        );
        await waitFor(() => client.stage == RunnerStage.running);

        expect(client.history.flutterLinesFor('admin'), isEmpty);
      },
    );

    test(
      'when the runner reports a stage change, '
      'then the client mirrors it',
      () async {
        final client = RunnerClient(socketPath: server.socketPath);
        addTearDown(client.close);
        await client.attach();

        runner.emit(
          const StageChangedEvent(RunnerStage.degraded),
        );
        await waitFor(() => client.stage == RunnerStage.degraded);

        expect(client.isRunning, isFalse);
      },
    );

    test(
      'when an app is launching at attach time, '
      'then the client reports it as launching',
      () async {
        runner
          ..flutterAppIds = ['admin']
          ..launchingFlutterApps = {'admin'};

        final client = RunnerClient(socketPath: server.socketPath);
        addTearDown(client.close);
        await client.attach();

        expect(client.isFlutterAppLaunching('admin'), isTrue);
        expect(client.isFlutterAppRunning('admin'), isFalse);
      },
    );

    test(
      'when the runner discards operations, '
      'then the client drops them rather than showing them in flight',
      () async {
        runner.activeOperations = [
          (
            operation: TrackedOperation(id: 'scope_1', label: 'GET /api/one'),
            startedAt: DateTime.utc(2026, 8, 25),
          ),
        ];

        final client = RunnerClient(socketPath: server.socketPath);
        addTearDown(client.close);
        await client.attach();
        expect(client.history.activeOperations.keys, ['scope_1']);

        runner.eventController.add(
          const OperationsDiscardedEvent(['scope_1']),
        );
        await waitFor(() => client.history.activeOperations.isEmpty);

        expect(client.history.operationStartTimes, isEmpty);
      },
    );

    test(
      'when an app goes from launching to running, '
      'then the client follows both transitions',
      () async {
        runner.flutterAppIds = ['admin'];

        final client = RunnerClient(socketPath: server.socketPath);
        addTearDown(client.close);
        await client.attach();

        runner.eventController.add(
          const FlutterAppStateEvent(
            appId: 'admin',
            running: false,
            launching: true,
          ),
        );
        await waitFor(() => client.isFlutterAppLaunching('admin'));
        expect(client.isFlutterAppLaunching('admin'), isTrue);

        runner.eventController.add(
          const FlutterAppStateEvent(
            appId: 'admin',
            running: true,
            launching: false,
            url: 'http://localhost:5000',
          ),
        );
        await waitFor(() => client.isFlutterAppRunning('admin'));
        expect(client.isFlutterAppLaunching('admin'), isFalse);
      },
    );

    test(
      'when a running app reports launch progress, which carries no URL, '
      'then the client keeps the URL it holds',
      () async {
        runner.flutterAppIds = ['admin'];

        final client = RunnerClient(socketPath: server.socketPath);
        addTearDown(client.close);
        await client.attach();

        runner.eventController.add(
          const FlutterAppStateEvent(
            appId: 'admin',
            running: true,
            launching: false,
            url: 'http://localhost:5000',
          ),
        );
        await waitFor(
          () => client.flutterAppUrls['admin'] == 'http://localhost:5000',
        );

        runner.eventController.add(
          const FlutterAppStateEvent(
            appId: 'admin',
            running: true,
            launching: false,
            launchStage: 'reloading',
          ),
        );
        await pumpEventQueue();
        await pumpEventQueue();

        expect(client.flutterAppUrls['admin'], 'http://localhost:5000');
      },
    );

    test(
      'when an app stops, '
      'then the client drops the URL it was serving',
      () async {
        runner.flutterAppIds = ['admin'];

        final client = RunnerClient(socketPath: server.socketPath);
        addTearDown(client.close);
        await client.attach();

        runner.eventController.add(
          const FlutterAppStateEvent(
            appId: 'admin',
            running: true,
            launching: false,
            url: 'http://localhost:5000',
          ),
        );
        await waitFor(
          () => client.flutterAppUrls['admin'] == 'http://localhost:5000',
        );

        runner.eventController.add(
          const FlutterAppStateEvent(
            appId: 'admin',
            running: false,
            launching: false,
          ),
        );
        await waitFor(() => client.flutterAppUrls['admin'] == null);

        expect(client.flutterAppUrls['admin'], isNull);
      },
    );

    test(
      'when the client issues a command, '
      'then the runner runs it',
      () async {
        var restarts = 0;
        runner.onHotRestart = () async => restarts++;

        final client = RunnerClient(socketPath: server.socketPath);
        addTearDown(client.close);
        await client.attach();

        await client.hotRestart();

        expect(restarts, 1);
      },
    );

    test(
      'when a migration stops for warnings, '
      'then the client sees the flag rather than a prompt',
      () async {
        runner.onCreateMigration = ({String? tag, bool force = false}) async =>
            const MigrationResult(
              message: 'aborted',
              isError: true,
              abortedForWarnings: true,
            );

        final client = RunnerClient(socketPath: server.socketPath);
        addTearDown(client.close);
        await client.attach();

        final result = await client.createMigration();

        expect(result.isError, isTrue);
        expect(result.abortedForWarnings, isTrue);
      },
    );

    test(
      'when the runner restarts under the client, '
      'then the client reattaches and reloads the new snapshot',
      () async {
        final client = RunnerClient(
          socketPath: server.socketPath,
          reconnectDelay: const Duration(milliseconds: 20),
        );
        addTearDown(client.close);
        await client.attach();
        expect(client.history.serverEntries, isEmpty);

        await server.close();
        await runner.eventController.close();

        await serveReplacement(
          tempDir,
          FakeRunnerApi()
            ..logHistory = [
              LogEntry(
                time: DateTime.utc(2026, 8, 25),
                level: LogLevel.info,
                message: 'Fresh runner.',
                scope: LogScope.root('server'),
              ),
            ],
        );

        await waitFor(() => client.history.serverEntries.isNotEmpty);

        expect(
          (client.history.serverEntries.single as LogEntry).message,
          'Fresh runner.',
        );
      },
      timeout: const Timeout(Duration(seconds: 60)),
    );

    test(
      'when a client only connects to issue a command, '
      'then it asks for no snapshot, so it does not count as a UI',
      () async {
        var stopped = false;
        runner.onStop = () async => stopped = true;
        final client = RunnerClient(socketPath: server.socketPath);
        addTearDown(client.close);

        await client.connect();
        await client.stop();

        expect(stopped, isTrue);
        expect(runner.snapshotCalls, 0);
      },
    );

    test(
      'when the runner stops answering for longer than the reconnect deadline, '
      'then the client declares it gone',
      () async {
        final client = RunnerClient(
          socketPath: server.socketPath,
          reconnectDelay: const Duration(milliseconds: 10),
          reconnectDeadline: const Duration(milliseconds: 100),
        );
        addTearDown(client.close);
        final connected = <bool>[];
        client.connectionChanges.listen(connected.add);
        await client.attach();

        await server.close();

        await client.gone;
        expect(connected.last, isFalse);
      },
    );

    test(
      'when no reconnect deadline is given, '
      'then the client keeps waiting, so a UI outlives a runner restart',
      () async {
        final client = RunnerClient(
          socketPath: server.socketPath,
          reconnectDelay: const Duration(milliseconds: 10),
        );
        addTearDown(client.close);
        await client.attach();

        await server.close();

        var gone = false;
        unawaited(client.gone.then((_) => gone = true));
        await Future<void>.delayed(const Duration(milliseconds: 200));

        expect(gone, isFalse);
      },
    );

    test(
      'when a peer accepts the connection but never answers the snapshot, '
      'then attaching gives up at its deadline rather than waiting forever',
      () async {
        final silent = await _silentPeer(tempDir);
        final client = RunnerClient(
          socketPath: silent,
          reconnectDelay: const Duration(milliseconds: 10),
          replyTimeout: const Duration(milliseconds: 50),
        );
        addTearDown(client.close);

        await expectLater(
          client.attach(waitFor: const Duration(milliseconds: 200)),
          throwsA(isA<RunnerUnreachableException>()),
        );
      },
    );

    test(
      'when the client closes while a peer has not answered the snapshot, '
      'then attaching ends without waiting for the reply timeout',
      () async {
        final silent = await _silentPeer(tempDir);
        final client = RunnerClient(
          socketPath: silent,
          replyTimeout: const Duration(seconds: 30),
        );
        final attaching = expectLater(
          client.attach().timeout(const Duration(seconds: 5)),
          throwsA(isA<RunnerUnreachableException>()),
        );
        // Long enough to connect and send the snapshot request.
        await Future<void>.delayed(const Duration(milliseconds: 200));

        await client.close();

        await attaching;
      },
    );

    test(
      'when a peer accepts the connection but never acknowledges a stop, '
      'then the stop fails rather than waiting forever',
      () async {
        final silent = await _silentPeer(tempDir);
        final client = RunnerClient(
          socketPath: silent,
          replyTimeout: const Duration(milliseconds: 50),
        );
        addTearDown(client.close);
        await client.connect();

        await expectLater(client.stop(), throwsA(isA<TimeoutException>()));
      },
    );

    test(
      'when nothing is listening, '
      'then the first attach reports it rather than retrying silently',
      () async {
        final client = RunnerClient(
          socketPath: '${tempDir.path}/absent.sock',
        );
        addTearDown(client.close);

        await expectLater(
          client.attach(),
          throwsA(isA<RunnerUnreachableException>()),
        );
      },
    );
  });
}

/// Binds a socket in [tempDir] until teardown, accepting connections and never
/// writing back.
Future<String> _silentPeer(Directory tempDir) async {
  final path = '${tempDir.path}/silent.sock';
  final server = await bindUnixSocket(path);
  addTearDown(server.close);
  server.listen((socket) => socket.drain<void>());
  return path;
}
