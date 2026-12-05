import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cli_tools/cli_tools.dart' show ExitException;
import 'package:config/config.dart';
import 'package:path/path.dart' as p;
import 'package:serverpod_cli/src/commands/serverpod_command_runner.dart';
import 'package:serverpod_cli/src/commands/start.dart';
import 'package:serverpod_cli/src/config/config.dart';
import 'package:serverpod_cli/src/config/experimental_feature.dart';
import 'package:serverpod_cli/src/config_info/config_info.dart'
    show InsightsServerUnavailableException;
import 'package:serverpod_cli/src/generated/version.dart';
import 'package:serverpod_cli/src/runner/runner_api.dart'
    show RunnerStartingException;
import 'package:serverpod_cli/src/runner/runner_client.dart'
    show RunnerUnreachableException;
import 'package:serverpod_cli/src/runner/runner_log_file.dart';
import 'package:serverpod_cli/src/runner/runner_manifest.dart';
import 'package:serverpod_cli/src/runner/runner_paths.dart';
import 'package:serverpod_cli/src/runner/runner_registry.dart';
import 'package:serverpod_cli/src/runner/runner_socket_server.dart';
import 'package:serverpod_cli/src/runner/runner_stage.dart';
import 'package:serverpod_cli/src/util/serverpod_cli_logger.dart';
import 'package:serverpod_logging_cli/serverpod_logging_cli.dart';
import 'package:serverpod_shared/log_io.dart' show TestLogWriter;
import 'package:serverpod_shared/serverpod_shared.dart' show ServerpodAddresses;
import 'package:test/test.dart';
import 'package:test_descriptor/test_descriptor.dart' as d;

import '../test_util/fake_runner_api.dart';
import '../test_util/file_system_entity_helpers.dart';
import '../test_util/hold_lock.dart';
import '../test_util/short_temp_dir.dart';

const _asked = RunnerConfig(watch: true, flutter: true, serverArgs: []);

/// A server package beside its client, the shape `GeneratorConfig` expects.
d.DirectoryDescriptor _mockProject() => d.dir('project', [
  d.dir('my_project_server', [
    d.file('pubspec.yaml', '''
name: my_project_server
dependencies:
  serverpod: ^2.0.0
'''),
    d.dir('lib', [
      d.dir('src', [d.dir('protocol', [])]),
    ]),
    d.dir('.dart_tool', [
      d.file('package_config.json', '''
{
  "configVersion": 2,
  "packages": [
    {"name": "my_project_server", "rootUri": "../", "packageUri": "lib/"},
    {"name": "serverpod", "rootUri": "../../serverpod", "packageUri": "lib/"}
  ]
}
'''),
    ]),
  ]),
  d.dir('my_project_client', [
    d.file('pubspec.yaml', '''
name: my_project_client
dependencies:
  serverpod_client: ^2.0.0
'''),
    d.dir('lib', [
      d.dir('src', [d.dir('protocol', [])]),
    ]),
  ]),
]);

