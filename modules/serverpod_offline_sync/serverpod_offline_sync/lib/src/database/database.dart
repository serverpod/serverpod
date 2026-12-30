// The Database type is implemented here as a test-style proxy; some lints
// flag internal Serverpod APIs used by generated code.
// ignore_for_file: invalid_use_of_internal_member

import 'dart:async';
import 'dart:collection';

import 'package:clock/clock.dart';
import 'package:meta/meta.dart';
import 'package:serverpod_database/serverpod_database.dart';
import 'package:uuid/uuid.dart';

import '../crdt/extensions.dart';
import '../crdt/merge.dart';
import '../generated/protocol.dart';
import '../spaces/membership.dart';
import '../sync/cancellation.dart';
import '../sync/diagnostics.dart';
import '../sync/engine.dart';
import '../sync/exceptions.dart';
import '../sync/integrity_violation.dart';
import 'includes.dart';
import 'merge_utils/database_helpers.dart';
import 'native_watch_effects.dart';
import 'recorder.dart';
import 'session.dart';
import 'tombstone.dart';
import 'watch_aware_database.dart';

part 'space.dart';
part 'space_transaction.dart';
part 'watch.dart';

/// Map of transaction hashes to the space they are associated with.
@internal
final spaceForTransaction = _ScopedTransactionBindings<OfflineSyncSpace>();

/// Map of transaction hashes to the authenticated user associated with them.
@internal
final userForTransaction = _ScopedTransactionBindings<UuidValue>();

/// Map of transactions to the local clock node of their acting user.
@internal
final clockNodeForTransaction = _ScopedTransactionBindings<CrdtNode>();

/// Immediate authenticated peer supplying authored facts in an inbound merge.
@internal
final sourcePeerForTransaction = _ScopedTransactionBindings<int>();

/// The first [OfflineSyncDatabase] created around each delegate database.
///
/// A proxy in front of an [OfflineSyncDatabase], such as the database that
/// `serverpod_test` gives its sessions, hides it but forwards
/// [Database.analyzer], whose `database` is the delegate. This leads from the
/// delegate back to the [OfflineSyncDatabase].
@internal
final offlineSyncDatabaseByDelegate = Expando<OfflineSyncDatabase>();

/// Database proxy that runs insert/update/delete ORM operations inside a
/// transaction to record each change in the CRDT tables.
class OfflineSyncDatabase implements Database {
  /// Creates a CRDT-aware database wrapper around the inner database.
  OfflineSyncDatabase(
    Database delegate, {

    /// The list of tables to sync with CRDT.
    required List<Table> syncTables,

    /// Shared CRDT database metadata.
    OfflineSyncDatabaseContext? context,

    /// Maximum number of merge changes sent in one sync stream message.
    int syncBatchSize = OfflineSyncEngine.defaultSyncBatchSize,

    /// Optional throttle between continuous sync rounds.
    Duration continuousSyncInterval = OfflineSyncEngine.defaultContinuousSyncInterval,

    /// The user ID to use for all CRDT operations. This should only be used for
    /// databases operating on the client side, where all data is for the same user.
    /// Otherwise, the user ID must be passed through the transaction.
    UuidValue? persistentUserId,
  }) : this._(
         delegate,
         context ??
             OfflineSyncDatabaseContext(
               syncTables: syncTables,
               serializationManager: delegate.serializationManager,
             ),
         syncTables: syncTables,
         syncBatchSize: syncBatchSize,
         continuousSyncInterval: continuousSyncInterval,
         persistentUserId: persistentUserId,
       );

  OfflineSyncDatabase._(
    this._delegate,
    this._context, {
    required this._syncTables,
    required this._syncBatchSize,
    required this._continuousSyncInterval,
    required UuidValue? persistentUserId,
  }) : _recorder = CrdtMutationRecorder(
         _delegate,
         context: _context,
         persistentUserId: persistentUserId,
       ),
       _passThrough = WatchAwareDatabase(_delegate, _context) {
    offlineSyncDatabaseByDelegate[_delegate] ??= this;
  }

  final Database _delegate;

  /// Receives the calls Offline Sync passes through without tracking.
  final WatchAwareDatabase _passThrough;
  final OfflineSyncDatabaseContext _context;
  final List<Table> _syncTables;
  final int _syncBatchSize;
  final Duration _continuousSyncInterval;

  final CrdtMutationRecorder _recorder;

  late final _sync = OfflineSyncEngine(
    syncTables: _syncTables,
    serializationManager: serializationManager,
    syncBatchSize: _syncBatchSize,
    continuousSyncInterval: _continuousSyncInterval,
    databaseContext: _context,
  );

  /// Initializes the CRDT database.
  Future<void> initialize() async {
    await _recorder.initialize();
  }

  /// Initializes lazily before opening a snapshot, preserving live caches.
  @internal
  Future<void> ensureInitialized() => _ensureInitialized();

  Future<void> _ensureInitialized() async {
    await _recorder.ensureInitialized();
  }

  /// The hash describing the synchronized schema configured for this database.
  String get syncTablesHash => _sync.currentSyncTablesHash;

  /// Returns the identifier of the effective user's local clock node.
  Future<UuidValue> currentNodeId({UuidValue? userId}) async {
    await _ensureInitialized();
    final effectiveUserId = await _requireUserId(userId);
    final node = await _recorder.getOrCreateUserNode(effectiveUserId);
    return node.uuidNodeId;
  }

  /// Runs a symmetric CRDT sync session over a bidirectional event stream.
  Stream<OfflineSyncStreamEvent> sync({
    required Stream<OfflineSyncStreamEvent> inbound,
    required OfflineSyncPeerMode mode,
    UuidValue? userId,
    bool once = false,
    OfflineSyncOnMergeSuccess? onMergeSuccess,
  }) async* {
    await _ensureInitialized();
    final effectiveUserId = await _requireUserId(userId);
    yield* _sync.sync(
      _delegate.session,
      userId: effectiveUserId,
      inbound: inbound,
      once: once,
      onMergeSuccess: onMergeSuccess,
      mode: mode,
    );
  }

