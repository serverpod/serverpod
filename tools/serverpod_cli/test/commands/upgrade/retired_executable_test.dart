import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:serverpod_cli/src/commands/upgrade/retired_executable.dart';
import 'package:test/test.dart';

import '../../test_util/file_system_entity_helpers.dart';

Directory _createTempDirectory() {
  final directory = Directory.systemTemp.createTempSync('serverpod_retired');
  addTearDown(() => directory.deleteWithRetry(recursive: true));
  return directory;
}

/// An environment whose Dart data home is `<root>/data`.
Map<String, String> _dataHomeIn(Directory root) => {
  'DART_DATA_HOME': p.join(root.path, 'data'),
};

/// Creates `<root>/bundle/bin/serverpod[.exe]` holding `old`, laid out like
/// an app bundle `dart install` writes.
String _createBundledExecutable(Directory root) {
  final path = p.join(
    root.path,
    'bundle',
    'bin',
    Platform.isWindows ? 'serverpod.exe' : 'serverpod',
  );
  File(path)
    ..createSync(recursive: true)
    ..writeAsStringSync('old');
  return path;
}

void main() {
  test(
    'Given an executable in an app bundle, '
    'when retiring it, '
    'then it is moved into the retired directory and a copy takes its place.',
    () {
      final root = _createTempDirectory();
      final executable = _createBundledExecutable(root);
      final environment = _dataHomeIn(root);
      final retiredDirectory = retiredExecutablesDirectory(environment);

      final retiredPath = retireExecutable(
        executable,
        environment: environment,
      );

      expect(p.isWithin(retiredDirectory, retiredPath), isTrue);
      expect(File(retiredPath).readAsStringSync(), 'old');
      expect(File(executable).readAsStringSync(), 'old');
    },
  );

  test(
    'Given an executable retired earlier under the same PID, '
    'when retiring it again, '
    'then the earlier one is kept.',
    () {
      final root = _createTempDirectory();
      final executable = _createBundledExecutable(root);
      final environment = _dataHomeIn(root);
      final retiredDirectory = retiredExecutablesDirectory(environment);
      final earlier = retireExecutable(
        executable,
        environment: environment,
      );

      retireExecutable(executable, environment: environment);

      expect(Directory(retiredDirectory).listSync(), hasLength(2));
      expect(File(earlier).existsSync(), isTrue);
    },
  );

  test(
    'Given no executable at the path, '
    'when retiring it, '
    'then it throws and nothing is retired.',
    () {
      final root = _createTempDirectory();
      final environment = _dataHomeIn(root);
      final retiredDirectory = retiredExecutablesDirectory(environment);

      expect(
        () => retireExecutable(
          p.join(root.path, 'bundle', 'bin', 'serverpod'),
          environment: environment,
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(Directory(retiredDirectory).listSync(), isEmpty);
    },
  );

  test(
    'Given executables retired by earlier upgrades, '
    'when deleting retired executables, '
    'then the retired directory is emptied.',
    () {
      final root = _createTempDirectory();
      final environment = _dataHomeIn(root);
      final retiredDirectory = retiredExecutablesDirectory(environment);
      for (final name in ['serverpod.exe.100.old', 'serverpod.exe.200.old']) {
        File(p.join(retiredDirectory, name))
          ..createSync(recursive: true)
          ..writeAsStringSync('old');
      }

      deleteRetiredExecutables(environment: environment);

      expect(Directory(retiredDirectory).listSync(), isEmpty);
    },
  );

  test(
    'Given no retired directory, '
    'when deleting retired executables, '
    'then nothing is created.',
    () {
      final root = _createTempDirectory();
      final environment = _dataHomeIn(root);
      final retiredDirectory = retiredExecutablesDirectory(environment);

      deleteRetiredExecutables(environment: environment);

      expect(Directory(retiredDirectory).existsSync(), isFalse);
    },
  );

  test(
    'Given no Dart data home in the environment, '
    'when deleting retired executables, '
    'then it returns normally.',
    () {
      expect(() => deleteRetiredExecutables(environment: {}), returnsNormally);
    },
  );

  group(
    'Given a compiled executable running from an app bundle,',
    // Only Windows refuses to delete a running executable.
    testOn: 'windows',
    () {
      late String probe;

      setUpAll(() async {
        final directory = Directory.systemTemp.createTempSync('retire_probe');
        addTearDown(() => directory.deleteWithRetry(recursive: true));
        probe = p.join(directory.path, 'probe.exe');
        final result = await Process.run(Platform.resolvedExecutable, [
          'compile',
          'exe',
          p.join(
            'test',
            'commands',
            'upgrade',
            'fixtures',
            'retire_running_executable_probe.dart',
          ),
          '-o',
          probe,
        ]);
        expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      });

      test(
        'when it retires itself and its app bundle is deleted, '
        'then the deletion succeeds.',
        () async {
          final root = _createTempDirectory();
          final executable = p.join(
            root.path,
            'bundle',
            'bin',
            p.basename(probe),
          );
          Directory(p.dirname(executable)).createSync(recursive: true);
          File(probe).copySync(executable);

          final result = await Process.run(executable, [
            p.join(root.path, 'data'),
          ]);

          expect(
            result.exitCode,
            0,
            reason: '${result.stdout}${result.stderr}',
          );
          expect(Directory(p.join(root.path, 'bundle')).existsSync(), isFalse);
        },
      );
    },
  );
}
