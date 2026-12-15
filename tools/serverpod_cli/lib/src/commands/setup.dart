import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:cli_tools/cli_tools.dart';
import 'package:config/command.dart';
import 'package:config/config.dart';
import 'package:path/path.dart' as p;
import 'package:serverpod_cli/src/commands/doctor.dart';
import 'package:serverpod_cli/src/commands/serverpod_command.dart';
import 'package:serverpod_cli/src/commands/upgrade/cli_installation.dart';
import 'package:serverpod_cli/src/doctor/doctor_check.dart';
import 'package:serverpod_cli/src/doctor/flutter_check.dart';
import 'package:serverpod_cli/src/downloads/resource_manager.dart';
import 'package:serverpod_cli/src/setup/env_setup.dart';
import 'package:serverpod_cli/src/setup/flutter_install.dart';
import 'package:serverpod_cli/src/util/dart_install.dart';
import 'package:serverpod_cli/src/util/sdk_resolver.dart';
import 'package:serverpod_cli/src/util/serverpod_cli_logger.dart';

enum SetupOption<V> implements OptionDefinition<V> {
  yes(
    FlagOption(
      argName: 'yes',
      argAbbrev: 'y',
      defaultsTo: false,
      negatable: false,
      helpText: 'Make the changes without asking.',
    ),
  );

  const SetupOption(this.option);

  @override
  final ConfigOptionBase<V> option;
}

/// The `serverpod setup` command: installs what Serverpod needs and puts it
/// on PATH. Every step checks first, so a rerun only changes what is missing.
///
/// This is what the install script runs from the bootstrap bundle.
class SetupCommand extends ServerpodCommand<SetupOption> {
  static const String commandName = 'setup';

  @override
  final name = commandName;

  @override
  final description =
      'Install Flutter if none is found, install the Serverpod CLI, and put '
      'both on PATH.\n\n'
      'Safe to run again: each step only changes what is missing.';

  SetupCommand() : super(options: SetupOption.values);

  @override
  Future<void> run(CommandContext<SetupOption, void> context) async {
    final yes = context.config.value(SetupOption.yes);

    if (Platform.isWindows) {
      log.error(
        'serverpod setup is not supported on Windows yet. See '
        'https://docs.serverpod.dev/installation for manual setup.',
      );
      throw ExitException.error();
    }

    final home = LocalStorageManager.homeDirectory.path;
    final serverpodDirectory = resourceManager.localStorageDirectory.path;
    final managedFlutterRoot = managedFlutterRootIn(serverpodDirectory);

    final results = await runDoctorChecks();
    final flutter = results.firstWhere((r) => r.id == FlutterCheck.id);

    // Flutter is reused when it is there, installed when it is not, and left
    // to the user when it is the wrong version or will not run.
    final FlutterArchive? flutterToInstall;
    switch (flutter.status) {
      // Misconfigured is the Flutter a previous run installed, found on disk
      // but not on PATH. It is reused as is; the env step below adds the entry.
      case DoctorStatus.ready || DoctorStatus.misconfigured:
        flutterToInstall = null;
      case DoctorStatus.missing:
        flutterToInstall = pinnedFlutterArchiveFor(Abi.current());
        if (flutterToInstall == null) {
          log.error(
            'Serverpod cannot install Flutter on ${Abi.current()} yet. '
            'Install it from https://docs.flutter.dev/get-started/install, '
            'then run `serverpod setup` again.',
          );
          throw ExitException.error();
        }
      case DoctorStatus.incompatible || DoctorStatus.unknown:
        printDoctorReport(results);
        log.error('Fix Flutter first, then run `serverpod setup` again.');
        throw ExitException.error();
    }

    final installation = CliInstallation.resolve();
    final installCli = !File(installation.managedExecutable).existsSync();

    final shell = Platform.environment['SHELL'];
    EnvSetup resolveEnv() => EnvSetup.resolve(
      home: home,
      serverpodDirectory: serverpodDirectory,
      shell: shell,
    );
    final envBefore = resolveEnv();

    if (flutterToInstall == null && !installCli && envBefore.isUpToDate) {
      return _finish(envBefore);
    }

    log.info(
      [
        'Setup will:',
        if (flutterToInstall != null)
          '  install Flutter $pinnedFlutterVersion to $managedFlutterRoot',
        if (installCli)
          '  install the Serverpod CLI with `dart install serverpod_cli`',
        if (envBefore.shellKnown)
          '  write ${envBefore.envFile.path} with the PATH entries they need '
              'and source it from your shell startup files'
        else
          '  write ${envBefore.envFile.path} with the PATH entries they need '
              '(your shell, ${shell ?? 'unknown'}, is not zsh, bash, or '
              'fish, so you will have to source it yourself)',
      ].join('\n'),
      newParagraph: true,
    );
    // The logger writes from another isolate; the plan should land before
    // the first progress line does.
    await log.flush();
    if (!yes && !await confirmChanges()) {
      log.info('Nothing changed.');
      return;
    }

    final flutterRoot = flutterToInstall == null
        ? flutter.path!
        : await _installFlutter(flutterToInstall, serverpodDirectory);
    if (installCli) await _installCli(flutterRoot);

    final env = resolveEnv();
    if (!env.isUpToDate) env.apply();
    await _finish(env);
  }

