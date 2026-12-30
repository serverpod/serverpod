import 'package:serverpod_database/serverpod_database.dart' hide Protocol;
import 'package:uuid/uuid.dart';

import '../crdt/extensions.dart';
import '../generated/protocol.dart';
import 'merge_utils/database_helpers.dart';
import 'unique_index_utils.dart';

/// Thrown when CRDT schema reconciliation cannot be applied safely.
///
/// The registry and projection state are left unchanged. Each message names
/// the affected table and column and tells the developer how to convert data
/// and attest the new type identity on [CrdtSchemaColumn].
class OfflineSyncSchemaReconciliationException implements Exception {
  /// Creates a [OfflineSyncSchemaReconciliationException] from one or more failures.
  OfflineSyncSchemaReconciliationException(this.failures)
    : assert(failures.isNotEmpty, 'At least one failure is required.');

  /// Actionable failure messages, one per blocked change.
  final List<String> failures;

  @override
  String toString() =>
      'OfflineSyncSchemaReconciliationException: ${failures.join(' ')}';
}

/// Manages the CRDT schema for a database.
class CrdtSchemaRegistry {
  /// Creates a new instance of [CrdtSchemaRegistry].
  ///
  /// [tableDefinitions] replaces the ambient schema rather than overriding
  /// parts of it, so it must describe every table in [syncTables]: persisted
  /// type identity needs a `ColumnDefinition` for every synced column. Passing
  /// null resolves the definitions from the session's serialization manager.
  CrdtSchemaRegistry(
    this._session, {
    required this.syncTables,
    Iterable<TableDefinition>? tableDefinitions,
    this.marksUnwrittenColumns = true,
  }) {
    final tablesWithoutUuidPk = syncTables.where(
      (table) => table.id is! Column<UuidValue>,
    );
    if (tablesWithoutUuidPk.isNotEmpty) {
      throw StateError(
        'CRDT can only synchronize tables with a UUID primary key, but '
        '${tablesWithoutUuidPk.length} table(s) do not have a UUID primary key: '
        '${tablesWithoutUuidPk.map((t) => '"${t.tableName}"').join(', ')}',
      );
    }

    final tablesWithoutSpaceId = syncTables
        .where((table) => table.offlineSyncSpaceIdColumn == null)
        .toList();
    if (tablesWithoutSpaceId.isNotEmpty) {
      throw StateError(
        'CRDT can only synchronize tables with a nullable int spaceId column, '
        'but ${tablesWithoutSpaceId.length} table(s) are missing it or declare '
        'it with the wrong type: '
        '${tablesWithoutSpaceId.map((t) => '"${t.tableName}"').join(', ')}'
        '$_spaceIdFieldHelp',
      );
    }

    final definitions =
        tableDefinitions ??
        _session.db.serializationManager.getTargetTableDefinitions();
    _tableDefinitionsByName = {
      for (final table in definitions)
        if (table.schema == 'public') table.name: table,
    };
    final tablesMissingDefinitions = [
      for (final table in syncTables)
        if (!_tableDefinitionsByName.containsKey(table.tableName)) table.tableName,
    ];
    if (tablesMissingDefinitions.isNotEmpty) {
      throw StateError(
        'CRDT requires a TableDefinition for every synced table, but '
        '${tablesMissingDefinitions.length} table(s) have none: '
        '${tablesMissingDefinitions.map((name) => '"$name"').join(', ')}.',
      );
    }
    final tableDefinitionsByName = _tableDefinitionsByName;
    _validateForeignKeyBoundaries(syncTables, definitions);

    final globalUniqueIndexes = _globalUniqueIndexViolations(
      syncTables,
      tableDefinitionsByName,
    );
    if (globalUniqueIndexes.isNotEmpty) {
      throw StateError(
        'CRDT can only synchronize tables with per-space unique indexes, but '
        '${globalUniqueIndexes.length} unique index(es) do not include spaceId: '
        '${globalUniqueIndexes.join(', ')}. '
        'Add spaceId to the unique index fields. '
        'The only allowed global unique indexes are foreign-key-only indexes '
        'whose target tables are also synchronized.',
      );
    }

    final requiredFKeyUniqueColumns = crdtRequiredForeignKeyOnlyUniqueColumnViolations(
      syncTables,
      tableDefinitionsByName,
    );
    if (requiredFKeyUniqueColumns.isNotEmpty) {
      throw StateError(
        'CRDT can only synchronize 1:1 relations when the foreign key column is '
        'nullable, but the following foreign keys are non-nullable: '
        '"${requiredFKeyUniqueColumns.join("', '")}". '
        'Make the relation optional/nullable.',
      );
    }

    final jsonUniqueIndexes = crdtJsonUniqueIndexViolations(
      syncTables,
      tableDefinitionsByName,
    );
    if (jsonUniqueIndexes.isNotEmpty) {
      throw StateError(
        'CRDT cannot synchronize unique indexes that include json or jsonb '
        'columns, because sync does not define canonical cross-dialect JSON '
        'equality: ${jsonUniqueIndexes.join(', ')}. Remove those columns from '
        'the unique index.',
      );
    }

    final nonReleasableUniqueIndexes = crdtNonReleasableUniqueIndexViolations(
      syncTables,
      tableDefinitionsByName,
    );
    if (nonReleasableUniqueIndexes.isNotEmpty) {
      throw StateError(
        'CRDT unique conflict resolution requires at least one releasable '
        'non-space column for ${nonReleasableUniqueIndexes.length} unique '
        'index(es): ${nonReleasableUniqueIndexes.join(', ')}. '
        'Only nullable, text, and non-FK UUID unique columns are supported.',
      );
    }

    final tablesMissingSpaceIdRelation = _missingCrdtSpaceRelations(
      syncTables,
      tableDefinitionsByName,
    );
    if (tablesMissingSpaceIdRelation.isNotEmpty) {
      final constraints = [
        for (final name in tablesMissingSpaceIdRelation)
          for (final fk in tableDefinitionsByName[name]!.foreignKeys)
            if (fk.columns.contains('spaceId')) fk.constraintName,
      ]..sort();
      throw StateError(
        'CRDT synced tables must declare spaceId as a cascade relation to '
        'offline_sync_spaces, but ${tablesMissingSpaceIdRelation.length} table(s) are '
        'missing this relation: '
        '${tablesMissingSpaceIdRelation.map((t) => '"$t"').join(', ')}'
        '${constraints.isEmpty ? '' : '. Check the ownership constraints: ${constraints.join(', ')}'}'
        '$_spaceIdFieldHelp',
      );
    }

    final nonDeferredForeignKeys = _nonDeferredForeignKeyViolations(
      syncTables,
      tableDefinitionsByName,
    );
    if (nonDeferredForeignKeys.isNotEmpty) {
      throw StateError(
        'CRDT requires deferred foreign keys for non-optional relations, but '
        '${nonDeferredForeignKeys.length} foreign key(s) are not deferred: '
        '${nonDeferredForeignKeys.map((fk) => '"$fk"').join(', ')}. Mark these '
        'as "deferred" or make the relation optional.',
      );
    }

    final restrictForeignKeys = _restrictForeignKeyViolations(
      syncTables,
      tableDefinitionsByName,
    );
    if (restrictForeignKeys.isNotEmpty) {
      throw StateError(
        'CRDT requires "NO ACTION" instead of "RESTRICT" on synced foreign '
        'keys, but ${restrictForeignKeys.length} foreign key(s) use "RESTRICT": '
        '${restrictForeignKeys.map((fk) => '"$fk"').join(', ')}. Declare the '
        'models with "database: sync" and run "serverpod generate", which '
        'emits "onDelete=Restrict" as "NO ACTION".',
      );
    }
  }

