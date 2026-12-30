part of 'engine.dart';

/// A complete range of this replica's committed state, detached from its snapshot.
typedef OfflineSyncCapture = ({
  List<CrdtMergeChange> changes,
  List<OfflineSyncSpaceCheckpoint> checkpoints,
});

/// Durable replica-local checkpoint capture and receiver receipts.
extension OfflineSyncRevisionCapture on OfflineSyncEngine {
  /// Resolves one authenticated connection identity, shared by all its spaces.
  ///
  /// The first [syncTablesHash] a follower announces stays with its identity.
  Future<OfflineSyncPeer> resolvePeer(
    DatabaseSession session,
    UuidValue userId,
    UuidValue peerUuid, {
    String? syncTablesHash,
  }) async {
    Future<OfflineSyncPeer?> find() => OfflineSyncPeer.db.findFirstRow(
      session,
      where: (t) => t.userUuid.equals(userId) & t.peerUuid.equals(peerUuid),
    );

    final existing = await find();
    if (existing != null) {
      if (syncTablesHash == null || existing.syncTablesHash != null) return existing;
      // Until now, both sides could only sync on the same version.
      return OfflineSyncPeer.db.updateRow(
        session,
        existing.copyWith(syncTablesHash: syncTablesHash),
        columns: (t) => [t.syncTablesHash],
      );
    }

    final inserted = await OfflineSyncPeer.db.insert(
      session,
      [
        OfflineSyncPeer(
          userUuid: userId,
          peerUuid: peerUuid,
          syncTablesHash: syncTablesHash,
        ),
      ],
      ignoreConflicts: true,
    );
    return inserted.firstOrNull ??
        (await find() ?? (throw StateError('The authenticated peer is missing.')));
  }

  /// Reports committed incoming revisions for the authenticated user and space.
  Future<OfflineSyncSinceRevision> createSyncSinceRevision(
    DatabaseSession session, {
    required UuidValue userId,
    required UuidValue spaceId,
  }) async => _sinceRevision(
    spaceId,
    await _readPeerCheckpoints(session, userId: userId, spaceId: spaceId),
  );

  Future<List<OfflineSyncPeerCheckpoint>> _readPeerCheckpoints(
    DatabaseSession session, {
    required UuidValue userId,
    required UuidValue spaceId,
  }) async {
    final space = await OfflineSyncSpaceManager(
      session,
      projectionSchemaHash: currentSyncTablesHash,
    ).getOrCreate(spaceId);
    return OfflineSyncPeerCheckpoint.db.find(
      session,
      where: (t) => t.spaceId.equals(space.id) & t.peer.userUuid.equals(userId),
      include: OfflineSyncPeerCheckpoint.include(peer: OfflineSyncPeer.include()),
    );
  }

  OfflineSyncSinceRevision _sinceRevision(
    UuidValue spaceId,
    List<OfflineSyncPeerCheckpoint> progress,
  ) => OfflineSyncSinceRevision(
    uuidSpaceId: spaceId,
    nodeCheckpoints: [
      for (final cursor in progress)
        // A checkpoint can exist only to remember the peer's schema.
        if (cursor.revision > 0)
          OfflineSyncNodeCheckpoint(
            uuidNodeId: cursor.peer!.peerUuid,
            revision: cursor.revision,
          ),
    ],
  );

  /// Remembers that [peer] holds everything in [spaceIds] that the version of
  /// the schema with [syncTablesHash] has.
  Future<void> _recordPeerSchema(
    DatabaseSession session, {
    required OfflineSyncPeer peer,
    required Set<UuidValue> spaceIds,
    required String syncTablesHash,
  }) async {
    final spaces = await OfflineSyncSpace.db.find(
      session,
      where: (t) => t.uuidSpaceId.inSet(spaceIds),
    );
    await OfflineSyncPeerCheckpoint.db.upsert(
      session,
      [
        for (final space in spaces)
          OfflineSyncPeerCheckpoint(
            spaceId: space.id!,
            peerId: peer.id!,
            revision: 0,
            syncTablesHash: syncTablesHash,
          ),
      ],
      conflictColumns: (t) => [t.spaceId, t.peerId],
      updateColumns: (t) => [t.syncTablesHash],
      noReturn: true,
    );
  }