void main() {
  setUp(() {
    initializeLoggerWith(ServerpodCliLogger(TestLogWriter()));
    addTearDown(closeLogger);
  });

  group('Given a runner that has published but is still starting,', () {
    late Directory tempDir;
    late Process holder;
    late RunnerSocketServer socket;
    late RunnerManifest starting;

    setUp(() async {
      tempDir = await createShortTempDir('rsu');

      // A live runner keeps its lock even when a socket probe fails. Use a
      // separate process so the caller cannot retake its own POSIX lock.
      holder = await holdLockFromAnotherProcess(tempDir.path);

      socket = RunnerSocketServer(serverDir: tempDir.path);
      await socket.start();

      starting = RunnerManifest(
        pid: holder.pid,
        spawnId: 'spawned',
        stage: RunnerStage.starting,
        projectId: RunnerRegistry.idFor(tempDir.path),
        config: const RunnerConfig(watch: true, flutter: true, serverArgs: []),
      );
      await starting.writeTo(tempDir.path);
    });

    tearDown(() async {
      await socket.close();
      await tempDir.deleteWithRetry(recursive: true);
    });

    test(
      'when the spawned runner is awaited under its spawn id, '
      'then it is reported as published',
      () async {
        final outcome = await awaitRunnerManifest(
          tempDir.path,
          pid: holder.pid,
          spawnId: 'spawned',
          timeout: const Duration(seconds: 2),
        );

        expect(outcome, isA<RunnerPublished>());
      },
    );

    test(
      'when the spawned runner published under another pid than the one '
      'spawned, '
      'then it is still reported as published, as dart runs it in a child',
      () async {
        final outcome = await awaitRunnerManifest(
          tempDir.path,
          pid: 1,
          spawnId: 'spawned',
          timeout: const Duration(seconds: 2),
        );

        expect(outcome, isA<RunnerPublished>());
      },
    );

    test(
      'when a runner with another spawn id published while the spawned '
      'runner is awaited, '
      'then it is reported as taken rather than adopted as the spawned one',
      () async {
        final outcome = await awaitRunnerManifest(
          tempDir.path,
          pid: holder.pid,
          spawnId: 'other',
          timeout: const Duration(seconds: 2),
        );

        expect(outcome, isA<RunnerTaken>());
      },
    );

    test(
      'when a probe fails while the runner still holds its lock, '
      'then the caller keeps waiting, and leaves once the lock is released',
      () async {
        await socket.close();
        final up = awaitStackUp(tempDir.path, starting);
        var settled = false;
        unawaited(
          up.then((_) => settled = true, onError: (_) => settled = true),
        );

        await Future<void>.delayed(const Duration(milliseconds: 700));
        expect(settled, isFalse);

        holder.kill();
        await expectLater(
          up,
          throwsA(
            isA<ExitException>().having((e) => e.exitCode, 'exitCode', 1),
          ),
        );
      },
    );

    test(
      'when the stage moves on, '
      'then a caller that does not attach gets the manifest that says so',
      () async {
        final up = awaitStackUp(tempDir.path, starting);
        await Future<void>.delayed(const Duration(milliseconds: 300));
        await starting
            .copyWith(
              stage: RunnerStage.running,
              servers: const ServerpodAddresses(api: 'http://localhost:8080'),
            )
            .writeTo(tempDir.path);

        expect((await up).stage, RunnerStage.running);
      },
    );

    test(
      'when the runner aborts and leaves its manifest behind, '
      'then the caller leaves with the code the runner named',
      () async {
        final up = awaitStackUp(tempDir.path, starting);
        final aborted = expectLater(
          up,
          throwsA(
            isA<ExitException>().having((e) => e.exitCode, 'exitCode', 3),
          ),
        );

        await Future<void>.delayed(const Duration(milliseconds: 300));
        await starting
            .copyWith(stage: RunnerStage.stopping, exitCode: 3)
            .writeTo(tempDir.path);
        await socket.close();
        holder.kill();
        await holder.exitCode;

        await aborted;
      },
    );

    test(
      'when the runner is running but has not published its addresses, '
      'then a caller that does not attach waits for them',
      () async {
        final up = awaitStackUp(tempDir.path, starting);
        await Future<void>.delayed(const Duration(milliseconds: 300));
        await starting
            .copyWith(stage: RunnerStage.running)
            .writeTo(tempDir.path);
        await Future<void>.delayed(const Duration(milliseconds: 300));
        await starting
            .copyWith(
              stage: RunnerStage.running,
              servers: const ServerpodAddresses(api: 'http://localhost:8080'),
            )
            .writeTo(tempDir.path);

        expect((await up).servers?.api, 'http://localhost:8080');
      },
    );

    test(
      'when the runner runs on without publishing its addresses, '
      'then the caller keeps waiting, since the pod is still booting',
      () async {
        await starting
            .copyWith(stage: RunnerStage.running)
            .writeTo(tempDir.path);

        final up = awaitStackUp(tempDir.path, starting);
        var settled = false;
        up.whenComplete(() => settled = true).ignore();
        await Future<void>.delayed(const Duration(seconds: 1));

        expect(settled, isFalse);
        await starting
            .copyWith(
              stage: RunnerStage.running,
              servers: const ServerpodAddresses(api: 'http://localhost:8080'),
            )
            .writeTo(tempDir.path);
        await up;
      },
    );

    group('when a probe fails while it is running without addresses,', () {
      late bool completedBeforeAddresses;
      late RunnerManifest ready;

      setUp(() async {
        final running = starting.copyWith(stage: RunnerStage.running);
        await running.writeTo(tempDir.path);
        await socket.close();

        final up = awaitStackUp(tempDir.path, running);
        var settled = false;
        up.whenComplete(() => settled = true).ignore();

        await Future<void>.delayed(const Duration(milliseconds: 700));
        completedBeforeAddresses = settled;

        socket = RunnerSocketServer(serverDir: tempDir.path);
        await socket.start();
        await running
            .copyWith(
              servers: const ServerpodAddresses(api: 'http://localhost:8080'),
            )
            .writeTo(tempDir.path);
        ready = await up;
      });

      test(
        'then the caller waits for the socket to recover and addresses to publish.',
        () {
          expect(completedBeforeAddresses, isFalse);
          expect(ready.servers?.api, 'http://localhost:8080');
        },
      );
    });

    group('when its manifest is temporarily unavailable during startup,', () {
      late bool completedBeforePublication;
      late RunnerManifest ready;

      setUp(() async {
        await File(serverpodRunnerManifestPath(tempDir.path)).delete();

        final up = awaitStackUp(tempDir.path, starting);
        var settled = false;
        up.whenComplete(() => settled = true).ignore();

        await Future<void>.delayed(const Duration(milliseconds: 700));
        completedBeforePublication = settled;

        await starting
            .copyWith(
              stage: RunnerStage.running,
              servers: const ServerpodAddresses(api: 'http://localhost:8080'),
            )
            .writeTo(tempDir.path);
        ready = await up;
      });

      test(
        'then the caller waits for the runner to publish its addresses.',
        () {
          expect(completedBeforePublication, isFalse);
          expect(ready.servers?.api, 'http://localhost:8080');
        },
      );
    });

    test(
      'when its manifest is unavailable and the runner releases its lock, '
      'then the caller reports an aborted start.',
      () async {
        await File(serverpodRunnerManifestPath(tempDir.path)).delete();
        await socket.close();
        holder.kill();
        await holder.exitCode;

        await expectLater(
          awaitStackUp(tempDir.path, starting),
          throwsA(
            isA<ExitException>().having((e) => e.exitCode, 'exitCode', 1),
          ),
        );
      },
    );
  });

  group('Given a runner manifest,', () {
    late RunnerManifest manifest;

    setUp(() {
      manifest = const RunnerManifest(
        pid: 4242,
        stage: RunnerStage.starting,
        projectId: 'test-project',
        config: _asked,
      );
    });

    test(
      'when the runner is degraded, '
      'then reporting it ready fails, since the stack is not up',
      () {
        expect(
          () => reportRunnerReady(
            manifest.copyWith(stage: RunnerStage.degraded),
          ),
          throwsA(isA<ExitException>()),
        );
      },
    );

    test(
      'when the runner is up with its addresses published, '
      'then reporting it ready prints them',
      () async {
        final writer = TestLogWriter();
        initializeLoggerWith(ServerpodCliLogger(writer));

        reportRunnerReady(
          manifest.copyWith(
            stage: RunnerStage.running,
            servers: const ServerpodAddresses(
              api: 'http://localhost:8080',
              web: 'http://localhost:8082',
            ),
          ),
        );
        await log.flush();

        expect(
          writer.entries.map((e) => e.message),
          containsAllInOrder([
            contains('http://localhost:8080'),
            contains('http://localhost:8082'),
          ]),
        );
      },
    );
  });

  group('Given a spawned runner that died before it published,', () {
    late Directory tempDir;
    late int deadPid;

    setUp(() async {
      tempDir = await createShortTempDir('rsd');
      final gone = await Process.start(Platform.resolvedExecutable, [
        '--version',
      ]);
      await gone.exitCode;
      deadPid = gone.pid;
    });

    tearDown(() async {
      await tempDir.deleteWithRetry(recursive: true);
    });

    /// Expects [outcome] to still be pending after half a second.
    Future<void> expectStillWaiting(Future<RunnerStartOutcome> outcome) async {
      var settled = false;
      unawaited(outcome.whenComplete(() => settled = true));
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(settled, isFalse);
    }

    /// Publishes a runner that answers on its socket, as the winner would.
    Future<void> publishWinner() async {
      final socket = RunnerSocketServer(serverDir: tempDir.path);
      addTearDown(socket.close);
      await RunnerManifest(
        pid: 4242,
        projectId: RunnerRegistry.idFor(tempDir.path),
        config: _asked,
      ).writeTo(tempDir.path);
      await socket.start();
    }

    test(
      'when it is awaited, '
      'then the wait ends as soon as its pid is gone, not at the deadline',
      () async {
        final watch = Stopwatch()..start();

        final outcome = await awaitRunnerManifest(
          tempDir.path,
          pid: deadPid,
          spawnId: 'spawned',
          timeout: const Duration(seconds: 10),
        );

        expect(outcome, isA<RunnerAborted>());
        expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
      },
    );

    test(
      'when another runner holds the lock and no manifest exists, '
      'then the wait goes on until that runner publishes, which took it',
      () async {
        await holdLockFromAnotherProcess(tempDir.path);

        final outcome = awaitRunnerManifest(
          tempDir.path,
          pid: deadPid,
          spawnId: 'spawned',
          timeout: const Duration(seconds: 10),
        );
        await expectStillWaiting(outcome);
        await publishWinner();

        expect(await outcome, isA<RunnerTaken>());
      },
    );

    test(
      'when another runner holds the lock and an earlier manifest is left, '
      'then the wait goes on until that runner replaces it, which took it',
      () async {
        await RunnerManifest(
          pid: 4141,
          stage: RunnerStage.stopping,
          exitCode: 1,
          projectId: RunnerRegistry.idFor(tempDir.path),
          config: _asked,
        ).writeTo(tempDir.path);
        await holdLockFromAnotherProcess(tempDir.path);

        final outcome = awaitRunnerManifest(
          tempDir.path,
          pid: deadPid,
          spawnId: 'spawned',
          timeout: const Duration(seconds: 10),
        );
        await expectStillWaiting(outcome);
        await publishWinner();

        expect(await outcome, isA<RunnerTaken>());
      },
    );
  });

  group('Given the global options a start command ran with,', () {
    Configuration<GlobalOption> global(List<String> args) =>
        Configuration.resolveNoExcept(options: GlobalOption.values, args: args);

    test(
      'when none were given, '
      'then the spawned runner gets none',
      () {
        expect(runnerServeGlobalArgs(global([])), isEmpty);
      },
    );

    test(
      'when experimental features and verbose were given, '
      'then the spawned runner gets them',
      () {
        expect(
          runnerServeGlobalArgs(
            global(['--verbose', '--experimental-features', 'all']),
          ),
          ['--verbose', '--experimental-features', 'all'],
        );
      },
    );

    test(
      'when analytics were turned off, '
      'then the runner is told so, since it records its own command',
      () {
        expect(runnerServeGlobalArgs(global(['--no-analytics'])), [
          '--no-analytics',
        ]);
      },
    );
  });

  group('Given a runner log appended to across runs,', () {
    late Directory tempDir;
    late File logFile;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('rlt');
      logFile = File(serverpodRunnerLogPath(tempDir.path));
      await logFile.create(recursive: true);
    });

    tearDown(() async {
      await tempDir.deleteWithRetry(recursive: true);
    });

    test(
      'when the tail is printed for a runner that logged its start line, '
      'then only the lines of that run are in it',
      () async {
        await logFile.writeAsString(
          '${runnerLogStartLine(7)}\nearlier run\n'
          '${runnerLogStartLine(8)}\nthis run\nfailed\n',
        );

        expect(await printRunnerLogTail(tempDir.path, pid: 8), [
          'this run',
          'failed',
        ]);
      },
    );

    test(
      'when the file rotated past the runner\'s start line, '
      'then the whole file is the tail',
      () async {
        await logFile.writeAsString('after rotation\n');

        expect(await printRunnerLogTail(tempDir.path, pid: 8), [
          'after rotation',
        ]);
      },
    );
  });

  group('Given a runner that has published that it is stopping,', () {
    late Directory root;
    late String serverDir;
    late RunnerSocketServer socket;
    late GeneratorConfig config;

    setUp(() async {
      // The test sandbox can be too deep for a Unix socket address.
      root = await createShortTempDir('rst');
      await _mockProject().create(root.path);
      serverDir = p.join(root.path, 'project', 'my_project_server');
      socket = RunnerSocketServer(serverDir: serverDir);
      await socket.start();

      await RunnerManifest(
        pid: 4242,
        cliVersion: templateVersion,
        stage: RunnerStage.stopping,
        exitCode: 3,
        projectId: RunnerRegistry.idFor(serverDir),
        config: _asked,
      ).writeTo(serverDir);

      CommandLineExperimentalFeatures.initialize([]);
      config = await GeneratorConfig.load(
        serverRootDir: serverDir,
        interactive: false,
      );
    });

    tearDown(() async {
      await socket.close();
      await root.deleteWithRetry(recursive: true);
    });

    test(
      'when it is still stopping once the wait runs out, '
      'then a caller is refused rather than handed the one on its way out',
      () async {
        await expectLater(
          ensureRunner(
            config: config,
            serverDir: serverDir,
            asked: _asked,
            useTui: true,
            lockWait: const Duration(milliseconds: 300),
          ),
          throwsA(isA<ExitException>()),
        );
      },
    );

    test(
      'when its socket is closed and it holds the lock past the wait, '
      'then a caller is refused rather than spawning one that dies on the lock',
      () async {
        await socket.close();
        await holdLockFromAnotherProcess(serverDir);
        await RunnerManifest(
          pid: 4242,
          cliVersion: templateVersion,
          stage: RunnerStage.stopping,
          projectId: RunnerRegistry.idFor(serverDir),
          config: _asked,
        ).writeTo(serverDir);

        await expectLater(
          ensureRunner(
            config: config,
            serverDir: serverDir,
            asked: _asked,
            useTui: true,
            lockWait: const Duration(milliseconds: 300),
          ),
          throwsA(isA<ExitException>()),
        );
        expect(await RunnerManifest.readFrom(serverDir), isNotNull);
      },
    );
  });

  group('Given a runner that holds the lock but has not bound its socket,', () {
    late Directory root;
    late String serverDir;
    late GeneratorConfig config;
    late Process holder;

    setUp(() async {
      root = await createShortTempDir('rsw');
      await _mockProject().create(root.path);
      serverDir = p.join(root.path, 'project', 'my_project_server');
      await RunnerManifest(
        pid: 4242,
        cliVersion: templateVersion,
        stage: RunnerStage.starting,
        projectId: RunnerRegistry.idFor(serverDir),
        config: _asked,
      ).writeTo(serverDir);
      holder = await holdLockFromAnotherProcess(serverDir);

      CommandLineExperimentalFeatures.initialize([]);
      config = await GeneratorConfig.load(
        serverRootDir: serverDir,
        interactive: false,
      );
    });

    tearDown(() async {
      await root.deleteWithRetry(recursive: true);
    });

    test(
      'when its socket starts answering during the wait, '
      'then a caller gets that runner as one it did not spawn',
      () async {
        final ensured = ensureRunner(
          config: config,
          serverDir: serverDir,
          asked: _asked,
          useTui: true,
          lockWait: const Duration(seconds: 20),
        );
        var settled = false;
        ensured.whenComplete(() => settled = true).ignore();

        await Future<void>.delayed(const Duration(milliseconds: 500));
        expect(settled, isFalse);

        final socket = RunnerSocketServer(serverDir: serverDir);
        await socket.start();
        addTearDown(socket.close);
        final (:manifest, :spawned) = await ensured;
        expect(manifest.pid, 4242);
        expect(spawned, isFalse);
      },
    );

    test(
      'when it releases the lock during the wait, '
      'then a caller moves on to starting one',
      () async {
        // A pod started by hand makes the caller leave rather than spawn.
        final vmService = await HttpServer.bind(
          InternetAddress.loopbackIPv4,
          0,
        );
        addTearDown(() => vmService.close(force: true));
        vmService.listen((request) async {
          (await WebSocketTransformer.upgrade(request)).listen((_) {});
        });
        await File(userVmServiceInfoPath(serverDir)).create(recursive: true);
        await File(userVmServiceInfoPath(serverDir)).writeAsString(
          jsonEncode({'uri': 'http://127.0.0.1:${vmService.port}/'}),
        );

        final ensured = ensureRunner(
          config: config,
          serverDir: serverDir,
          asked: _asked,
          useTui: true,
          lockWait: const Duration(seconds: 20),
        );
        var settled = false;
        ensured.whenComplete(() => settled = true).ignore();

        await Future<void>.delayed(const Duration(milliseconds: 500));
        expect(settled, isFalse);

        holder.kill();
        await expectLater(
          ensured,
          throwsA(
            isA<ExitException>().having((e) => e.exitCode, 'exitCode', 0),
          ),
        );
      },
    );
  });

  group('Given a start interrupted while its spawned runner came up,', () {
    late Directory root;
    late RunnerSocketServer socket;
    late FakeRunnerApi runner;
    late RunnerManifest manifest;

    setUp(() async {
      root = await createShortTempDir('rsi');
      socket = RunnerSocketServer(serverDir: root.path);
      await socket.start();
      runner = FakeRunnerApi();
      socket.connect(runner);
      manifest = RunnerManifest(
        pid: 4242,
        spawnId: 'spawned',
        projectId: RunnerRegistry.idFor(root.path),
        config: _asked,
      );
      await manifest.writeTo(root.path);
    });

    tearDown(() async {
      await socket.close();
      await root.deleteWithRetry(recursive: true);
    });

    test(
      'when the start stops the runner, '
      'then the stop reaches it and the start returns once it is down',
      () async {
        var stops = 0;
        runner.onStop = () async => stops++;

        await stopInterruptedRunner(root.path, manifest);

        expect(stops, 1);
      },
    );
  });

  group('Given a pod started by hand and no runner,', () {
    late Directory root;
    late String serverDir;
    late HttpServer vmService;
    late GeneratorConfig config;

    setUp(() async {
      root = await createShortTempDir('rsh');
      await _mockProject().create(root.path);
      serverDir = p.join(root.path, 'project', 'my_project_server');

      // A websocket that accepts the upgrade passes for a live VM service.
      vmService = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      vmService.listen((request) async {
        final socket = await WebSocketTransformer.upgrade(request);
        socket.listen((_) {});
      });
      await File(userVmServiceInfoPath(serverDir)).create(recursive: true);
      await File(userVmServiceInfoPath(serverDir)).writeAsString(
        jsonEncode({'uri': 'http://127.0.0.1:${vmService.port}/'}),
      );

      CommandLineExperimentalFeatures.initialize([]);
      config = await GeneratorConfig.load(
        serverRootDir: serverDir,
        interactive: false,
      );
    });

    tearDown(() async {
      await vmService.close(force: true);
      await root.deleteWithRetry(recursive: true);
    });

    test(
      'when a caller asks for a runner, '
      'then it leaves cleanly without spawning one, saying so on this terminal',
      () async {
        await expectLater(
          ensureRunner(
            config: config,
            serverDir: serverDir,
            asked: _asked,
            useTui: true,
          ),
          throwsA(
            isA<ExitException>().having((e) => e.exitCode, 'exitCode', 0),
          ),
        );
        expect(await RunnerManifest.readFrom(serverDir), isNull);
      },
    );
  });

  group('Given the vm service info file a pod leaves behind,', () {
    test(
      'when it records a URI, '
      'then that is the existing server to attach to',
      () {
        expect(
          vmServiceUriFrom('{"uri": "http://127.0.0.1:1234/"}'),
          'http://127.0.0.1:1234/',
        );
      },
    );

    test(
      'when it holds JSON that is not an object, '
      'then it reads as no existing server rather than throwing',
      () {
        expect(vmServiceUriFrom('[]'), isNull);
      },
    );

    test(
      'when its uri is not a string, '
      'then it reads as no existing server',
      () {
        expect(vmServiceUriFrom('{"uri": 7}'), isNull);
      },
    );

    test(
      'when it holds no JSON at all, '
      'then it reads as no existing server',
      () {
        expect(vmServiceUriFrom('not json'), isNull);
      },
    );
  });

  group('Given a runner that stopped after it was resolved,', () {
    late Directory tempDir;
    late RunnerManifest resolved;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('rur');
      resolved = RunnerManifest(
        pid: 4242,
        stage: RunnerStage.starting,
        projectId: RunnerRegistry.idFor(tempDir.path),
        config: _asked,
      );
    });

    tearDown(() async {
      await tempDir.deleteWithRetry(recursive: true);
    });

    test(
      'when the attach fails and its manifest carries the exit code, '
      'then the client leaves with that code, not saying no runner listens',
      () async {
        await resolved
            .copyWith(stage: RunnerStage.stopping, exitCode: 0)
            .writeTo(tempDir.path);

        await expectLater(
          explainUnreachableRunner(
            tempDir.path,
            resolved,
            const RunnerUnreachableException('tui.sock'),
          ),
          throwsA(
            isA<ExitException>().having((e) => e.exitCode, 'exitCode', 0),
          ),
        );
      },
    );

    test(
      'when the attach fails and another runner has published since, '
      'then the failure is reported as it is',
      () async {
        await resolved
            .copyWith(stage: RunnerStage.stopping, exitCode: 0)
            .writeTo(tempDir.path);
        final other = RunnerManifest(
          pid: 4243,
          stage: RunnerStage.starting,
          projectId: resolved.projectId,
          config: _asked,
        );

        await expectLater(
          explainUnreachableRunner(
            tempDir.path,
            other,
            const RunnerUnreachableException('tui.sock'),
          ),
          throwsA(
            isA<ExitException>().having(
              (e) => e.exitCode,
              'exitCode',
              ExitException.codeError,
            ),
          ),
        );
      },
    );
  });

  group('Given a stack that may serve web,', () {
    test(
      'when the pod has published its addresses, '
      'then the addresses decide',
      () {
        expect(
          stackServesWeb(
            const ServerpodAddresses(
              api: 'http://localhost:8080',
              web: 'http://localhost:8082',
            ),
            null,
          ),
          isTrue,
        );
        expect(
          stackServesWeb(
            const ServerpodAddresses(api: 'http://localhost:8080'),
            null,
          ),
          isFalse,
        );
      },
    );

    test(
      'when the pod has published nothing and the config cannot be read, '
      'then the refresh stays on',
      () {
        expect(stackServesWeb(null, null), isTrue);
      },
    );
  });

  group('Given a runner whose pod has not reported its addresses yet,', () {
    test(
      'when applying migrations asks for the Insights address, '
      'then it fails saying the runner is still starting',
      () {
        expect(
          () => stackInsightsAddress(
            null,
            command: 'applying migrations',
            runMode: 'development',
          ),
          throwsA(isA<RunnerStartingException>()),
        );
      },
    );
  });

  group(
    'Given a runner whose pod has reported its addresses without an Insights address,',
    () {
      test(
        'when applying migrations asks for the Insights address, '
        'then it fails naming what the Insights server needs, '
        'not that the runner is still starting',
        () {
          expect(
            () => stackInsightsAddress(
              const ServerpodAddresses(api: 'http://localhost:8080'),
              command: 'applying migrations',
              runMode: 'development',
              hint: 'A hot restart applies pending migrations.',
            ),
            throwsA(
              isA<InsightsServerUnavailableException>().having(
                (e) => '$e',
                'message',
                allOf(
                  contains('applying migrations is not available'),
                  contains('`insightsServer`'),
                  contains('`config/development.yaml`'),
                  contains('`serviceSecret`'),
                  endsWith('A hot restart applies pending migrations.'),
                ),
              ),
            ),
          );
        },
      );
    },
  );

  group('Given a StartCommand,', () {
    late StartCommand command;

    setUp(() {
      command = StartCommand();
    });

    test('when --target is omitted, then bin/main.dart is selected', () {
      final config = command.resolveConfiguration(command.argParser.parse([]));

      expect(config.value(StartOption.target), 'bin/main.dart');
    });

    test('when --target is given, then its path is selected', () {
      final config = command.resolveConfiguration(
        command.argParser.parse(['--target', 'bin/main_enterprise.dart']),
      );

      expect(config.value(StartOption.target), 'bin/main_enterprise.dart');
    });

    test('when -t is given, then its path is selected', () {
      final config = command.resolveConfiguration(
        command.argParser.parse(['-t', 'bin/main_enterprise.dart']),
      );

      expect(config.value(StartOption.target), 'bin/main_enterprise.dart');
    });

    test(
      'when resolving configuration with passthrough args after --, '
      'then it succeeds without errors.',
      () {
        final argResults = command.argParser.parse(
          ['--', '--apply-migrations'],
        );

        final config = command.resolveConfiguration(argResults);

        expect(config.errors, isEmpty);
      },
    );

    test(
      'when resolving configuration with passthrough args after --, '
      'then passthrough args are in argResults.rest.',
      () {
        final argResults = command.argParser.parse(
          ['--', '--apply-migrations', '--mode', 'production'],
        );

        expect(argResults.rest, ['--apply-migrations', '--mode', 'production']);
      },
    );

    test(
      'when resolving configuration without --docker, '
      'then the docker flag is unset.',
      () {
        final config = command.resolveConfiguration(
          command.argParser.parse([]),
        );

        expect(config.optionalValue(StartOption.docker), isNull);
      },
    );

    test(
      'when resolving configuration without --attach, '
      'then attaching is on, so `serverpod start` still shows the stack',
      () {
        final config = command.resolveConfiguration(
          command.argParser.parse([]),
        );

        expect(config.value(StartOption.attach), isTrue);
      },
    );

    test(
      'when resolving configuration with --no-attach, '
      'then attaching is off, which is the path an agent takes',
      () {
        final config = command.resolveConfiguration(
          command.argParser.parse(['--no-attach']),
        );

        expect(config.value(StartOption.attach), isFalse);
      },
    );

    test(
      'when resolving configuration with --docker, '
      'then the docker flag is true',
      () {
        final config = command.resolveConfiguration(
          command.argParser.parse(['--docker']),
        );

        expect(config.optionalValue(StartOption.docker), isTrue);
      },
    );

    test(
      'when resolving configuration with --no-docker, '
      'then the docker flag is false.',
      () {
        final config = command.resolveConfiguration(
          command.argParser.parse(['--no-docker']),
        );

        expect(config.optionalValue(StartOption.docker), isFalse);
      },
    );
  });
}
