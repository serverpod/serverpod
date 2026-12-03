import 'dart:io';

import 'package:serverpod_cli/src/config/development_notifications_config.dart';
import 'package:serverpod_cli/src/create/create.dart'
    show ServerpodTemplateType;
import 'package:serverpod_cli/src/create/template_context.dart';
import 'package:serverpod_cli/src/create/template_renderer.dart';
import 'package:serverpod_cli/src/util/serverpod_cli_logger.dart';
import 'package:serverpod_logging_cli/serverpod_logging_cli.dart';
import 'package:serverpod_shared/log_io.dart' show LogLevel, TestLogWriter;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

void main() {
  late Directory directory;
  late File pubspec;
  late TestLogWriter writer;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('notification_config_');
    pubspec = File('${directory.path}/pubspec.yaml');
    writer = TestLogWriter();
    initializeLoggerWith(ServerpodCliLogger(writer));
  });

  tearDown(() async {
    await closeLogger();
    await directory.delete(recursive: true);
  });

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
      'then notifications are disabled with a warning.', () async {
    await pubspec.writeAsString(
      'serverpod:\n  enable_development_notifications: "true"\n',
    );

    final enabled = loadDevelopmentNotificationsEnabled(pubspec);
    await log.flush();

    expect(enabled, isFalse);
    expect(writer.entries, hasLength(1));
    expect(writer.entries.single.level, LogLevel.warning);
    expect(
      writer.entries.single.message,
      'The "serverpod: enable_development_notifications" property must be a boolean. '
      'Development notifications are disabled.',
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
      'when its server pubspec template is rendered, '
      'then CLI notifications are enabled by default.', () async {
    await File(
      '../../templates/serverpod_templates/projectname_server/pubspec.yaml',
    ).copy(pubspec.path);

    await const TemplateRenderer().renderPaths(
      [pubspec.path],
      TemplateContext(template: ServerpodTemplateType.fullstack),
    );
    final settings =
        (loadYaml(await pubspec.readAsString()) as YamlMap)['serverpod']
            as YamlMap;

    expect(loadDevelopmentNotificationsEnabled(pubspec), isTrue);
    expect(settings['scripts'], contains('flutter_build'));
    expect(settings['flutter_apps'], contains('projectname'));
  });

  test('Given a new server project without Flutter, '
      'when its server pubspec template is rendered, '
      'then CLI notifications are enabled by default.', () async {
    await File(
      '../../templates/serverpod_templates/projectname_server/pubspec.yaml',
    ).copy(pubspec.path);

    await const TemplateRenderer().renderPaths(
      [pubspec.path],
      TemplateContext(template: ServerpodTemplateType.server),
    );
    final settings =
        (loadYaml(await pubspec.readAsString()) as YamlMap)['serverpod']
            as YamlMap;

    expect(loadDevelopmentNotificationsEnabled(pubspec), isTrue);
    expect(settings, {'enable_development_notifications': true});
  });
}
