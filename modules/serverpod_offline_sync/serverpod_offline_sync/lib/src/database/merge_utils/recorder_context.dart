import 'package:meta/meta.dart';
import 'package:serverpod_database/serverpod_database.dart' hide Protocol;
import 'package:serverpod_serialization/serverpod_serialization.dart';

import '../../crdt/extensions.dart';
import '../../generated/protocol.dart';
import '../../hlc/hlc.dart';
import '../../managers/hlc.dart';
import '../../managers/space.dart';
import '../database.dart';
import '../recorder.dart';
import '../session.dart';
import '../unique_index_utils.dart';
import 'database_helpers.dart';
import 'merge_progress.dart';
import 'types.dart';
import 'unique_resolver.dart' show projectionValuesEqual;

/// Whether a foreign key target row is absent, visible, or hidden.
@internal
enum ForeignKeyTargetPresence {
  absent,
  visible,
  hidden,
}

/// The acting user's clock within one transaction.
class _UserClock {
  _UserClock(this.node);

  /// Advanced in memory as timestamps are allocated.
  final CrdtNode node;
  final managers = <int, HlcManager>{};
  bool active = false;
  Future<void>? nodeLocked;
  final spacesLocked = <int, Future<void>>{};

  /// The stored clock, as read when locked.
  Hlc? persisted;

  /// The stored high-water mark of each locked space.
  final spaceHighWater = <int, Hlc?>{};

  /// Immutable identities read with the locked spaces, used after commitment.
  final spaceUuids = <int, UuidValue>{};

  /// Delivery order is local to this database and independent of author HLCs.
  final storedRevisions = <int, int>{};
  final writtenRevisions = <int, int>{};

  /// Spaces whose clock must be stored.
  final usedInSpaces = <int>{};
}

/// Shared state and database access for the CRDT recorder and its helpers.
///
/// Owns per-recorder space/HLC management and the low-level domain and CRDT
/// metadata queries shared by the mutation recorder, the unique conflict
/// resolver, and the foreign key projector.
@internal
class CrdtRecorderContext {
  /// Creates a [CrdtRecorderContext] instance.
  CrdtRecorderContext(
    this.database, {
    required this.databaseContext,
    required this.persistentUserId,
  });

  /// The underlying user database (not the CRDT proxy).
  final Database database;

  /// Process-level CRDT metadata shared across recorders.
  final OfflineSyncDatabaseContext databaseContext;

  /// The user ID to use for all CRDT operations. This should only be used for
  /// databases operating on the client side, where all data is for the same user.
  /// Otherwise, the user ID must be passed through the transaction.
  final UuidValue? persistentUserId;

  /// A plain session over [database] for metadata queries.
  late final DatabaseSession databaseSession = database.session;

  /// PostgreSQL stores merge progress in one statement; elsewhere the reference
  /// writer issues one ORM write per table with the same effect.
  late final MergeProgressWriter _mergeProgress =
      database.dialect == DatabaseDialect.postgres
      ? PostgresMergeProgressWriter(databaseSession)
      : OrmMergeProgressWriter(databaseSession);

  /// Manages [OfflineSyncSpace] rows and their cache.
  late final OfflineSyncSpaceManager spaceManager = OfflineSyncSpaceManager(
    databaseSession,
    projectionSchemaHash: databaseContext.syncTablesHash,
  );

  // A user clock belongs to the active transaction, not a wrapper or a space.
  // Nested wrappers share it; completing or rolling back the scope drops it.
  static final _userClocks = Expando<Map<int, _UserClock>>();

  _UserClock _userClockFor(Transaction transaction) {
    final node = clockNodeFor(transaction);
    return (_userClocks[transaction] ??= {})[node.id!] ??= _UserClock(node.copyWith());
  }

  /// The acting or persistent user's local clock node in [transaction].
  CrdtNode clockNodeFor(Transaction transaction) {
    final node = clockNodeForTransaction[transaction];
    if (node != null) return node;
    final userId = persistentUserId;
    if (userId == null) {
      throw StateError('No user clock found for transaction or persistent user ID.');
    }
    return spaceManager.getCachedUserNode(userId);
  }

  /// Whether an enclosing [withUserClock] scope will store the clock.
  bool hasActiveUserClock(Transaction transaction) {
    final nodeId = clockNodeFor(transaction).id!;
    return _userClocks[transaction]?[nodeId]?.active ?? false;
  }

  /// Shares the acting user's clock within an atomic scope without reading it yet.
  ///
  /// The outermost scope stores the clock and its spaces' high-water marks once
  /// on success. In a transaction the caller owns, which may commit after a
  /// failure, call [persistUserClock] in the writes' savepoint instead.
  Future<R> withUserClock<R>(
    Transaction transaction,
    TransactionFunction<R> action,
  ) async {
    final nodeId = clockNodeFor(transaction).id!;
    final userClock = _userClockFor(transaction);
    if (userClock.active) return action(transaction);

    userClock.active = true;
    try {
      final result = await action(transaction);
      await _persistUserClock(userClock, transaction);
      return result;
    } finally {
      final clocks = _userClocks[transaction]!..remove(nodeId);
      if (clocks.isEmpty) _userClocks[transaction] = null;
    }
  }

  /// Locks the acting user's clock, then the acting space, once per transaction
  /// and space, and observes the space's high-water mark.
  ///
  /// Both are `FOR NO KEY UPDATE`, so rows referencing them are not blocked.
  Future<void> lockUserClock(Transaction transaction) {
    final userClock = _userClockFor(transaction);
    final spaceId = spaceIdFor(transaction);
    return userClock.spacesLocked[spaceId] ??= () async {
      await (userClock.nodeLocked ??= _lockClockNode(userClock, transaction));
      await _lockSpace(userClock, spaceId, transaction);
    }();
  }

  /// Locks all spaces before nested savepoints can release any acquired lock.
  Future<void> lockUserClockInSpaces(
    Transaction transaction,
    Iterable<int> spaceIds,
  ) async {
    final userClock = _userClockFor(transaction);
    await (userClock.nodeLocked ??= _lockClockNode(userClock, transaction));
    for (final spaceId in spaceIds.toSet().toList()..sort()) {
      await (userClock.spacesLocked[spaceId] ??= _lockSpace(
        userClock,
        spaceId,
        transaction,
      ));
    }
  }

  /// Matches in-memory clock changes to a nested SQL savepoint's outcome.
  Future<R> withUserClockSavepoint<R>(
    Transaction transaction,
    TransactionFunction<R> action,
  ) async {
    final userClock = _userClockFor(transaction);
    final lastHlc = userClock.node.lastHlc;
    final usedInSpaces = Set<int>.of(userClock.usedInSpaces);
    final writtenRevisions = Map<int, int>.of(userClock.writtenRevisions);
    final persisted = userClock.persisted;
    final spaceHighWater = Map<int, Hlc?>.of(userClock.spaceHighWater);
    final storedRevisions = Map<int, int>.of(userClock.storedRevisions);
    try {
      return await databaseContext.withSpaceChangesSavepoint(transaction, action);
    } catch (_) {
      userClock.node.lastHlc = lastHlc;
      userClock.persisted = persisted;
      userClock.spaceHighWater
        ..clear()
        ..addAll(spaceHighWater);
      userClock.storedRevisions
        ..clear()
        ..addAll(storedRevisions);
      userClock.usedInSpaces
        ..clear()
        ..addAll(usedInSpaces);
      userClock.writtenRevisions
        ..clear()
        ..addAll(writtenRevisions);
      rethrow;
    }
  }