  /// Help text appended to schema validation errors that describes the required
  /// `spaceId` ownership field on every synced model.
  static const _spaceIdFieldHelp =
      '\n\n'
      'Add this field to every synced model:\n'
      'fields:\n'
      '  id: UuidValue?, defaultPersist=random_v7\n'
      '  ### Owner space of this row. Maintained by the CRDT sync layer.\n'
      '  spaceId: int?, relation(parent=offline_sync_spaces, onDelete=Cascade)\n\n'
      'If the column is declared with scope=serverOnly, remove the scope; '
      'the column must exist on every database.';

  final DatabaseSession _session;

  /// The list of tables to sync with CRDT.
  final List<Table> syncTables;

  /// Whether columns added to a table are marked as unwritten in its rows.
  final bool marksUnwrittenColumns;

  /// Whether the last [syncAndGetSchema] call inserted, updated, or deleted
  /// registry rows.
  bool get registryChanged => _registryChanged;
  var _registryChanged = false;

  /// Serverpod table definitions by table name.
  late final Map<String, TableDefinition> _tableDefinitionsByName;

  late final _columnsPerTableName = {
    for (final table in syncTables)
      table.tableName: [
        for (final column in table.columns)
          if (column.columnName != 'spaceId') column.columnName,
      ],
  };