  /// Reports what a new shell will see once [env] is sourced, and exits
  /// non-zero when that is still not everything Serverpod needs.
  ///
  /// Shared by a run that changed things and a rerun that found nothing to
  /// change, so both agree: the shell setup ran in may not have sourced the
  /// env file yet, and that is not a failure.
  Future<void> _finish(EnvSetup env) async {
    if (!env.shellKnown) {
      // Nothing sources the env file for this shell, so the checks run
      // against the real environment and show the PATH still missing.
      log.warning(
        'Add this line to your shell\'s startup file, then open a new '
        'terminal:\n  ${env.sourceLine}',
        newParagraph: true,
      );
      printDoctorReport(await runDoctorChecks());
      throw ExitException.error();
    }

    final currentPath = Platform.environment['PATH'] ?? '';
    if (pathWith(env.entries, currentPath) != currentPath) {
      log.info(
        'Open a new terminal for the PATH change to take effect. Scripts that '
        'run serverpod should run `${env.sourceLine}` first.',
        newParagraph: true,
      );
    }

    final after = await runDoctorChecks(environment: env.environment);
    printDoctorReport(after);
    if (!after.every((r) => r.isReady)) throw ExitException.error();
  }

  /// Downloads and unpacks [archive] under [serverpodDirectory] and runs the
  /// new Flutter once, returning the SDK root.
  Future<String> _installFlutter(
    FlutterArchive archive,
    String serverpodDirectory,
  ) async {
    final downloads = Directory.systemTemp.createTempSync('serverpod_flutter');
    final String root;
    try {
      final file = File(p.join(downloads.path, p.basename(archive.url.path)));
      await _step(
        'Downloading Flutter $pinnedFlutterVersion',
        () => downloadFlutterArchive(archive, file),
      );
      root = await _step(
        'Unpacking Flutter to ${managedFlutterRootIn(serverpodDirectory)}',
        () => extractFlutterArchive(file, serverpodDirectory),
      );
    } finally {
      downloads.deleteSync(recursive: true);
    }

    // Flutter's first run builds its tool and fills its cache, which takes
    // minutes. Done here, without a timeout, so the checks afterwards see a
    // Flutter that answers right away.
    await _runFlutterOnce(root);
    return root;
  }

  /// Runs `flutter --version` on the SDK at [flutterRoot], which builds its
  /// tool and fetches its Dart SDK on a first run.
  Future<void> _runFlutterOnce(String flutterRoot) async {
    final ok = await log.progress(
      'Setting up Flutter (its first run takes a few minutes)',
      () async {
        final result = await Process.run(flutterExecutableIn(flutterRoot), [
          '--version',
        ]);
        return result.exitCode == 0;
      },
    );
    if (!ok) {
      log.error(
        '`flutter --version` failed. Run it yourself to see why, then run '
        '`serverpod setup` again.',
      );
      throw ExitException.error();
    }
  }

  Future<void> _installCli(String flutterRoot) async {
    // A reused Flutter that has never run has no Dart SDK in its cache yet.
    final dartSdk = embeddedDartSdkIn(flutterRoot);
    if (!isDartSdk(dartSdk)) await _runFlutterOnce(flutterRoot);
    if (!isDartSdk(dartSdk)) {
      log.error(
        'The Flutter at $flutterRoot has no Dart SDK in bin/cache even after '
        '`flutter --version`. Run `flutter doctor` to see what is wrong with '
        'it, then run `serverpod setup` again.',
      );
      throw ExitException.error();
    }

    final result = await runDartInstall(
      'serverpod_cli',
      message: 'Installing the Serverpod CLI',
      dartExecutable: dartExecutableIn(dartSdk),
    );
    if (result.success) return;

    final details = result.errorOutput;
    log.error(
      'Failed to install the Serverpod CLI.'
      '${details.isEmpty ? '' : '\n$details'}',
    );
    throw ExitException.error();
  }

  /// Runs [action] behind a spinner labeled [message], exiting with the
  /// failure's message when it throws.
  Future<T> _step<T>(String message, Future<T> Function() action) async {
    late T value;
    String? failure;
    final ok = await log.progress(message, () async {
      try {
        value = await action();
        return true;
      } on FlutterInstallException catch (e) {
        failure = e.message;
        return false;
      }
    });
    if (!ok) {
      log.error(failure!);
      throw ExitException.error();
    }
    return value;
  }
}