  Future<void> _lockClockNode(_UserClock userClock, Transaction transaction) async {
    final nodeId = userClock.node.id!;
    final node = await CrdtNode.db.findById(
      databaseSession,
      nodeId,
      transaction: transaction,
      lockMode: LockMode.forNoKeyUpdate,
    );
    if (node == null) throw StateError('Local clock node $nodeId is missing.');
    userClock.node.lastHlc = node.lastHlc;
    userClock.persisted = node.lastHlc;
  }

  Future<void> _lockSpace(
    _UserClock userClock,
    int spaceId,
    Transaction transaction,
  ) async {
    final space = await OfflineSyncSpace.db.findById(
      databaseSession,
      spaceId,
      transaction: transaction,
      lockMode: LockMode.forNoKeyUpdate,
    );
    if (space == null) throw StateError('Space $spaceId is missing.');
    userClock.spaceHighWater[spaceId] = space.lastHlc;
    userClock.spaceUuids[spaceId] = space.uuidSpaceId;
    userClock.storedRevisions[spaceId] = space.syncRevision;
    if (space.lastHlc case final highWater?) {
      HlcManager(spaceId, userClock.node).observe(highWater);
    }
  }

  /// Stores the acting user's clock now, inside the caller's savepoint.
  Future<void> persistUserClock(Transaction transaction) =>
      _persistUserClock(_userClockFor(transaction), transaction);

  /// Allocates one revision for all effective facts written in this scope.
  /// The space lock remains held through commit, so revision order is commit order.
  int revisionFor(Transaction transaction) {
    final clock = _userClockFor(transaction);
    final spaceId = spaceIdFor(transaction);
    final stored = clock.storedRevisions[spaceId];
    if (stored == null) throw StateError('Lock the space before recording a fact.');
    return clock.writtenRevisions.putIfAbsent(spaceId, () => stored + 1);
  }

  /// Immediate peer identity is bound by the session, never by an author's HLC.
  int? sourcePeerIdFor(Transaction transaction) =>
      sourcePeerForTransaction[transaction];

  /// Stores the observed author clocks, the applying user's clock, the local
  /// revision and the sender's complete receipt in the merge's transaction.
  Future<void> persistMergeProgress(
    List<OfflineSyncSpaceNode> progress,
    Transaction transaction, {
    int? receivedRevision,
  }) async {
    final receipt = receivedRevision == null
        ? null
        : OfflineSyncPeerCheckpoint(
            spaceId: spaceIdFor(transaction),
            peerId:
                sourcePeerIdFor(transaction) ??
                (throw StateError(
                  'A received revision requires an authenticated peer.',
                )),
            revision: receivedRevision,
          );
    await _persistUserClock(
      _userClockFor(transaction),
      transaction,
      receivedProgress: progress,
      receivedReceipt: receipt,
    );
  }

  /// Stores the clock and the high-water mark of each space it was used in,
  /// when they moved. A transaction that only read stores nothing.
  Future<void> _persistUserClock(
    _UserClock userClock,
    Transaction transaction, {
    List<OfflineSyncSpaceNode>? receivedProgress,
    OfflineSyncPeerCheckpoint? receivedReceipt,
  }) async {
    final lastHlc = userClock.node.lastHlc;
    final clockUsed =
        lastHlc != null &&
        (userClock.usedInSpaces.isNotEmpty || userClock.writtenRevisions.isNotEmpty);
    if (!clockUsed && (receivedProgress?.isNotEmpty ?? false)) {
      throw StateError('Received progress has no applying clock.');
    }
    final writeClock = clockUsed && lastHlc != userClock.persisted;
    final spaces = <OfflineSyncSpace>[];
    if (clockUsed) {
      for (final spaceId in {
        ...userClock.usedInSpaces,
        ...userClock.writtenRevisions.keys,
      }) {
        final highWater = userClock.spaceHighWater[spaceId];
        final storedRevision = userClock.storedRevisions[spaceId]!;
        final revision = userClock.writtenRevisions[spaceId] ?? storedRevision;
        final spaceHlc = lastHlc.maxBetween(highWater);
        if (spaceHlc == highWater && revision == storedRevision) continue;
        spaces.add(
          OfflineSyncSpace(
            id: spaceId,
            uuidSpaceId: userClock.spaceUuids[spaceId],
            lastHlc: spaceHlc,
            syncRevision: revision,
          ),
        );
      }
    }

    if (receivedProgress != null) {
      await _mergeProgress.write(
        MergeProgress(
          observedClocks: receivedProgress,
          clock: writeClock ? userClock.node : null,
          spaces: spaces,
          receipt: receivedReceipt,
        ),
        transaction,
      );
    } else {
      if (writeClock) {
        await CrdtNode.db.updateWhere(
          databaseSession,
          columnValues: (t) => [t.lastHlc(lastHlc)],
          where: (t) => t.id.equals(userClock.node.id),
          transaction: transaction,
          noReturn: true,
        );
      }
      for (final space in spaces) {
        await OfflineSyncSpace.db.updateWhere(
          databaseSession,
          columnValues: (t) => [
            if (space.lastHlc != userClock.spaceHighWater[space.id])
              t.lastHlc(space.lastHlc),
            if (space.syncRevision != userClock.storedRevisions[space.id])
              t.syncRevision(space.syncRevision),
          ],
          where: (t) => t.id.equals(space.id),
          transaction: transaction,
          noReturn: true,
        );
      }
    }

    for (final space in spaces) {
      if (space.syncRevision != userClock.storedRevisions[space.id]) {
        databaseContext.recordSpaceChange(
          transaction,
          space.uuidSpaceId,
          space.syncRevision,
        );
      }
      userClock.spaceHighWater[space.id!] = space.lastHlc;
      userClock.storedRevisions[space.id!] = space.syncRevision;
    }
    if (clockUsed) userClock.persisted = lastHlc;
    userClock.usedInSpaces.clear();
    // Keep writtenRevisions: subsequent writes share this transaction's revision.
    // storedRevisions prevents a second flush when no clock or revision changed.
  }

  /// CRDT schema ids by table name: `tableName -> (tableId, columnsByName)`.
  Map<String, (int, Map<String, CrdtSchemaColumn>)> get schema =>
      databaseContext.schema;

  /// The list of tables to sync with CRDT.
  List<Table> get syncTables => databaseContext.syncTables;

  /// Returns the local [CrdtSchemaTable] id for [tableName], or null when the
  /// table is not registered for CRDT synchronization.
  int? tableIdForName(String tableName) => databaseContext.tableIdForName(tableName);

  /// Whether the given table name is tracked by CRDT.
  bool isCrdtTrackedTableName(String tableName) =>
      databaseContext.isCrdtTrackedTableName(tableName);

