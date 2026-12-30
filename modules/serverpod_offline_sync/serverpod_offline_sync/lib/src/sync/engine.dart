import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:meta/meta.dart';
import 'package:serverpod_database/serverpod_database.dart';
import 'package:uuid/uuid.dart';

import '../crdt/extensions.dart';
import '../crdt/merge.dart';
import '../database/database.dart';
import '../database/merge_utils/database_helpers.dart';
import '../database/recorder.dart';
import '../database/unique_index_utils.dart';
import '../generated/protocol.dart';
import '../hlc/hlc.dart';
import '../managers/space.dart';
import '../spaces/membership.dart';
import 'cancellation.dart';
import 'diagnostics.dart';
import 'exceptions.dart';
import 'integrity_violation.dart';
import 'merge_event.dart';
import 'schema_history.dart';
import 'space_state.dart';

export 'merge_event.dart';
export 'schema_history.dart' show OfflineSyncOlderDefinitions;
export 'space_state.dart' show OfflineSyncPeerMode;

part 'session.dart';
part 'revision_capture.dart';

/// A tuple representing the ownership of a domain row.
typedef DomainRowOwner = ({bool exists, int? spaceId});

/// A cache of domain row owners by table name and row id.
typedef DomainRowOwnerCache = Map<(String, UuidValue), DomainRowOwner>;

typedef _HashedSyncTable = ({
  String name,
  TableDefinition? definition,
  List<String> columnNames,
});

typedef _OutboundPayloads = Map<(String, int, UuidValue), Map<String, dynamic>>;

/// The shared CRDT synchronization logic used by both client and server nodes.
class OfflineSyncEngine {
  /// Creates a new [OfflineSyncEngine] instance.
  OfflineSyncEngine({
    /// The list of tables to sync with CRDT.
    required List<Table> syncTables,

    /// The serialization manager to use for deserializing merge changes.
    required DatabaseSerializationManager serializationManager,

    /// Shared CRDT database metadata.
    OfflineSyncDatabaseContext? databaseContext,

    /// Maximum number of merge changes sent in one sync stream message.
    int syncBatchSize = defaultSyncBatchSize,

    /// Optional throttle between continuous sync rounds.
    this._continuousSyncInterval = defaultContinuousSyncInterval,

    /// Reads the database definitions of the application's earlier versions.
    ///
    /// The authoritative side keeps syncing with followers on those versions
    /// while every change since then only added something. Without it, both
    /// sides must be on the same version.
    this._olderDefinitions,
  }) : _syncTables = syncTables,
       _serializationManager = serializationManager,
       _databaseContext =
           databaseContext ??
           OfflineSyncDatabaseContext(
             syncTables: syncTables,
             serializationManager: serializationManager,
           ),
       _syncBatchSize = syncBatchSize {
    if (syncBatchSize < 1) {
      throw ArgumentError.value(syncBatchSize, 'syncBatchSize', 'Must be >= 1');
    }
  }

  /// Default maximum number of merge changes sent in one stream message.
  static const defaultSyncBatchSize = 100;

  /// Continuous sync responds immediately unless a throttle is configured.
  static const defaultContinuousSyncInterval = Duration.zero;

  final List<Table> _syncTables;
  final DatabaseSerializationManager _serializationManager;
  final OfflineSyncDatabaseContext _databaseContext;
  final int _syncBatchSize;
  final Duration _continuousSyncInterval;
  final OfflineSyncOlderDefinitions? _olderDefinitions;

  /// Wraps [database] in a CRDT-aware database using this sync context.
  OfflineSyncDatabase wrapDatabase(Database database, {UuidValue? persistentUserId}) {
    if (database is OfflineSyncDatabase) return database;
    return OfflineSyncDatabase(
      database,
      syncTables: _syncTables,
      syncBatchSize: _syncBatchSize,
      continuousSyncInterval: _continuousSyncInterval,
      persistentUserId: persistentUserId,
      context: _databaseContext,
    );
  }

