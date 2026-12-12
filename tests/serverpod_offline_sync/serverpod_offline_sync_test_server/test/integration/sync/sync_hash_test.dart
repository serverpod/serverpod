import 'package:serverpod_database/serverpod_database.dart' hide Protocol;
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart'
    hide Protocol;
import 'package:serverpod_offline_sync_test_client/serverpod_offline_sync_test_client.dart';
import 'package:test/test.dart';

void main() {
  final protocol = Protocol();

  final syncTables = [Address.t, Person.t, Unique.t];

  final addressDefinition = protocol.getTableDefinition(Address.t);
  final personDefinition = protocol.getTableDefinition(Person.t);
  final uniqueDefinition = protocol.getTableDefinition(Unique.t);
  final typesDefinition = protocol.getTableDefinition(Types.t);

  group('Given table definitions with different table and schema elements order,', () {
    final baseDefinitions = [
      addressDefinition,
      personDefinition,
      uniqueDefinition,
    ];

    final changedDefinitions = [
      for (final definition in baseDefinitions)
        definition.copyWith(
          columns: definition.columns.reversed.toList(),
          foreignKeys: definition.foreignKeys.reversed.toList(),
          indexes: definition.indexes.reversed.toList(),
        ),
    ];

    test(
      'when comparing the definition hashes, '
      'then their hash values are equal.',
      () {
        final baseHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: baseDefinitions,
        );

        final changedHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: changedDefinitions,
        );

        expect(changedHash, baseHash);
      },
    );
  });

  group('Given table definitions with different non-unique indexes,', () {
    final baseDefinitions = [
      typesDefinition,
    ];
    final changedDefinitions = [
      typesDefinition.copyWith(
        indexes: [
          typesDefinition.indexes.single.copyWith(
            elements: [
              typesDefinition.indexes.single.elements.single.copyWith(
                definition: 'aText',
              ),
            ],
          ),
        ],
      ),
    ];

    test(
      'when comparing the definition hashes, '
      'then their hash values are equal.',
      () {
        final baseHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: baseDefinitions,
        );

        final changedHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: changedDefinitions,
        );

        expect(changedHash, baseHash);
      },
    );
  });

  group('Given table definitions with different columns,', () {
    final baseDefinitions = [
      personDefinition,
    ];

    final changedDefinitions = [
      personDefinition.copyWith(
        columns: [
          ...personDefinition.columns,
          personDefinition.columns.last.copyWith(name: 'shadowColumn'),
        ],
      ),
    ];

    test(
      'when comparing the definition hashes, '
      'then their hash values are different.',
      () {
        final baseHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: baseDefinitions,
        );

        final changedHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: changedDefinitions,
        );

        expect(changedHash, isNot(baseHash));
      },
    );
  });

  group('Given table definitions with different foreign keys,', () {
    final baseDefinitions = [
      addressDefinition,
    ];
    final changedDefinitions = [
      addressDefinition.copyWith(
        foreignKeys: [
          for (final fk in addressDefinition.foreignKeys)
            // Only mutate the inhabitantId FK; the spaceId->offline_sync_spaces FK
            // must remain unchanged so it does not interfere with this test.
            if (fk.columns.contains('inhabitantId'))
              fk.copyWith(onDelete: ForeignKeyAction.cascade)
            else
              fk,
        ],
      ),
    ];

    test(
      'when comparing the definition hashes, '
      'then their hash values are different.',
      () {
        final baseHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: baseDefinitions,
        );

        final changedHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: changedDefinitions,
        );

        expect(changedHash, isNot(baseHash));
      },
    );
  });

  group('Given table definitions with different unique indexes,', () {
    final baseDefinitions = [
      addressDefinition,
    ];
    final foreignKeyUniqueIndex = addressDefinition.indexes.singleWhere(
      (index) => index.indexName == 'address__inhabitantId__unique_idx',
    );
    final changedDefinitions = [
      addressDefinition.copyWith(
        indexes: [
          foreignKeyUniqueIndex.copyWith(
            elements: [
              for (final element in foreignKeyUniqueIndex.elements)
                element.definition == 'inhabitantId'
                    ? element.copyWith(definition: 'street')
                    : element,
            ],
          ),
        ],
      ),
    ];

    test(
      'when comparing the definition hashes, '
      'then their hash values are different.',
      () {
        final baseHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: baseDefinitions,
        );

        final changedHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: changedDefinitions,
        );

        expect(changedHash, isNot(baseHash));
      },
    );
  });

  group('Given table definitions with different column storage types,', () {
    final baseDefinitions = [
      uniqueDefinition,
    ];
    final changedDefinitions = [
      uniqueDefinition.copyWith(
        columns: [
          for (final column in uniqueDefinition.columns)
            column.name == 'name'
                ? column.copyWith(columnType: ColumnType.uuid)
                : column,
        ],
      ),
    ];

    test(
      'when comparing the definition hashes, '
      'then their hash values are different.',
      () {
        final baseHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: baseDefinitions,
        );

        final changedHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: changedDefinitions,
        );

        expect(changedHash, isNot(baseHash));
      },
    );
  });

  group('Given table definitions with different column Dart types,', () {
    final baseDefinitions = [
      uniqueDefinition,
    ];
    final changedDefinitions = [
      uniqueDefinition.copyWith(
        columns: [
          for (final column in uniqueDefinition.columns)
            column.name == 'name' ? column.copyWith(dartType: 'String?') : column,
        ],
      ),
    ];

    test(
      'when comparing the definition hashes, '
      'then their hash values are different.',
      () {
        final baseHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: baseDefinitions,
        );

        final changedHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: changedDefinitions,
        );

        expect(changedHash, isNot(baseHash));
      },
    );
  });

  group('Given table definitions with different column nullability,', () {
    final baseDefinitions = [
      uniqueDefinition,
    ];
    final changedDefinitions = [
      uniqueDefinition.copyWith(
        columns: [
          for (final column in uniqueDefinition.columns)
            column.name == 'name' ? column.copyWith(isNullable: true) : column,
        ],
      ),
    ];

    test(
      'when comparing the definition hashes, '
      'then their hash values are different.',
      () {
        final baseHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: baseDefinitions,
        );

        final changedHash = OfflineSyncEngine.computeSyncTablesHash(
          syncTables,
          tableDefinitions: changedDefinitions,
        );

        expect(changedHash, isNot(baseHash));
      },
    );
  });

  test(
    'Given SetDefault relations referencing the same fallback UUID, '
    'when the UUID literals differ in case and quoting, '
    'then the schemas remain compatible.',
    () {
      const uuid = '550e8400-e29b-41d4-a716-446655440000';
      expect(_parentDefaultHash("'${uuid.toUpperCase()}'"), _parentDefaultHash(uuid));
    },
  );

  test(
    'Given a nullable SetDefault relation with a fixed fallback, '
    'when the fallback becomes null, '
    'then the schemas are incompatible.',
    () {
      expect(
        _parentDefaultHash(null),
        isNot(_parentDefaultHash('550e8400-e29b-41d4-a716-446655440000')),
      );
    },
  );

  test(
    'Given a relation that clears the parent on deletion, '
    'when its insertion default changes, '
    'then the schemas remain compatible.',
    () {
      expect(
        _parentDefaultHash(null, onDelete: ForeignKeyAction.setNull),
        _parentDefaultHash(
          '550e8400-e29b-41d4-a716-446655440000',
          onDelete: ForeignKeyAction.setNull,
        ),
      );
    },
  );
}

String _parentDefaultHash(
  String? parentDefault, {
  ForeignKeyAction onDelete = ForeignKeyAction.setDefault,
}) {
  final tables = Protocol().getTargetTableDefinitions();
  final child = tables.singleWhere((t) => t.name == UniqueSetDefaultChild.t.tableName);
  child.columns.singleWhere((c) => c.name == 'parentId').columnDefault = parentDefault;
  child.foreignKeys.singleWhere((fk) => fk.columns.contains('parentId')).onDelete =
      onDelete;
  return OfflineSyncEngine.computeSyncTablesHash(syncTables, tableDefinitions: tables);
}

extension on DatabaseSerializationManager {
  TableDefinition getTableDefinition(Table table) {
    return getTargetTableDefinitions()
        .firstWhere((def) => def.name == table.tableName)
        .copyWith();
  }
}
