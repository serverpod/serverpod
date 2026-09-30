@Tags(['upgrade'])
@Timeout(Duration(minutes: 20))
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:serverpod_cli/src/generated/version.dart';
import 'package:serverpod_cli_e2e_test/src/run_serverpod.dart';
import 'package:test/test.dart';

/// The newest stable serverpod_cli on pub.dev.
Future<String> _latestPublishedVersion() async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(
      Uri.https('pub.dev', '/api/packages/serverpod_cli'),
    );
    final response = await request.close();
    final body =
        jsonDecode(await response.transform(utf8.decoder).join())
            as Map<String, dynamic>;
    return (body['latest'] as Map<String, dynamic>)['version'] as String;
  } finally {
    client.close();
  }
}

/// Copies [source] into [destination], recursively.
void _copyDirectory(Directory source, String destination) {
  for (final entity in source.listSync(recursive: true)) {
    final target = p.join(
      destination,
      p.relative(entity.path, from: source.path),
    );
    if (entity is Directory) {
      Directory(target).createSync(recursive: true);
    } else if (entity is File) {
      Directory(p.dirname(target)).createSync(recursive: true);
      entity.copySync(target);
    }
  }
}

/// Lays out the CLI built from this checkout the way `dart install` installs
/// a hosted package, under [dartDataHome], and returns the executable
/// `dart install` puts on PATH.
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
  _copyDirectory(Directory(p.dirname(p.dirname(builtExecutable))), bundle);

  final executable = p.join(
    bundle,
    'bin',
    Platform.isWindows ? 'serverpod.exe' : 'serverpod',
  );
  File(
    p.join(bundle, 'bin', p.basename(builtExecutable)),
  ).renameSync(executable);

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
        addTearDown(() => sandbox.delete(recursive: true));
        final dartDataHome = p.join(sandbox.resolveSymbolicLinksSync(), 'data');

        final serverpod = await _installBuiltCli(dartDataHome);
        target = await _latestPublishedVersion();

        final environment = {
          'DART_DATA_HOME': dartDataHome,
          'PATH': [
            p.dirname(serverpod),
            Platform.environment['PATH'] ?? '',
          ].join(Platform.isWindows ? ';' : ':'),
        };

        Future<ProcessResult> run(List<String> args) => Process.run(
          serverpod,
          [...args, '--verbose', '--no-analytics'],
          environment: environment,
          runInShell: Platform.isWindows,
        );

        // --force, for when this checkout is the newest published version.
        upgrade = await run(['upgrade', '--version', target, '--force']);
        version = await run(['--version']);
      });

      test('then the upgrade succeeds', () {
        expect(
          upgrade.exitCode,
          0,
          reason: '${upgrade.stdout}\n${upgrade.stderr}',
        );
      });

      test('then serverpod reports the installed version', () {
        expect(
          version.stdout,
          contains('Serverpod version: $target'),
          reason: '${version.stdout}\n${version.stderr}',
        );
      });
    },
  );
}