  /// The CRDT schema column for the given table and column names, if any.
  CrdtSchemaColumn? schemaColumn(String tableName, String columnName) =>
      databaseContext.schemaColumn(tableName, columnName);

  /// The CRDT schema column ids for the given table and column names.
  ///
  /// Columns without a CRDT schema entry are omitted from the result.
  Map<String, int> schemaColumnIds(
    String tableName,
    Iterable<String> columnNames,
  ) => databaseContext.schemaColumnIds(tableName, columnNames);

  /// Serverpod table definitions by table name.
  Map<String, TableDefinition> get tableDefinitionsByName =>
      databaseContext.tableDefinitionsByName;

  /// Column definitions by table name and column name.
  Map<String, Map<String, ColumnDefinition>> get columnsByTableAndName =>
      databaseContext.columnsByTableAndName;

  /// Synced tables by table name.
  Map<String, Table> get syncTableByName => databaseContext.syncTableByName;

  /// The columns of [table] that this version of the application synchronizes.
  List<Column> syncedColumnsOf(Table table) =>
      (syncTableByName[table.tableName] ?? table).managedColumns;

  /// Column names of every synced table, used to space merge metadata lookups.
  Map<String, Set<String>> get syncedTableColumnNamesForMerge =>
      databaseContext.syncedTableColumnNamesForMerge;

  /// The default value declared for the given column, if usable.
  Object? defaultValueForColumn(String tableName, String columnName) =>
      databaseContext.defaultValueForColumn(tableName, columnName);

  Future<List<CrdtDataRow>> findCrdtRows(
    String tableName,
    Set<UuidValue> rowIds,
    Transaction transaction, {
    CrdtDataRowInclude? include,
  }) {
    final (tableId, _) = schema[tableName]!;
    final spaceId = spaceIdFor(transaction);
    return CrdtDataRow.db.find(
      databaseSession,
      where: (t) =>
          t.spaceId.equals(spaceId) &
          t.tblId.equals(tableId) &
          t.uuidRowId.inSet(rowIds),
      include: include,
      transaction: transaction,
    );
  }

  Future<List<CrdtDataRow>> findRequiredCrdtRows(
    String tableName,
    Set<UuidValue> rowIds,
    String operation,
    Transaction transaction, {
    bool includeDeleted = false,
  }) async {
    final crdtDataRows = await findCrdtRows(
      tableName,
      rowIds,
      transaction,
      include: includeDeleted
          ? CrdtDataRow.include(deleted: CrdtDataDeleted.include())
          : null,
    );
    if (crdtDataRows.length != rowIds.length) {
      final found = crdtDataRows.map((e) => e.uuidRowId).toSet();
      final missing = rowIds.difference(found);
      throw StateError(
        'Missing CRDT rows for ${missing.length} $operation domain rows:\n'
        '${missing.map((id) => '  - $id').join('\n')}',
      );
    }
    return crdtDataRows;
  }

  /// Checks local projection dependencies in one database snapshot.
  Future<bool> localProjectionDependenciesAreStable({
    required String tableName,
    required Set<UuidValue> rowIds,
    required bool persisted,
    required Map<String, Set<UuidValue>> parentsByTable,
    required Map<String, Set<String>> referencingColumnsByTable,
    required List<Map<String, Set<Object?>>> uniqueClaims,
    required Transaction transaction,
  }) async {
    final (tableId, _) = schema[tableName]!;
    final spaceId = spaceIdFor(transaction);
    final ids = rowIds.sqlLiteralList();
    final rowPredicate =
        'r."spaceId" = $spaceId AND r."tblId" = $tableId '
        'AND r."uuidRowId" IN ($ids)';
    final conditions = <String>[
      if (persisted)
        '''(SELECT COUNT(*) FROM "crdt_data_rows" r
LEFT JOIN "crdt_data_tombstone" d ON d."rowId" = r."id"
WHERE $rowPredicate AND ($_rowVisible)
  AND (d."id" IS NULL OR d."clFlag" % 2 = 1)) = ${rowIds.length}'''
      else
        'NOT EXISTS (SELECT 1 FROM "crdt_data_rows" r WHERE $rowPredicate)',
      // A merge can adopt a domain row written without CRDT metadata. Such an
      // upsert may retain omitted columns, so it needs the full projection.
      if (!persisted)
        '''NOT EXISTS (SELECT 1 FROM "${tableName.escapeIdentifier()}"
WHERE "id" IN ($ids))''',
      // An attempted FK may own a unique fallback different from its authored value.
      '''NOT EXISTS (
SELECT 1 FROM "crdt_data_attempted_value" a
JOIN "crdt_data_fields" f ON f."id" = a."fieldId"
JOIN "crdt_data_rows" r ON r."id" = f."rowId"
WHERE r."spaceId" = $spaceId AND r."tblId" = $tableId)''',
    ];
    for (final MapEntry(key: parentTable, value: parentIds) in parentsByTable.entries) {
      final (parentTableId, _) = schema[parentTable]!;
      conditions.add('''(SELECT COUNT(*)
FROM "${parentTable.escapeIdentifier()}" p
JOIN "crdt_data_rows" r ON r."uuidRowId" = p."id"
  AND r."tblId" = $parentTableId AND r."spaceId" = $spaceId
LEFT JOIN "crdt_data_tombstone" d ON d."rowId" = r."id"
WHERE p."spaceId" = $spaceId AND p."id" IN (${parentIds.sqlLiteralList()})
  AND ($_rowVisible) AND (d."id" IS NULL OR d."clFlag" % 2 = 1)
) = ${parentIds.length}''');
    }
    final encodedIds = {
      for (final id in rowIds)
        ValueEncoder.instance.encodeColumnValue(
          CrdtDataAttemptedValue.t.value,
          Protocol().dynamicFieldToJson(id),
        ),
    };
    for (final MapEntry(key: childTable, value: columnNames)
        in referencingColumnsByTable.entries) {
      final predicates = [
        for (final column in columnNames) '"${column.escapeIdentifier()}" IN ($ids)',
      ].join(' OR ');
      conditions.add(
        'NOT EXISTS (SELECT 1 FROM "${childTable.escapeIdentifier()}" '
        'WHERE $predicates)',
      );
      final (childTableId, columns) = schema[childTable]!;
      final columnIds = {
        for (final name in columnNames) ?columns[name]?.id,
      };
      if (columnIds.isEmpty) continue;
      conditions.add('''NOT EXISTS (
SELECT 1 FROM "crdt_data_attempted_value" a
JOIN "crdt_data_fields" f ON f."id" = a."fieldId"
JOIN "crdt_data_rows" r ON r."id" = f."rowId"
WHERE r."spaceId" = $spaceId AND r."tblId" = $childTableId
  AND f."columnId" IN (${columnIds.join(', ')})
  AND a."value" IN (${encodedIds.join(', ')}))''');
    }
    for (final claims in uniqueClaims) {
      final predicates = [
        for (final MapEntry(key: column, value: values) in claims.entries)
          '("${column.escapeIdentifier()}" IN (${values.sqlLiteralList()}))',
      ].join(' AND ');
      conditions.add(
        'NOT EXISTS (SELECT 1 FROM "${tableName.escapeIdentifier()}" '
        'WHERE $predicates AND "id" NOT IN ($ids))',
      );
    }
    final result = await database.unsafeQuery(
      'SELECT ${conditions.map((condition) => "($condition)").join(" AND ")}',
      transaction: transaction,
    );
    final stable = result.single.first;
    return stable == true || stable == 1;
  }