  /// Merges remote CRDT changes into [spaceId] as the local [userId].
  ///
  /// [userId] defaults to the persistent user and [spaceId] to that user's
  /// personal space. The merge advances [userId]'s clock and keeps each fact's
  /// source node. Set [requireWriteAccess] when accepting a follower upload.
  /// The role is checked after admission and locked until the merge commits.
  /// Trusted replication into a follower can write its read-only spaces.
  ///
  /// When the sender is on an older version of the application, set
  /// [columnsUnknownToSender] to the columns of each table that it doesn't have.
  /// A row it inserts again keeps their values, as with
  /// [CrdtMergeInsert.unwrittenColumns].
  ///
  /// If [cancellation] is requested before the merge callback finishes, the merge
  /// rolls back and throws [OfflineSyncCancelledException]. The transaction
  /// boundary waits for cleanup; cancellation does not interrupt an executing
  /// SQL statement or undo a transaction already committing.
  ///
  /// Returns an immutable, conservative set of domain tables affected by this
  /// committed merge, including indirect visibility projections. Replayed or
  /// clock-only merges return an empty set.
  Future<Set<String>> mergeChanges(
    CrdtMergeSet mergeSet, {
    UuidValue? userId,
    UuidValue? spaceId,
    OfflineSyncCancellation? cancellation,
    bool requireWriteAccess = false,
    int? sourcePeerId,
    int? receivedRevision,
    Set<String> Function(String tableName)? columnsUnknownToSender,
  }) async {
    if (mergeSet.isEmpty && receivedRevision == null) return const {};
    if (receivedRevision != null && (sourcePeerId == null || receivedRevision < 0)) {
      throw ArgumentError('A received revision requires an authenticated peer.');
    }
    cancellation?.throwIfCancelled();
    await _ensureInitialized();

    final effectiveUserId =
        userId ??
        _recorder.persistentUserId ??
        (throw StateError(
          'A user ID is required when merging changes without a persistent user.',
        ));
    final effectiveSpaceId = spaceId ?? effectiveUserId;
    return OfflineSyncDiagnostics.measure(
      'merge',
      () => _context.runMerge(effectiveUserId, effectiveSpaceId, () async {
        cancellation?.throwIfCancelled();
        // Source nodes are shared by every space; commit them before locking.
        await OfflineSyncDiagnostics.measure(
          'merge.prepareSources',
          () => _recorder.ensureSourceNodes({
            for (final change in mergeSet) change.uuidNodeId,
          }),
        );
        cancellation?.throwIfCancelled();
        try {
          return await _transactionAs<Set<String>>(
            effectiveUserId,
            effectiveSpaceId,
            (tx) async {
              if (requireWriteAccess && mergeSet.isNotEmpty) {
                await _assertMergeWriteAccess(
                  mergeSet.first,
                  effectiveUserId,
                  effectiveSpaceId,
                  tx,
                );
              }
              if (sourcePeerId != null) sourcePeerForTransaction[tx] = sourcePeerId;
              try {
                await _recorder.mergeChanges(
                  mergeSet,
                  tx,
                  receivedRevision: receivedRevision,
                  columnsUnknownToSender: columnsUnknownToSender,
                );
              } finally {
                sourcePeerForTransaction.remove(tx);
              }
              return _context.watchEffects.affectedTables(tx);
            },
            authoring: false,
            cancellation: cancellation,
          );
        } on OfflineSyncIntegrityViolationException catch (exception) {
          final persistedViolation = await recordOfflineSyncIntegrityViolation(
            _delegate.session,
            violation: exception.violation,
          );
          throw OfflineSyncIntegrityViolationException(persistedViolation);
        }
      }, cancellation: cancellation),
      data: {
        'userId': effectiveUserId.toString(),
        'spaceId': effectiveSpaceId.toString(),
        'changes': mergeSet.length,
        'rows': {
          for (final change in mergeSet) (change.tableName, change.uuidRowId),
        }.length,
      },
    );
  }

  Future<void> _assertMergeWriteAccess(
    CrdtMergeChange change,
    UuidValue userId,
    UuidValue spaceId,
    Transaction transaction,
  ) async {
    if (userId == spaceId) return;
    final membership = await OfflineSyncSpaceMember.db.findFirstRow(
      _delegate.session,
      where: (t) =>
          t.userUuid.equals(userId) &
          t.spaceId.equals(spaceForTransaction[transaction]!.id),
      transaction: transaction,
      lockMode: LockMode.forNoKeyUpdate,
    );
    if (membership?.role.canWrite ?? false) return;

    final now = clock.now().toUtc();
    throw OfflineSyncIntegrityViolationException(
      OfflineSyncIntegrityViolation(
        type: OfflineSyncViolationType.unauthorizedWrite,
        domainTableName: change.tableName,
        uuidRowId: change.uuidRowId,
        ownerSpaceUuid: null,
        incomingSpaceUuid: spaceId,
        operation: switch (change) {
          CrdtMergeInsert() => OfflineSyncViolationOperation.mergeInsert,
          CrdtMergeUpdate() => OfflineSyncViolationOperation.mergeUpdate,
          CrdtMergeDelete() => OfflineSyncViolationOperation.mergeDelete,
        },
        uuidNodeId: change.uuidNodeId,
        crdtDataRowId: null,
        hlcDatetime: change.hlcDatetime,
        hlcCounter: change.hlcCounter,
        firstSeenAt: now,
        lastSeenAt: now,
        occurrences: 1,
      ),
    );
  }

  @override
  DatabaseAnalyzer get analyzer => _delegate.analyzer;

  @override
  DatabaseDialect get dialect => _delegate.dialect;

  @override
  DatabaseSerializationManager get serializationManager =>
      _delegate.serializationManager;

