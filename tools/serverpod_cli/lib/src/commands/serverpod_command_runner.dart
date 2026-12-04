import 'dart:async';
import 'dart:io';

import 'package:args/args.dart';
import 'package:ci/ci.dart' as ci;
import 'package:cli_tools/cli_tools.dart';
import 'package:config/config.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:serverpod_cli/src/analytics/cli_analytics.dart';
import 'package:serverpod_cli/src/commands/language_server.dart';
import 'package:serverpod_cli/src/config/experimental_feature.dart';
import 'package:serverpod_cli/src/downloads/resource_manager.dart';
import 'package:serverpod_cli/src/update_prompt/prompt_to_update.dart';
import 'package:serverpod_cli/src/util/browser_launcher.dart';
import 'package:serverpod_cli/src/util/command_line_tools.dart';
import 'package:serverpod_cli/src/util/directory.dart';
import 'package:serverpod_cli/src/util/sdk_resolver.dart';
import 'package:serverpod_cli/src/util/serverpod_cli_logger.dart';

import '../generated/completion_script_carapace.dart';
import 'create.dart' show CreateCommand;
import 'doctor.dart' show DoctorCommand;
import 'quickstart.dart' show QuickstartCommand;
import 'setup.dart' show SetupCommand;
import 'upgrade.dart' show UpgradeCommand;
import 'version.dart' show VersionCommand;

Future<void> _preCommandEnvironmentChecks() async {
  try {
    try {
      await sdkResolver.dartSdk;
    } on SdkResolutionException {
      log.error(
        'Failed to run serverpod. You need to have dart installed and in your \$PATH',
      );
      throw ExitException.error();
    }
    if (!ci.isCI && !await sdkResolver.isFlutterInstalled) {
      log.error(
        'Failed to run serverpod. You need to have flutter installed and in your \$PATH',
      );
      if (await CommandLineTools.existsCommand('fvm', ['--version'])) {
        // Raw, so text wrapping never breaks a command across lines.
        log.error('\n${_fvmShimInstructions()}\n', type: const RawLogType());
      }
      throw ExitException.error();
    }

    if (log.logLevel == LogLevel.debug) {
      log.debug(await sdkResolver.describeResolution());
    }
  } on SdkResolutionTimeoutException catch (e) {
    log.error('Failed to run serverpod. ${e.message}');
    throw ExitException.error();
  }
}

/// Returns the page to open on the [runCount]th run: the welcome page on the
/// first run, the check-in page on the 20th, and null otherwise.
///
/// The Serverpod CLI ID is only added when [analyticsEnabled] is true.
Uri? welcomePageUrl({
  required int runCount,
  required String serverpodCliId,
  required bool analyticsEnabled,
}) {
  final query = analyticsEnabled ? '?serverpod_cli_id=$serverpodCliId' : '';
  return switch (runCount) {
    1 => Uri.parse('https://serverpod.dev/welcome$query'),
    20 => Uri.parse('https://serverpod.dev/checkin$query'),
    _ => null,
  };
}

/// Whether [command] scaffolds a new project instead of working in an existing
/// one, so a server found near the current directory is not the one it acts on.
///
/// `create` and `quickstart` given the name `.` upgrade the project found from
/// the current directory instead, so that form is not a new project.
bool createsNewProject(ArgResults command) {
  if (command.name != CreateCommand.commandName &&
      command.name != QuickstartCommand.commandName) {
    return false;
  }
  final projectName = command.wasParsed('name')
      ? command['name']
      : command.rest.firstOrNull;
  return projectName != '.';
}

/// Pops the web browser on the first and 20th run.
///
/// If the user ID is not available, the welcome and check-in pages are
/// skipped, to avoid invoking the webpage every time the CLI is run if any
/// configuration prevents the CLI from writing to the user home directory.
Future<void> _preCommandWelcome({required bool analyticsEnabled}) async {
  final runCount = resourceManager.runCount;
  final uuid = resourceManager.uniqueUserId;
  if (uuid == null) return;

  final url = welcomePageUrl(
    runCount: runCount,
    serverpodCliId: uuid,
    analyticsEnabled: analyticsEnabled,
  );
  if (url != null) await BrowserLauncher.openUrl(url);
}