  /// The target column definitions of every synced table, keyed by table and
  /// column name.
  late final _columnDefinitionsPerTableName = {
    for (final table in syncTables)
      table.tableName: {
        for (final column
            in _tableDefinitionsByName[table.tableName]?.columns ??
                const <ColumnDefinition>[])
          if (column.name != 'spaceId') column.name: column,
      },
  };

  /// Ensures that the CRDT schema is created for the database.
  ///
  /// Reconciliation plans every addition, drop, possible rename, and type or
  /// policy change before mutating. Failures throw
  /// [OfflineSyncSchemaReconciliationException] without writing registry rows.
  Future<(List<CrdtSchemaTable>, List<CrdtSchemaColumn>)> syncAndGetSchema() async {
    return _session.db.transaction((transaction) async {
      // PostgreSQL readers can otherwise plan the same missing column before
      // either writer commits. SQLite already serializes write transactions.
      if (_session.db.dialect == DatabaseDialect.postgres) {
        await _session.db.unsafeExecute(
          'LOCK TABLE "crdt_schema_tables" IN SHARE ROW EXCLUSIVE MODE',
          transaction: transaction,
        );
      }
      final existingTables = await CrdtSchemaTable.db.find(
        _session,
        transaction: transaction,
      );
      final existingColumns = await CrdtSchemaColumn.db.find(
        _session,
        transaction: transaction,
      );
      final plan = await _planReconciliation(
        existingTables: existingTables,
        existingColumns: existingColumns,
        transaction: transaction,
      );
      if (plan.failures.isNotEmpty) {
        throw OfflineSyncSchemaReconciliationException(plan.failures);
      }
      return _applyReconciliation(
        plan,
        existingTables: existingTables,
        existingColumns: existingColumns,
        transaction: transaction,
      );
    });
  }