  /// The bound and every selected metadata/value read share one snapshot.
  ///
  /// A peer on an older [peerSchema] gets nothing about the tables and columns
  /// it doesn't have. [leftOut] names the spaces that the peer still holds
  /// through an even older version, or through an unknown one if null. Their
  /// capture adds everything that version left out, whatever the checkpoint.
  Future<OfflineSyncCapture> captureChanges(
    DatabaseSession session, {
    required Map<UuidValue, int> checkpointsBySpaceUuid,
    int? peerId,
    OfflineSyncSchemaVersion? peerSchema,
    Map<UuidValue, OfflineSyncSchemaVersion?> leftOut = const {},
  }) async {
    if (checkpointsBySpaceUuid.isEmpty) {
      return (
        changes: const <CrdtMergeChange>[],
        checkpoints: const <OfflineSyncSpaceCheckpoint>[],
      );
    }

    // Wrapped databases may initialize the registry in a write transaction.
    // Do that before opening the consistent capture snapshot.
    await wrapDatabase(session.db).ensureInitialized();

    try {
      return await session.db.transaction(
        (transaction) async {
          final spaces = await OfflineSyncSpace.db.find(
            session,
            where: (t) => t.uuidSpaceId.inSet(checkpointsBySpaceUuid.keys.toSet()),
            transaction: transaction,
          );
          for (final space in spaces) {
            if (checkpointsBySpaceUuid[space.uuidSpaceId]! > space.syncRevision) {
              throw StateError('The peer checkpoint exceeds this replica epoch.');
            }
          }

          final spaceUuidById = {
            for (final space in spaces) space.id!: space.uuidSpaceId,
          };
          final revisions = {
            for (final space in spaces)
              space.id!: checkpointsBySpaceUuid[space.uuidSpaceId]!,
          };
          final changes = await _collectRevisionChanges(
            session,
            spaceUuidById,
            revisions,
            peerId,
            peerSchema,
            peerSchema == null || leftOut.isEmpty
                ? _LeftOutFacts.none
                : await _findLeftOutFacts(
                    session,
                    peerSchema,
                    {
                      for (final space in spaces)
                        if (leftOut.containsKey(space.uuidSpaceId))
                          space.id!: leftOut[space.uuidSpaceId],
                    },
                    transaction,
                  ),
            transaction,
          );

          return (
            changes: changes,
            checkpoints: [
              for (final space in spaces)
                OfflineSyncSpaceCheckpoint(
                  uuidSpaceId: space.uuidSpaceId,
                  revision: space.syncRevision,
                ),
            ],
          );
        },
        settings: const TransactionSettings(
          isolationLevel: IsolationLevel.repeatableRead,
        ),
      );
    } on PendingOutboundIntegrityViolation catch (violation) {
      await _recordAndThrowIntegrityViolation(session, violation);
    }
  }

  /// Finds what [peerSchema] has and the version the peer holds each space
  /// through doesn't.
  Future<_LeftOutFacts> _findLeftOutFacts(
    DatabaseSession session,
    OfflineSyncSchemaVersion peerSchema,
    Map<int, OfflineSyncSchemaVersion?> heldBySpaceId,
    Transaction transaction,
  ) async {
    final columns = await CrdtSchemaColumn.db.find(
      session,
      include: CrdtSchemaColumn.include(tbl: CrdtSchemaTable.include()),
      transaction: transaction,
    );
    final tableIds = <int, Set<int>>{};
    final columnIds = <int, Set<int>>{};
    final rowsWithValue = <_RowsWithValue>[];
    for (final MapEntry(key: spaceId, value: held) in heldBySpaceId.entries) {
      for (final column in columns) {
        final tableName = column.tbl!.name;
        if (!peerSchema.hasColumn(tableName, column.name) ||
            (held?.hasColumn(tableName, column.name) ?? false)) {
          continue;
        }
        (columnIds[spaceId] ??= {}).add(column.id!);
        if (!(held?.hasTable(tableName) ?? false)) {
          (tableIds[spaceId] ??= {}).add(column.tblId);
          continue;
        }

        final definition =
            _schemaHistory.columnWhenAdded(held!, tableName, column.name) ??
            _databaseContext.columnsByTableAndName[tableName]![column.name]!;
        final query = _rowsWithImplicitValueQuery(
          spaceId,
          tableName,
          column,
          addedValue: definition.addedValueSql(session.db.dialect),
          dialect: session.db.dialect,
        );
        final result = await session.db.unsafeQuery(query, transaction: transaction);
        if (result.isEmpty) continue;
        rowsWithValue.add((
          column: column,
          rowIds: {for (final row in result) row.first as int},
          query: query,
        ));
      }
    }
    return _LeftOutFacts(tableIds, columnIds, rowsWithValue);
  }

  /// Selects the rows whose [column] has no field record, and another value
  /// than the [addedValue] that adding the column gave the peer's rows.
  String _rowsWithImplicitValueQuery(
    int spaceId,
    String tableName,
    CrdtSchemaColumn column, {
    required String? addedValue,
    required DatabaseDialect dialect,
  }) =>
      '''
SELECT r."id" FROM "crdt_data_rows" r
JOIN "${tableName.escapeIdentifier()}" d ON d."id" = r."uuidRowId"
WHERE r."spaceId" = $spaceId AND r."tblId" = ${column.tblId}
  AND ${changedSinceAddedPredicate(column.name, addedValue, dialect)}
  AND NOT EXISTS (
    SELECT 1 FROM "crdt_data_fields" f
    WHERE f."rowId" = r."id" AND f."columnId" = ${column.id!}
  )''';