  Future<void> upsertCrdtFieldsForRows(
    String tableName,
    List<CrdtDataRow> crdtDataRows,
    List<CrdtSchemaColumn> schemaColumns,
    Transaction transaction, {
    Set<MergeFieldKey> skippedFields = const {},
  }) async {
    if (crdtDataRows.isEmpty || schemaColumns.isEmpty) return;

    final hlcManager = hlcManagerFor(transaction);
    final fields = <CrdtDataField>[];
    for (final row in crdtDataRows) {
      for (final schemaCol in schemaColumns) {
        if (skippedFields.contains((tableName, row.uuidRowId, schemaCol.name))) {
          continue;
        }
        final hlc = hlcManager.increment();
        fields.add(
          CrdtDataField(
            spaceId: row.spaceId,
            syncRevision: revisionFor(transaction),
            rowId: row.id!,
            columnId: schemaCol.id!,
            nodeId: hlcManager.normalizedNodeId,
            hlcDatetime: hlc.datetime,
            hlcCounter: hlc.counter,
          ),
        );
      }
    }
    if (fields.isEmpty) return;
    await CrdtDataField.db.upsert(
      databaseSession,
      fields,
      conflictColumns: (t) => [t.rowId, t.columnId],
      updateColumns: (t) => [
        t.nodeId,
        t.hlcDatetime,
        t.hlcCounter,
        t.syncRevision,
        t.sourcePeerId,
      ],
      transaction: transaction,
      noReturn: true,
    );
  }

  /// Reauthors existing fields at their row's newly persisted insertion HLC.
  ///
  /// This runs before reprojection so unique claims use their new age. Updating
  /// in place preserves attempted values whose foreign key cascades on field
  /// deletion. [rows] carries the newly stamped metadata returned by the row
  /// update, so no field or domain reads are needed. Ordinary field records can
  /// be removed once projection is complete.
  ///
  /// The records in [unwritten] stay as they are.
  Future<void> resetReinsertedFieldClocks(
    List<CrdtDataRow> rows,
    Transaction transaction, {
    Set<int> unwritten = const {},
  }) async {
    for (final row in rows) {
      await CrdtDataField.db.updateWhere(
        databaseSession,
        columnValues: (t) => [
          t.nodeId(row.nodeId),
          t.hlcDatetime(row.hlcDatetime),
          t.hlcCounter(row.hlcCounter),
          t.syncRevision(row.syncRevision),
          t.sourcePeerId(row.sourcePeerId),
        ],
        where: (t) => unwritten.isEmpty
            ? t.rowId.equals(row.id)
            : t.rowId.equals(row.id) & t.id.notInSet(unwritten),
        transaction: transaction,
        noReturn: true,
      );
    }
  }

  /// Records that nobody has written the given columns of these inserted rows.
  Future<Map<MergeFieldKey, CrdtDataField>> markUnwrittenFields(
    Map<MergeRowKey, ({CrdtDataRow row, List<String> columnNames})> rows,
    Transaction transaction,
  ) async {
    final marks = <MergeFieldKey, CrdtDataField>{};
    for (final MapEntry(key: (tableName, rowId), value: (:row, :columnNames))
        in rows.entries) {
      for (final columnName in columnNames) {
        final column = schemaColumn(tableName, columnName);
        if (column == null) continue;
        if (!column.hasUnwrittenRows) {
          column.hasUnwrittenRows = true;
          await CrdtSchemaColumn.db.updateRow(
            databaseSession,
            column,
            columns: (t) => [t.hasUnwrittenRows],
            transaction: transaction,
          );
        }
        marks[(tableName, rowId, columnName)] = CrdtDataField(
          spaceId: row.spaceId,
          rowId: row.id!,
          columnId: column.id!,
          nodeId: row.nodeId,
          hlcDatetime: crdtUnwrittenDatetime,
          hlcCounter: 0,
        );
      }
    }
    if (marks.isEmpty) return marks;

    final stored = await CrdtDataField.db.upsert(
      databaseSession,
      marks.values.toList(),
      conflictColumns: (t) => [t.rowId, t.columnId],
      updateColumns: (t) => [t.hlcDatetime, t.hlcCounter, t.syncRevision],
      transaction: transaction,
    );
    final idByField = {
      for (final field in stored) (field.rowId, field.columnId): field.id,
    };
    return {
      for (final MapEntry(:key, value: mark) in marks.entries)
        key: mark.copyWith(
          id: idByField[(mark.rowId, mark.columnId)],
          node: rows[(key.$1, key.$2)]!.row.node,
        ),
    };
  }

  /// Reads the columns that nobody has written in [rowIds], with the id of
  /// their field record and the value they hold now.
  Future<UnwrittenFields> readUnwrittenFields(
    String tableName,
    Set<UuidValue> rowIds,
    Transaction transaction,
  ) async {
    final (_, columns) = schema[tableName]!;
    final nameById = {
      for (final column in columns.values)
        if (column.hasUnwrittenRows) column.id!: column.name,
    };
    if (nameById.isEmpty || rowIds.isEmpty) return const {};

    final records = await database.unsafeQuery(
      '''
SELECT f."id", f."columnId", r."uuidRowId" FROM "crdt_data_fields" f
JOIN "crdt_data_rows" r ON r."id" = f."rowId"
WHERE f."columnId" IN (${nameById.keys.join(', ')})
  AND f."hlcDatetime" = ${crdtUnwrittenDatetime.sqlLiteral()}
  AND r."uuidRowId" IN (${rowIds.sqlLiteralList()})
''',
      transaction: transaction,
    );
    final idByField = {
      for (final record in records)
        (
          tableName,
          UuidValueJsonExtension.fromJson(record[2]),
          nameById[record[1]]!,
        ): record.first as int,
    };
    final values = await readDomainColumnValues(
      tableName,
      {for (final (_, rowId, _) in idByField.keys) rowId},
      {for (final (_, _, columnName) in idByField.keys) columnName}.toList(),
      transaction,
    );
    return {
      for (final MapEntry(:key, value: id) in idByField.entries)
        key: (id: id, value: values[key.$2]?[key.$3]),
    };
  }

  /// The fields of [before] that a write of whole rows left as they were.
  ///
  /// Saving a whole row writes all its columns, but leaving one of these as it
  /// is only means that this database never received its value. Recording it as
  /// written would replace that value for everyone.
  Future<UnwrittenFields> findStillUnwrittenFields(
    UnwrittenFields before,
    Transaction transaction,
  ) async {
    if (before.isEmpty) return const {};
    final after = await readDomainColumnValues(
      before.keys.first.$1,
      {for (final (_, rowId, _) in before.keys) rowId},
      {for (final (_, _, columnName) in before.keys) columnName}.toList(),
      transaction,
    );
    return {
      for (final MapEntry(:key, :value) in before.entries)
        if (projectionValuesEqual(value.value, after[key.$2]?[key.$3])) key: value,
    };
  }