  Future<_SchemaReconciliationPlan> _planReconciliation({
    required List<CrdtSchemaTable> existingTables,
    required List<CrdtSchemaColumn> existingColumns,
    required Transaction transaction,
  }) async {
    final existingTablesByName = {
      for (final table in existingTables) table.name: table,
    };
    final targetTableNames = _columnsPerTableName.keys.toSet();
    final tablesToInsert = [
      for (final name in targetTableNames)
        if (!existingTablesByName.containsKey(name)) name,
    ]..sort();
    final tablesToDelete = [
      for (final table in existingTables)
        if (!targetTableNames.contains(table.name)) table,
    ];

    final columnsByTableId = <int, Map<String, CrdtSchemaColumn>>{};
    for (final column in existingColumns) {
      columnsByTableId.putIfAbsent(column.tblId, () => {})[column.name] = column;
    }

    final columnsToInsert = <_PendingSchemaColumn>[];
    final columnsToUpdate = <CrdtSchemaColumn>[];
    final columnsToDelete = <CrdtSchemaColumn>[];
    final failures = <String>[];

    for (final tableName in targetTableNames) {
      final existingTable = existingTablesByName[tableName];
      final existingByName = existingTable == null
          ? const <String, CrdtSchemaColumn>{}
          : columnsByTableId[existingTable.id!] ?? const <String, CrdtSchemaColumn>{};
      final targetColumnNames = _columnsPerTableName[tableName]!;
      final addedColumnNames = [
        for (final columnName in targetColumnNames)
          if (!existingByName.containsKey(columnName)) columnName,
      ]..sort();
      final droppedColumns = [
        for (final column in existingByName.values)
          if (!targetColumnNames.contains(column.name)) column,
      ];

      if (addedColumnNames.isNotEmpty && droppedColumns.isNotEmpty) {
        final failure = await _describeAmbiguousColumnDrop(
          tableName: tableName,
          addedColumnNames: addedColumnNames,
          droppedColumns: droppedColumns,
          transaction: transaction,
        );
        if (failure != null) failures.add(failure);
      }

      for (final columnName in addedColumnNames) {
        columnsToInsert.add(
          (
            tableName: tableName,
            tblId: existingTable?.id,
            columnName: columnName,
          ),
        );
      }
      columnsToDelete.addAll(droppedColumns);

      for (final columnName in targetColumnNames) {
        final stored = existingByName[columnName];
        if (stored == null) continue;
        final definition = _requiredColumnDefinition(tableName, columnName);
        if (_typeIdentityMatches(stored, definition)) continue;

        if (stored.id != null &&
            await _hasAttemptedValueRows(stored.id!, transaction)) {
          failures.add(
            _describeUnconvertedTypeChange(tableName, columnName, stored, definition),
          );
          continue;
        }

        columnsToUpdate.add(
          stored.copyWith(
            columnType: definition.columnType.name,
            dartType: definition.dartType ?? '',
            isNullable: definition.isNullable,
          ),
        );
      }
    }

    if (tablesToInsert.isNotEmpty && tablesToDelete.isNotEmpty) {
      final failure = await _describeAmbiguousTableDrop(
        tablesToInsert: tablesToInsert,
        tablesToDelete: tablesToDelete,
        transaction: transaction,
      );
      if (failure != null) failures.add(failure);
    }

    return _SchemaReconciliationPlan(
      tablesToInsert: tablesToInsert,
      tablesToDelete: tablesToDelete,
      columnsToInsert: columnsToInsert,
      columnsToUpdate: columnsToUpdate,
      columnsToDelete: columnsToDelete,
      failures: failures,
    );
  }

  /// Why an add-and-drop in the same table cannot be told apart from a rename,
  /// or null when the dropped columns carry no CRDT field metadata.
  ///
  /// A rename reaches reconciliation as one column disappearing and another
  /// appearing, and adopting the wrong one would silently reassign history.
  Future<String?> _describeAmbiguousColumnDrop({
    required String tableName,
    required List<String> addedColumnNames,
    required List<CrdtSchemaColumn> droppedColumns,
    required Transaction transaction,
  }) async {
    final droppedWithMetadata = <String>[];
    for (final column in droppedColumns) {
      if (column.id != null && await _hasFieldMetadata(column.id!, transaction)) {
        droppedWithMetadata.add('$tableName.${column.name}');
      }
    }
    if (droppedWithMetadata.isEmpty) return null;

    return 'Cannot reconcile $tableName: columns '
        '${droppedWithMetadata.join(', ')} would be dropped while '
        '${addedColumnNames.map((name) => '$tableName.$name').join(', ')} '
        'would be added, and the dropped columns still have CRDT field '
        'metadata. Update CrdtSchemaColumn.name in a migration to rename, '
        'or explicitly delete the old schema column (cascading field '
        'metadata) for a real drop, then initialize again.';
  }

  /// The table-level counterpart of [_describeAmbiguousColumnDrop].
  Future<String?> _describeAmbiguousTableDrop({
    required List<String> tablesToInsert,
    required List<CrdtSchemaTable> tablesToDelete,
    required Transaction transaction,
  }) async {
    final droppedTablesWithRows = <String>[];
    for (final table in tablesToDelete) {
      if (table.id != null && await _hasDataRows(table.id!, transaction)) {
        droppedTablesWithRows.add(table.name);
      }
    }
    if (droppedTablesWithRows.isEmpty) return null;

    return 'Cannot reconcile schema: tables ${droppedTablesWithRows.join(', ')} '
        'would be dropped while ${tablesToInsert.join(', ')} would be added, '
        'and the dropped tables still have CRDT row metadata. Update '
        'CrdtSchemaTable.name in a migration to rename, or explicitly delete '
        'the old schema table (cascading metadata) for a real drop, then '
        'initialize again.';
  }

