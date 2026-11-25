import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:cli_tools/cli_tools.dart';
import 'package:config/config.dart';
import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';
import 'package:serverpod_cli/src/analytics/cli_analytics.dart';
import 'package:serverpod_cli/src/analytics/project_metadata_store.dart';
import 'package:serverpod_cli/src/commands/create.dart';
import 'package:serverpod_cli/src/commands/language_server.dart';
import 'package:serverpod_cli/src/commands/quickstart.dart';
import 'package:serverpod_cli/src/commands/serverpod_command_runner.dart';
import 'package:serverpod_cli/src/commands/version.dart';
import 'package:serverpod_cli/src/util/serverpod_cli_logger.dart';
import 'package:test/test.dart';
import 'package:test_descriptor/test_descriptor.dart' as d;

class MockLogOutput {
  List<String> messages = [];

  void info(String message) {
    messages.add(message);
  }

  void error(String message) {
    messages.add(message);
  }

  void debug(String message) {
    messages.add(message);
  }

  void warning(String message) {
    messages.add(message);
  }

  MockLogOutput reset() {
    messages.clear();
    return this;
  }
}

class MockLogger extends VoidLogger {
  final MockLogOutput output = MockLogOutput();

  MockLogger();

  @override
  void info(String message, {bool newParagraph = false, LogType? type}) {
    output.info(message);
  }

  @override
  void error(
    String message, {
    bool newParagraph = false,
    LogType? type,
    Object? exception,
    StackTrace? stackTrace,
  }) {
    output.error(message);
  }

  @override
  void debug(String message, {bool newParagraph = false, LogType? type}) {
    // The real logger drops messages below the active level before they reach
    // any output; mirror that here so a debug-level diagnostic does not show
    // up in assertions about what a command actually printed.
    if (logLevel.index > LogLevel.debug.index) return;
    output.debug(message);
  }

  @override
  void warning(String message, {bool newParagraph = false, LogType? type}) {
    output.warning(message);
  }
}

class MockAnalytics implements Analytics {
  List<String> trackedEvents = [];

  int numberOfCleanups = 0;

  @override
  void track({
    required String event,
    Map<String, dynamic> properties = const {},
  }) {
    trackedEvents.add(event);
  }

  void identify({String? email, Map<String, dynamic>? properties}) {}

  @override
  void cleanUp() {
    numberOfCleanups++;
  }

  @override
  Future<void> flush() async {}

  @override
  Future<void> sendEvent({
    required String event,
    Map<String, dynamic> properties = const {},
  }) async {}
}

class MockCommand extends Command {
  static const String commandName = 'mock-command';
  List<String> trackedOptions = [];
  int numberOfRuns = 0;

  @override
  final name = commandName;

  @override
  final description = 'Mock command used for testing.';

  @override
  void run() {
    trackedOptions.add(argResults!['name']);
    numberOfRuns++;
  }

  MockCommand() {
    argParser.addOption(
      'name',
      defaultsTo: 'alex',
      allowed: <String>['alex', 'isak', 'viktor'],
    );
  }
}

class LanguageServerMockCommand extends Command {
  @override
  final name = LanguageServerCommand.commandName;

  @override
  final description = 'Language Server Mock command used for testing.';

  @override
  void run() {}
}

class MockVersionCommand extends Command {
  int numberOfRuns = 0;

  @override
  final name = 'version';

  @override
  final description = 'Mock version command used for testing.';

  @override
  void run() {
    numberOfRuns++;
  }
}

class NoopCreateCommand extends CreateCommand {
  @override
  Future<void> runWithConfig(Configuration<CreateOption> commandConfig) async {}
}

class NoopQuickstartCommand extends QuickstartCommand {
  @override
  Future<void> runWithConfig(
    Configuration<QuickstartOption> commandConfig,
  ) async {}
}

class TestFixture {
  final MockAnalytics analytics;
  final MockCommand mockCommand;
  final ServerpodCommandRunner runner;
  final MockLogOutput logOutput;

