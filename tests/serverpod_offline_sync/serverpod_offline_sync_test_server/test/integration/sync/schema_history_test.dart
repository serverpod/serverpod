import 'dart:io';

import 'package:serverpod_database/serverpod_database.dart'
    show FileSystemMigrationArtifactStore, TableDefinition;
import 'package:serverpod_offline_sync/src/sync/schema_history.dart';
import 'package:test/test.dart';

import '../test_tools/older_version.dart';

void main() {
  final current = OlderVersion(const {});
  final older = OlderVersion({'shared_child.flavor'});

  /// The current definitions with another default for `shared_child.flavor`.
  List<TableDefinition> withDefault(String? value) => [
    for (final table in current.syncDefinitions)
      table.copyWith(
        columns: [
          for (final column in table.columns)
            if ((table.name, column.name) == ('shared_child', 'flavor'))
              column.copyWith(columnDefault: value)
            else
              column,
        ],
      ),
  ];

  OfflineSyncSchemaHistory history(
    Stream<List<TableDefinition>> olderDefinitions, {
    String? currentHash,
    List<TableDefinition>? currentTables,
  }) => OfflineSyncSchemaHistory(
    currentHash: currentHash ?? current.schema.hash,
    currentTables: currentTables ?? current.syncDefinitions,
    notSynced: const {'unique_no_release'},
    olderDefinitions: () => olderDefinitions,
  );

  group('Given the migrations of the test server,', () {
    test('when reading the definitions of the last one, '
        'then they have the hash that the server announces.', () async {
      final store = FileSystemMigrationArtifactStore(
        projectDirectory: Directory.current,
      );
      final last = (await store.listVersions()).last;
      final definition = await store.readDatabaseDefinition(last);

      final schemas = history(
        Stream.value(definition!.tables),
        currentHash: 'a later version',
      );

      expect(
        (await schemas.find(current.schema.hash))?.hash,
        current.schema.hash,
      );
    });
  });

  group('Given a history,', () {
    test('when finding the current version, '
        'then no older definition is read.', () async {
      final schemas = history(Stream.error(StateError('read')));

      expect(
        (await schemas.findSyncable(current.schema.hash))?.hash,
        current.schema.hash,
      );
    });

    test('when the default of a field changed after it was added, '
        'then the field has its first default when added.', () async {
      final schemas = history(
        Stream.fromIterable([
          withDefault("'salted'"),
          older.getTargetTableDefinitions(),
        ]),
      );
      final held = await schemas.findSyncable(older.schema.hash);

      expect(
        schemas.columnWhenAdded(held!, 'shared_child', 'flavor')?.columnDefault,
        "'salted'",
      );
    });

    test('when a required field lost its default after it was added, '
        'then apps from before the field can not sync.', () async {
      final schemas = history(
        Stream.fromIterable([
          current.getTargetTableDefinitions(),
          older.getTargetTableDefinitions(),
        ]),
        currentTables: withDefault(null),
      );

      expect(await schemas.findSyncable(older.schema.hash), isNull);
      expect((await schemas.find(older.schema.hash))?.hash, older.schema.hash);
    });

    test('when a class was renamed without changing the hash, '
        'then apps with that hash can not sync.', () async {
      final renamed = older.getTargetTableDefinitions();
      final schemas = history(
        Stream.fromIterable([
          renamed,
          [
            for (final table in renamed)
              if (table.name == 'person')
                table.copyWith(dartName: 'OriginalPerson')
              else
                table,
          ],
        ]),
      );

      expect(await schemas.findSyncable(older.schema.hash), isNull);
    });

    test('when a table was removed and added again with the same schema, '
        'then apps with that schema can not sync.', () async {
      final definitions = older.getTargetTableDefinitions();
      final schemas = history(
        Stream.fromIterable([
          definitions,
          [
            for (final table in definitions)
              if (table.name != 'unique_nullable') table,
          ],
          definitions,
        ]),
      );

      expect(await schemas.findSyncable(older.schema.hash), isNull);
    });

    test('when an older definition can not be read, '
        'then apps from before it can not sync.', () async {
      final schemas = history(Stream.error(const FormatException('broken')));

      expect(await schemas.findSyncable(older.schema.hash), isNull);
    });
  });
}