  Future<void> recordFieldsUpdatedByTable(
    String tableName,
    Set<UuidValue> rowIds,
    List<String> columnNames,
    Transaction transaction,
  ) async {
    if (rowIds.isEmpty || columnNames.isEmpty) return;
    if (!isCrdtTrackedTableName(tableName)) return;

    final crdtDataRows = await findCrdtRows(tableName, rowIds, transaction);
    if (crdtDataRows.isEmpty) return;

    final (_, colMap) = schema[tableName]!;
    final schemaColumns = [
      for (final columnName in columnNames)
        if (colMap[columnName] != null) colMap[columnName]!,
    ];
    if (schemaColumns.isEmpty) return;

    await upsertCrdtFieldsForRows(
      tableName,
      crdtDataRows,
      schemaColumns,
      transaction,
    );
  }

  Future<void> markCrdtRowsDeleted(
    List<CrdtDataRow> crdtDataRows,
    // Preserved verbatim from the recorder; positional bool matches tombstone API.
    // ignore: avoid_positional_boolean_parameters
    bool isDeleted,
    CrdtDataDeletedReason reason,
    Transaction transaction,
  ) async {
    final existingTombs = await CrdtDataDeleted.db.find(
      databaseSession,
      where: (t) => t.rowId.inSet(crdtDataRows.map((r) => r.id!).toSet()),
      transaction: transaction,
    );
    final tombByCrdtRowPk = {for (final t in existingTombs) t.rowId: t};

    final hlcManager = hlcManagerFor(transaction);
    final toInsert = <CrdtDataDeleted>[];
    final toUpdate = <CrdtDataDeleted>[];

    for (final row in crdtDataRows) {
      final rowPk = row.id!;
      final hlc = hlcManager.increment();
      final existing = tombByCrdtRowPk[rowPk];
      final clFlag = _nextClFlag(existing, isDeleted);

      if (existing == null) {
        toInsert.add(
          CrdtDataDeleted(
            spaceId: row.spaceId,
            syncRevision: revisionFor(transaction),
            rowId: rowPk,
            nodeId: hlcManager.normalizedNodeId,
            hlcDatetime: hlc.datetime,
            hlcCounter: hlc.counter,
            clFlag: clFlag,
            reason: reason,
          ),
        );
      } else {
        toUpdate.add(
          existing.copyWith(
            syncRevision: revisionFor(transaction),
            sourcePeerId: null,
            nodeId: hlcManager.normalizedNodeId,
            hlcDatetime: hlc.datetime,
            hlcCounter: hlc.counter,
            clFlag: clFlag,
            reason: reason,
          ),
        );
      }
    }

    if (toInsert.isNotEmpty) {
      await CrdtDataDeleted.db.insert(
        databaseSession,
        toInsert,
        transaction: transaction,
      );
    }
    if (toUpdate.isNotEmpty) {
      await CrdtDataDeleted.db.update(
        databaseSession,
        toUpdate,
        transaction: transaction,
      );
    }

    await applyRowVisibility(
      crdtDataRows,
      visibility: reason.toVisibility(isDeleted: isDeleted),
      transaction: transaction,
    );
  }

  Future<void> applyRowVisibility(
    List<CrdtDataRow> rows, {
    required CrdtDataRowVisibility visibility,
    required Transaction transaction,
  }) async {
    final toUpdate = rows
        .where((row) => row.visibility != visibility)
        .map((row) => row.copyWith(visibility: visibility))
        .toList();
    if (toUpdate.isEmpty) return;

    await CrdtDataRow.db.update(
      databaseSession,
      toUpdate,
      columns: (t) => [t.visibility],
      transaction: transaction,
    );

    databaseContext.recordVisibleRows(toUpdate, transaction);
  }

  Future<void> applyRowVisibilityFromUserTombstone(
    CrdtDataRow row,
    CrdtDataDeleted tombstone,
    Transaction transaction,
  ) async {
    await applyRowVisibility(
      [row],
      visibility: tombstone.reason.toVisibility(isDeleted: tombstone.isDeleted),
      transaction: transaction,
    );
  }

  Future<Set<UuidValue>> findVisibleReferencingRowIds({
    required String tableName,
    required String columnName,
    required Object? value,
    required Transaction transaction,
  }) async {
    return findVisibleDomainRowIdsWhere(
      tableName: tableName,
      predicates: [domainColumnPredicate(columnName, value)],
      transaction: transaction,
    );
  }

  /// Row ids in [tableName] whose [columnName] holds one of [values].
  ///
  /// Unlike [findVisibleReferencingRowIds] this keeps hidden rows: projection
  /// has to see a hidden child before it can decide whether the child comes
  /// back with its parent.
  Future<Set<UuidValue>> findDomainRowIdsWhereColumnIn({
    required String tableName,
    required String columnName,
    required Set<Object?> values,
    required Transaction transaction,
  }) => findDomainRowIdsWhereColumnsIn(
    tableName: tableName,
    valuesByColumn: {columnName: values},
    transaction: transaction,
  );

  /// Row ids of [tableName] owed one of [values] on one of [columnNames].
  ///
  /// A row that does not hold its authored value keeps it in a sparse attempted
  /// value, so this is how a pass finds the rows waiting for a claim or a
  /// parent it is about to free. The comparison literal is built by the same
  /// encoders the write path uses — the dynamic envelope from the protocol, then
  /// the structured-column encoder — which is what keeps it dialect correct:
  /// `jsonb(...)` against SQLite's binary JSONB, a jsonb literal on Postgres.
  Future<Set<UuidValue>> findRowIdsHoldingAttemptedValues({
    required String tableName,
    required Set<String> columnNames,
    required Set<Object?> values,
    required Transaction transaction,
  }) async {
    if (columnNames.isEmpty || values.isEmpty) return const {};
    return findRowIdsHoldingAnyAttemptedValues(
      tableName: tableName,
      alternatives: [(columnNames: columnNames, values: values)],
      transaction: transaction,
    );
  }

  /// Matches the union of claim lookups without mixing their columns and values.
  Future<Set<UuidValue>> findRowIdsHoldingAnyAttemptedValues({
    required String tableName,
    required List<({Set<String> columnNames, Set<Object?> values})> alternatives,
    required Transaction transaction,
  }) async {
    final query = _attemptedClaimsQuery(tableName, alternatives, transaction);
    if (query == null) return const {};

    return _rowIds(await database.unsafeQuery(query, transaction: transaction));
  }

  String? _attemptedClaimsQuery(
    String tableName,
    List<({Set<String> columnNames, Set<Object?> values})> alternatives,
    Transaction transaction,
  ) {
    final (tableId, columns) = schema[tableName]!;
    final predicates = <String>{};
    for (final alternative in alternatives) {
      final columnIds = {
        for (final columnName in alternative.columnNames) ?columns[columnName]?.id,
      };
      if (columnIds.isEmpty) continue;

      final encodedValues = {
        for (final value in alternative.values)
          if (value != null)
            ValueEncoder.instance.encodeColumnValue(
              CrdtDataAttemptedValue.t.value,
              Protocol().dynamicFieldToJson(value),
            ),
      };
      if (encodedValues.isEmpty) continue;

      predicates.add(
        '(f."columnId" IN (${columnIds.join(', ')}) '
        'AND a."value" IN (${encodedValues.join(', ')}))',
      );
    }
    if (predicates.isEmpty) return null;

    final spaceId = spaceIdFor(transaction);
    return '''
SELECT DISTINCT r."uuidRowId" AS "id"
FROM "crdt_data_attempted_value" a
JOIN "crdt_data_fields" f ON f."id" = a."fieldId"
JOIN "crdt_data_rows" r ON r."id" = f."rowId"
WHERE r."spaceId" = $spaceId
  AND r."tblId" = $tableId
  AND (${predicates.join(' OR ')})
''';
  }