  TestFixture(
    this.analytics,
    this.mockCommand,
    this.runner,
    this.logOutput,
  );
}

TestFixture createTestFixture(MockLogger testLogger, Version version) {
  var analytics = MockAnalytics();
  var runner = ServerpodCommandRunner.createCommandRunner(
    analytics,
    false,
    version,
    onBeforeRunCommand: (_) => Future(() => {}),
  );
  var mockCommand = MockCommand();
  runner.addCommand(mockCommand);
  runner.addCommand(LanguageServerMockCommand());
  runner.addCommand(VersionCommand(version));
  return TestFixture(analytics, mockCommand, runner, testLogger.output.reset());
}

void main() {
  final version = Version(1, 1, 0);
  var testLogger = MockLogger();
  setUpAll(() {
    initializeLoggerWith(testLogger);
  });

  tearDownAll(() async {
    await closeLogger();
  });

  late TestFixture fixture;
  setUp(() {
    fixture = createTestFixture(testLogger, version);
  });
  group('Given the command runner,', () {
    test('when no log level flag is provided', () async {
      List<String> args = [];

      await fixture.runner.run(args);

      expect(log.logLevel, equals(LogLevel.info));
    });

    test(
      'when only --${BetterCommandRunnerFlags.verbose} flag is provided',
      () async {
        List<String> args = [
          '--${BetterCommandRunnerFlags.verbose}',
        ];

        await fixture.runner.run(args);

        expect(log.logLevel, equals(LogLevel.debug));
      },
    );
    test(
      'when only --${BetterCommandRunnerFlags.quiet} flag is provided',
      () async {
        List<String> args = [
          '--${BetterCommandRunnerFlags.quiet}',
        ];

        await fixture.runner.run(args);

        expect(log.logLevel, equals(LogLevel.nothing));
      },
    );

    test(
      'when --${BetterCommandRunnerFlags.verbose} and --${BetterCommandRunnerFlags.quiet} flags are provided',
      () async {
        List<String> args = [
          '--${BetterCommandRunnerFlags.verbose}',
          '--${BetterCommandRunnerFlags.quiet}',
        ];

        await fixture.runner.run(args);

        expect(log.logLevel, equals(LogLevel.debug));
      },
    );

    test(
      'when ${LanguageServerCommand.commandName} command is provided',
      () async {
        List<String> args = [LanguageServerCommand.commandName];

        await fixture.runner.run(args);

        expect(log.logLevel, equals(LogLevel.nothing));
      },
    );
  });

  test(
    'Given version subcommand, when run, then prints only version',
    () async {
      await fixture.runner.run(['version']);

      var logOutput = fixture.logOutput;
      expect(logOutput.messages, hasLength(1));
      expect(logOutput.messages.first, equals('Serverpod version: 1.1.0'));
    },
  );

  test(
    'Given --version flag, when run, then should exit early and not show help',
    () async {
      await fixture.runner.run(['--version']);

      var logOutput = fixture.logOutput;
      expect(logOutput.messages, hasLength(1));
      expect(logOutput.messages.first, equals('Serverpod version: 1.1.0'));
    },
  );

  test(
    'Given command runner, when its commands are listed, '
    'then completion command is registered',
    () {
      expect(fixture.runner.commands.containsKey('completion'), isTrue);
    },
  );

  group('Given the command runner,', () {
    test(
      'when no interactive flag is provided, then value should be null',
      () async {
        List<String> args = [MockCommand.commandName];

        await fixture.runner.run(args);

        var interactiveValue = fixture.runner.globalConfiguration.optionalValue(
          GlobalOption.interactive,
        );
        expect(interactiveValue, isNull);
      },
    );

    test(
      'when --interactive flag is provided, then value should be true',
      () async {
        List<String> args = [
          '--interactive',
          MockCommand.commandName,
        ];

        await fixture.runner.run(args);

        var interactiveValue = fixture.runner.globalConfiguration.optionalValue(
          GlobalOption.interactive,
        );
        expect(interactiveValue, isTrue);
      },
    );

    test(
      'when --no-interactive flag is provided, then value should be false',
      () async {
        List<String> args = [
          '--no-interactive',
          MockCommand.commandName,
        ];

        await fixture.runner.run(args);

        var interactiveValue = fixture.runner.globalConfiguration.optionalValue(
          GlobalOption.interactive,
        );
        expect(interactiveValue, isFalse);
      },
    );
  });

  group('Given the command runner with a before-run hook,', () {
    late bool? analyticsEnabledInHook;
    late ServerpodCommandRunner runner;

    setUp(() {
      analyticsEnabledInHook = null;
      runner = ServerpodCommandRunner.createCommandRunner(
        MockAnalytics(),
        false,
        version,
        onBeforeRunCommand: (runner) async {
          analyticsEnabledInHook = runner.analyticsEnabled();
        },
      )..addCommand(MockCommand());
    });

    test(
      'when run without --no-analytics, '
      'then the hook sees analytics as enabled',
      () async {
        await runner.run([MockCommand.commandName]);

        expect(analyticsEnabledInHook, isTrue);
      },
    );

    test(
      'when run with --no-analytics, '
      'then the hook sees analytics as disabled',
      () async {
        await runner.run(['--no-analytics', MockCommand.commandName]);

        expect(analyticsEnabledInHook, isFalse);
      },
    );
  });

  group('Given a project command,', () {
    Configuration<OptionDefinition> configuration(
      List<OptionDefinition> options,
      List<String> args,
    ) {
      return Configuration.resolve(options: options, args: args);
    }

    test('when create is given a project name, '
        'then it creates a new project', () {
      expect(
        createsNewProject(
          command: CreateCommand(),
          config: configuration(CreateOption.values, ['my_app']),
        ),
        isTrue,
      );
    });

    test('when create is given a project name with --name, '
        'then it creates a new project', () {
      expect(
        createsNewProject(
          command: CreateCommand(),
          config: configuration(CreateOption.values, ['--name', 'my_app']),
        ),
        isTrue,
      );
    });

    test('when quickstart is given a project name, '
        'then it creates a new project', () {
      expect(
        createsNewProject(
          command: QuickstartCommand(),
          config: configuration(QuickstartOption.values, ['my_app']),
        ),
        isTrue,
      );
    });

    test('when create is given ".", '
        'then it does not create a new project', () {
      expect(
        createsNewProject(
          command: CreateCommand(),
          config: configuration(CreateOption.values, ['.']),
        ),
        isFalse,
      );
    });

    test('when quickstart is given "." with --name, '
        'then it does not create a new project', () {
      expect(
        createsNewProject(
          command: QuickstartCommand(),
          config: configuration(QuickstartOption.values, ['--name', '.']),
        ),
        isFalse,
      );
    });

    test('when a command that works in a project is checked, '
        'then it does not create a new project', () {
      expect(
        createsNewProject(
          command: MockCommand(),
          config: configuration(const <OptionDefinition>[], []),
        ),
        isFalse,
      );
    });
  });

  group(
    'Given analytics is enabled and a folder holding a Serverpod server,',
    () {
      late ServerpodCommandRunner runner;
      late String parentDir;
      late String serverDir;

      setUp(() async {
        initializeCliAnalytics(CliAnalytics(analytics: MockAnalytics()));
        runner =
            ServerpodCommandRunner.createCommandRunner(
              MockAnalytics(),
              false,
              version,
              onBeforeRunCommand: (_) async {},
            )..addCommands([
              MockCommand(),
              NoopCreateCommand(),
              NoopQuickstartCommand(),
            ]);

        // Anchors git-dir resolution inside the sandbox so metadata never
        // escapes to an ambient repo.
        await d.dir('.git', [d.file('config', '')]).create();
        await d.dir('projects', [
          d.dir('other_app_server', [
            d.file(
              'pubspec.yaml',
              'name: other_app_server\n'
                  'dependencies:\n'
                  '  serverpod: ^3.0.0\n',
            ),
          ]),
        ]).create();
        parentDir = p.join(d.sandbox, 'projects');
        serverDir = p.join(parentDir, 'other_app_server');
      });

      tearDown(() => initializeCliAnalytics(CliAnalytics.disabled()));

      Future<Map<String, int>> runFrom(
        String directory,
        List<String> args,
      ) async {
        await IOOverrides.runZoned(
          () => runner.run(args),
          getCurrentDirectory: () => Directory(directory),
        );
        await cliAnalytics.flush();
        final metadata = await ProjectMetadataStore.loadOrCreate(serverDir);
        return metadata.commandInvocations;
      }

      test(
        'when create is run with a new project name from that folder, '
        'then the server does not count the invocation',
        () async {
          final invocations = await runFrom(parentDir, ['create', 'my_app']);

          expect(invocations, isEmpty);
        },
      );

      test(
        'when quickstart is run with a new project name from that folder, '
        'then the server does not count the invocation',
        () async {
          final invocations = await runFrom(parentDir, [
            'quickstart',
            'my_app',
          ]);

          expect(invocations, isEmpty);
        },
      );

      test(
        'when create is run with a new project name from the server directory, '
        'then the server does not count the invocation',
        () async {
          final invocations = await runFrom(serverDir, ['create', 'my_app']);

          expect(invocations, isEmpty);
        },
      );

      test(
        'when create is run with "." from that folder, '
        'then the server counts the invocation',
        () async {
          final invocations = await runFrom(parentDir, ['create', '.']);

          expect(invocations, {'create': 1});
        },
      );

      test(
        'when a command is run from the server directory, '
        'then the server counts the invocation',
        () async {
          final invocations = await runFrom(serverDir, [
            MockCommand.commandName,
          ]);

          expect(invocations, {MockCommand.commandName: 1});
        },
      );

      test(
        'when a command is run from that folder as the project root, '
        'then the server counts the invocation',
        () async {
          final invocations = await runFrom(parentDir, [
            MockCommand.commandName,
          ]);

          expect(invocations, {MockCommand.commandName: 1});
        },
      );
    },
  );

  group('Given analytics is enabled,', () {
    test(
      'when the welcome page URL is built for the first run, '
      'then it is the welcome page with the Serverpod CLI ID',
      () {
        final url = welcomePageUrl(
          runCount: 1,
          serverpodCliId: 'cli-id',
          analyticsEnabled: true,
        );

        expect(
          url,
          Uri.parse('https://serverpod.dev/welcome?serverpod_cli_id=cli-id'),
        );
      },
    );

    test(
      'when the welcome page URL is built for the 20th run, '
      'then it is the check-in page with the Serverpod CLI ID',
      () {
        final url = welcomePageUrl(
          runCount: 20,
          serverpodCliId: 'cli-id',
          analyticsEnabled: true,
        );

        expect(
          url,
          Uri.parse('https://serverpod.dev/checkin?serverpod_cli_id=cli-id'),
        );
      },
    );

    test(
      'when the welcome page URL is built for any other run, '
      'then there is no page to open',
      () {
        final url = welcomePageUrl(
          runCount: 2,
          serverpodCliId: 'cli-id',
          analyticsEnabled: true,
        );

        expect(url, isNull);
      },
    );
  });

  group('Given analytics is disabled,', () {
    test(
      'when the welcome page URL is built for the first run, '
      'then it is the welcome page without any ID',
      () {
        final url = welcomePageUrl(
          runCount: 1,
          serverpodCliId: 'cli-id',
          analyticsEnabled: false,
        );

        expect(url, Uri.parse('https://serverpod.dev/welcome'));
      },
    );

    test(
      'when the welcome page URL is built for the 20th run, '
      'then it is the check-in page without any ID',
      () {
        final url = welcomePageUrl(
          runCount: 20,
          serverpodCliId: 'cli-id',
          analyticsEnabled: false,
        );

        expect(url, Uri.parse('https://serverpod.dev/checkin'));
      },
    );
  });
}
