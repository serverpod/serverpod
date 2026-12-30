import 'package:serverpod_database/serverpod_database.dart';
import 'package:test/test.dart';

void main() {
  final person = _table('person', columns: [_column('name')]);

  List<String> changes(
    List<TableDefinition> older,
    List<TableDefinition> newer,
  ) => findBreakingSyncChanges(older: older, newer: newer);

  group('Given a synced table,', () {
    for (final (addition, table) in [
      (
        'a nullable field',
        _table('person', columns: [_column('name'), _column('note', null)]),
      ),
      (
        'a required field with a default',
        _table(
          'person',
          columns: [_column('name'), _column('flavor', "'plain'", false)],
        ),
      ),
      (
        'a nullable field with its own unique index',
        _table(
          'person',
          columns: [_column('name'), _column('note', null)],
          unique: [
            ['spaceId', 'note'],
          ],
        ),
      ),
      (
        'a nullable field with a SetNull relation',
        _table(
          'person',
          columns: [_column('name'), _column('friendId', null)],
          relations: [
            _relation('friendId', 'person', ForeignKeyAction.setNull),
          ],
        ),
      ),
      (
        'an index that is not unique',
        _table('person', columns: [_column('name')], indexed: ['name']),
      ),
    ]) {
      test('when $addition is added, then nothing breaks.', () {
        expect(changes([person], [table]), isEmpty);
      });
    }

    for (final (change, table, message) in [
      (
        'a required field without a default is added',
        _table(
          'person',
          columns: [_column('name'), _column('note', null, false)],
        ),
        'The new field "person.note" is required and has no default.',
      ),
      (
        'a field with a NoAction relation is added',
        _table(
          'person',
          columns: [_column('name'), _column('friendId', null)],
          relations: [_relation('friendId', 'person', null)],
        ),
        'The new relation of "person.friendId" uses onDelete=NoAction. '
            'Older apps can only keep syncing with onDelete=SetNull.',
      ),
      (
        'a field with a relation and a default is added',
        _table(
          'person',
          columns: [_column('name'), _column('friendId', "'id'")],
          relations: [
            _relation('friendId', 'person', ForeignKeyAction.setNull),
          ],
        ),
        'The new relation of "person.friendId" has a default parent.',
      ),
      (
        'a unique index is added to an existing field',
        _table(
          'person',
          columns: [_column('name')],
          unique: [
            ['spaceId', 'name'],
          ],
        ),
        'The new unique index "person__spaceId_name" includes a field that '
            'already exists, is required, or has a default.',
      ),
      (
        'a unique index is added to a new and an existing field',
        _table(
          'person',
          columns: [_column('name'), _column('note', null)],
          unique: [
            ['spaceId', 'name', 'note'],
          ],
        ),
        'The new unique index "person__spaceId_name_note" includes a field '
            'that already exists, is required, or has a default.',
      ),
      (
        'a field is removed',
        _table('person', columns: []),
        'The field "person.name" is removed.',
      ),
      (
        'a field changes its type',
        _table(
          'person',
          columns: [_column('name').copyWith(columnType: ColumnType.bigint)],
        ),
        'The type of "person.name" changes.',
      ),
      (
        'a vector changes its size',
        _table(
          'person',
          columns: [_column('name').copyWith(vectorDimension: 3)],
        ),
        'The type of "person.name" changes.',
      ),
      (
        'a field keeps its column under another name',
        _table(
          'person',
          columns: [
            _column('name').copyWith(fieldName: 'fullName'),
          ],
        ),
        'The field of the column "person.name" is renamed.',
      ),
      (
        'the class is renamed',
        _table(
          'person',
          columns: [_column('name')],
        ).copyWith(dartName: 'Human'),
        'The class of the table "person" is renamed.',
      ),
      (
        'a field becomes nullable',
        _table('person', columns: [_column('name', null)]),
        'The field "person.name" becomes nullable.',
      ),
    ]) {
      test('when $change, then the change is named.', () {
        expect(changes([person], [table]), [message]);
      });
    }

    test('when the table is removed, then the change is named.', () {
      expect(changes([person], []), [
        'The table "person" is removed from sync.',
      ]);
    });
  });

  group('Given a synced table with a relation and a unique index,', () {
    TableDefinition child(
      ForeignKeyAction? onDelete, {
      bool unique = true,
      String? parentDefault,
    }) => _table(
      'child',
      columns: [_column('name'), _column('parentId', parentDefault)],
      relations: [_relation('parentId', 'person', onDelete)],
      unique: [
        if (unique) ['spaceId', 'name'],
      ],
    );
    final older = child(ForeignKeyAction.cascade);

    test('when onDelete changes, then the change is named once.', () {
      expect(
        changes([person, older], [person, child(ForeignKeyAction.setNull)]),
        ['The relation of "child.parentId" changes.'],
      );
    });

    test('when the unique index is removed, then the change is named.', () {
      expect(
        changes(
          [person, older],
          [person, child(ForeignKeyAction.cascade, unique: false)],
        ),
        ['The unique index "child__spaceId_name" is removed or changes.'],
      );
    });

    test(
      'when the default parent of a SetDefault relation changes, '
      'then the change is named.',
      () {
        expect(
          changes(
            [person, child(ForeignKeyAction.setDefault, parentDefault: "'a'")],
            [person, child(ForeignKeyAction.setDefault, parentDefault: "'b'")],
          ),
          ['The default parent of "child.parentId" changes.'],
        );
      },
    );
  });

  group('Given a synced table and a new one,', () {
    TableDefinition added(
      String name,
      String parent,
      ForeignKeyAction? onDelete,
    ) => _table(
      name,
      columns: [_column('parentId', null)],
      relations: [_relation('parentId', parent, onDelete)],
    );

    for (final action in [
      ForeignKeyAction.cascade,
      ForeignKeyAction.setNull,
    ]) {
      test(
        'when the new table refers to it with ${action.name}, '
        'then nothing breaks.',
        () {
          expect(
            changes([person], [person, added('note', 'person', action)]),
            isEmpty,
          );
        },
      );
    }

    for (final action in [
      null,
      ForeignKeyAction.noAction,
      ForeignKeyAction.restrict,
      ForeignKeyAction.setDefault,
    ]) {
      test(
        'when the new table refers to it with ${action?.name ?? 'no action set'}, '
        'then the relation is named.',
        () {
          expect(
            changes([person], [person, added('note', 'person', action)]),
            [
              contains(
                'The relation of "note.parentId" to "person" uses onDelete=',
              ),
            ],
          );
        },
      );
    }

    test(
      'when a second new table refers with NoAction to one that is deleted '
      'with the existing table, '
      'then that relation is named.',
      () {
        expect(
          changes(
            [person],
            [
              person,
              added('attachment', 'note', ForeignKeyAction.noAction),
              added('note', 'person', ForeignKeyAction.cascade),
            ],
          ),
          [
            'The relation of "attachment.parentId" to "note" uses '
                'onDelete=NoAction. Older apps can only keep syncing with '
                'onDelete=Cascade or onDelete=SetNull.',
          ],
        );
      },
    );

    test(
      'when a second new table refers with NoAction to an independent one, '
      'then nothing breaks.',
      () {
        expect(
          changes(
            [person],
            [
              person,
              _table('tag', columns: [_column('name')]),
              added('attachment', 'tag', ForeignKeyAction.noAction),
            ],
          ),
          isEmpty,
        );
      },
    );
  });

  group('Given the tables of a database,', () {
    final withoutSpace = person.copyWith(name: 'local', foreignKeys: []);

    test(
      'when finding the synced ones, then the ownership relation decides.',
      () {
        expect(
          findSyncTableDefinitions([person, withoutSpace]).map((t) => t.name),
          ['person'],
        );
      },
    );

    test(
      'when finding the synced ones, '
      'then a table that is known not to sync is left out.',
      () {
        expect(
          findSyncTableDefinitions([person], notSynced: {'person'}),
          isEmpty,
        );
      },
    );
  });
}