  /// Sparse roots and children that may depend on a changed SET DEFAULT target.
  ///
  /// A blocked original-parent deletion has no child override, so include
  /// authored tombstones even when projection currently keeps the row visible.
  /// Cascade ancestors find those blocked indirectly; hidden rows and existing
  /// overrides also cover missing-parent repair and unique FK projection.
  Future<Set<MergeRowKey>> findSetDefaultDependencyRows({
    required Set<String> ancestorTableNames,
    required String childTableName,
    required String childColumn,
    required Transaction transaction,
  }) async {
    final tablesById = {
      for (final name in {...ancestorTableNames, childTableName})
        schema[name]!.$1: name,
    };
    final (childTableId, columns) = schema[childTableName]!;
    final columnId = columns[childColumn]!.id!;
    final spaceId = spaceIdFor(transaction);
    final result = await database.unsafeQuery(
      '''SELECT r."tblId", r."uuidRowId"
FROM "crdt_data_rows" r
LEFT JOIN "crdt_data_tombstone" d ON d."rowId" = r."id"
WHERE r."spaceId" = $spaceId
  AND r."tblId" IN (${tablesById.keys.join(', ')})
  AND ($_rowHidden OR d."clFlag" % 2 = 0)
UNION
SELECT r."tblId", r."uuidRowId"
FROM "crdt_data_attempted_value" a
JOIN "crdt_data_fields" f ON f."id" = a."fieldId"
JOIN "crdt_data_rows" r ON r."id" = f."rowId"
WHERE r."spaceId" = $spaceId
  AND r."tblId" = $childTableId
  AND f."columnId" = $columnId
''',
      transaction: transaction,
    );
    return {
      for (final row in result)
        (tablesById[row[0]]!, UuidValueJsonExtension.fromJson(row[1])),
    };
  }

  /// Row ids in [tableName] whose columns hold one of the listed values.
  ///
  /// A composite unique index is matched column by column, so the result is a
  /// superset of the exact tuples. Loading a few extra rows is what a whole
  /// table load did anyway, and the query stays a plain indexed lookup.
  Future<Set<UuidValue>> findDomainRowIdsWhereColumnsIn({
    required String tableName,
    required Map<String, Set<Object?>> valuesByColumn,
    required Transaction transaction,
  }) => findDomainRowIdsWhereAnyColumnsIn(
    tableName: tableName,
    alternatives: [valuesByColumn],
    transaction: transaction,
  );

  /// Matches each composite claim independently and unions the matching row ids.
  Future<Set<UuidValue>> findDomainRowIdsWhereAnyColumnsIn({
    required String tableName,
    required List<Map<String, Set<Object?>>> alternatives,
    required Transaction transaction,
  }) async {
    final query = _domainClaimsQuery(tableName, alternatives);
    if (query == null) return const {};

    return _rowIds(await database.unsafeQuery(query, transaction: transaction));
  }

  String? _domainClaimsQuery(
    String tableName,
    List<Map<String, Set<Object?>>> alternatives,
  ) {
    final predicates = <String>{};
    for (final valuesByColumn in alternatives) {
      if (valuesByColumn.isEmpty) continue;
      if (valuesByColumn.values.any((values) => values.isEmpty)) continue;

      final claim = valuesByColumn.entries
          .map(
            (entry) =>
                '"${entry.key.escapeIdentifier()}" IN (${entry.value.sqlLiteralList()})',
          )
          .join(') AND (');
      predicates.add('(($claim))');
    }
    if (predicates.isEmpty) return null;

    return '''
SELECT "id"
FROM "${tableName.escapeIdentifier()}"
WHERE ${predicates.join(' OR ')}
''';
  }

  /// Reads one closure wave without a separate round trip for each table.
  /// Every claim keeps its original predicate and attempted-value encoding.
  Future<Map<(String, bool), Set<UuidValue>>> findProjectionClaimRows({
    required Map<(String, bool), List<Map<String, Set<Object?>>>> requests,
    required Transaction transaction,
  }) async {
    final queries = <String>[];
    final tablesById = <int, String>{};
    final matches = <(String, bool), Set<UuidValue>>{};
    for (final MapEntry(key: key, value: claims) in requests.entries) {
      matches[key] = {};
      final (table, attempted) = key;
      final tableId = schema[table]!.$1;
      tablesById[tableId] = table;
      final query = attempted
          ? _attemptedClaimsQuery(table, [
              for (final claim in claims)
                (
                  columnNames: claim.keys.toSet(),
                  values: {for (final values in claim.values) ...values},
                ),
            ], transaction)
          : _domainClaimsQuery(table, claims);
      if (query == null) continue;

      queries.add(
        'SELECT $tableId AS "tableId", ${attempted ? 1 : 0} AS "attempted", '
        'q."id" AS "rowId" FROM ($query) q',
      );
    }
    if (queries.isEmpty) return matches;

    // Bound compound query size for large schemas. Every chunk uses the same
    // locked transaction and contributes to the same closure wave.
    const maxQueriesPerStatement = 128;
    for (var offset = 0; offset < queries.length; offset += maxQueriesPerStatement) {
      final result = await database.unsafeQuery(
        queries.skip(offset).take(maxQueriesPerStatement).join('\nUNION ALL\n'),
        transaction: transaction,
      );
      for (final row in result) {
        matches[(tablesById[row[0]]!, row[1] == 1)]!.add(
          UuidValueJsonExtension.fromJson(row[2]),
        );
      }
    }
    return matches;
  }

  Future<Set<UuidValue>> findVisibleDomainRowIdsWhere({
    required String tableName,
    required List<String> predicates,
    required Transaction transaction,
  }) async {
    final result = await database.unsafeQuery(
      '''
SELECT d."id"
${_visibilityJoin(tableName, transaction)}
WHERE (${predicates.join(') AND (')})
  AND ($_rowVisible)
''',
      transaction: transaction,
    );
    return _rowIds(result);
  }

  /// The `FROM` and `JOIN` pairing domain rows of [tableName] with their CRDT
  /// metadata, as the aliases `d` and `r`.
  ///
  /// An untracked row has no metadata, so `r` is null for it; [_rowVisible]
  /// reads that pair as one boolean.
  String _visibilityJoin(String tableName, Transaction transaction) {
    final (tableId, _) = schema[tableName]!;
    final spaceId = spaceIdFor(transaction);
    return '''
FROM "${tableName.escapeIdentifier()}" d
LEFT JOIN "crdt_data_rows" r
  ON r."spaceId" = $spaceId AND r."tblId" = $tableId AND r."uuidRowId" = d."id"''';
  }