  /// Reads row/tombstone metadata, then the field/attempted-value metadata of
  /// the same candidate rows, and batches insert and update payloads, all in
  /// the same capture snapshot.
  Future<List<CrdtMergeChange>> _collectRevisionChanges(
    DatabaseSession session,
    Map<int, UuidValue> spaceUuidById,
    Map<int, int> revisions,
    int? peerId,
    OfflineSyncSchemaVersion? peerSchema,
    _LeftOutFacts leftOut,
    Transaction transaction,
  ) async {
    final rows = await CrdtDataRow.db.find(
      session,
      transaction: transaction,
      where: (t) => _pendingRevisionRows(t.id, revisions, peerId, leftOut),
      include: CrdtDataRow.include(
        tbl: CrdtSchemaTable.include(),
        node: CrdtNode.include(),
        deleted: CrdtDataDeleted.include(node: CrdtNode.include()),
      ),
    );
    if (rows.isEmpty) return const [];

    // Selects the candidate rows again rather than through a list include,
    // which would inline every found row id into one statement.
    final fields = await CrdtDataField.db.find(
      session,
      transaction: transaction,
      where: (t) =>
          _pendingRevisionRows(t.rowId, revisions, peerId, leftOut) &
          (_afterSpaceRevisionFilter(
                t.spaceId,
                t.syncRevision,
                t.sourcePeerId,
                revisions,
                peerId,
              ) |
              t.attemptedValue.id.notEquals(null) |
              leftOut.fieldFilter(t) |
              // An insertion names the columns it didn't write.
              Expression(
                '${t.hlcDatetime} <= (SELECT "hlcDatetime" '
                'FROM "crdt_data_rows" WHERE "id" = ${t.rowId})',
              )),
      include: CrdtDataField.include(
        column: CrdtSchemaColumn.include(),
        node: CrdtNode.include(),
        attemptedValue: CrdtDataAttemptedValue.include(),
      ),
    );
    final fieldsByRowId = <int, List<CrdtDataField>>{};
    for (final field in fields) {
      fieldsByRowId.putIfAbsent(field.rowId, () => []).add(field);
    }
    for (final row in rows) {
      row.fields = fieldsByRowId[row.id];
    }

    bool pending(int spaceId, int revision, int? sourcePeerId) =>
        revision > revisions[spaceId]! && (peerId == null || sourcePeerId != peerId);

    final inserts = <CrdtDataRow>[];
    final updates = <CrdtDataField>[];
    final deletes = <CrdtDataDeleted>[];
    for (final row in rows) {
      final tableName = row.tbl!.name;
      if (!(peerSchema?.hasTable(tableName) ?? true)) continue;

      final wholeRow = leftOut.hasTable(row);
      final inserted =
          wholeRow || pending(row.spaceId, row.syncRevision, row.sourcePeerId);
      if (inserted) inserts.add(row);

      // Children need their owner metadata without retaining a cyclic graph.
      final owner = row.copyWith(fields: null, deleted: null);
      for (final field in row.fields ?? const <CrdtDataField>[]) {
        if (field.isUnwritten ||
            !(peerSchema?.hasColumn(tableName, field.column!.name) ?? true)) {
          continue;
        }
        final wasLeftOut = leftOut.hasField(field);
        if (!wasLeftOut &&
            !pending(field.spaceId, field.syncRevision, field.sourcePeerId)) {
          continue;
        }
        // An insertion already carries the fields that share its clock, but a
        // peer that has the row ignores it.
        if (field.hlc == row.hlc && (wholeRow || !wasLeftOut)) continue;
        updates.add(field.copyWith(row: owner));
      }
      for (final column in leftOut.columnsWithValue(row)) {
        updates.add(
          CrdtDataField(
            spaceId: row.spaceId,
            rowId: row.id!,
            row: owner,
            columnId: column.id!,
            column: column,
            nodeId: row.nodeId,
            node: row.node,
            hlcDatetime: row.hlcDatetime,
            hlcCounter: row.hlcCounter,
          ),
        );
      }
      final deleted = row.deleted;
      if (deleted != null &&
          (wholeRow ||
              pending(deleted.spaceId, deleted.syncRevision, deleted.sourcePeerId))) {
        deletes.add(deleted.copyWith(row: owner));
      }
    }

    final owners = DomainRowOwnerCache();
    final payloads = await _loadOutboundRows(session, inserts, updates, transaction);
    return [
      ...await _streamInserts(
        session,
        spaceUuidById,
        inserts,
        payloads,
        owners,
        transaction,
      ).toList(),
      ...await _streamUpdates(
        session,
        spaceUuidById,
        updates,
        payloads,
        owners,
        transaction,
      ).toList(),
      ...await _streamDeletes(
        session,
        spaceUuidById,
        deletes,
        owners,
        transaction,
      ).toList(),
    ];
  }
}