/// How fvm users put `fvm flutter` behind a `flutter` on their PATH.
String _fvmShimInstructions() {
  // Without a project pin or a global version, `fvm flutter` runs the
  // `flutter` on PATH, which is the shim itself.
  const globalVersion =
      'Also set a version with `fvm global <version>`, or the shim ends up\n'
      'calling itself outside projects pinned with fvm.';
  if (Platform.isWindows) {
    return 'If you use fvm, create `%USERPROFILE%\\.fvm_shim` and save a '
        '`flutter.bat`\n'
        'file in it containing this line:\n'
        '\n'
        '  @fvm flutter %*\n'
        '\n'
        'Add that folder to the front of your PATH environment variable\n'
        'and reopen your terminal.\n'
        '\n'
        '$globalVersion\n'
        '\n'
        'Then verify:\n'
        '\n'
        '  where.exe flutter\n'
        '\n'
        'The first result from `where.exe flutter` should be your '
        '`flutter.bat` shim.';
  }
  return 'If you use fvm, add a `flutter` that runs `fvm flutter`:\n'
      '\n'
      '  mkdir -p ~/.fvm_shim\n'
      '  printf \'#!/bin/sh\\nexec fvm flutter "\$@"\\n\' > ~/.fvm_shim/flutter\n'
      '  chmod +x ~/.fvm_shim/flutter\n'
      '\n'
      'Put the shim directory at the front of your \$PATH:\n'
      '\n'
      '  export PATH="\$HOME/.fvm_shim:\$PATH"\n'
      '\n'
      'Reopen your terminal.\n'
      '\n'
      '$globalVersion\n'
      '\n'
      'Then verify:\n'
      '\n'
      '  which flutter\n'
      '\n'
      '`which flutter` should report your `~/.fvm_shim/flutter` shim.';
}

Future<void> _preCommandPrints(ServerpodCommandRunner runner) async {
  if (!runner._productionMode) {
    log.debug('Development mode.');
    return;
  }

  if (runner._invokedCommandName == UpgradeCommand.commandName) return;

  await promptToUpdateIfNeeded(runner._cliVersion);
}

Future<void> _serverpodOnBeforeRunCommand(BetterCommandRunner runner) async {
  runner as ServerpodCommandRunner;

  // Doctor reports on missing SDKs and setup installs them, so neither can
  // refuse to run without them. Scripts also need doctor's stdout and the
  // user's profile left untouched.
  if (runner._invokedCommandName == DoctorCommand.commandName ||
      runner._invokedCommandName == SetupCommand.commandName) {
    return;
  }

  await _preCommandEnvironmentChecks();
  // `BetterCommandRunner.run` resolves `--no-analytics` before it invokes this
  // hook, so the state read here is final.
  await _preCommandWelcome(analyticsEnabled: runner.analyticsEnabled());
  await _preCommandPrints(runner);
}

class ServerpodCommandRunner extends BetterCommandRunner<GlobalOption, void> {
  final bool _productionMode;
  final Version _cliVersion;
  String? _invokedCommandName;

  ServerpodCommandRunner(
    super.executableName,
    super.description, {
    required bool productionMode,
    required Version cliVersion,
    super.messageOutput,
    super.onBeforeRunCommand,
    super.setLogLevel,
    super.onAnalyticsEvent,
    super.enableCompletionCommand,
    super.embeddedCompletions,
  }) : _productionMode = productionMode,
       _cliVersion = cliVersion,
       super(globalOptions: GlobalOption.values);

