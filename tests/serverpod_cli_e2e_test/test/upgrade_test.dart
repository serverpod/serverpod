@Tags(['upgrade'])
@Timeout(Duration(minutes: 20))
library;

import 'dart:io';

import 'package:collection/collection.dart';
import 'package:path/path.dart' as p;
import 'package:serverpod_cli/src/commands/upgrade/published_versions.dart';
import 'package:serverpod_cli/src/generated/version.dart';
import 'package:serverpod_cli/src/util/copy_directory.dart';
import 'package:serverpod_cli_e2e_test/src/run_serverpod.dart';
import 'package:serverpod_shared/serverpod_shared.dart' show FileEx;
import 'package:test/test.dart';

/// The newest stable serverpod_cli on pub.dev.
Future<String> _latestPublishedVersion() async {
  final published = await fetchPublishedVersions('serverpod_cli');
  if (published == null) fail('Could not reach pub.dev.');
  return published.where((v) => !v.isPreRelease).max.toString();
}

/// Lays out the CLI built from this checkout the way `dart install` of Dart
/// 3.13 installs a hosted package, under [dartDataHome], and returns the
/// executable `dart install` puts on PATH.
///
/// On Windows the executable is named `serverpod.exe`, as `dart install` names
/// it, since cmd.exe resumes the rewritten `serverpod.bat` at its old byte
/// offset. Elsewhere it keeps its built name, which its launcher uses to find
/// its AOT snapshot in `lib/`.
Future<String> _installBuiltCli(String dartDataHome) async {
  final builtExecutable = await compiledServerpodCliExe;
  final installRoot = p.join(dartDataHome, 'install');

  final bundle = p.join(
    installRoot,
    'app-bundles',
    'serverpod_cli',
    'hosted',
    templateVersion,
    'bundle',
  );
  copyDirectory(
    Directory(p.dirname(p.dirname(builtExecutable))),
    Directory(bundle),
  );

  final builtName = p.basename(builtExecutable);
  final executable = p.join(
    bundle,
    'bin',
    Platform.isWindows ? 'serverpod.exe' : builtName,
  );
  if (Platform.isWindows) {
    File(p.join(bundle, 'bin', builtName)).renameSync(executable);
  }

  final bin = Directory(p.join(installRoot, 'bin'))..createSync();
  if (Platform.isWindows) {
    final entry = p.join(bin.path, 'serverpod.bat');
    File(entry).writeAsStringSync(
      '@ECHO OFF\n'
      'REM target_file_path_marker\n'
      '"$executable" %*\n'
      'EXIT /B %ERRORLEVEL%\n',
    );
    return entry;
  }

  final entry = p.join(bin.path, 'serverpod');
  Link(entry).createSync(executable);
  return entry;
}

void main() {
  group(
    'Given a Serverpod CLI installed by dart install, '
    'when it upgrades itself and serverpod is run again,',
    () {
      late String target;
      late ProcessResult upgrade;
      late ProcessResult version;

      setUpAll(() async {
        final sandbox = Directory.systemTemp.createTempSync('serverpod_up');
        addTearDown(() => sandbox.deleteBestEffort(recursive: true));
        final dartDataHome = p.join(sandbox.resolveSymbolicLinksSync(), 'data');

        final serverpod = await _installBuiltCli(dartDataHome);
        target = await _latestPublishedVersion();

        Future<ProcessResult> run(List<String> args) => Process.run(
          serverpod,
          [...args, '--verbose', '--no-analytics'],
          environment: {'DART_DATA_HOME': dartDataHome},
          runInShell: Platform.isWindows,
        );

        // --force, for when this checkout is the newest published version.
        upgrade = await run(['upgrade', '--version', target, '--force']);
        version = await run(['--version']);
      });

      test('then the upgrade succeeds.', () {
        expect(
          upgrade.exitCode,
          0,
          reason: '${upgrade.stdout}\n${upgrade.stderr}',
        );
      });

      test('then serverpod reports the installed version.', () {
        expect(
          version.stdout,
          contains('Serverpod version: $target'),
          reason: '${version.stdout}\n${version.stderr}',
        );
      });
    },
  );
}