  late final Map<String, Table> _syncTablesByName = {
    for (final table in _syncTables) table.tableName: table,
  };

  late final Map<String, String> _classNamesByTableName = {
    for (final definition in _serializationManager.getTargetTableDefinitions())
      if (definition.schema == 'public' && definition.dartName != null)
        definition.name: definition.dartName!,
  };

  /// The deterministic hash representing the current synchronized schema.
  String get currentSyncTablesHash => _databaseContext.syncTablesHash;

  late final _schemaHistory = _createSchemaHistory();

  OfflineSyncSchemaHistory _createSchemaHistory() {
    final definitions = _serializationManager.getTargetTableDefinitions();
    return OfflineSyncSchemaHistory(
      currentHash: currentSyncTablesHash,
      currentTables: [
        for (final table in definitions)
          if (table.schema == 'public' && _syncTablesByName.containsKey(table.name))
            table,
      ],
      notSynced: {
        for (final table in findSyncTableDefinitions(definitions))
          if (!_syncTablesByName.containsKey(table.name)) table.name,
      },
      olderDefinitions: _olderDefinitions,
    );
  }

  /// Computes a deterministic fixed-size hash of the synchronized schema.
  ///
  /// The [tableDefinitions] is the list of all table definitions in the
  /// database, which must include the definitions for all [syncTables].
  static String computeSyncTablesHash(
    List<Table> syncTables, {
    required List<TableDefinition> tableDefinitions,
  }) {
    final definitionsByName = {
      for (final definition in tableDefinitions)
        if (definition.schema == 'public') definition.name: definition,
    };
    return _hashSyncTables([
      for (final table in syncTables)
        (
          name: table.tableName,
          definition: definitionsByName[table.tableName],
          columnNames: [for (final column in table.columns) column.columnName],
        ),
    ]);
  }

  /// Computes the same hash as [computeSyncTablesHash] for a version of the
  /// application of which only the [tables] definitions are left.
  @internal
  static String hashSyncTableDefinitions(Iterable<TableDefinition> tables) =>
      _hashSyncTables([
        for (final table in tables)
          (
            name: table.name,
            definition: table,
            columnNames: [for (final column in table.columns) column.name],
          ),
      ]);

  static String _hashSyncTables(List<_HashedSyncTable> tables) {
    final canonicalSignature = _computeCanonicalSyncTablesSignature(tables);
    // Use two deterministic namespace-based UUIDv5 hashes to keep the payload
    // fixed-size while substantially reducing the practical collision risk.
    const uuid = Uuid();
    return '${uuid.v5(Namespace.url.value, canonicalSignature)}:'
        '${uuid.v5(Namespace.oid.value, canonicalSignature)}';
  }

  /// Exports committed facts after each space's replica-local revision.
  ///
  /// Zero exports the complete current state. For delivery, use [captureChanges]
  /// and acknowledge its captured bounds only after the receiver commits them.
  /// Bounds, metadata, and authored payloads share one repeatable-read snapshot,
  /// released before this stream yields so consumers cannot hold its locks.
  Stream<CrdtMergeChange> collectPendingChanges(
    DatabaseSession session, {
    required Map<UuidValue, int> checkpointsBySpaceUuid,
  }) async* {
    final capture = await captureChanges(
      session,
      checkpointsBySpaceUuid: checkpointsBySpaceUuid,
    );
    yield* Stream.fromIterable(capture.changes);
  }