  @override
  Future<void> runCommand(ArgResults topLevelResults) async {
    // `--no-analytics` is resolved by [BetterCommandRunner.run] before this
    // point, so this is the one place the opt-out state is final. Every `cli.*`
    // call site reads it from the singleton instead of taking a flag. Set
    // before the `--version` early return so the state is never stale.
    cliAnalytics.enabled = analyticsEnabled();

    // Installed before any command runs so every call site reads one answer.
    // Resolution itself is lazy, so a command that never touches an SDK never
    // pays for looking one up.
    initializeSdkResolver();

    if (globalConfiguration.value(GlobalOption.version)) {
      await commands['version']?.run();
      return; // Exit early to prevent showing help text
    }

    var experimentalFeatures = globalConfiguration.value(
      GlobalOption.experimentalFeatures,
    );

    for (var feature in experimentalFeatures) {
      log.info('Enabling experimental feature: ${feature.name}.');
    }
    CommandLineExperimentalFeatures.initialize(experimentalFeatures);

    // Counted straight off the registered command list, so a renamed or newly
    // added command is picked up without touching the analytics code.
    final commandName = _invokedCommandName = topLevelResults.command?.name;
    if (commandName != null &&
        commands.containsKey(commandName) &&
        !createsNewProject(topLevelResults.command!) &&
        cliAnalytics.enabled) {
      final serverDir = findServerDirectory(Directory.current);
      if (serverDir != null) {
        unawaited(
          cliAnalytics.recordCommandInvocation(
            serverDir: serverDir.path,
            commandName: commandName,
          ),
        );
      }
    }

    await super.runCommand(topLevelResults);
  }

  static ServerpodCommandRunner createCommandRunner(
    Analytics analytics,
    bool productionMode,
    Version cliVersion, {
    OnBeforeRunCommand onBeforeRunCommand = _serverpodOnBeforeRunCommand,
  }) {
    return ServerpodCommandRunner(
      'serverpod',
      'Manage your serverpod app development',
      enableCompletionCommand: true,
      embeddedCompletions: [completionScriptCarapace],
      messageOutput: MessageOutput(
        usageLogger: log.info,
      ),
      setLogLevel: _configureLogLevel,
      onBeforeRunCommand: onBeforeRunCommand,
      onAnalyticsEvent: (event, properties) => analytics.track(
        event: event,
        properties: properties,
      ),
      productionMode: productionMode,
      cliVersion: cliVersion,
    );
  }

  static void _configureLogLevel({
    required CommandRunnerLogLevel parsedLogLevel,
    String? commandName,
  }) {
    var logLevel = LogLevel.info;

    if (parsedLogLevel == CommandRunnerLogLevel.verbose) {
      logLevel = LogLevel.debug;
    } else if (parsedLogLevel == CommandRunnerLogLevel.quiet) {
      logLevel = LogLevel.nothing;
    } else if (commandName == LanguageServerCommand.commandName) {
      logLevel = LogLevel.nothing;
    }

    log.logLevel = logLevel;
  }
}

/// The options every command accepts.
enum GlobalOption<V> implements OptionDefinition<V> {
  quiet(BetterCommandRunnerFlags.quietOption),
  verbose(BetterCommandRunnerFlags.verboseOption),
  analytics(BetterCommandRunnerFlags.analyticsOption),
  interactive(
    FlagOption(
      argName: 'interactive',
      negatable: true,
      helpText:
          'Enable interactive prompts. Automatically disabled in CI environments.',
    ),
  ),
  version(
    FlagOption(
      argName: 'version',
      helpText: VersionCommand.usageDescription,
      negatable: false,
      defaultsTo: false,
    ),
  ),
  experimentalFeatures(
    MultiOption<ExperimentalFeature>(
      multiParser: MultiParser(EnumParser(ExperimentalFeature.values)),
      argName: 'experimental-features',
      defaultsTo: [],
      helpText:
          'Enable experimental features. Experimental features might be removed at any time.',
    ),
  ),
  ;

  const GlobalOption(this.option);

  @override
  final ConfigOptionBase<V> option;
}
