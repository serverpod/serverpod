import 'dart:io';

import 'package:source_span/source_span.dart';
import 'package:yaml/yaml.dart';
import 'package:yaml_edit/yaml_edit.dart';

import '../util/yaml_util.dart';

/// Reads the CLI-only opt-in from the server pubspec. Absent means disabled.
/// Read at each child launch so restarting the server picks up changes.
bool loadDevelopmentNotificationsEnabled(File serverPubspecFile) {
  final pubspec = loadYamlMap(serverPubspecFile.readAsStringSync());
  final serverpod = pubspec.nodes['serverpod'];
  if (serverpod is! YamlMap) return false;
  final setting = serverpod.nodes['enable_development_notifications'];
  if (setting == null) return false;
  if (setting.value is! bool) {
    throw SourceSpanFormatException(
      'The "serverpod: enable_development_notifications" property must be a boolean.',
      setting.span,
    );
  }
  return setting.value as bool;
}

/// Enables desktop alerts when the CLI creates a new server project.
/// Existing projects and upgrades retain their explicitly configured behavior.
void enableDevelopmentNotificationsForNewProject(File serverPubspecFile) {
  final contents = serverPubspecFile.readAsStringSync();
  final editor = YamlEditor(contents);
  if (loadYamlMap(contents)['serverpod'] == null) {
    editor.update(['serverpod'], <String, Object?>{});
  }
  editor.update(['serverpod', 'enable_development_notifications'], true);
  serverPubspecFile.writeAsStringSync(editor.toString());
}
