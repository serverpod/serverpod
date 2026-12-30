import 'dart:io';

import 'package:serverpod_cli/analyzer.dart';
import 'package:serverpod_cli/src/analyzer/models/stateful_analyzer.dart';
import 'package:serverpod_cli/src/database/create_definition.dart';
import 'package:serverpod_cli/src/generator/code_generation_collector.dart';
import 'package:serverpod_database/serverpod_database.dart'
    show MigrationVersionArtifacts;
import 'package:serverpod_service_client/serverpod_service_client.dart';
import 'package:test/test.dart';

import '../test_util/builders/generator_config_builder.dart';
import '../test_util/builders/model_source_builder.dart';
import '../test_util/builders/module_config_builder.dart';
import '../test_util/file_system_entity_helpers.dart';

const _projectName = 'example_project';

void main() {
  late Directory serverDirectory;
  late MigrationGenerator generator;

  setUp(() async {
    serverDirectory = await Directory.systemTemp.createTemp('sync_changes_');
    generator = MigrationGenerator(
      directory: serverDirectory,
      projectName: _projectName,
    );
  });

  tearDown(() => serverDirectory.deleteWithRetry(recursive: true));

  Future<List<String>?> breakingChanges({
    required List<SerializableModelDefinition> previous,
    required List<SerializableModelDefinition> next,
  }) async {
    await generator.persistMigration(_migration('1', previous));
    return generator.findBreakingChangesInSync(_migration('2', next), next);
  }

  test(
    'Given a synced table, '
    'when a migration adds a nullable field, '
    'then nothing stops installed apps.',
    () async {
      expect(
        await breakingChanges(
          previous: _models(fields: ['name: String']),
          next: _models(fields: ['name: String', 'note: String?']),
        ),
        isEmpty,
      );
    },
  );

  test(
    'Given a synced table, '
    'when a migration adds a table with the default relation to it, '
    'then the relation is named.',
    () async {
      expect(
        await breakingChanges(
          previous: _models(fields: ['name: String']),
          next: _models(
            fields: ['name: String'],
            childFields: ['parent: Example?, relation(optional)'],
          ),
        ),
        [
          'The relation of "child.parentId" to "example" uses '
              'onDelete=NoAction. Older apps can only keep syncing with '
              'onDelete=Cascade or onDelete=SetNull.',
        ],
      );
    },
  );

  test(
    'Given a synced table, '
    'when a migration adds an index that is not unique, '
    'then there is nothing to report.',
    () async {
      expect(
        await breakingChanges(
          previous: _models(fields: ['name: String']),
          next: _models(
            fields: ['name: String'],
            indexes: ['example_name_idx:', '  fields: name'],
          ),
        ),
        isNull,
      );
    },
  );

  test(
    'Given a synced table, '
    'when a migration stops syncing it, '
    'then the table is named.',
    () async {
      expect(
        await breakingChanges(
          previous: _models(fields: ['name: String']),
          next: _models(database: 'all', fields: ['name: String']),
        ),
        ['The table "example" is removed from sync.'],
      );
    },
  );

  test(
    'Given a table that is not synced, '
    'when a migration removes a field, '
    'then there is nothing to report.',
    () async {
      expect(
        await breakingChanges(
          previous: _models(
            database: 'server',
            fields: ['name: String', 'note: String?'],
          ),
          next: _models(database: 'server', fields: ['name: String']),
        ),
        isNull,
      );
    },
  );
}

MigrationVersionArtifacts _migration(
  String version,
  List<SerializableModelDefinition> models,
) {
  var definition = createDatabaseDefinitionFromModels(models, _projectName, []);
  return MigrationVersionArtifacts(
    version: version,
    definitionSql: '',
    migrationSql: '',
    definition: definition,
    projectDefinition: definition,
    migration: DatabaseMigration(
      actions: [],
      warnings: [],
      migrationApiVersion: definition.migrationApiVersion,
    ),
  );
}

/// An `example` table with [fields], and a `child` one if it has fields.
List<SerializableModelDefinition> _models({
  required List<String> fields,
  String database = 'sync',
  List<String> indexes = const [],
  List<String> childFields = const [],
}) {
  String model(String name, String table, List<String> fields) =>
      '''
class: $name
table: $table
database: $database
fields:
  ${fields.join('\n  ')}
''';

  var collector = CodeGenerationCollector();
  var models = StatefulAnalyzer(
    GeneratorConfigBuilder().withModules([
      ModuleConfigBuilder('serverpod_offline_sync').build(),
    ]).build(),
    [
      ModelSourceBuilder().withOfflineSyncSpaceModel().build(),
      ModelSourceBuilder()
          .withFileName('example')
          .withYaml(
            [
              model('Example', 'example', fields),
              if (indexes.isNotEmpty) 'indexes:\n  ${indexes.join('\n  ')}',
            ].join(),
          )
          .build(),
      if (childFields.isNotEmpty)
        ModelSourceBuilder()
            .withFileName('child')
            .withYaml(model('Child', 'child', childFields))
            .build(),
    ],
    (_, errors) => collector.addErrors(errors.errors),
  ).validateAll();
  expect(collector.errors, isEmpty);
  return models;
}
