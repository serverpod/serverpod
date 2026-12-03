import 'dart:io';

import 'package:source_span/source_span.dart';
import 'package:yaml/yaml.dart';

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
