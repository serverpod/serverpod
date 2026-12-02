import 'dart:io';

import 'package:serverpod_cli/src/config/development_notifications_config.dart';
import 'package:serverpod_cli/src/create/create.dart'
    show ServerpodTemplateType;
import 'package:serverpod_cli/src/create/template_context.dart';
import 'package:serverpod_cli/src/create/template_renderer.dart';
import 'package:source_span/source_span.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

void main() {
  late Directory directory;
  late File pubspec;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('notification_config_');
    pubspec = File('${directory.path}/pubspec.yaml');
  });

  tearDown(() => directory.delete(recursive: true));

  test('Given an existing project without CLI settings, '
      'when its notification setting is loaded, '
      'then desktop notifications remain disabled.', () async {
    await pubspec.writeAsString('name: example_server\n');

    expect(loadDevelopmentNotificationsEnabled(pubspec), isFalse);
  });

  test('Given a project with other CLI settings but no notification opt-in, '
      'when its notification setting is loaded, '
      'then desktop notifications remain disabled.', () async {
    await pubspec.writeAsString('serverpod:\n  flutter_apps: {}\n');

    expect(loadDevelopmentNotificationsEnabled(pubspec), isFalse);
  });

  test('Given a project opted into development notifications, '
      'when its notification setting is loaded, '
      'then desktop notifications are enabled.', () async {
    await pubspec.writeAsString(
      'serverpod:\n  enable_development_notifications: true\n',
    );

    expect(loadDevelopmentNotificationsEnabled(pubspec), isTrue);
  });

  test('Given a project explicitly disabling development notifications, '
      'when its notification setting is loaded, '
      'then desktop notifications remain disabled.', () async {
    await pubspec.writeAsString(
      'serverpod:\n  enable_development_notifications: false\n',
    );

    expect(loadDevelopmentNotificationsEnabled(pubspec), isFalse);
  });

  test('Given a notification setting containing text instead of a boolean, '
      'when it is loaded, '
      'then the invalid opt-in is rejected.', () async {
    await pubspec.writeAsString(
      'serverpod:\n  enable_development_notifications: "true"\n',
    );

    expect(
      () => loadDevelopmentNotificationsEnabled(pubspec),
      throwsA(isA<SourceSpanFormatException>()),
    );
  });

  test('Given an opted-in project whose setting is later disabled, '
      'when the next child launch reloads its configuration, '
      'then notifications are disabled.', () async {
    await pubspec.writeAsString(
      'serverpod:\n  enable_development_notifications: true\n',
    );
    final initiallyEnabled = loadDevelopmentNotificationsEnabled(pubspec);

    await pubspec.writeAsString(
      'serverpod:\n  enable_development_notifications: false\n',
    );
    final enabledAfterRestart = loadDevelopmentNotificationsEnabled(pubspec);

    expect(initiallyEnabled, isTrue);
    expect(enabledAfterRestart, isFalse);
  });

  test('Given a new fullstack project, '
      'when the CLI configures its rendered server pubspec, '
      'then CLI notifications are enabled by default.', () async {
    await File(
      '../../templates/serverpod_templates/projectname_server/pubspec.yaml',
    ).copy(pubspec.path);

    await const TemplateRenderer().renderPaths(
      [pubspec.path],
      TemplateContext(template: ServerpodTemplateType.fullstack),
    );
    enableDevelopmentNotificationsForNewProject(pubspec);

    expect(loadDevelopmentNotificationsEnabled(pubspec), isTrue);
  });

  test('Given a new server project without Flutter, '
      'when the CLI configures its rendered server pubspec, '
      'then CLI notifications are enabled by default.', () async {
    await File(
      '../../templates/serverpod_templates/projectname_server/pubspec.yaml',
    ).copy(pubspec.path);

    await const TemplateRenderer().renderPaths(
      [pubspec.path],
      TemplateContext(template: ServerpodTemplateType.server),
    );
    enableDevelopmentNotificationsForNewProject(pubspec);

    expect(loadDevelopmentNotificationsEnabled(pubspec), isTrue);
  });

  test('Given a new project with scripts and companion apps, '
      'when the CLI enables desktop notifications, '
      'then the existing CLI settings are preserved.', () async {
    await pubspec.writeAsString('''
name: example_server
serverpod:
  scripts:
    build: dart run build.dart
  flutter_apps:
    example:
      path: ../example_flutter
''');

    enableDevelopmentNotificationsForNewProject(pubspec);
    final configured = loadYaml(await pubspec.readAsString());

    expect(configured, {
      'name': 'example_server',
      'serverpod': {
        'scripts': {'build': 'dart run build.dart'},
        'flutter_apps': {
          'example': {'path': '../example_flutter'},
        },
        'enable_development_notifications': true,
      },
    });
  });
}
