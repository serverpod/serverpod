import 'dart:convert';
import 'dart:io';

import 'package:cli_tools/cli_tools.dart';
import 'package:config/config.dart';
import 'package:serverpod_cli/src/commands/serverpod_command.dart';
import 'package:serverpod_cli/src/doctor/dart_sdk_check.dart';
import 'package:serverpod_cli/src/doctor/doctor_check.dart';
import 'package:serverpod_cli/src/doctor/doctor_fix.dart';
import 'package:serverpod_cli/src/doctor/flutter_check.dart';
import 'package:serverpod_cli/src/doctor/git_check.dart';
import 'package:serverpod_cli/src/doctor/network_check.dart';
import 'package:serverpod_cli/src/doctor/serverpod_cli_check.dart';
import 'package:serverpod_cli/src/downloads/resource_manager.dart';
import 'package:serverpod_cli/src/util/serverpod_cli_logger.dart';

/// Bumped when the shape of the `--json` output changes incompatibly.
const doctorSchemaVersion = 1;

/// Runs the doctor checks, against [environment] instead of the process
/// environment when given.
typedef DoctorChecksRunner =
    Future<List<DoctorCheckResult>> Function({
      Map<String, String>? environment,
    });

enum DoctorOption<V> implements OptionDefinition<V> {
  json(
    FlagOption(
      argName: 'json',
      defaultsTo: false,
      negatable: false,
      helpText: 'Print the results as JSON instead of text.',
    ),
  ),
  fix(
    FlagOption(
      argName: 'fix',
      defaultsTo: false,
      negatable: false,
      helpText:
          'Write ~/.serverpod/env.sh with the PATH entries Serverpod needs '
          'and source it from your shell startup files. Asks before changing '
          'anything unless --yes is given.',
    ),
  ),
  yes(
    FlagOption(
      argName: 'yes',
      argAbbrev: 'y',
      defaultsTo: false,
      negatable: false,
      helpText: 'Approve the changes --fix proposes without asking.',
    ),
  );

  const DoctorOption(this.option);

  @override
  final ConfigOptionBase<V> option;
}

/// The `serverpod doctor` command, which reports whether the machine has the
/// tools Serverpod needs. Without `--fix` it never changes anything.
class DoctorCommand extends ServerpodCommand<DoctorOption> {
  static const String commandName = 'doctor';

  final DoctorChecksRunner _runChecks;

  @override
  final name = commandName;

  @override
  final description =
      'Check that Flutter, Dart, Git, and the Serverpod CLI are installed, '
      'compatible, and selected by PATH.\n\n'
      'Exits with an error when any check does not pass.';

  /// [runChecks] stands in for the real probes in tests.
  DoctorCommand({DoctorChecksRunner runChecks = runDoctorChecks})
    : _runChecks = runChecks,
      super(options: DoctorOption.values);

  @override
  Future<void> runWithConfig(
    Configuration<DoctorOption> commandConfig,
  ) async {
    final asJson = commandConfig.value(DoctorOption.json);
    final fix = commandConfig.value(DoctorOption.fix);
    final yes = commandConfig.value(DoctorOption.yes);

    var results = await _runChecks();

    if (fix) {
      results = await _applyFix(results, yes: yes, quiet: asJson);
    }

    if (asJson) {
      stdout.writeln(
        jsonEncode({
          'schemaVersion': doctorSchemaVersion,
          'ready': results.every((r) => r.isReady),
          'checks': results.map((r) => r.toJson()).toList(),
        }),
      );
    } else {
      printDoctorReport(results);
    }

    if (!results.every((r) => r.isReady)) throw ExitException.error();
  }

  /// Writes the env file and startup line the checks call for, then re-runs
  /// the checks with the PATH a new shell will have.
  ///
  /// [quiet] keeps stdout clean for `--json`, which then requires [yes].
  Future<List<DoctorCheckResult>> _applyFix(
    List<DoctorCheckResult> results, {
    required bool yes,
    required bool quiet,
  }) async {
    if (Platform.isWindows) {
      log.error('--fix is not supported on Windows yet.');
      throw ExitException.error();
    }
    if (quiet && !yes) {
      log.error('--fix with --json needs --yes, since there is no prompt.');
      throw ExitException.error();
    }

    final env = EnvSetup.resolve(
      home: LocalStorageManager.homeDirectory.path,
      serverpodDirectory: resourceManager.localStorageDirectory.path,
      shell: Platform.environment['SHELL'],
    );
    if (env.entries.isEmpty) {
      if (!quiet) log.info('Nothing for --fix to change.');
      return results;
    }

    // A rerun with nothing new leaves every file alone.
    if (env.isUpToDate) {
      if (!quiet) log.info('Nothing for --fix to change.');
      return _runChecks(environment: env.environment);
    }

    if (!quiet) log.info(env.describe().join('\n'), newParagraph: true);

    if (!yes && !await confirmChanges()) {
      log.info('Nothing changed.');
      return results;
    }

    env.apply();
    if (!quiet) {
      log.info(
        'Open a new terminal for the PATH change to take effect. Scripts that '
        'run serverpod should run `${env.sourceLine}` first.',
      );
    }

    return _runChecks(environment: env.environment);
  }
}

/// Runs every check in order. Flutter goes first so the Dart check can tell
/// whether PATH selects the SDK bundled with it.
Future<List<DoctorCheckResult>> runDoctorChecks({
  Map<String, String>? environment,
}) async {
  final flutter = await FlutterCheck.probe(
    managedRoot: managedFlutterRootIn(
      resourceManager.localStorageDirectory.path,
    ),
    environment: environment,
  );
  return [
    flutter,
    await DartSdkCheck.probe(
      flutterRoot: flutter.isReady ? flutter.path : null,
      environment: environment,
    ),
    ServerpodCliCheck.probe(environment: environment),
    await GitCheck.probe(environment: environment),
    await NetworkCheck.probe(),
  ];
}

/// Prints one line per check with its marker, then a summary line.
void printDoctorReport(List<DoctorCheckResult> results) {
  for (final result in results) {
    final lines = [
      '[${result.status.marker}] ${result.title}: ${result.message}',
      if (result.remedy != null) '    ${result.remedy}',
    ];
    log.info('${lines.join('\n')}\n', type: const RawLogType());
  }

  final issues = results.where((r) => !r.isReady).length;
  log.info(
    issues == 0
        ? 'Everything Serverpod needs is in place.'
        : '$issues ${issues == 1 ? 'issue' : 'issues'} found.',
    newParagraph: true,
  );
}
