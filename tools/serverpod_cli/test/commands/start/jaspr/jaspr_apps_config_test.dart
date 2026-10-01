import 'dart:io';

import 'package:cli_tools/cli_tools.dart';
import 'package:path/path.dart' as p;
import 'package:serverpod_cli/src/commands/start/jaspr/jaspr_apps.dart';
import 'package:serverpod_cli/src/util/serverpod_cli_logger.dart';
import 'package:test/test.dart';

class _ErrorLogger extends VoidLogger {
  final List<String> errors = [];

  @override
  void error(
    String message, {
    bool newParagraph = false,
    StackTrace? stackTrace,
    LogType? type,
  }) {
    errors.add(message);
  }
}

void main() {
  late Directory root;
  late _ErrorLogger logger;

  setUp(() async {
    logger = _ErrorLogger();
    initializeLoggerWith(logger);
    root = await Directory.systemTemp.createTemp('jaspr_apps_config_');
  });

  tearDown(() async {
    await closeLogger();
    await root.delete(recursive: true);
  });

  test(
    'Given a server pubspec declaring a Jaspr app whose path has no package, '
    'when the apps are loaded, '
    'then that app is left out and the others are kept.',
    () async {
      final serverDir = p.join(root.path, 'demo_server');
      final webDir = p.join(root.path, 'demo_web');
      await Directory(serverDir).create(recursive: true);
      await Directory(webDir).create(recursive: true);
      await File(p.join(webDir, 'pubspec.yaml'))
          .writeAsString('name: demo_web\n');
      await File(p.join(serverDir, 'pubspec.yaml')).writeAsString('''
name: demo_server
serverpod:
  jaspr_apps:
    website:
      path: ../demo_web
    admin:
      path: ../demo_admin
''');

      final apps = loadJasprApps(
        serverDir: serverDir,
        serverpodToolDir: p.join(serverDir, '.dart_tool', 'serverpod'),
      );

      expect(apps.map((app) => app.id), ['website']);
      expect(apps.single.packageName, 'demo_web');
    },
  );

  group('Given a Jaspr app package,', () {
    late String serverDir;

    setUp(() async {
      serverDir = p.join(root.path, 'demo_server');
      final webDir = p.join(root.path, 'demo_web');
      await Directory(serverDir).create(recursive: true);
      await Directory(webDir).create(recursive: true);
      await File(p.join(webDir, 'pubspec.yaml'))
          .writeAsString('name: demo_web\n');
    });

    Future<List<JasprAppConfig>> loadWith(String entries) async {
      await File(p.join(serverDir, 'pubspec.yaml')).writeAsString('''
name: demo_server
serverpod:
  jaspr_apps:
$entries
''');
      return loadJasprApps(
        serverDir: serverDir,
        serverpodToolDir: p.join(serverDir, '.dart_tool', 'serverpod'),
      );
    }

    test('when the server declares it under an id that is not a string, '
        'then the app is left out with an error.', () async {
      final apps = await loadWith('''
    2024:
      path: ../demo_web
''');

      expect(apps, isEmpty);
      expect(logger.errors.single, contains('"2024"'));
    });

    test('when the server declares it without a path, '
        'then the app is left out with an error.', () async {
      final apps = await loadWith('''
    website: {}
''');

      expect(apps, isEmpty);
      expect(logger.errors.single, contains('needs a string id and a path'));
    });

    test('when its pubspec has no name, '
        'then the app is left out with an error.', () async {
      await File(p.join(root.path, 'demo_web', 'pubspec.yaml'))
          .writeAsString('environment:\n  sdk: ^3.0.0\n');

      final apps = await loadWith('''
    website:
      path: ../demo_web
''');

      expect(apps, isEmpty);
      expect(logger.errors.single, contains('has no name'));
    });
  });
}