  /// Merges a remote [mergeSet] and atomically records its complete sender revision.
  ///
  /// Inbound merge applies each remote change as [userId] in [spaceId], then
  /// materializes foreign-key projection into domain tables via
  /// [OfflineSyncDatabase.mergeChanges].
  ///
  /// Throws if the merge fails. The sync stream should be closed so the next
  /// attempt resumes from the last persisted checkpoint.
  ///
  /// Returns the greatest HLC synced in the batch and the domain tables whose
  /// rows or visibility may have changed. An empty batch returns a null
  /// `syncedHlc` and an empty `affectedTables` set.
  @visibleForTesting
  Future<({Hlc? syncedHlc, Set<String> affectedTables})> mergeInboundBatch(
    DatabaseSession session, {
    required UuidValue userId,
    required UuidValue spaceId,
    required CrdtMergeSet mergeSet,
    int? sourcePeerId,
    int? receivedRevision,
    OfflineSyncCancellation? cancellation,
    bool requireWriteAccess = false,
    Set<String> Function(String tableName)? columnsUnknownToSender,
  }) async {
    if (mergeSet.isEmpty && receivedRevision == null) {
      return (syncedHlc: null, affectedTables: const <String>{});
    }
    final maxSyncedHlc = mergeSet.isEmpty ? null : mergeSet.maxHlc;
    final offlineSyncDb = _openOfflineSyncDatabase(session);
    final affectedTables = await offlineSyncDb.mergeChanges(
      mergeSet,
      userId: userId,
      spaceId: spaceId,
      cancellation: cancellation,
      sourcePeerId: sourcePeerId,
      receivedRevision: receivedRevision,
      requireWriteAccess: requireWriteAccess,
      columnsUnknownToSender: columnsUnknownToSender,
    );
    return (syncedHlc: maxSyncedHlc, affectedTables: affectedTables);
  }

  /// Synchronizes independent numbered batches over one bidirectional stream.
  ///
  /// Receivers acknowledge only committed batches. A finite session completes
  /// after the follower's selected upload and a server snapshot taken after that
  /// upload commits have both been acknowledged. Continuous sessions remain
  /// silent until changes or membership updates need to be sent.
  ///
  /// [onMergeSuccess] receives an [OfflineSyncMergeEvent] for each space a
  /// batch changed: an [OfflineSyncReceivedMerge] after this node commits a
  /// received batch, and an [OfflineSyncSentMerge] after the peer acknowledges
  /// a sent one. Events arrive one at a time, in the order the session commits
  /// them, and the session waits for each before going on. If it throws, the
  /// session ends with that error, and the batch stays committed.
  Stream<OfflineSyncStreamEvent> sync(
    DatabaseSession session, {
    required UuidValue userId,
    required Stream<OfflineSyncStreamEvent> inbound,
    required OfflineSyncPeerMode mode,
    bool once = false,
    OfflineSyncOnMergeSuccess? onMergeSuccess,
  }) => _SyncSession(
    this,
    session,
    userId: userId,
    inbound: inbound,
    mode: mode,
    once: once,
    onMergeSuccess: onMergeSuccess,
  ).stream;

  void _validateSyncTablesHash(String syncTablesHash) {
    if (syncTablesHash != currentSyncTablesHash) {
      throw OfflineSyncTablesHashMismatchException(
        received: syncTablesHash,
        expected: currentSyncTablesHash,
      );
    }
  }

  OfflineSyncDatabase _openOfflineSyncDatabase(DatabaseSession session) {
    final db = session.db;
    // The wrapper is ephemeral and every operation performed on it lazily
    // ensures initialization, so there is nothing to eagerly initialize here.
    // Calling `initialize()` would re-run the per-session setup.
    return db is OfflineSyncDatabase ? db : wrapDatabase(db);
  }