typedef _RowsWithValue = ({CrdtSchemaColumn column, Set<int> rowIds, String query});

/// Facts that a peer doesn't have because it last synchronized with a version
/// that lacks their table or column.
class _LeftOutFacts {
  const _LeftOutFacts(this._tableIds, this._columnIds, this._rowsWithValue);

  static const none = _LeftOutFacts({}, {}, []);

  /// Ids of the lacking tables and columns, by space id.
  final Map<int, Set<int>> _tableIds;
  final Map<int, Set<int>> _columnIds;

  /// Rows that hold a value for a column without a field record of their own,
  /// because the value came with the whole row or from outside of sync.
  final List<_RowsWithValue> _rowsWithValue;

  bool hasTable(CrdtDataRow row) =>
      _tableIds[row.spaceId]?.contains(row.tblId) ?? false;

  bool hasField(CrdtDataField field) =>
      _columnIds[field.spaceId]?.contains(field.columnId) ?? false;

  Iterable<CrdtSchemaColumn> columnsWithValue(CrdtDataRow row) => [
    for (final entry in _rowsWithValue)
      if (entry.rowIds.contains(row.id)) entry.column,
  ];

  Expression fieldFilter(CrdtDataFieldTable t) {
    Expression filter = Constant.bool(false);
    for (final MapEntry(key: spaceId, value: columnIds) in _columnIds.entries) {
      filter = filter | (t.spaceId.equals(spaceId) & t.columnId.inSet(columnIds));
    }
    return filter;
  }

  /// Queries that select the ids of all rows with one of these facts.
  Iterable<String> get rowIdQueries sync* {
    for (final MapEntry(key: spaceId, value: ids) in _tableIds.entries) {
      yield 'SELECT "id" FROM "crdt_data_rows" '
          'WHERE "spaceId" = $spaceId AND "tblId" IN (${ids.join(', ')})';
    }
    for (final MapEntry(key: spaceId, value: ids) in _columnIds.entries) {
      yield 'SELECT "rowId" FROM "crdt_data_fields" '
          'WHERE "spaceId" = $spaceId AND "columnId" IN (${ids.join(', ')})';
    }
    for (final entry in _rowsWithValue) {
      yield entry.query;
    }
  }
}

/// Each change kind enters through its own indexed space/revision range. A
/// correlated OR over every row in a space would scan already acknowledged data.
Expression _pendingRevisionRows(
  ColumnComparable<int?> rowId,
  Map<int, int> revisions,
  int? peerId,
  _LeftOutFacts leftOut,
) {
  final row = CrdtDataRow.t;
  final field = CrdtDataField.t;
  final deleted = CrdtDataDeleted.t;
  final rowFilter = _afterSpaceRevisionFilter(
    row.spaceId,
    row.syncRevision,
    row.sourcePeerId,
    revisions,
    peerId,
  );
  final fieldFilter = _afterSpaceRevisionFilter(
    field.spaceId,
    field.syncRevision,
    field.sourcePeerId,
    revisions,
    peerId,
  );
  final deletedFilter = _afterSpaceRevisionFilter(
    deleted.spaceId,
    deleted.syncRevision,
    deleted.sourcePeerId,
    revisions,
    peerId,
  );
  return Expression('''$rowId IN (
SELECT ${row.id} FROM "crdt_data_rows" WHERE $rowFilter
UNION
SELECT ${field.rowId} FROM "crdt_data_fields" WHERE $fieldFilter
UNION
SELECT ${deleted.rowId} FROM "crdt_data_tombstone" WHERE $deletedFilter
${leftOut.rowIdQueries.map((query) => 'UNION\n$query\n').join()})''');
}

Expression _afterSpaceRevisionFilter(
  ColumnInt spaceId,
  ColumnInt revision,
  ColumnInt sourcePeerId,
  Map<int, int> checkpoints,
  int? knownByPeerId,
) {
  Expression afterRevision = Constant.bool(false);
  for (final entry in checkpoints.entries) {
    afterRevision =
        afterRevision | (spaceId.equals(entry.key) & (revision > entry.value));
  }
  return knownByPeerId == null
      ? afterRevision
      : afterRevision &
            (sourcePeerId.equals(null) | sourcePeerId.notEquals(knownByPeerId));
}
