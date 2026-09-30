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

/// Creates `<root>/bundle/bin/serverpod[.exe]` holding [content], laid out
/// like an app bundle `dart install` writes.
String _createBundledExecutable(
  final Directory root, {
  final String content = 'old',
}) {
  final path = p.join(
    root.path,
    'bundle',
    'bin',
    Platform.isWindows ? 'serverpod.exe' : 'serverpod',
  );
  File(path)
    ..createSync(recursive: true)
    ..writeAsStringSync(content);
  return path;
}

void main() {
  test(
    'Given an executable in an app bundle, '
    'when retiring it, '
    'then it is moved into the retired directory',
    () {
      final root = _createTempDirectory();
      final executable = _createBundledExecutable(root);
      final retiredDirectory = p.join(root.path, 'retired');

      final retired = RetiredExecutable.retire(
        executable,
        directory: retiredDirectory,
      );

      expect(retired, isNotNull);
      expect(File(executable).existsSync(), isFalse);
      expect(p.isWithin(retiredDirectory, retired!.retiredPath), isTrue);
      expect(File(retired.retiredPath).readAsStringSync(), 'old');
    },
  );

  test(
    'Given no executable at the path, '
    'when retiring it, '
    'then nothing is retired',
    () {
      final root = _createTempDirectory();

      final retired = RetiredExecutable.retire(
        p.join(root.path, 'bundle', 'bin', 'serverpod'),
        directory: p.join(root.path, 'retired'),
      );

      expect(retired, isNull);
    },
  );

  test(
    'Given a retired executable whose app bundle is untouched, '
    'when restoring it, '
    'then it is moved back where it was',
    () {
      final root = _createTempDirectory();
      final executable = _createBundledExecutable(root);
      final retired = RetiredExecutable.retire(
        executable,
        directory: p.join(root.path, 'retired'),
      )!;

      final restored = retired.restore();

      expect(restored, isTrue);
      expect(File(executable).readAsStringSync(), 'old');
      expect(File(retired.retiredPath).existsSync(), isFalse);
    },
  );

  test(
    'Given a retired executable whose app bundle was deleted, '
    'when restoring it, '
    'then it stays retired',
    () {
      final root = _createTempDirectory();
      final executable = _createBundledExecutable(root);
      final retired = RetiredExecutable.retire(
        executable,
        directory: p.join(root.path, 'retired'),
      )!;
      Directory(p.join(root.path, 'bundle')).deleteSync(recursive: true);

      final restored = retired.restore();

      expect(restored, isFalse);
      expect(File(executable).existsSync(), isFalse);
      expect(File(retired.retiredPath).existsSync(), isTrue);
    },
  );

  test(
    'Given a retired executable replaced by a newly installed one, '
    'when restoring it, '
    'then the new executable is kept',
    () {
      final root = _createTempDirectory();
      final executable = _createBundledExecutable(root);
      final retired = RetiredExecutable.retire(
        executable,
        directory: p.join(root.path, 'retired'),
      )!;
      _createBundledExecutable(root, content: 'new');

      final restored = retired.restore();

      expect(restored, isFalse);
      expect(File(executable).readAsStringSync(), 'new');
    },
  );

  test(
    'Given executables retired by earlier upgrades, '
    'when deleting retired executables, '
    'then the retired directory is emptied',
    () {
      final root = _createTempDirectory();
      final retiredDirectory = p.join(root.path, 'retired');
      for (final name in ['serverpod.exe.100.old', 'serverpod.exe.200.old']) {
        File(p.join(retiredDirectory, name))
          ..createSync(recursive: true)
          ..writeAsStringSync('old');
      }

      deleteRetiredExecutables(directory: retiredDirectory);

      expect(Directory(retiredDirectory).listSync(), isEmpty);
    },
  );

  test(
    'Given no retired directory, '
    'when deleting retired executables, '
    'then nothing is created',
    () {
      final root = _createTempDirectory();
      final retiredDirectory = p.join(root.path, 'retired');

      deleteRetiredExecutables(directory: retiredDirectory);

      expect(Directory(retiredDirectory).existsSync(), isFalse);
    },
  );

  group('Given a compiled executable running from an app bundle,', () {
    late String probe;

    setUpAll(() async {
      final directory = Directory.systemTemp.createTempSync('retire_probe');
      addTearDown(() => directory.deleteWithRetry(recursive: true));
      probe = p.join(
        directory.path,
        Platform.isWindows ? 'probe.exe' : 'probe',
      );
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
      'then the deletion succeeds',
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
          p.join(root.path, 'retired'),
        ]);

        expect(
          result.exitCode,
          0,
          reason: '${result.stdout}${result.stderr}',
        );
        expect(Directory(p.join(root.path, 'bundle')).existsSync(), isFalse);
      },
    );
  });
}