  /// Why a column's type identity cannot move while attempted values still
  /// hold envelopes written against the old one.
  String _describeUnconvertedTypeChange(
    String tableName,
    String columnName,
    CrdtSchemaColumn stored,
    ColumnDefinition definition,
  ) {
    final target = _formatTypeIdentityFromDefinition(definition);
    return 'Cannot change $tableName.$columnName type identity from '
        '${_formatTypeIdentity(stored)} to $target, because attempted-value '
        'rows still exist. Convert the domain column and every affected '
        'attempted-value envelope to the target types, then attest completion '
        'by updating CrdtSchemaColumn for $tableName.$columnName to $target as '
        'the final step of the same migration.';
  }

  Future<(List<CrdtSchemaTable>, List<CrdtSchemaColumn>)> _applyReconciliation(
    _SchemaReconciliationPlan plan, {
    required List<CrdtSchemaTable> existingTables,
    required List<CrdtSchemaColumn> existingColumns,
    required Transaction transaction,
  }) async {
    _registryChanged = plan.hasMutations;
    if (plan.hasMutations) {
      // Registry repairs also require projection when the declared schema
      // hash is unchanged. Keep that work pending across process restarts.
      await OfflineSyncSpace.db.updateWhere(
        _session,
        where: (t) => t.projectionSchemaHash.notEquals(null),
        columnValues: (t) => [t.projectionSchemaHash(null)],
        transaction: transaction,
        noReturn: true,
      );
    }

    // The registry is small but this runs on the path into the app, so the
    // result is folded from the rows already read plus what the writes return
    // rather than reading both tables a second time.
    final insertedTables = plan.tablesToInsert.isEmpty
        ? const <CrdtSchemaTable>[]
        : await CrdtSchemaTable.db.insert(
            _session,
            [for (final name in plan.tablesToInsert) CrdtSchemaTable(name: name)],
            transaction: transaction,
          );

    if (plan.columnsToDelete.isNotEmpty) {
      await CrdtSchemaColumn.db.delete(
        _session,
        plan.columnsToDelete,
        transaction: transaction,
      );
    }
    if (plan.tablesToDelete.isNotEmpty) {
      await CrdtSchemaTable.db.delete(
        _session,
        plan.tablesToDelete,
        transaction: transaction,
      );
    }

    // Deleted ids are only removed from rows read before the delete: the
    // database can hand a freed id straight back to a row inserted after it.
    final deletedTableIds = {for (final table in plan.tablesToDelete) table.id};
    final tableRows = [
      for (final table in existingTables)
        if (!deletedTableIds.contains(table.id) &&
            _columnsPerTableName.containsKey(table.name))
          table,
      for (final table in insertedTables)
        if (_columnsPerTableName.containsKey(table.name)) table,
    ];
    final tableIdByName = {for (final table in tableRows) table.name: table.id!};
    final tableNameById = {for (final table in tableRows) table.id!: table.name};

    final tablesWithUnwrittenRows = <int>{
      if (marksUnwrittenColumns)
        for (final tableId in {
          for (final pending in plan.columnsToInsert) ?pending.tblId,
        })
          if (await _hasDataRows(tableId, transaction)) tableId,
    };
    final insertedColumns = plan.columnsToInsert.isEmpty
        ? const <CrdtSchemaColumn>[]
        : await CrdtSchemaColumn.db.insert(
            _session,
            [
              for (final pending in plan.columnsToInsert)
                _newSchemaColumn(
                  tableName: pending.tableName,
                  tblId: pending.tblId ?? tableIdByName[pending.tableName]!,
                  columnName: pending.columnName,
                  hasUnwrittenRows: tablesWithUnwrittenRows.contains(pending.tblId),
                ),
            ],
            transaction: transaction,
          );
    await _markUnwrittenRows(insertedColumns, tableNameById, transaction);
    if (plan.columnsToUpdate.isNotEmpty) {
      await CrdtSchemaColumn.db.update(
        _session,
        plan.columnsToUpdate,
        columns: (t) => [t.columnType, t.dartType, t.isNullable],
        transaction: transaction,
      );
    }

    final deletedColumnIds = {for (final column in plan.columnsToDelete) column.id};
    final updatedColumnsById = {
      for (final column in plan.columnsToUpdate) column.id: column,
    };
    bool isTargetColumn(CrdtSchemaColumn column) {
      final tableName = tableNameById[column.tblId];
      if (tableName == null) return false;
      return (_columnsPerTableName[tableName] ?? const <String>[]).contains(
        column.name,
      );
    }

    final columnRows = [
      for (final stored in existingColumns)
        if (!deletedColumnIds.contains(stored.id))
          if (updatedColumnsById[stored.id] ?? stored case final column)
            if (isTargetColumn(column)) column,
      for (final column in insertedColumns)
        if (isTargetColumn(column)) column,
    ];

    return (tableRows, columnRows);
  }