  Stream<CrdtMergeInsert> _streamInserts(
    DatabaseSession session,
    Map<int, UuidValue> spaceUuidById,
    List<CrdtDataRow> rows,
    _OutboundPayloads domainRows,
    DomainRowOwnerCache ownerCache,
    Transaction transaction,
  ) async* {
    for (final row in rows) {
      final tableName = row.tbl!.name;
      if (!_syncTablesByName.containsKey(tableName)) continue;

      final table = _syncTablesByName[tableName]!;
      final dartName = _classNamesByTableName[tableName];
      if (dartName == null) continue;

      final spaceId = row.spaceId;
      final spaceUuid = spaceUuidById[spaceId]!;

      final values = domainRows[(tableName, spaceId, row.uuidRowId)];
      final owner = values == null
          ? await _readDomainRowOwner(
              session,
              tableName,
              row.uuidRowId,
              ownerCache,
              transaction,
            )
          : (exists: true, spaceId: spaceId);
      ownerCache[(tableName, row.uuidRowId)] = owner;
      if (!owner.exists) {
        _throwPendingIntegrityViolation(
          crdtDataRowId: row.id,
          type: OfflineSyncViolationType.missingDomainRow,
          operation: OfflineSyncViolationOperation.outboundInsert,
          tableName: tableName,
          rowId: row.uuidRowId,
          ownerSpaceId: null,
          incomingSpaceUuid: spaceUuid,
          uuidNodeId: row.node!.uuidNodeId,
          hlc: row.hlc,
        );
      }
      if (owner.spaceId != spaceId) {
        _throwPendingIntegrityViolation(
          crdtDataRowId: row.id,
          type: OfflineSyncViolationType.ownershipCollision,
          operation: OfflineSyncViolationOperation.outboundInsert,
          tableName: tableName,
          rowId: row.uuidRowId,
          ownerSpaceId: owner.spaceId,
          incomingSpaceUuid: spaceUuid,
          uuidNodeId: row.node!.uuidNodeId,
          hlc: row.hlc,
        );
      }

      yield CrdtMergeInsert(
        uuidSpaceId: spaceUuid,
        hlcDatetime: row.hlcDatetime,
        hlcCounter: row.hlcCounter,
        tableName: tableName,
        uuidRowId: row.uuidRowId,
        uuidNodeId: row.node!.uuidNodeId,
        data: _decodeOutboundRow(
          session,
          table,
          dartName,
          values!,
          row.fields,
        ),
        unwrittenColumns: row.unwrittenColumns,
      );
    }
  }

  Stream<CrdtMergeUpdate> _streamUpdates(
    DatabaseSession session,
    Map<int, UuidValue> spaceUuidById,
    List<CrdtDataField> fields,
    _OutboundPayloads domainRows,
    DomainRowOwnerCache ownerCache,
    Transaction transaction,
  ) async* {
    for (final field in fields) {
      final tableName = field.row!.tbl!.name;
      if (!_syncTablesByName.containsKey(tableName)) continue;
      final spaceId = field.row!.spaceId;
      final spaceUuid = spaceUuidById[spaceId]!;
      final columnName = field.column!.name;
      final values = domainRows[(tableName, spaceId, field.row!.uuidRowId)];
      final owner = values == null
          ? await _readDomainRowOwner(
              session,
              tableName,
              field.row!.uuidRowId,
              ownerCache,
              transaction,
            )
          : (exists: true, spaceId: spaceId);
      ownerCache[(tableName, field.row!.uuidRowId)] = owner;
      if (!owner.exists) {
        _throwPendingIntegrityViolation(
          crdtDataRowId: field.row!.id,
          type: OfflineSyncViolationType.missingDomainRow,
          operation: OfflineSyncViolationOperation.outboundUpdate,
          tableName: tableName,
          rowId: field.row!.uuidRowId,
          ownerSpaceId: null,
          incomingSpaceUuid: spaceUuid,
          uuidNodeId: field.node!.uuidNodeId,
          hlc: field.hlc,
        );
      }
      if (owner.spaceId != spaceId) {
        _throwPendingIntegrityViolation(
          crdtDataRowId: field.row!.id,
          type: OfflineSyncViolationType.ownershipCollision,
          operation: OfflineSyncViolationOperation.outboundUpdate,
          tableName: tableName,
          rowId: field.row!.uuidRowId,
          ownerSpaceId: owner.spaceId,
          incomingSpaceUuid: spaceUuid,
          uuidNodeId: field.node!.uuidNodeId,
          hlc: field.hlc,
        );
      }

      final attempted = field.attemptedValue;
      final dynamic value;
      if (attempted != null) {
        value = attempted.value;
      } else {
        final column = _syncTablesByName[tableName]!.columns.singleWhere(
          (c) => c.columnName == columnName,
        );
        value = _decodeColumnValue(
          tableName,
          columnName,
          _decodeStructuredValue(session, column, values![columnName]),
        );
      }

      yield CrdtMergeUpdate(
        uuidSpaceId: spaceUuid,
        hlcDatetime: field.hlcDatetime,
        hlcCounter: field.hlcCounter,
        tableName: tableName,
        uuidRowId: field.row!.uuidRowId,
        uuidNodeId: field.node!.uuidNodeId,
        columnName: columnName,
        value: value,
      );
    }
  }