  /// Merges [where] with the CRDT visibility predicates scoped to the queried
  /// tables and the user associated with [transaction] (or the persistent user).
  ///
  /// Read filters are membership-wide. Write filters stay pinned to the acting
  /// space so mutations cannot cross space boundaries.
  Future<Expression?> _whereVisibleWithTombstone<T extends TableRow>(
    Expression? where,
    Include? include,
    Transaction? transaction, {
    required bool membershipWide,
  }) async {
    if (include == null && !_recorder.isCrdtTracked<T>()) return where;

    final spaceIds = await _spaceIdsForQueries(
      transaction,
      membershipWide: membershipWide,
    );
    return mergeWhereWithTombstone<T>(
      serializationManager,
      where,
      include,
      tableIdForName: _recorder.tableIdForName,
      spaceIds: () => spaceIds,
    );
  }

  /// Watches committed SQLite rows with the same visibility as [find].
  ///
  /// The first subscription waits for schema reconciliation and projection repair.
  ///
  /// Membership is evaluated by SQL on every execution, including nested list
  /// queries. The caller's include graph is never modified. Watches use the
  /// persistent user, or admin visibility when no persistent user is configured;
  /// they do not inherit a transaction's user or acting space.
  ///
  /// Like Serverpod's watch, this is unsupported on PostgreSQL. Raw SQL in caller
  /// expressions still requires [alsoTriggerOnTables] for its dependencies.
  ///
  /// Results refresh when queried rows or relationships change, including when
  /// rows become hidden or visible or the user's access to a space changes.
  /// Unrelated changes may be skipped. The stream can still emit unchanged
  /// results, for example after writing the same values or changing another
  /// row in a queried table.
  ///
  /// If your app changes Offline Sync metadata outside these write methods, set
  /// [OfflineSyncDatabaseContext.filterMetadataChanges] to false so watches
  /// continue to reflect those changes.
  @override
  Stream<List<T>> watch<T extends TableRow>({
    Expression? where,
    int? limit,
    int? offset,
    Column? orderBy,
    List<Column>? orderByList,
    Include? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<Table>? alsoTriggerOnTables,
  }) => _watch<T>(
    where: where,
    limit: limit,
    offset: offset,
    orderBy: orderBy,
    orderByList: orderByList,
    include: include,
    throttle: throttle,
    alsoTriggerOnTables: alsoTriggerOnTables,
  );

  /// Delegates raw watches without adding CRDT visibility or membership filters.
  /// Callers own the SQL and its [triggerOnTables] dependencies.
  @override
  Stream<DatabaseResult> unsafeWatch(
    String query, {
    QueryParameters? parameters,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<String>? triggerOnTables,
  }) => _delegate.unsafeWatch(
    query,
    parameters: parameters,
    throttle: throttle,
    triggerOnTables: triggerOnTables,
  );