  /// Records at clock zero that nobody has written the added [columns] in the
  /// rows this database already has.
  ///
  /// The records have revision zero, which is never sent.
  Future<void> _markUnwrittenRows(
    List<CrdtSchemaColumn> columns,
    Map<int, String> tableNameById,
    Transaction transaction,
  ) async {
    final marked = columns.where((column) => column.hasUnwrittenRows).toList();
    if (marked.isEmpty) return;
    for (final column in marked) {
      column.addedValue = await _findOnlyValue(
        tableNameById[column.tblId]!,
        column.name,
        transaction,
      );
    }
    await CrdtSchemaColumn.db.update(
      _session,
      marked,
      columns: (t) => [t.addedValue],
      transaction: transaction,
    );
    await _session.db.unsafeExecute(
      '''
INSERT INTO "crdt_data_fields"
  ("spaceId", "syncRevision", "rowId", "columnId", "nodeId", "hlcDatetime", "hlcCounter")
SELECT r."spaceId", 0, r."id", c."id", r."nodeId",
  ${crdtUnwrittenDatetime.sqlLiteral()}, 0
FROM "crdt_schema_columns" c
JOIN "crdt_data_rows" r ON r."tblId" = c."tblId"
WHERE c."id" IN (${marked.map((column) => column.id!).join(', ')})
''',
      transaction: transaction,
    );
  }

  /// The SQL literal of the value that every row of a table has in a column, or
  /// null if they differ.
  Future<String?> _findOnlyValue(
    String tableName,
    String columnName,
    Transaction transaction,
  ) async {
    final column = '"${columnName.escapeIdentifier()}"';
    final literal = switch (_session.db.dialect) {
      DatabaseDialect.sqlite => 'quote($column)',
      DatabaseDialect.postgres => 'quote_nullable($column::text)',
    };
    final values = await _session.db.unsafeQuery(
      'SELECT DISTINCT $literal FROM "${tableName.escapeIdentifier()}" LIMIT 2',
      transaction: transaction,
    );
    return values.length == 1 ? values.single.first as String : null;
  }

  CrdtSchemaColumn _newSchemaColumn({
    required String tableName,
    required int tblId,
    required String columnName,
    required bool hasUnwrittenRows,
  }) {
    final definition = _requiredColumnDefinition(tableName, columnName);
    return CrdtSchemaColumn(
      tblId: tblId,
      name: columnName,
      columnType: definition.columnType.name,
      dartType: definition.dartType ?? '',
      isNullable: definition.isNullable,
      hasUnwrittenRows: hasUnwrittenRows,
    );
  }

  ColumnDefinition _requiredColumnDefinition(String tableName, String columnName) {
    final definition = _columnDefinitionsPerTableName[tableName]?[columnName];
    if (definition == null) {
      throw StateError(
        'No column definition found for $tableName.$columnName.',
      );
    }
    return definition;
  }

  bool _typeIdentityMatches(CrdtSchemaColumn stored, ColumnDefinition target) {
    return stored.columnType == target.columnType.name &&
        stored.dartType == (target.dartType ?? '') &&
        stored.isNullable == target.isNullable;
  }

  /// The stored and target forms of a type identity are formatted alike so a
  /// failure message reads as one comparison.
  String _formatTypeIdentity(CrdtSchemaColumn stored) =>
      _typeIdentity(stored.columnType, stored.dartType, stored.isNullable);

  String _formatTypeIdentityFromDefinition(ColumnDefinition target) => _typeIdentity(
    target.columnType.name,
    target.dartType ?? '',
    target.isNullable,
  );

  String _typeIdentity(String columnType, String dartType, bool isNullable) =>
      'columnType=$columnType dartType=$dartType isNullable=$isNullable';