  Stream<CrdtMergeDelete> _streamDeletes(
    DatabaseSession session,
    Map<int, UuidValue> spaceUuidById,
    List<CrdtDataDeleted> tombstones,
    DomainRowOwnerCache ownerCache,
    Transaction transaction,
  ) async* {
    for (final tombstone in tombstones) {
      if (!tombstone.reason.isSynced) continue;

      final tableName = tombstone.row!.tbl!.name;
      if (!_syncTablesByName.containsKey(tableName)) continue;

      final spaceId = tombstone.row!.spaceId;
      final spaceUuid = spaceUuidById[spaceId]!;
      final owner = await _readDomainRowOwner(
        session,
        tableName,
        tombstone.row!.uuidRowId,
        ownerCache,
        transaction,
      );
      if (owner.exists && owner.spaceId != spaceId) {
        _throwPendingIntegrityViolation(
          crdtDataRowId: tombstone.row!.id,
          type: OfflineSyncViolationType.ownershipCollision,
          operation: OfflineSyncViolationOperation.outboundDelete,
          tableName: tableName,
          rowId: tombstone.row!.uuidRowId,
          ownerSpaceId: owner.spaceId,
          incomingSpaceUuid: spaceUuid,
          uuidNodeId: tombstone.node!.uuidNodeId,
          hlc: tombstone.hlc,
        );
      }

      yield CrdtMergeDelete(
        uuidSpaceId: spaceUuid,
        hlcDatetime: tombstone.hlcDatetime,
        hlcCounter: tombstone.hlcCounter,
        tableName: tableName,
        uuidRowId: tombstone.row!.uuidRowId,
        uuidNodeId: tombstone.node!.uuidNodeId,
        clFlag: tombstone.clFlag,
        reason: tombstone.reason,
      );
    }
  }

  /// Loads insert and update payloads in bounded batches in the same snapshot.
  /// An inserted row reads all its columns, an updated one only the columns its
  /// pending facts changed. Even an attempted-value override loads the id to
  /// verify domain ownership. Rows of a table and space share batches only when
  /// they need the same columns, so one wide row never widens the others' reads.
  Future<_OutboundPayloads> _loadOutboundRows(
    DatabaseSession session,
    List<CrdtDataRow> rows,
    List<CrdtDataField> fields,
    Transaction transaction,
  ) async {
    final columnsByRow = <(String, int, UuidValue), Set<String>>{};
    for (final row in rows) {
      final tableName = row.tbl!.name;
      final table = _syncTablesByName[tableName];
      if (table == null || !_classNamesByTableName.containsKey(tableName)) continue;
      columnsByRow[(tableName, row.spaceId, row.uuidRowId)] = {
        'id',
        for (final column in table.columns) column.columnName,
      };
    }
    for (final field in fields) {
      final row = field.row!;
      final tableName = row.tbl!.name;
      if (!_syncTablesByName.containsKey(tableName)) continue;
      final columns = columnsByRow.putIfAbsent(
        (tableName, row.spaceId, row.uuidRowId),
        () => {'id'},
      );
      if (field.attemptedValue == null) columns.add(field.column!.name);
    }

    final groups =
        <(String, int, String), ({Set<UuidValue> ids, Set<String> columns})>{};
    for (final MapEntry(key: (tableName, spaceId, id), value: columns)
        in columnsByRow.entries) {
      // Column positions name the set, so rows needing equal sets share a group.
      final selected = [
        for (final (index, column) in _syncTablesByName[tableName]!.columns.indexed)
          if (columns.contains(column.columnName)) index,
      ].join(',');
      final group = (tableName, spaceId, selected);
      groups.putIfAbsent(group, () => (ids: {}, columns: columns)).ids.add(id);
    }

    final payloads = _OutboundPayloads();
    for (final MapEntry(key: (tableName, spaceId, _), value: group) in groups.entries) {
      for (final values in await _selectOwnedRows(
        session,
        _syncTablesByName[tableName]!,
        spaceId,
        group.ids,
        group.columns,
        transaction,
      )) {
        final id = _serializationManager.deserialize<UuidValue>(values['id']);
        payloads[(tableName, spaceId, id)] = values;
      }
    }
    return payloads;
  }

