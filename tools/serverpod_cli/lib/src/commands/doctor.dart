import 'dart:convert';
import 'dart:io';

import 'package:cli_tools/cli_tools.dart';
import 'package:config/command.dart';
import 'package:config/config.dart';
import 'package:serverpod_cli/src/commands/serverpod_command.dart';
import 'package:serverpod_cli/src/doctor/dart_sdk_check.dart';
import 'package:serverpod_cli/src/doctor/doctor_check.dart';
import 'package:serverpod_cli/src/doctor/flutter_check.dart';
import 'package:serverpod_cli/src/doctor/git_check.dart';
import 'package:serverpod_cli/src/doctor/network_check.dart';
import 'package:serverpod_cli/src/doctor/serverpod_cli_check.dart';
import 'package:serverpod_cli/src/downloads/resource_manager.dart';
import 'package:serverpod_cli/src/setup/flutter_install.dart'
    show managedFlutterRootIn;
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
  );

  const DoctorOption(this.option);

  @override
  final ConfigOptionBase<V> option;
}

/// The `serverpod doctor` command, which reports whether the machine has the
/// tools Serverpod needs. It never changes anything; `serverpod setup` does.
class DoctorCommand extends ServerpodCommand<DoctorOption> {
  static const String commandName = 'doctor';

  final DoctorChecksRunner _runChecks;

  @override
  final name = commandName;

  @override
  final description =
      'Check that Flutter, Dart, Git, and the Serverpod CLI are installed, '
      'compatible, and selected by PATH.\n\n'
      'Exits with an error when any check does not pass. Run '
      '`serverpod setup` to fix what it finds.';

  /// [runChecks] stands in for the real probes in tests.
  DoctorCommand({DoctorChecksRunner runChecks = runDoctorChecks})
    : _runChecks = runChecks,
      super(options: DoctorOption.values);

  @override
  Future<void> run(CommandContext<DoctorOption, void> context) async {
    final asJson = context.config.value(DoctorOption.json);

    final results = await _runChecks();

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