  Future<bool> _hasAttemptedValueRows(int columnId, Transaction transaction) async {
    final row = await CrdtDataAttemptedValue.db.findFirstRow(
      _session,
      where: (t) => t.field.columnId.equals(columnId),
      transaction: transaction,
    );
    return row != null;
  }

  Future<bool> _hasFieldMetadata(int columnId, Transaction transaction) async {
    final row = await CrdtDataField.db.findFirstRow(
      _session,
      where: (t) => t.columnId.equals(columnId),
      transaction: transaction,
    );
    return row != null;
  }

  Future<bool> _hasDataRows(int tableId, Transaction transaction) async {
    final row = await CrdtDataRow.db.findFirstRow(
      _session,
      where: (t) => t.tblId.equals(tableId),
      transaction: transaction,
    );
    return row != null;
  }
}

class _SchemaReconciliationPlan {
  _SchemaReconciliationPlan({
    required this.tablesToInsert,
    required this.tablesToDelete,
    required this.columnsToInsert,
    required this.columnsToUpdate,
    required this.columnsToDelete,
    required this.failures,
  });

  final List<String> tablesToInsert;
  final List<CrdtSchemaTable> tablesToDelete;
  final List<_PendingSchemaColumn> columnsToInsert;
  final List<CrdtSchemaColumn> columnsToUpdate;
  final List<CrdtSchemaColumn> columnsToDelete;
  final List<String> failures;

  bool get hasMutations =>
      tablesToInsert.isNotEmpty ||
      tablesToDelete.isNotEmpty ||
      columnsToInsert.isNotEmpty ||
      columnsToUpdate.isNotEmpty ||
      columnsToDelete.isNotEmpty;
}

typedef _PendingSchemaColumn = ({
  String tableName,
  int? tblId,
  String columnName,
});

List<String> _globalUniqueIndexViolations(
  List<Table> syncTables,
  Map<String, TableDefinition> tableDefinitionsByName,
) {
  final syncTableNames = {for (final table in syncTables) table.tableName};
  return [
    for (final tableName in syncTableNames)
      for (final index
          in tableDefinitionsByName[tableName]?.indexes ?? const <IndexDefinition>[])
        if (_isForbiddenGlobalUniqueIndex(
          tableDefinitionsByName[tableName]!,
          index,
          syncTableNames,
        ))
          '$tableName.${index.indexName}',
  ];
}

bool _isForbiddenGlobalUniqueIndex(
  TableDefinition tableDefinition,
  IndexDefinition index,
  Set<String> syncTableNames,
) {
  if (!index.isUnique || index.isPrimary) return false;
  if (isCrdtSpaceUniqueIndex(index)) return false;

  return !isCrdtAllowedForeignKeyOnlyUniqueIndex(
    tableDefinition,
    index,
    syncTableNames,
  );
}

List<String> _missingCrdtSpaceRelations(
  List<Table> syncTables,
  Map<String, TableDefinition> tableDefinitionsByName,
) {
  return [
    for (final table in syncTables)
      if (tableDefinitionsByName.containsKey(table.tableName) &&
          !_hasCrdtSpaceRelation(tableDefinitionsByName[table.tableName]!))
        table.tableName,
  ];
}

ColumnDefinition? _integerColumn(TableDefinition table, String name) {
  final column = table.findColumnNamed(name);
  return switch (column?.columnType) {
    ColumnType.bigint || ColumnType.integer => column,
    _ => null,
  };
}

bool _hasCrdtSpaceRelation(TableDefinition table) =>
    _integerColumn(table, 'spaceId')?.isNullable == true &&
    table.foreignKeys.any(_isCrdtSpaceForeignKey);

bool _isCrdtSpaceForeignKey(ForeignKeyDefinition fk) =>
    _isSpaceReference(fk) &&
    fk.columns.single == 'spaceId' &&
    fk.onDelete == ForeignKeyAction.cascade;

bool _isSpaceReference(ForeignKeyDefinition fk) {
  return fk.columns.length == 1 &&
      fk.referenceTableSchema == 'public' &&
      fk.referenceTable == 'offline_sync_spaces' &&
      fk.referenceColumns.length == 1 &&
      fk.referenceColumns.single == 'id' &&
      (fk.onUpdate == null || fk.onUpdate == ForeignKeyAction.noAction);
}