  /// Ids per payload query. A capture keeps every payload until it emits them,
  /// so this bounds the statement size and PostgreSQL planning, not memory.
  /// Each extra query costs a round trip; much longer lists plan slower.
  static const _payloadBatchSize = 1000;

  /// Reads [columnNames] of the rows in [ids] that [spaceId] still owns,
  /// [_payloadBatchSize] ids per query, in [transaction]'s snapshot.
  ///
  /// The domain table and projected columns are only known at runtime, so a
  /// generated repository cannot express this query. One targeted SQL
  /// projection also avoids fetching and serializing unrelated columns.
  Future<List<Map<String, dynamic>>> _selectOwnedRows(
    DatabaseSession session,
    Table table,
    int spaceId,
    Set<UuidValue> ids,
    Set<String> columnNames,
    Transaction transaction,
  ) async {
    final projection = table.columns
        .where((column) => columnNames.contains(column.columnName))
        .map(
          (column) =>
              '${_outboundColumnExpression(session, column)} '
              'AS "${column.columnName.escapeIdentifier()}"',
        )
        .join(', ');
    final idList = ids.toList();
    final rows = <Map<String, dynamic>>[];
    for (var start = 0; start < idList.length; start += _payloadBatchSize) {
      final batch = idList.skip(start).take(_payloadBatchSize);
      final result = await session.db.unsafeQuery(
        'SELECT $projection FROM "${table.tableName.escapeIdentifier()}" '
        'WHERE "id" IN (${batch.sqlLiteralList()}) '
        'AND "spaceId" = ${spaceId.sqlLiteral()}',
        transaction: transaction,
      );
      rows.addAll(result.map((row) => row.toColumnMap()));
    }
    return rows;
  }

  /// Decodes a domain row for outbound insert sync.
  ///
  /// Takes the materialized row from the domain table, then swaps any columns
  /// with an active [CrdtDataAttemptedValue] back to the authored value before
  /// deserializing. This is the inverse of inbound FK materialization: the wire
  /// payload carries attempted facts, not locally projected visible values.
  Object _decodeOutboundRow(
    DatabaseSession session,
    Table table,
    String dartName,
    Map<String, dynamic> rawValues,
    List<CrdtDataField>? attemptedValueFields,
  ) {
    final columnMap =
        <String, dynamic>{
            for (final column in table.columns)
              column.columnName: _decodeStructuredValue(
                session,
                column,
                rawValues[column.columnName],
              ),
          }
          // Domain columns hold visible/materialized FK values; restore attempted
          // values for override columns before building the outbound merge payload.
          ..applyAuthoredAttemptedValues(attemptedValueFields)
          // spaceId is local ownership metadata; it is never emitted on the wire.
          ..remove('spaceId');

    // A table definition names its class the way its own package spells it, so
    // a model owned by a shared package reports the unprefixed name while the
    // host protocol answers only to the package-prefixed one. Carrying the name
    // in the payload lets the host fall through to the protocol that owns the
    // model rather than failing on a name it does not know.
    // `Object` rather than `dynamic`: a dynamic target is read as a wrapped
    // dynamic field instead of a model payload.
    return session.db.serializationManager.deserialize<Object>({
      ...columnMap,
      '__className__': dartName,
    });
  }

