import 'package:serverpod_shared/serverpod_shared.dart' show DatabaseDialect;

import '../adapters/postgres/postgres_default_value.dart';
import '../adapters/sqlite/sqlite_default_value.dart';
import '../generated/protocol.dart';
import 'default_keywords.dart';

/// The column that holds the owner space of a row on tables with
/// `database: sync`.
const _spaceIdColumn = 'spaceId';

/// The table of the `serverpod_offline_sync` module that [_spaceIdColumn]
/// references.
const _spacesTable = 'offline_sync_spaces';

/// Finds the tables of [tables] that have the shape `database: sync` requires:
/// a UUID primary key and the `spaceId` ownership relation.
///
/// A stored migration doesn't tell which tables were synced. A table can also
/// declare that shape by hand without being synced, so the caller names the
/// ones it knows in [notSynced].
List<TableDefinition> findSyncTableDefinitions(
  Iterable<TableDefinition> tables, {
  Set<String> notSynced = const {},
}) => [
  for (final table in tables)
    if (table.schema == 'public' &&
        !notSynced.contains(table.name) &&
        table.columns.any(
          (column) =>
              column.name == defaultPrimaryKeyName &&
              column.columnType == ColumnType.uuid,
        ) &&
        table.foreignKeys.any(
          (key) =>
              key.columns.length == 1 &&
              key.columns.single == _spaceIdColumn &&
              key.referenceTable == _spacesTable &&
              key.onDelete == ForeignKeyAction.cascade,
        ))
      table,
];

/// Describes every change between two versions of the synced tables that stops
/// apps on the [older] version from syncing with a server on the [newer] one.
///
/// The result is empty when the newer version only adds tables and columns,
/// and nothing about them can change a row that the older version has. Older
/// apps then show the same rows as everyone else, without the new values.
List<String> findBreakingSyncChanges({
  required List<TableDefinition> older,
  required List<TableDefinition> newer,
}) {
  final olderByName = {for (final table in older) table.name: table};
  final newerByName = {for (final table in newer) table.name: table};
  final newTables = [
    for (final table in newer)
      if (!olderByName.containsKey(table.name)) table,
  ];
  return [
    for (final table in older)
      if (newerByName[table.name] case final next?)
        ..._changesInTable(table, next)
      else
        'The table "${table.name}" is removed from sync.',
    ..._newTablesThatRestoreParents(newTables, olderByName.keys.toSet()),
  ];
}

Iterable<String> _changesInTable(
  TableDefinition older,
  TableDefinition newer,
) sync* {
  final table = older.name;
  final olderColumns = {for (final c in older.syncedColumns) c.name: c};
  final newerColumns = {for (final c in newer.syncedColumns) c.name: c};
  bool isNew(String column) =>
      column != _spaceIdColumn && !olderColumns.containsKey(column);

  // Rows are exchanged with the names of their class and fields.
  if (older.dartName != null &&
      newer.dartName != null &&
      older.dartName != newer.dartName) {
    yield 'The class of the table "$table" is renamed.';
  }

  for (final column in olderColumns.values) {
    final next = newerColumns[column.name];
    if (next == null) {
      yield 'The field "$table.${column.name}" is removed.';
    } else if (next.isNullable != column.isNullable) {
      yield 'The field "$table.${column.name}" becomes '
          '${next.isNullable ? 'nullable' : 'required'}.';
    } else if (next.columnType != column.columnType ||
        next.vectorDimension != column.vectorDimension ||
        next.dartType != column.dartType) {
      yield 'The type of "$table.${column.name}" changes.';
    } else if ((next.fieldName ?? next.name) !=
        (column.fieldName ?? column.name)) {
      yield 'The field of the column "$table.${column.name}" is renamed.';
    } else if (next.columnDefault != column.columnDefault &&
        (older.usesSetDefault(column.name) ||
            newer.usesSetDefault(column.name))) {
      yield 'The default parent of "$table.${column.name}" changes.';
    }
  }

  // A relation or a unique index of the older version has to stay the same,
  // because the older app keeps resolving conflicts with it.
  final olderKeys = {for (final key in older.foreignKeys) key.identity};
  final newerKeys = {for (final key in newer.foreignKeys) key.identity};
  final changedKeys = [
    for (final key in older.foreignKeys)
      if (!newerKeys.contains(key.identity)) key,
    for (final key in newer.foreignKeys)
      if (!olderKeys.contains(key.identity)) key,
  ];
  yield* {
    for (final key in changedKeys)
      if (!key.columns.any(isNew) &&
          key.columns.every(newerColumns.containsKey))
        'The relation of "$table.${key.columns.join(', ')}" changes.',
  };

  final olderIndexes = {for (final i in older.uniqueIndexes) i.identity};
  final newerIndexes = {for (final i in newer.uniqueIndexes) i.identity};
  for (final index in older.uniqueIndexes) {
    if (newerIndexes.contains(index.identity)) continue;
    if (!index.columnNames.every(
      (name) => name == _spaceIdColumn || newerColumns.containsKey(name),
    )) {
      continue; // Already reported with its removed field.
    }
    yield 'The unique index "${index.indexName}" is removed or changes.';
  }
  for (final index in newer.uniqueIndexes) {
    if (olderIndexes.contains(index.identity)) continue;
    // Resolving a conflict may only release fields the older app doesn't have.
    if (index.columnNames.every(
      (name) =>
          name == _spaceIdColumn ||
          (isNew(name) &&
              newerColumns[name]!.isNullable &&
              newerColumns[name]!.columnDefault == null),
    )) {
      continue;
    }
    yield 'The new unique index "${index.indexName}" includes a field that '
        'already exists, is required, or has a default.';
  }

  for (final column in newerColumns.values) {
    if (!isNew(column.name)) continue;
    if (!column.isNullable && column.columnDefault == null) {
      yield 'The new field "$table.${column.name}" is required and has no '
          'default.';
    }
    for (final key in newer.relationsOf(column.name)) {
      if (key.onDelete != ForeignKeyAction.setNull) {
        yield 'The new relation of "$table.${column.name}" uses '
            'onDelete=${key.onDeleteName}. Older apps can only keep syncing '
            'with onDelete=SetNull.';
      } else if (column.columnDefault != null) {
        yield 'The new relation of "$table.${column.name}" has a default '
            'parent.';
      }
    }
  }
}