bool _allowsSpaceReference(
  TableDefinition table,
  ForeignKeyDefinition fk, {
  required bool isSynced,
}) {
  if (isSynced) {
    return _isCrdtSpaceForeignKey(fk) && _integerColumn(table, 'spaceId') != null;
  }
  if (!_isSpaceReference(fk)) return false;
  final column = _integerColumn(table, fk.columns.single);
  if (column == null) return false;
  return switch (fk.onDelete) {
    ForeignKeyAction.cascade ||
    ForeignKeyAction.restrict ||
    ForeignKeyAction.noAction ||
    null => true,
    ForeignKeyAction.setNull => column.isNullable,
    ForeignKeyAction.setDefault => false,
  };
}

/// Metadata identities come from the module's generated schema, including
/// when a caller supplies only its own domain definitions.
final _metadataTables = {
  for (final t in Protocol.targetTableDefinitions) (t.schema, t.name),
};

void _validateForeignKeyBoundaries(
  List<Table> syncTables,
  Iterable<TableDefinition> definitions,
) {
  final synced = {
    for (final t in syncTables) (t.schema ?? 'public', t.unqualifiedTableName),
  };
  final violations = <String>[];
  for (final table in definitions) {
    final child = (table.schema, table.name);
    final isSynced = synced.contains(child);
    for (final fk in table.foreignKeys) {
      final parent = (fk.referenceTableSchema, fk.referenceTable);
      if (_allowsSpaceReference(table, fk, isSynced: isSynced)) continue;
      if (_metadataTables.contains(child) == _metadataTables.contains(parent) &&
          isSynced == synced.contains(parent) &&
          (!isSynced || (fk.columns.length == 1 && fk.referenceColumns.length == 1))) {
        continue;
      }
      violations.add(
        '${fk.constraintName}: ${table.schema}.${table.name}(${fk.columns.join(', ')}) '
        '-> ${fk.referenceTableSchema}.${fk.referenceTable}(${fk.referenceColumns.join(', ')})',
      );
    }
  }
  if (violations.isEmpty) return;
  throw StateError(
    'Unsupported offline sync foreign keys: ${(violations..sort()).join('; ')}. '
    'Keep related application tables on the same side of the sync boundary or '
    'remove the relation. Synced relations must use a single column. '
    'Application tables may reference public.offline_sync_spaces.id through '
    'a single integer column with onUpdate=NoAction or no update action. '
    'Synced tables require the spaceId ownership column with onDelete=Cascade. '
    'Non-synced tables may use any column name with Cascade, Restrict, or '
    'NoAction, or SetNull if that column is nullable.',
  );
}

List<String> _nonDeferredForeignKeyViolations(
  List<Table> syncTables,
  Map<String, TableDefinition> tableDefinitionsByName,
) {
  return [
    for (final table in syncTables)
      if (tableDefinitionsByName[table.tableName] case final tableDefinition?)
        for (final fk in tableDefinition.foreignKeys)
          if (!_isCrdtSpaceForeignKey(fk) &&
              !_isRepairableByProjection(fk, tableDefinition) &&
              fk.deferrable != DeferrableConstraint.initiallyDeferred)
            '${table.tableName}.${fk.columns.join(',')}',
  ];
}

bool _isRepairableByProjection(
  ForeignKeyDefinition fk,
  TableDefinition tableDefinition,
) {
  if (fk.columns.length != 1) return false;
  for (final column in tableDefinition.columns) {
    if (column.name == fk.columns.single) return column.isNullable;
  }
  return false;
}

List<String> _restrictForeignKeyViolations(
  List<Table> syncTables,
  Map<String, TableDefinition> tableDefinitionsByName,
) {
  return [
    for (final table in syncTables)
      if (tableDefinitionsByName.containsKey(table.tableName))
        for (final fk in tableDefinitionsByName[table.tableName]!.foreignKeys)
          if (!_isCrdtSpaceForeignKey(fk) && fk.onDelete == ForeignKeyAction.restrict)
            '${table.tableName}.${fk.columns.join(',')}',
  ];
}