  Future<DomainRowOwner> _readDomainRowOwner(
    DatabaseSession session,
    String tableName,
    UuidValue rowId,
    DomainRowOwnerCache ownerCache,
    Transaction transaction,
  ) async {
    final cached = ownerCache[(tableName, rowId)];
    if (cached != null) return cached;

    final encodedRowId = rowId.sqlLiteral();
    final escapedTableName = tableName.escapeIdentifier();
    final result = await session.db.unsafeQuery(
      'SELECT "spaceId" FROM "$escapedTableName" '
      'WHERE "id" = $encodedRowId '
      'LIMIT 1',
      transaction: transaction,
    );
    final owner = result.isEmpty
        ? (exists: false, spaceId: null)
        : (exists: true, spaceId: result.first[0] as int?);
    ownerCache[(tableName, rowId)] = owner;
    return owner;
  }

  Never _throwPendingIntegrityViolation({
    required int? crdtDataRowId,
    required OfflineSyncViolationType type,
    required OfflineSyncViolationOperation operation,
    required String tableName,
    required UuidValue rowId,
    required int? ownerSpaceId,
    required UuidValue incomingSpaceUuid,
    required UuidValue uuidNodeId,
    Hlc? hlc,
  }) {
    throw PendingOutboundIntegrityViolation(
      crdtDataRowId: crdtDataRowId,
      type: type,
      operation: operation,
      tableName: tableName,
      rowId: rowId,
      ownerSpaceId: ownerSpaceId,
      incomingSpaceUuid: incomingSpaceUuid,
      uuidNodeId: uuidNodeId,
      hlc: hlc,
    );
  }

  Future<Never> _recordAndThrowIntegrityViolation(
    DatabaseSession session,
    PendingOutboundIntegrityViolation pending,
  ) async {
    final ownerSpaceUuid = await _spaceUuidForNormalizedId(
      session,
      pending.ownerSpaceId,
    );
    final now = clock.now().toUtc();
    final violation = OfflineSyncIntegrityViolation(
      type: pending.type,
      domainTableName: pending.tableName,
      uuidRowId: pending.rowId,
      ownerSpaceUuid: ownerSpaceUuid,
      incomingSpaceUuid: pending.incomingSpaceUuid,
      operation: pending.operation,
      uuidNodeId: pending.uuidNodeId,
      crdtDataRowId: pending.crdtDataRowId,
      hlcDatetime: pending.hlc?.datetime,
      hlcCounter: pending.hlc?.counter,
      firstSeenAt: now,
      lastSeenAt: now,
      occurrences: 1,
    );
    final persisted = await recordOfflineSyncIntegrityViolation(
      session,
      violation: violation,
    );
    throw OfflineSyncIntegrityViolationException(persisted);
  }

  Future<UuidValue?> _spaceUuidForNormalizedId(
    DatabaseSession session,
    int? spaceId,
  ) async {
    if (spaceId == null) return null;

    final space = await OfflineSyncSpace.db.findById(session, spaceId);
    return space?.uuidSpaceId;
  }

  String _outboundColumnExpression(DatabaseSession session, Column column) {
    final identifier = '"${column.columnName.escapeIdentifier()}"';
    if (session.db.dialect == DatabaseDialect.sqlite && column is ColumnStructured) {
      return 'json($identifier)';
    }
    return identifier;
  }

  /// Temporary workaround for raw queries bypassing Serverpod's column-aware
  /// result normalization. [_outboundColumnExpression] converts SQLite JSONB to
  /// JSON text so this method can decode both JSON and JSONB before deserialization.
  ///
  /// TODO: Serverpod needs a public API for adapter-specific, column-aware decoding
  /// of raw query results across supported types and databases. Replace this helper
  /// and [_outboundColumnExpression] with that upstream API when it is available.
  dynamic _decodeStructuredValue(
    DatabaseSession session,
    Column column,
    Object? value,
  ) {
    if (session.db.dialect == DatabaseDialect.sqlite &&
        (column is ColumnStructured || column is ColumnSerializable) &&
        value is String) {
      return jsonDecode(value);
    }
    return value;
  }