  /// Whether tracked row alias `r` is hidden; shared by metadata/domain lookups.
  static final _rowHidden = 'r."visibility" > $crdtRowLastVisibleVisibilityIndex';

  /// Whether the row joined by [_visibilityJoin] is visible in this space.
  static final _rowVisible =
      'r."id" IS NULL OR r."visibility" <= $crdtRowLastVisibleVisibilityIndex';

  /// Presence of the [value] target in [parentTableName].
  ///
  /// A foreign key can only reference a unique column, so at most one row
  /// answers; a value with no row at all is [ForeignKeyTargetPresence.absent].
  Future<ForeignKeyTargetPresence> lookupForeignKeyTargetPresence({
    required String parentTableName,
    required String parentColumn,
    required UuidValue value,
    required Transaction transaction,
  }) async {
    final presences = await lookupForeignKeyTargetPresences(
      parentTableName: parentTableName,
      parentColumn: parentColumn,
      values: {value},
      transaction: transaction,
    );
    return presences[value] ?? ForeignKeyTargetPresence.absent;
  }

  /// Presence of every [values] target in [parentTableName], by value.
  ///
  /// Resolving a whole merge batch at once is what keeps the single-value form
  /// off the insert path, where it asked once per foreign key of every row.
  /// Values with no row are absent from the result rather than reported.
  Future<Map<UuidValue, ForeignKeyTargetPresence>> lookupForeignKeyTargetPresences({
    required String parentTableName,
    required String parentColumn,
    required Set<UuidValue> values,
    required Transaction transaction,
  }) async {
    if (values.isEmpty) return const {};

    final spaceId = spaceIdFor(transaction);
    final result = await database.unsafeQuery(
      '''
SELECT d."${parentColumn.escapeIdentifier()}",
  CASE WHEN $_rowVisible THEN 1 ELSE 0 END AS visible
${_visibilityJoin(parentTableName, transaction)}
WHERE (${domainColumnPredicate('spaceId', spaceId)})
  AND (d."${parentColumn.escapeIdentifier()}" IN (${values.sqlLiteralList()}))
''',
      transaction: transaction,
    );

    return {
      for (final row in result)
        UuidValueJsonExtension.fromJson(row.first): (row[1] as num) == 1
            ? ForeignKeyTargetPresence.visible
            : ForeignKeyTargetPresence.hidden,
    };
  }

  /// Encodes model or merge values using the same column-aware encoder as ORM
  /// writes. The generated column retains semantics such as DateTime, Duration,
  /// binary data, and structured JSON that a SQL storage type alone cannot.
  String encodeDomainColumnValue(String tableName, String columnName, Object? value) {
    final column = syncTableByName[tableName]!.columns.singleWhere(
      (column) => column.columnName == columnName,
    );
    return ValueEncoder.instance.encodeColumnValue(column, value);
  }

  Future<void> updateDomainRows(
    String tableName,
    Set<UuidValue> rowIds,
    Map<String, Object?> updates,
    Transaction transaction,
  ) async {
    if (rowIds.isEmpty || updates.isEmpty) return;

    final assignments = updates.entries
        .map(
          (e) =>
              '"${e.key.escapeIdentifier()}" = '
              '${encodeDomainColumnValue(tableName, e.key, e.value)}',
        )
        .join(', ');

    await database.unsafeExecute(
      '''
UPDATE "${tableName.escapeIdentifier()}"
SET $assignments
WHERE "id" IN (${rowIds.sqlLiteralList()})
''',
      transaction: transaction,
    );

    databaseContext.watchEffects.record(transaction, {tableName});
  }