  @override
  Future<List<T>> find<T extends TableRow>({
    Expression? where,
    int? limit,
    int? offset,
    Column? orderBy,
    List<Column>? orderByList,
    Transaction? transaction,
    Include? include,
    LockMode? lockMode,
    LockBehavior? lockBehavior,
  }) async {
    final queryInclude = copyInclude(include);
    await _ensureInitialized();
    final result = await _delegate.find<T>(
      where: await _whereVisibleWithTombstone<T>(
        where,
        queryInclude,
        transaction,
        membershipWide: true,
      ),
      limit: limit,
      offset: offset,
      orderBy: orderBy,
      orderByList: orderByList,
      transaction: transaction,
      include: queryInclude,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
    return _stripSpaceIdFromSpaceScopedRead(result, queryInclude, transaction);
  }

  @override
  Future<T?> findById<T extends TableRow>(
    Object id, {
    Transaction? transaction,
    Include? include,
    LockMode? lockMode,
    LockBehavior? lockBehavior,
  }) async {
    final queryInclude = copyInclude(include);
    await _ensureInitialized();
    final table = serializationManager.getTableForType(T);
    final where = table?.id.equals(id);
    final result = await _delegate.findFirstRow<T>(
      where: await _whereVisibleWithTombstone<T>(
        where,
        queryInclude,
        transaction,
        membershipWide: true,
      ),
      transaction: transaction,
      include: queryInclude,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
    if (result == null) return null;
    return _stripSpaceIdFromSpaceScopedRead([result], queryInclude, transaction).single;
  }

  @override
  Future<T?> findFirstRow<T extends TableRow>({
    Expression? where,
    int? offset,
    Column? orderBy,
    List<Column>? orderByList,
    Transaction? transaction,
    Include? include,
    LockMode? lockMode,
    LockBehavior? lockBehavior,
  }) async {
    final queryInclude = copyInclude(include);
    await _ensureInitialized();
    final result = await _delegate.findFirstRow<T>(
      where: await _whereVisibleWithTombstone<T>(
        where,
        queryInclude,
        transaction,
        membershipWide: true,
      ),
      offset: offset,
      orderBy: orderBy,
      orderByList: orderByList,
      transaction: transaction,
      include: queryInclude,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
    if (result == null) return null;
    return _stripSpaceIdFromSpaceScopedRead([result], queryInclude, transaction).single;
  }

  /// Runs a tracked write under the acting user's clock lock, taken before the
  /// write's savepoint so rolling it back keeps the lock.
  Future<R> _runTrackedWrite<R>(
    Transaction? transaction,
    TransactionFunction<R> action,
  ) {
    if (transaction != null) {
      _spaceTransactionContexts[transaction]?._assertScopeAccess();
    }
    if (transaction == null) {
      // The write owns its transaction, so its scope stores the clock.
      return _context.runTransaction(
        _delegate,
        (tx) => _recorder.withUserClock(tx, (tx) async {
          await _recorder.lockUserClock(tx);
          return action(tx);
        }),
        uncertain: false,
      );
    }

    // An enclosing scope stores the clock at its end. Otherwise the caller may
    // catch a failure and still commit, so store it inside the savepoint.
    final storesOwnClock = !_recorder.hasActiveUserClock(transaction);
    return _recorder.withUserClock(transaction, (tx) async {
      await _recorder.lockUserClock(tx);
      return _context.watchEffects.isolate(_delegate, tx, (tx) async {
        final result = await action(tx);
        if (storesOwnClock) await _recorder.persistUserClock(tx);
        return result;
      });
    });
  }

  @override
  Future<List<T>> insert<T extends TableRow>(
    List<T> rows, {
    Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    if (rows.isEmpty) return [];
    await _ensureInitialized();
    if (!_recorder.isCrdtTracked<T>(rows.first.table)) {
      return _passThrough.insert<T>(
        rows,
        transaction: transaction,
        ignoreConflicts: ignoreConflicts,
        noReturn: noReturn,
      );
    }
    return _runTrackedWrite(
      transaction,
      (tx) async {
        final prepared = _prepareRowsForInsert(rows, tx);
        final deletedRowIds = await _recorder.deletedRowIds(prepared.rows, tx);
        final rowsToInsert = [
          for (final row in prepared.rows)
            if (!deletedRowIds.contains(row.id)) row,
        ];
        final plannedInsert = await _recorder.planLocalInserts(rowsToInsert, tx);

        // Tracked rows can only skip RETURNING when the prepared rows are
        // exactly what gets inserted: every id is caller-provided and a
        // conflict throws instead of silently dropping rows.
        final skipReturn =
            noReturn && !ignoreConflicts && !rows.any((row) => row.id == null);

        final result = plannedInsert.rows.isEmpty
            ? <T>[]
            : await insertWithExplicitNulls<T>(
                _delegate,
                plannedInsert.rows,
                explicitNulls: {
                  for (final row in plannedInsert.rows)
                    if ({
                          for (final column in row.table.crdtSyncableColumns)
                            if (column.hasDefault &&
                                row.id != null &&
                                plannedInsert.attempts.containsKey((
                                  row.table.tableName,
                                  row.id as UuidValue,
                                  column.columnName,
                                )) &&
                                (row.toJsonForDatabase() as Map)[column.columnName] ==
                                    null)
                              column.columnName,
                        }
                        case final columns when columns.isNotEmpty)
                      row.id as UuidValue: columns,
                },
                transaction: tx,
                ignoreConflicts: ignoreConflicts,
                noReturn: skipReturn,
              );

        final insertedRows = skipReturn ? plannedInsert.rows : result;
        await _recorder.afterInsert<T>(
          insertedRows,
          tx,
          attempts: plannedInsert.attempts,
        );

        final reinsertedRows = await _reinsertTombstonedRows(
          prepared.rows,
          insertedRows,
          tx,
          deletedRowIds: deletedRowIds,
        );
        if (noReturn) return <T>[];

        final affectedRows = _orderAffectedRows(
          prepared.rows,
          insertedRows,
          reinsertedRows,
        );
        _stripStampedRows(affectedRows, prepared);
        return affectedRows;
      },
    );
  }

  @override
  Future<T> insertRow<T extends TableRow>(
    T row, {
    Transaction? transaction,
  }) async {
    return (await insert<T>([row], transaction: transaction)).single;
  }

  @override
  Future<List<T>> upsert<T extends TableRow>(
    List<T> rows, {
    required List<Column> conflictColumns,
    List<Column>? updateColumns,
    Expression? updateWhere,
    Transaction? transaction,
    bool noReturn = false,
  }) async {
    if (rows.isEmpty) return [];
    await _ensureInitialized();
    if (!_recorder.isCrdtTracked<T>(rows.first.table)) {
      return _passThrough.upsert<T>(
        rows,
        conflictColumns: conflictColumns,
        updateColumns: updateColumns,
        updateWhere: updateWhere,
        transaction: transaction,
        noReturn: noReturn,
      );
    }
    return _runTrackedWrite(
      transaction,
      (tx) async {
        final prepared = _prepareRowsForInsert(rows, tx);
        final unwrittenBefore = await _recorder.readUnwrittenFields(
          prepared.rows,
          updateColumns,
          tx,
          conflictColumns: conflictColumns,
        );
        final planningRows = _recorder.withForeignKeyInsertDefaults(prepared.rows);
        final projection = await _recorder.prepareLocalUpsert(
          planningRows,
          conflictColumns,
          updateColumns,
          tx,
        );

        // CRDT metadata needs the affected rows even when the public call uses
        // noReturn, because inserted rows may have database-generated ids.
        final result = await _delegate.upsert<T>(
          prepared.rows,
          conflictColumns: conflictColumns,
          updateColumns: updateColumns,
          updateWhere: await _whereVisibleWithTombstone<T>(
            updateWhere,
            null,
            tx,
            membershipWide: false,
          ),
          transaction: tx,
        );

        final reinsertedRows = await _reinsertTombstonedRows(
          prepared.rows,
          result,
          tx,
        );

        final insertedRows = await _rowsWithoutCrdtMetadata(result, tx);
        await _recorder.afterInsert(insertedRows, tx);

        final insertedRowIds = {
          for (final row in insertedRows)
            if (row.id is UuidValue) row.id as UuidValue,
        };
        final updatedRows = [
          for (final row in result)
            if (row.id is! UuidValue || !insertedRowIds.contains(row.id)) row,
        ];
        await _recorder.afterUpdate(
          updatedRows,
          updateColumns,
          tx,
          projectionUnchanged: projection.projectionUnchanged,
          domainBeforeUpsert: projection.domain,
          upsertInputs: updateColumns == null && projection.domain.isNotEmpty
              ? _recorder.upsertInputsByRow(
                  suppliedRows: prepared.rows,
                  databaseRows: planningRows,
                  updatedRows: updatedRows,
                  conflictColumns: conflictColumns,
                )
              : const {},
          upsertConflictColumns: conflictColumns.map((c) => c.columnName).toSet(),
          unwrittenBefore: unwrittenBefore,
        );
        if (noReturn) return <T>[];
        _stripStampedRows(result, prepared);
        for (final row in reinsertedRows) {
          final rowId = row.id;
          if (rowId == null || !prepared.explicitRowIds.contains(rowId)) {
            _stripSpaceId(row);
          }
        }
        return [...result, ...reinsertedRows];
      },
    );
  }

  /// Reinserts upserted rows whose conflict target is a tombstoned row.
  ///
  /// The visibility filter merged into `updateWhere` keeps the delegate upsert
  /// from updating hidden rows, so they come back missing from [result]. From
  /// the caller's perspective a deleted row does not exist, so the upsert must
  /// behave as an insert: the domain row is overwritten with the incoming
  /// values — ignoring `updateColumns` and `updateWhere` — and the tombstone
  /// is lifted, mirroring the [insertRow] reinsert path.
  Future<List<T>> _reinsertTombstonedRows<T extends TableRow>(
    List<T> preparedRows,
    List<T> result,
    Transaction transaction, {
    Set<UuidValue>? deletedRowIds,
  }) async {
    final returnedIds = <Object>{
      for (final row in result)
        if (row.id != null) row.id as Object,
    };

    final missingRows = [
      for (final row in preparedRows)
        if (row.id case final rowId? when !returnedIds.contains(rowId)) row,
    ];
    deletedRowIds ??= await _recorder.deletedRowIds(missingRows, transaction);
    final rowsToReinsert = [
      for (final row in missingRows)
        if (deletedRowIds.contains(row.id)) row,
    ];
    if (rowsToReinsert.isEmpty) return [];
    // Hidden targets were filtered out of the delegate's upsert results, so
    // its duplicate-target check cannot see these restorations. Check the
    // submitted identities before turning them into ordinary updates.
    if (rowsToReinsert.map((row) => row.id).toSet().length != rowsToReinsert.length) {
      throw DatabaseQueryException(
        'ON CONFLICT DO UPDATE command cannot affect row a second time',
        code: switch (dialect) {
          DatabaseDialect.postgres => PgErrorCode.cardinalityViolation,
          DatabaseDialect.sqlite => SqliteErrorCode.integrityConstraintViolation,
        },
      );
    }

    // Planning a restore can already write its values.
    final unwrittenBefore = await _recorder.readUnwrittenFields(
      rowsToReinsert,
      null,
      transaction,
    );
    final plannedReinserts = await _recorder.planLocalUpdates(
      rowsToReinsert,
      null,
      transaction,
      restoring: true,
    );
    final reinsertedRows = await _delegate.update<T>(
      plannedReinserts.rows,
      transaction: transaction,
    );
    await _recorder.afterReinsert(
      reinsertedRows,
      transaction,
      unwrittenBefore: unwrittenBefore,
    );
    return reinsertedRows;
  }

  List<T> _orderAffectedRows<T extends TableRow>(
    List<T> preparedRows,
    List<T> insertedRows,
    List<T> reinsertedRows,
  ) {
    if (insertedRows.length + reinsertedRows.length != preparedRows.length) {
      return [...insertedRows, ...reinsertedRows];
    }

    final reinsertedIds = {for (final row in reinsertedRows) row.id};
    final inserted = insertedRows.iterator;
    final reinserted = reinsertedRows.iterator;
    return [
      for (final row in preparedRows)
        reinsertedIds.contains(row.id)
            ? (reinserted..moveNext()).current
            : (inserted..moveNext()).current,
    ];
  }

  Future<List<T>> _rowsWithoutCrdtMetadata<T extends TableRow>(
    List<T> rows,
    Transaction transaction,
  ) async {
    if (rows.isEmpty) return [];

    final rowIds = {
      for (final row in rows)
        if (row.id is UuidValue) row.id as UuidValue,
    };
    if (rowIds.isEmpty) return [];

    final tableId = _recorder.tableIdForName(rows.first.table.tableName)!;
    final spaceId = _requireEffectiveSpace(transaction).id!;
    final crdtRows = await CrdtDataRow.db.find(
      _delegate.session,
      where: (t) =>
          t.spaceId.equals(spaceId) &
          t.tblId.equals(tableId) &
          t.uuidRowId.inSet(rowIds),
      transaction: transaction,
    );
    final existingRowIds = crdtRows.map((row) => row.uuidRowId).toSet();

    return [
      for (final row in rows)
        if (row.id is UuidValue && !existingRowIds.contains(row.id)) row,
    ];
  }

  @override
  Future<T?> upsertRow<T extends TableRow>(
    T row, {
    required List<Column> conflictColumns,
    List<Column>? updateColumns,
    Expression? updateWhere,
    Transaction? transaction,
  }) async {
    await _ensureInitialized();
    final result = await upsert<T>(
      [row],
      conflictColumns: conflictColumns,
      updateColumns: updateColumns,
      updateWhere: updateWhere,
      transaction: transaction,
    );
    if (result.length > 1) {
      throw DatabaseUnexpectedResultException(
        'Failed to upsert row, affected number of rows is ${result.length} != 1',
      );
    }
    return result.firstOrNull;
  }

  @override
  Future<List<T>> update<T extends TableRow>(
    List<T> rows, {
    List<Column>? columns,
    Transaction? transaction,
    bool noReturn = false,
  }) async {
    if (rows.isEmpty) return [];
    await _ensureInitialized();
    if (!_recorder.isCrdtTracked<T>(rows.first.table)) {
      return _passThrough.update<T>(
        rows,
        columns: columns,
        transaction: transaction,
        noReturn: noReturn,
      );
    }
    return _runTrackedWrite(
      transaction,
      (tx) async {
        final unwrittenBefore = await _recorder.readUnwrittenFields(rows, columns, tx);
        final plannedUpdates = await _recorder.planLocalUpdates(rows, columns, tx);
        final updatedRows = [
          for (final row in plannedUpdates.rows)
            await _updateRowWithoutRecording(
              row,
              stripSpaceId: _shouldStripReturnedSpaceId(row, tx),
              transaction: tx,
              columns: columns,
            ),
        ];

        await _recorder.afterUpdate(
          updatedRows,
          columns,
          tx,
          projectionUnchanged: plannedUpdates.projectionUnchanged,
          projectionRows: plannedUpdates.projectionRows,
          unwrittenBefore: unwrittenBefore,
        );
        return noReturn ? <T>[] : updatedRows;
      },
    );
  }

  @override
  Future<T> updateRow<T extends TableRow>(
    T row, {
    List<Column>? columns,
    Transaction? transaction,
  }) async {
    await _ensureInitialized();
    if (!_recorder.isCrdtTracked<T>(row.table)) {
      return _passThrough.updateRow<T>(
        row,
        columns: columns,
        transaction: transaction,
      );
    }
    return _runTrackedWrite(
      transaction,
      (tx) async {
        final unwrittenBefore = await _recorder.readUnwrittenFields([row], columns, tx);
        final plannedUpdates = await _recorder.planLocalUpdates([row], columns, tx);
        final stripSpaceId = _shouldStripReturnedSpaceId(row, tx);
        final updatedRow = await _updateRowWithoutRecording(
          plannedUpdates.rows.single,
          stripSpaceId: stripSpaceId,
          transaction: tx,
          columns: columns,
        );

        await _recorder.afterUpdate(
          [updatedRow],
          columns,
          tx,
          projectionUnchanged: plannedUpdates.projectionUnchanged,
          projectionRows: plannedUpdates.projectionRows,
          unwrittenBefore: unwrittenBefore,
        );
        return updatedRow;
      },
    );
  }

  Future<T> _updateRowWithoutRecording<T extends TableRow>(
    T row, {
    required Transaction transaction,
    required bool stripSpaceId,
    List<Column>? columns,
  }) async {
    final values = row.toJsonForDatabase() as Map<String, dynamic>;
    final columnValues = (columns ?? row.table.managedColumns).crdtSyncableColumns
        .map((c) => ColumnValue(c, values[c.columnName]))
        .toList();

    final where = row.table.id.equals(row.id);
    final updatedRows = await _delegate.updateWhere<T>(
      columnValues: columnValues,
      where: (await _whereVisibleWithTombstone<T>(
        where,
        null,
        transaction,
        membershipWide: false,
      ))!,
      transaction: transaction,
    );

    if (updatedRows.isEmpty) {
      throw DatabaseUnexpectedResultException(
        'Failed to update row, no rows updated',
      );
    }

    final updatedRow = updatedRows.single;
    if (stripSpaceId) _stripSpaceId(updatedRow);
    return updatedRow;
  }

  @override
  Future<T?> updateById<T extends TableRow>(
    Object id, {
    required List<ColumnValue> columnValues,
    Transaction? transaction,
  }) async {
    await _ensureInitialized();
    final table = serializationManager.getTableForType(T);
    if (table == null) return null;

    final updatedRows = await updateWhere<T>(
      columnValues: columnValues,
      where: table.id.equals(id),
      transaction: transaction,
    );

    if (updatedRows.isEmpty) return null;
    return updatedRows.single;
  }

  @override
  Future<List<T>> updateWhere<T extends TableRow>({
    required List<ColumnValue> columnValues,
    required Expression where,
    int? limit,
    int? offset,
    Column? orderBy,
    List<Column>? orderByList,
    Transaction? transaction,
    bool noReturn = false,
  }) async {
    await _ensureInitialized();
    if (!_recorder.isCrdtTracked<T>()) {
      return _passThrough.updateWhere<T>(
        columnValues: columnValues,
        where: where,
        limit: limit,
        offset: offset,
        orderBy: orderBy,
        orderByList: orderByList,
        transaction: transaction,
        noReturn: noReturn,
      );
    }

    _assertNoSpaceIdColumnValues<T>(columnValues);
    return _runTrackedWrite(
      transaction,
      (tx) async {
        final scopedWhere = (await _whereVisibleWithTombstone<T>(
          where,
          null,
          tx,
          membershipWide: false,
        ))!;
        final columns = columnValues.map((e) => e.column).toList();
        final plan = await _recorder.planLocalUpdateWhere<T>(
          columns,
          scopedWhere,
          tx,
          limit: limit,
          offset: offset,
          orderBy: orderBy,
          orderByList: orderByList,
        );
        final selectedWhere = plan == null
            ? scopedWhere
            : serializationManager.getTableForType(T)!.id.inSet(plan.rowIds);
        final result = await _delegate.updateWhere<T>(
          columnValues: columnValues,
          where: selectedWhere,
          limit: plan == null ? limit : null,
          offset: plan == null ? offset : null,
          orderBy: orderBy,
          orderByList: orderByList,
          transaction: tx,
        );

        _recorder.validateAuthoredRows(result, columns);
        await _recorder.afterUpdate(
          result,
          columns,
          tx,
          authoredColumnValues: true,
          projectionRows: plan?.projectionRows ?? const {},
        );
        if (noReturn) return <T>[];
        result.forEach(_stripSpaceId);
        return result;
      },
    );
  }

  @override
  Future<List<T>> delete<T extends TableRow>(
    List<T> rows, {
    Column? orderBy,
    List<Column>? orderByList,
    Transaction? transaction,
    bool noReturn = false,
  }) async {
    if (rows.isEmpty) return [];
    await _ensureInitialized();
    return deleteWhere<T>(
      where: rows.first.table.id.inSet(
        rows.map((row) => row.id).castToIdType().toSet(),
      ),
      orderBy: orderBy,
      orderByList: orderByList,
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  @override
  Future<T> deleteRow<T extends TableRow>(
    T row, {
    Transaction? transaction,
  }) async {
    await _ensureInitialized();
    final deletedRows = await deleteWhere<T>(
      where: row.table.id.equals(row.id),
      transaction: transaction,
    );

    if (deletedRows.isEmpty) {
      throw DatabaseUnexpectedResultException(
        'Failed to delete row, no rows deleted.',
      );
    }

    return deletedRows.single;
  }

  @override
  Future<List<T>> deleteWhere<T extends TableRow>({
    required Expression where,
    Column? orderBy,
    List<Column>? orderByList,
    Transaction? transaction,
    bool noReturn = false,
  }) async {
    await _ensureInitialized();
    if (!_recorder.isCrdtTracked<T>()) {
      return _passThrough.deleteWhere<T>(
        where: where,
        orderBy: orderBy,
        orderByList: orderByList,
        transaction: transaction,
        noReturn: noReturn,
      );
    }

    return _runTrackedWrite(
      transaction,
      (tx) async {
        final rows = await _delegate.find<T>(
          where: await _whereVisibleWithTombstone<T>(
            where,
            null,
            tx,
            membershipWide: false,
          ),
          orderBy: orderBy,
          orderByList: orderByList,
          transaction: tx,
        );

        await _recorder.insteadOfDelete<T>(rows, tx);
        if (noReturn) return <T>[];
        return _stripSpaceIdFromSpaceScopedRead(rows, null, tx);
      },
    );
  }

  @override
  Future<int> count<T extends TableRow>({
    Expression? where,
    int? limit,
    bool useCache = true,
    Transaction? transaction,
  }) async {
    await _ensureInitialized();
    return _delegate.count<T>(
      where: await _whereVisibleWithTombstone<T>(
        where,
        null,
        transaction,
        membershipWide: true,
      ),
      limit: limit,
      useCache: useCache,
      transaction: transaction,
    );
  }

  @override
  Future<void> lockRows<T extends TableRow>({
    required Expression where,
    required LockMode lockMode,
    required Transaction transaction,
    LockBehavior lockBehavior = LockBehavior.wait,
  }) async {
    await _ensureInitialized();
    return _delegate.lockRows<T>(
      where: (await _whereVisibleWithTombstone<T>(
        where,
        null,
        transaction,
        membershipWide: false,
      ))!,
      lockMode: lockMode,
      transaction: transaction,
      lockBehavior: lockBehavior,
    );
  }

  @override
  Future<R> transaction<R>(
    TransactionFunction<R> transactionFunction, {
    TransactionSettings? settings,
  }) async {
    // Do not initialize CRDT here. Serverpod runs database migrations inside
    // [transaction] before CRDT tables exist. Callers that need CRDT state
    // ([transactionForUser], mutating ORM methods) initialize explicitly.
    // Callers can roll back savepoints created before the first tracked write,
    // releasing its locks. Each write must reload and store its own clock;
    // only the explicitly bound APIs can safely share prelocked clock state.
    return _context.runTransaction(
      _delegate,
      transactionFunction,
      settings: settings,
      verifySavepoints: true,
    );
  }

  /// Executes the [transactionFunction] in a transaction with the provided [userId].
  ///
  /// Without [spaceId], writes act in the user's personal space. With [spaceId],
  /// [userId] stays the authenticated identity and [spaceId] is the space being
  /// acted in; the pair is checked before the transaction starts.
  ///
  /// The transaction locks [userId]'s clock and then the space before the
  /// callback runs, even for reads, so other transactions of that user and
  /// writes in that space wait for it. Under REPEATABLE READ, one that waited
  /// may fail with a serialization error instead.
  ///
  /// Do not await another transaction for the same user or space inside the
  /// callback: the two would deadlock.
  Future<R> transactionForUser<R>(
    UuidValue userId,
    TransactionFunction<R> transactionFunction, {
    UuidValue? spaceId,
    TransactionSettings? settings,
  }) async {
    await _ensureInitialized();
    final effectiveSpaceId = spaceId ?? userId;
    await _assertCanActInSpace(userId, effectiveSpaceId);

    return _transactionAs(
      userId,
      effectiveSpaceId,
      transactionFunction,
      authoring: true,
      settings: settings,
    );
  }

  /// Runs [action] as [userId] in [spaceId], locking both before it starts.
  ///
  /// The space, clock and participation rows commit beforehand, so a rollback
  /// keeps them.
  Future<R> _transactionAs<R>(
    UuidValue userId,
    UuidValue spaceId,
    TransactionFunction<R> action, {
    required bool authoring,
    TransactionSettings? settings,
    OfflineSyncCancellation? cancellation,
  }) async {
    final space = await _recorder.getOrCreateSpace(spaceId);
    final clockNode = await _recorder.getOrCreateUserNode(userId);
    if (authoring) await _recorder.ensureParticipation(space, clockNode);

    return _context.runTransaction<R>(
      _delegate,
      (tx) async {
        Future<R> run() async {
          try {
            spaceForTransaction[tx] = space;
            userForTransaction[tx] = userId;
            clockNodeForTransaction[tx] = clockNode;
            return await _recorder.withUserClock(tx, (tx) async {
              await _recorder.lockUserClock(tx);
              return action(tx);
            });
          } finally {
            spaceForTransaction.remove(tx);
            userForTransaction.remove(tx);
            clockNodeForTransaction.remove(tx);
          }
        }

        return cancellation == null ? run() : cancellation.run(tx, run);
      },
      settings: settings,
      uncertain: authoring,
    );
  }

  /// Executes [action] as [userId] in one local transaction across [spaceIds].
  ///
  /// Prepares the declared spaces and their user-clock participation before
  /// opening the transaction. Preparation survives a domain rollback. Locks the
  /// user's clock and then all declared spaces in ID order before [action].
  /// Do not await another transaction for this user or these spaces inside it.
  ///
  /// Tracked reads and writes require an active, awaited [OfflineSyncSpacesTransaction.runForSpace]
  /// callback. Nested scopes use savepoints; membership is rechecked in each
  /// scope. Remote replicas sync spaces independently, so atomicity is local.
  Future<R> transactionForSpaces<R>(
    UuidValue userId,
    Set<UuidValue> spaceIds,
    Future<R> Function(OfflineSyncSpacesTransaction spaces) action, {
    TransactionSettings? settings,
  }) async {
    final declaredSpaceIds = Set<UuidValue>.of(spaceIds);
    await _ensureInitialized();
    final preparedSpaces = <UuidValue, OfflineSyncSpace>{};
    for (final spaceId in declaredSpaceIds) {
      await _assertCanActInSpace(userId, spaceId);
      preparedSpaces[spaceId] = await _recorder.getOrCreateSpace(spaceId);
    }
    final clockNode = await _recorder.getOrCreateUserNode(userId);
    for (final space in preparedSpaces.values) {
      await _recorder.ensureParticipation(space, clockNode);
    }

    return _context.runTransaction(_delegate, (tx) async {
      OfflineSyncSpacesTransaction? spaces;
      userForTransaction[tx] = userId;
      clockNodeForTransaction[tx] = clockNode;
      try {
        return await _recorder.withUserClock(tx, (tx) async {
          await _recorder.lockUserClockInSpaces(
            tx,
            preparedSpaces.values.map((space) => space.id!),
          );
          final context = spaces = OfflineSyncSpacesTransaction._(
            this,
            userId,
            tx,
            preparedSpaces,
          );
          try {
            final result = await action(context);
            context._assertActive();
            if (context._activeScopes.isNotEmpty) {
              throw StateError('Await every runForSpace call before returning.');
            }
            return result;
          } finally {
            // Clock storage can yield after the callback returns. Expire the
            // context before that work so late scopes cannot outlive its clock.
            context._close();
          }
        });
      } finally {
        spaces?._close();
        spaceForTransaction.remove(tx);
        userForTransaction.remove(tx);
        clockNodeForTransaction.remove(tx);
      }
    }, settings: settings);
  }

  Future<R> _runBound<R>(
    Transaction tx,
    OfflineSyncSpace space,
    UuidValue userId,
    TransactionFunction<R> action,
  ) async {
    final previousSpace = spaceForTransaction[tx];
    final previousUser = userForTransaction[tx];
    spaceForTransaction[tx] = space;
    userForTransaction[tx] = userId;
    try {
      return await action(tx);
    } finally {
      if (previousSpace != null) {
        spaceForTransaction[tx] = previousSpace;
      } else {
        spaceForTransaction.remove(tx);
      }
      if (previousUser != null) {
        userForTransaction[tx] = previousUser;
      } else {
        userForTransaction.remove(tx);
      }
    }
  }

  Future<void> _assertCanActInSpace(
    UuidValue userId,
    UuidValue spaceId, {
    Transaction? transaction,
  }) async {
    if (userId == spaceId) return;

    // Authoritative membership: the source of truth on the server, the
    // read-only cache on a follower (empty until populated). A null role means
    // no membership row at all; a non-writable role means membership without
    // write access.
    final role = await OfflineSyncSpaceMembership.roleOf(
      _delegate.session,
      userUuid: userId,
      spaceUuid: spaceId,
      transaction: transaction,
    );
    if (role == null) {
      throw OfflineSyncSpaceMembershipException(userId: userId, spaceId: spaceId);
    }
    if (!role.canWrite) {
      throw OfflineSyncSpaceRoleException(userId: userId, spaceId: spaceId, role: role);
    }
  }

  Future<List<int>?> _spaceIdsForQueries(
    Transaction? transaction, {
    required bool membershipWide,
  }) async {
    if (!membershipWide) {
      return _actingSpaceIdsForQueries(transaction);
    }

    final userId = _userIdForQueries(transaction);
    if (userId == null) return null;

    // On the server this is authoritative membership; on a persistent client it
    // is the server-projected membership cache.
    final spaceGroups = await Future.wait<List<OfflineSyncSpace>>([
      OfflineSyncSpace.db.find(
        _delegate.session,
        where: (t) => t.uuidSpaceId.equals(userId),
        transaction: transaction,
      ),
      OfflineSyncSpaceMember.db
          .find(
            _delegate.session,
            where: (t) => t.userUuid.equals(userId),
            include: OfflineSyncSpaceMember.include(space: OfflineSyncSpace.include()),
            transaction: transaction,
          )
          .then((memberships) => [for (final member in memberships) member.space!]),
    ]);

    return {
      for (final spaces in spaceGroups)
        for (final space in spaces) space.id!,
    }.toList();
  }

  List<int>? _actingSpaceIdsForQueries(Transaction? transaction) {
    if (transaction != null) {
      _spaceTransactionContexts[transaction]?._assertScopeAccess();
    }

    final spaceId = _recorder.spaceForQueries(transaction)?.id;
    return spaceId == null ? null : [spaceId];
  }

  UuidValue? _userIdForQueries(Transaction? transaction) {
    if (transaction != null) {
      _spaceTransactionContexts[transaction]?._assertScopeAccess();
      final userId = userForTransaction[transaction];
      if (userId != null) return userId;
    }
    return _recorder.persistentUserId;
  }

  Future<UuidValue> _requireUserId(UuidValue? userId) async {
    return userId ??
        _recorder.persistentUserId ??
        (throw StateError(
          'A user ID is required when syncing without a persistent user.',
        ));
  }

  @override
  Future<int> unsafeExecute(
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
    QueryParameters? parameters,
  }) async {
    return _passThrough.unsafeExecute(
      query,
      timeoutInSeconds: timeoutInSeconds,
      transaction: transaction,
      parameters: parameters,
    );
  }

  @override
  Future<DatabaseResult> unsafeQuery(
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
    QueryParameters? parameters,
  }) async {
    return _passThrough.unsafeQuery(
      query,
      timeoutInSeconds: timeoutInSeconds,
      transaction: transaction,
      parameters: parameters,
    );
  }

  @override
  Future<int> unsafeSimpleExecute(
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
  }) async {
    return _passThrough.unsafeSimpleExecute(
      query,
      timeoutInSeconds: timeoutInSeconds,
      transaction: transaction,
    );
  }

  @override
  Future<DatabaseResult> unsafeSimpleQuery(
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
  }) async {
    return _passThrough.unsafeSimpleQuery(
      query,
      timeoutInSeconds: timeoutInSeconds,
      transaction: transaction,
    );
  }

  @override
  Future<bool> testConnection() => _delegate.testConnection();
}