  dynamic _decodeColumnValue(
    String tableName,
    String columnName,
    Object? value,
  ) {
    if (value == null) return null;

    final column = _syncTablesByName[tableName]!.columns.singleWhere(
      (column) => column.columnName == columnName,
    );
    return _serializationManager.deserialize<dynamic>(value, column.type);
  }

  static String _computeCanonicalSyncTablesSignature(List<_HashedSyncTable> tables) {
    final sortedTables = tables.toList()
      ..sort((left, right) => left.name.compareTo(right.name));

    return sortedTables
        .map((table) {
          final definition = table.definition;
          final columns = [
            if (definition != null)
              for (final column in definition.columns)
                if (column.name != 'spaceId')
                  _canonicalColumnIdentity(definition, column)
                else
                  for (final columnName in table.columnNames)
                    if (columnName != 'spaceId') columnName,
          ]..sort();
          final foreignKeys = _canonicalForeignKeys(definition);
          final uniqueIndexes = _canonicalUniqueIndexes(definition);
          return '${table.name}:'
              '${columns.join(',')}|'
              'fk[${foreignKeys.join(';')}]|'
              'uq[${uniqueIndexes.join(';')}]';
        })
        .join(';');
  }

  static String _canonicalColumnIdentity(
    TableDefinition table,
    ColumnDefinition column,
  ) {
    final releaseKind = crdtUniqueConflictReleaseKindForColumn(table, column);
    final identity =
        '${column.name}:${column.columnType.name}:${column.dartType}:'
        '${column.isNullable}:${releaseKind?.name ?? '-'}';
    final usesDeleteDefault = table.foreignKeys.any(
      (fk) =>
          fk.onDelete == ForeignKeyAction.setDefault &&
          fk.columns.contains(column.name),
    );
    if (!usesDeleteDefault) return identity;
    // Include even a null fallback so older peers cannot silently agree.
    return '$identity|setDefault:${column.projectionDefault ?? 'null'}';
  }

  static List<String> _canonicalForeignKeys(TableDefinition? definition) {
    if (definition == null) return const [];
    final entries = <String>[
      for (final fk in definition.foreignKeys)
        // Each foreign key must map all parameters.
        // ignore: no_adjacent_strings_in_list
        '${(fk.columns.toList()..sort()).join(',')}->'
            '${fk.referenceTableSchema}.${fk.referenceTable}'
            '(${(fk.referenceColumns.toList()..sort()).join(',')})'
            '|u:${fk.onUpdate?.toString() ?? '-'}'
            '|d:${fk.onDelete?.toString() ?? '-'}'
            '|m:${fk.matchType?.toString() ?? '-'}',
    ]..sort();

    return entries;
  }

  static List<String> _canonicalUniqueIndexes(TableDefinition? definition) {
    if (definition == null) return const [];

    final entries = <String>[
      for (final index in definition.indexes)
        if (index.isUnique && !index.isPrimary)
          () {
            final sortedElements = [
              for (final element in index.elements)
                '${element.type}:${element.definition}',
            ]..sort();
            return sortedElements.join(',');
          }(),
    ]..sort();

    return entries;
  }
}

extension on Map<String, dynamic> {
  /// Replaces materialized column values with authored values for sync.
  ///
  /// After local projection, the domain table stores the safe visible value
  /// while [CrdtDataAttemptedValue.value] preserves what was actually tried.
  /// Outbound sync must send the attempted value so peers can apply their own
  /// projection from the same fact.
  void applyAuthoredAttemptedValues(List<CrdtDataField>? attemptedValueFields) {
    if (attemptedValueFields == null) return;
    for (final field in attemptedValueFields) {
      final attempted = field.attemptedValue;
      if (attempted == null) continue;
      this[field.column!.name] = attempted.value;
    }
  }
}