/// Finds the relations of [newTables] that can bring back a row of
/// [olderTables] that an older app deleted.
///
/// Deleting such a row follows `Cascade` into the new tables, so a relation
/// between two new tables counts when the first one is reached that way.
Iterable<String> _newTablesThatRestoreParents(
  List<TableDefinition> newTables,
  Set<String> olderTables,
) sync* {
  final deletedWithOlderRows = {...olderTables};
  var grew = true;
  while (grew) {
    grew = false;
    for (final table in newTables) {
      if (table.relations.any(
        (key) =>
            key.onDelete == ForeignKeyAction.cascade &&
            deletedWithOlderRows.contains(key.referenceTable),
      )) {
        grew = deletedWithOlderRows.add(table.name) || grew;
      }
    }
  }

  for (final table in newTables) {
    for (final key in table.relations) {
      if (key.onDelete == ForeignKeyAction.cascade ||
          key.onDelete == ForeignKeyAction.setNull ||
          !deletedWithOlderRows.contains(key.referenceTable)) {
        continue;
      }
      yield 'The relation of "${table.name}.${key.columns.join(', ')}" to '
          '"${key.referenceTable}" uses onDelete=${key.onDeleteName}. Older '
          'apps can only keep syncing with onDelete=Cascade or '
          'onDelete=SetNull.';
    }
  }
}

extension on TableDefinition {
  Iterable<ColumnDefinition> get syncedColumns =>
      columns.where((column) => column.name != _spaceIdColumn);

  Iterable<IndexDefinition> get uniqueIndexes =>
      indexes.where((index) => index.isUnique && !index.isPrimary);

  Iterable<ForeignKeyDefinition> get relations =>
      foreignKeys.where((key) => !key.columns.contains(_spaceIdColumn));

  Iterable<ForeignKeyDefinition> relationsOf(String column) =>
      relations.where((key) => key.columns.contains(column));

  bool usesSetDefault(String column) => relationsOf(
    column,
  ).any((key) => key.onDelete == ForeignKeyAction.setDefault);
}

extension on ForeignKeyDefinition {
  String get identity => [
    (columns.toList()..sort()).join(','),
    referenceTableSchema,
    referenceTable,
    (referenceColumns.toList()..sort()).join(','),
    onUpdate,
    onDelete,
    matchType,
  ].join('|');

  /// The action as models spell it.
  String get onDeleteName {
    final name = (onDelete ?? ForeignKeyAction.noAction).name;
    return name[0].toUpperCase() + name.substring(1);
  }
}

extension on IndexDefinition {
  Iterable<String> get columnNames =>
      elements.map((element) => element.definition);

  String get identity =>
      (elements
              .map((element) => '${element.type}:${element.definition}')
              .toList()
            ..sort())
          .join(',');
}

/// The value that adding a column gives to the rows a table already has.
extension AddedColumnValue on ColumnDefinition {
  /// The SQL expression of that value on [dialect], or null when every
  /// database generates its own, as with the default `now`.
  String? addedValueSql(DatabaseDialect dialect) {
    final value = columnDefault;
    if (value == null) return 'NULL';
    if (value == defaultIntSerial ||
        value == defaultDateTimeValueNow ||
        value == defaultUuidValueRandom ||
        value == defaultUuidValueRandomV7) {
      return null;
    }
    return switch (dialect) {
      DatabaseDialect.postgres => columnType.getPgColumnDefault(value),
      DatabaseDialect.sqlite => columnType.getSqliteColumnDefault(value),
    };
  }
}