  /// Materializes distinct authored values after merge ownership and conflict
  /// checks. Only unconstrained edits may use this path; projection writes
  /// retain their ordering and unique-value parking through [updateDomainRows].
  Future<void> updateUnconstrainedDomainRows(
    Map<MergeRowKey, Map<String, Object?>> updatesByRow,
    Transaction transaction,
  ) async {
    final groups =
        <
          (String table, String columns),
          ({List<String> columns, Map<UuidValue, Map<String, Object?>> rows})
        >{};

    for (final MapEntry(key: row, value: updates) in updatesByRow.entries) {
      if (updates.isEmpty) continue;

      final columns = updates.keys.toList()..sort();
      // SQL identifiers cannot contain NUL, so this distinguishes column sets
      // without grouping on the authored values themselves.
      final group = groups.putIfAbsent(
        (row.$1, columns.join('\x00')),
        () => (columns: columns, rows: {}),
      );
      group.rows[row.$2] = updates;
    }

    for (final MapEntry(key: (tableName, _), value: group) in groups.entries) {
      final table = '"${tableName.escapeIdentifier()}"';
      final names = [
        for (final column in ['id', ...group.columns]) '"${column.escapeIdentifier()}"',
      ];
      // A first row of NULLs read through the table's row type gives each VALUES
      // column its column's type, even when every new value is NULL or an
      // untyped JSON/UUID literal. Its NULL id joins no row.
      final typed = '(${names.map((name) => '(NULL::$table).$name').join(', ')})';
      final assignments = names.skip(1).map((name) => '$name = "v".$name').join(', ');

      final rows = group.rows.entries.toList();
      for (var offset = 0; offset < rows.length; offset += _domainUpdateBatchSize) {
        final batch = rows.skip(offset).take(_domainUpdateBatchSize).toList();
        if (batch.length == 1) {
          await updateDomainRows(
            tableName,
            {batch.single.key},
            batch.single.value,
            transaction,
          );
          continue;
        }

        final values = [
          typed,
          for (final MapEntry(key: id, value: updates) in batch)
            '(${[
              id.sqlLiteral(),
              for (final column in group.columns) encodeDomainColumnValue(tableName, column, updates[column]),
            ].join(', ')})',
        ];
        await database.unsafeExecute(
          '''
UPDATE $table AS "t"
SET $assignments
FROM (VALUES ${values.join(',\n')}) AS "v"(${names.join(', ')})
WHERE "t"."id" = "v"."id"
''',
          transaction: transaction,
        );
        databaseContext.watchEffects.record(transaction, {tableName});
      }
    }
  }

  /// Rows per batched domain update. The join costs about the same per row at
  /// any size, unlike a `CASE "id"` that searches its whole list for each row,
  /// so this only bounds the statement text and its planning, as the outbound
  /// payload reads do. Each further statement costs a round trip.
  static const _domainUpdateBatchSize = 1000;

  /// The `id` column of every row of a result whose first column is a row id.
  Set<UuidValue> _rowIds(DatabaseResult result) => {
    for (final row in result) UuidValueJsonExtension.fromJson(row.first),
  };

  Future<Map<UuidValue, Map<String, Object?>>> readDomainColumnValues(
    String tableName,
    Set<UuidValue> rowIds,
    List<String> columnNames,
    Transaction transaction,
  ) async {
    if (rowIds.isEmpty || columnNames.isEmpty) return {};

    final columns = [
      '"id"',
      for (final columnName in columnNames) '"${columnName.escapeIdentifier()}"',
    ].join(', ');

    final result = await database.unsafeQuery(
      '''
SELECT $columns
FROM "${tableName.escapeIdentifier()}"
WHERE "id" IN (${rowIds.sqlLiteralList()})
''',
      transaction: transaction,
    );

    return {
      for (final row in result)
        UuidValueJsonExtension.fromJson(row[0]): {
          for (final (index, columnName) in columnNames.indexed)
            columnName: row[index + 1],
        },
    };
  }

  Object? conflictFreeValue(
    UniqueColumnConflictRelease column,
    Object? value,
    String tableName,
    UuidValue conflictingId,
    String releaseSuffix,
  ) {
    switch (column.kind) {
      case CrdtUniqueConflictReleaseKind.setNull:
        return null;
      case CrdtUniqueConflictReleaseKind.textSuffix:
        if (value is String) {
          return '${value}__${releaseSuffix}__${conflictingId.uuid}';
        }
      case CrdtUniqueConflictReleaseKind.syntheticUuid:
        if (value != null) {
          final hash = const Uuid().v5(
            Namespace.oid.value,
            '$tableName.${column.columnName}:${value}__${releaseSuffix}__$conflictingId',
          );
          // Keep the deterministic payload, but mark these custom UUIDs with
          // version 8 so authored values can be rejected without domain reads.
          return UuidValue.fromString(hash.replaceRange(14, 15, '8'));
        }
    }

    throw StateError(
      'Unexpected value for $tableName.${column.columnName} while making '
      'tombstoned unique value conflict-free: ${value.runtimeType}.',
    );
  }

  CrdtDataRow withNextHlc(
    CrdtDataRow row,
    HlcManager hlcManager,
    Transaction transaction,
  ) {
    final hlc = hlcManager.increment();
    return row.copyWith(
      syncRevision: revisionFor(transaction),
      sourcePeerId: null,
      nodeId: hlcManager.normalizedNodeId,
      hlcDatetime: hlc.datetime,
      hlcCounter: hlc.counter,
    );
  }

  /// The acting user's clock for the acting space. Call [lockUserClock] first.
  HlcManager hlcManagerFor(Transaction transaction) {
    final userClock = _userClockFor(transaction);
    assert(
      userClock.active && userClock.nodeLocked != null,
      'Lock the user clock inside withUserClock before allocating timestamps.',
    );
    final space = effectiveSpaceFor(transaction);
    final spaceId = space.id!;
    return userClock.managers[spaceId] ??= HlcManager(
      spaceId,
      userClock.node,
      onUse: () {
        userClock.usedInSpaces.add(spaceId);
      },
    );
  }

  /// The normalized id of the space [transaction] acts in.
  int spaceIdFor(Transaction transaction) => effectiveSpaceFor(transaction).id!;

  Future<T> _findOrCreate<T>({
    required Future<T?> Function() find,
    required Future<void> Function() insert,
    required String label,
  }) async {
    final existing = await find();
    if (existing != null) return existing;

    await insert();
    final created = await find();
    return created ?? (throw StateError('Could not create $label.'));
  }

  Future<CrdtNode> findOrCreateNode(
    UuidValue uuidNodeId,
    Transaction transaction,
  ) => _findOrCreate(
    find: () => CrdtNode.db.findFirstRow(
      databaseSession,
      where: (t) => t.uuidNodeId.equals(uuidNodeId),
      transaction: transaction,
    ),
    insert: () => CrdtNode.db.insert(
      databaseSession,
      [CrdtNode(uuidNodeId: uuidNodeId)],
      transaction: transaction,
      ignoreConflicts: true,
    ),
    label: 'CRDT node "$uuidNodeId"',
  );

  Future<OfflineSyncSpaceNode> findOrCreateSpaceNode(
    int spaceId,
    int nodeId,
    Transaction transaction,
  ) => _findOrCreate(
    find: () => OfflineSyncSpaceNode.db.findFirstRow(
      databaseSession,
      where: (t) => t.spaceId.equals(spaceId) & t.nodeId.equals(nodeId),
      transaction: transaction,
    ),
    insert: () => OfflineSyncSpaceNode.db.insert(
      databaseSession,
      [OfflineSyncSpaceNode(spaceId: spaceId, nodeId: nodeId)],
      transaction: transaction,
      ignoreConflicts: true,
    ),
    label: 'CRDT space-node row for space $spaceId and node $nodeId',
  );

  OfflineSyncSpace effectiveSpaceFor(Transaction transaction) {
    final space = spaceForTransaction[transaction];
    if (space != null) return space;
    final userId = persistentUserId;
    if (userId == null) {
      throw StateError('No user ID found for transaction or persistent user ID.');
    }
    return spaceManager.getCached(userId);
  }

  Future<({int foreignKeyIndex, Object value})?> findInvalidForeignKeyReference({
    required String childTableName,
    required Set<UuidValue> childRowIds,
    required List<ForeignKeyDefinition> foreignKeys,
    required Transaction transaction,
  }) async {
    if (foreignKeys.isEmpty) return null;

    final spaceId = spaceIdFor(transaction);
    final escapedChildTable = childTableName.escapeIdentifier();
    final whereRowIds = childRowIds.sqlLiteralList();

    final foreignKeyBranches = foreignKeys.indexed.map((e) {
      final (index, foreignKey) = e;
      final childColumn = foreignKey.columns.single.escapeIdentifier();
      final parentTable = foreignKey.referenceTable.escapeIdentifier();
      final parentColumn = foreignKey.referenceColumns.single.escapeIdentifier();
      final (parentTableId, _) = schema[foreignKey.referenceTable]!;

      return '''
SELECT $index AS fk_idx, c."$childColumn" AS invalid_value
FROM "$escapedChildTable" c
LEFT JOIN "$parentTable" p
  ON p."$parentColumn" = c."$childColumn"
LEFT JOIN "crdt_data_rows" r
  ON r."spaceId" = $spaceId AND r."tblId" = $parentTableId AND r."uuidRowId" = p."id"
WHERE c."id" IN ($whereRowIds)
  AND c."$childColumn" IS NOT NULL
  AND (
    p."id" IS NULL OR
    p."spaceId" <> $spaceId OR
    $_rowHidden
  )
''';
    });

    final result = await database.unsafeQuery(
      '${foreignKeyBranches.join('UNION ALL\n')}LIMIT 1',
      transaction: transaction,
    );
    if (result.isEmpty) return null;

    final foreignKeyIndex = result.first[0] as int;
    return (
      foreignKeyIndex: foreignKeyIndex,
      // Raw SQLite UUID columns are blobs; report the authored identifier.
      value: canonicalDomainValue(
        result.first[1],
        columnsByTableAndName[childTableName]?[foreignKeys[foreignKeyIndex]
            .columns
            .single],
      )!,
    );
  }

  /// The unique-index conflict release metadata for [tableDefinition].
  List<UniqueIndexConflictRelease> uniqueIndexesForTable(
    TableDefinition tableDefinition,
  ) => databaseContext.uniqueIndexesForTable(tableDefinition);
}

int _nextClFlag(CrdtDataDeleted? current, bool isDeleted) {
  var next = (current?.clFlag ?? 1) + 1;
  if (next.isEven != isDeleted) next++;
  return next;
}