ColumnDefinition _column(
  String name, [
  Object? columnDefault = _required,
  bool isNullable = true,
]) => ColumnDefinition(
  name: name,
  columnType: ColumnType.text,
  isNullable: !identical(columnDefault, _required) && isNullable,
  columnDefault: identical(columnDefault, _required)
      ? null
      : columnDefault as String?,
  dartType: identical(columnDefault, _required) || !isNullable
      ? 'String'
      : 'String?',
);

const _required = Object();

ForeignKeyDefinition _relation(
  String column,
  String parent,
  ForeignKeyAction? onDelete, {
  String table = 'any',
}) => ForeignKeyDefinition(
  constraintName: '${table}_$column',
  columns: [column],
  referenceTable: parent,
  referenceTableSchema: 'public',
  referenceColumns: ['id'],
  onUpdate: ForeignKeyAction.noAction,
  onDelete: onDelete,
  matchType: null,
);

IndexDefinition _index(
  String table,
  List<String> columns, {
  bool unique = false,
}) => IndexDefinition(
  indexName: '${table}__${columns.join('_')}',
  elements: [
    for (final column in columns)
      IndexElementDefinition(
        type: IndexElementDefinitionType.column,
        definition: column,
      ),
  ],
  type: 'btree',
  isUnique: unique,
  isPrimary: false,
);

/// A table the way `database: sync` declares it.
TableDefinition _table(
  String name, {
  required List<ColumnDefinition> columns,
  List<ForeignKeyDefinition> relations = const [],
  List<List<String>> unique = const [],
  List<String> indexed = const [],
}) => TableDefinition(
  name: name,
  dartName: name,
  schema: 'public',
  module: 'test',
  columns: [
    ColumnDefinition(
      name: 'id',
      columnType: ColumnType.uuid,
      isNullable: false,
      columnDefault: 'random_v7',
      dartType: 'UuidValue?',
    ),
    ...columns,
    ColumnDefinition(
      name: 'spaceId',
      columnType: ColumnType.bigint,
      isNullable: true,
      dartType: 'int?',
    ),
  ],
  foreignKeys: [
    ...relations,
    _relation('spaceId', 'offline_sync_spaces', ForeignKeyAction.cascade),
  ],
  indexes: [
    for (final columns in unique) _index(name, columns, unique: true),
    if (indexed.isNotEmpty) _index(name, indexed),
  ],
);
