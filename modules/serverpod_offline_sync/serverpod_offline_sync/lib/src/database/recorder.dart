import 'dart:async';
import 'dart:collection';

import 'package:clock/clock.dart';
import 'package:meta/meta.dart';
import 'package:serverpod_database/serverpod_database.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';
import 'package:serverpod_shared/log.dart' show LogConvenience, log;
import 'package:uuid/uuid.dart';

import '../crdt/extensions.dart';
import '../crdt/merge.dart';
import '../generated/protocol.dart';
import '../hlc/hlc.dart';
import '../managers/hlc.dart';
import '../sync/cancellation.dart';
import '../sync/diagnostics.dart';
import '../sync/engine.dart';
import '../sync/exceptions.dart';
import 'database.dart';
import 'merge_utils/database_helpers.dart';
import 'merge_utils/foreign_key_graph.dart';
import 'merge_utils/foreign_key_projector.dart';
import 'merge_utils/recorder_context.dart';
import 'merge_utils/types.dart';
import 'merge_utils/unique_resolver.dart';
import 'native_watch_effects.dart';
import 'schema.dart';
import 'session.dart';
import 'unique_index_utils.dart';

part 'merge.dart';
part 'merge_admission.dart';
part 'merge_insert_batch.dart';
part 'merge_write_batch.dart';
part 'sync_recovery.dart';

typedef _CrdtSchema = Map<String, (int, Map<String, CrdtSchemaColumn>)>;

class _TransactionSpaceChanges {
  _TransactionSpaceChanges({required this.verifySavepoints});

  final bool verifySavepoints;
  final markers = <UuidValue, Set<int>>{};

  void record(UuidValue space, int marker) {
    if (!verifySavepoints) {
      markers[space] = {marker};
      return;
    }
    (markers[space] ??= {}).add(marker);
  }
}

/// Process-level CRDT database metadata shared by ephemeral database wrappers.
///
/// A single context is created per `OfflineSyncEngine` (i.e. once per Serverpod
/// instance) and shared by every ephemeral [OfflineSyncDatabase], so the schema is
/// synchronized once per process rather than once per `Session`.
/// Projection rebuilds required by registry changes are also shared; a failed
/// rebuild is retried by a later initialization.
///
/// The cached schema holds database-assigned identifiers and is never
/// invalidated for the lifetime of the context. This assumes the CRDT schema
/// rows stay stable while the process is alive, which holds for a normal server
/// whose database is not reset underneath it. If the schema rows are dropped and
/// re-created with different identifiers while the process lives, a new context
/// must be created.
class OfflineSyncDatabaseContext {
  /// Creates a [OfflineSyncDatabaseContext] for the configured synchronized tables.
  OfflineSyncDatabaseContext({
    required this.syncTables,
    required DatabaseSerializationManager serializationManager,
    int? maxConcurrentMerges,
    this.onCommittedSpaces,
    this.filterMetadataChanges = true,
    this.marksUnwrittenColumns = true,
  }) : _tableDefinitions = serializationManager.getTargetTableDefinitions(),
       _mergeAdmission = maxConcurrentMerges == null
           ? null
           : _MergeAdmission(maxConcurrentMerges);

  final _MergeAdmission? _mergeAdmission;

  /// Optional best-effort publication of space revisions after an owned
  /// transaction commits. The callback must enqueue work without waiting for
  /// network delivery. Publication failure never changes the commit outcome.
  final void Function(Map<UuidValue, int> revisions)? onCommittedSpaces;

  static final _transactionChanges = Expando<_TransactionSpaceChanges>();
  final _spaceListeners = <UuidValue, Set<void Function()>>{};
  final _syncRecovery = _SyncRecovery();

  /// Watches committed space versions and membership through one shared scan.
  /// Closing the subscription joins any scan using [session], so its caller can
  /// safely release the database session afterwards.
  @internal
  OfflineSyncRecoverySubscription watchCommittedState({
    required DatabaseSession session,
    required UuidValue userId,
    required Iterable<UuidValue> spaces,
    required void Function() onChanged,
  }) => _syncRecovery.subscribe(session, userId, spaces, onChanged);

  /// Subscribes to local commit hints for one space. The returned function
  /// removes the subscription. Hints carry no data or checkpoint authority.
  @internal
  void Function() onSpaceChanged(UuidValue space, void Function() listener) {
    final callback = Zone.current.bindCallback(listener);
    (_spaceListeners[space] ??= {}).add(callback);
    return () {
      final listeners = _spaceListeners[space];
      listeners?.remove(callback);
      if (listeners?.isEmpty ?? false) _spaceListeners.remove(space);
    };
  }

  /// Records the revision written by a transaction owned by a sync wrapper.
  /// Caller-owned transactions and other processes use periodic catch-up.
  @internal
  void recordSpaceChange(Transaction transaction, UuidValue space, int marker) {
    _transactionChanges[transaction]?.record(space, marker);
  }

  /// Restores pending notifications when a managed space savepoint rolls back.
  @internal
  Future<R> withSpaceChangesSavepoint<R>(
    Transaction transaction,
    TransactionFunction<R> action,
  ) async {
    final changed = _transactionChanges[transaction]?.markers;
    if (changed == null) return action(transaction);
    final before = {
      for (final entry in changed.entries) entry.key: Set<int>.of(entry.value),
    };
    try {
      return await action(transaction);
    } catch (_) {
      changed
        ..clear()
        ..addAll(before);
      rethrow;
    }
  }

  /// Publishes coalesced hints only after the database transaction completes.
  /// Its watch effects are sealed before commit and published after it. Every
  /// watch queries again after an [uncertain] transaction; pass false only
  /// when each write in [action] records the tables it changes.
  @internal
  Future<R> runTransaction<R>(
    Database database,
    TransactionFunction<R> action, {
    TransactionSettings? settings,
    bool verifySavepoints = false,
    bool uncertain = true,
  }) async {
    final changed = <UuidValue, int>{};
    final pending = _TransactionSpaceChanges(verifySavepoints: verifySavepoints);
    final result = await watchEffects.transaction<R>(
      database,
      (transaction) async {
        _transactionChanges[transaction] = pending;
        try {
          return await action(transaction);
        } finally {
          _transactionChanges[transaction] = null;
        }
      },
      settings: settings,
      uncertain: uncertain,
    );

    if (verifySavepoints && pending.markers.isNotEmpty) {
      // Plain transactions expose raw savepoints and cancellation. Reconcile
      // after the transaction returns, using a fresh read of durable state.
      // Retain earlier candidates so a rollback can reveal a prior write.
      // A concurrent overwrite may suppress an obsolete advisory wakeup.
      try {
        final spaces = await OfflineSyncSpace.db.find(
          database.session,
          where: (t) => t.uuidSpaceId.inSet(pending.markers.keys.toSet()),
        );
        for (final space in spaces) {
          if (pending.markers[space.uuidSpaceId]!.contains(space.syncRevision)) {
            changed[space.uuidSpaceId] = space.syncRevision;
          }
        }
      } on Object catch (error) {
        // Hint delivery must not change a completed transaction's outcome.
        log.warning(
          'Offline sync could not verify committed spaces to wake their '
          'streams: $error. Recovery polling still delivers the changes.',
        );
        return result;
      }
    } else {
      changed.addAll({
        for (final entry in pending.markers.entries) entry.key: entry.value.single,
      });
    }

    receiveCommittedSpaces(changed);
    if (changed.isNotEmpty) {
      try {
        onCommittedSpaces?.call(Map.unmodifiable(changed));
      } on Object catch (error) {
        log.warning(
          'Offline sync could not publish commit hints: $error. Other '
          'processes still see the changes at their next recovery scan.',
        );
      }
    }

    return result;
  }

  /// Wakes interested streams after a committed revision is observed locally
  /// or received through a hint transport. Hints never grant access or advance
  /// checkpoints. Every sender rechecks membership and captures durable data;
  /// recovery continues to compare database revisions after missed hints.
  void receiveCommittedSpaces(Map<UuidValue, int> changed) {
    final notificationWatch = OfflineSyncDiagnostics.enabled
        ? (Stopwatch()..start())
        : null;
    var listenersNotified = 0;
    for (final entry in changed.entries) {
      final space = entry.key;
      var delivered = true;
      for (final listener in _spaceListeners[space]?.toList() ?? const []) {
        try {
          listener();
          listenersNotified++;
        } on Object {
          // A best-effort hint cannot turn a committed write into a failure.
          delivered = false;
        }
      }
      if (delivered) _syncRecovery.recordDeliveredCommit(space, entry.value);
    }
    if (notificationWatch != null) {
      OfflineSyncDiagnostics.event('sync.commitNotification', {
        'spaces': changed.length,
        'listenersNotified': listenersNotified,
        'micros': notificationWatch.elapsedMicroseconds,
        'scope': 'contextListeners',
      });
    }
  }

  /// Admits a merge before it acquires database connections, when configured.
  /// Database transaction locks remain responsible for correctness.
  @internal
  Future<T> runMerge<T>(
    UuidValue userId,
    UuidValue spaceId,
    Future<T> Function() action, {
    OfflineSyncCancellation? cancellation,
  }) =>
      _mergeAdmission?.run(userId, spaceId, action, cancellation: cancellation) ??
      action();

  /// The list of tables to sync with CRDT.
  final List<Table> syncTables;

  /// Whether watches may skip metadata events using this context's write cache.
  ///
  /// Set to false when CRDT metadata is written directly through the underlying
  /// database, another isolate, an independently owned database connection,
  /// or indirectly through custom triggers or views.
  /// Domain-table and membership notifications are always observed natively.
  /// An unobserved transaction passed to Offline Sync also disables this
  /// optimization for the shared context's lifetime.
  final bool filterMetadataChanges;

  /// Whether a column that is added to a synchronized table is marked as
  /// unwritten in the rows this database already has.
  ///
  /// A follower needs this to accept the values that others wrote before it
  /// updated. The authoritative side already has them all, so it can set this
  /// to false and save one record per row and added column.
  final bool marksUnwrittenColumns;

  final List<TableDefinition> _tableDefinitions;

  /// Schema identity shared by the stored projection and the wire handshake.
  @internal
  late final String syncTablesHash = OfflineSyncEngine.computeSyncTablesHash(
    syncTables,
    tableDefinitions: _tableDefinitions,
  );

  NativeWatchEffects? _watchEffects;

  /// Shared by wrappers over the same delegate or engine context.
  @internal
  NativeWatchEffects get watchEffects => _watchEffects ??= NativeWatchEffects();

  /// Binds wrappers to their shared native-event bookkeeping.
  @internal
  void bindWatchEffects(Database database) {
    _watchEffects = NativeWatchEffects.bind(
      database,
      _watchEffects,
      filterMetadataChanges: filterMetadataChanges,
    );
  }

  /// Records domain owners of rows whose visibility can change.
  @internal
  void recordVisibleRows(Iterable<CrdtDataRow> rows, Transaction transaction) {
    final tables = <String>{};
    for (final row in rows) {
      final name = tableNameForId(row.tblId);
      if (name == null) {
        watchEffects.unknown(transaction);
        return;
      }
      tables.add(name);
    }
    if (tables.isNotEmpty) watchEffects.record(transaction, tables);
  }

  _CrdtSchema? _schema;
  Map<int, String>? _tableNamesById;
  Future<_CrdtSchema>? _schemaFuture;
  Future<void>? _projectionRebuildFuture;
  var _registryChanged = false;

  /// Whether schema reconciliation inserted, updated, or deleted registry rows
  /// during this context's first [initialize].
  @internal
  bool get registryChanged => _registryChanged;

  /// Initializes shared schema rows and caches their generated identifiers.
  Future<void> initialize(DatabaseSession session) async {
    if (_schema != null) return;

    final schemaFuture = _schemaFuture ??= _loadSchema(session);
    try {
      final schema = await schemaFuture;
      _tableNamesById = {
        for (final entry in schema.entries) entry.value.$1: entry.key,
      };
      _schema = schema;
    } catch (_) {
      if (identical(_schemaFuture, schemaFuture)) {
        _schemaFuture = null;
      }
      rethrow;
    }
  }

  Future<void> _rebuildProjectionsOnce(Future<void> Function() rebuild) async {
    // All sessions wait for the same check, including concurrent opens.
    final pending = _projectionRebuildFuture ??= rebuild();
    try {
      await pending;
    } catch (_) {
      if (identical(_projectionRebuildFuture, pending)) {
        _projectionRebuildFuture = null;
      }
      rethrow;
    }
  }

  Future<_CrdtSchema> _loadSchema(DatabaseSession session) async {
    final schemaRegistry = CrdtSchemaRegistry(
      session,
      syncTables: syncTables,
      tableDefinitions: _tableDefinitions,
      marksUnwrittenColumns: marksUnwrittenColumns,
    );
    final (tableRows, columnRows) = await schemaRegistry.syncAndGetSchema();
    _registryChanged = schemaRegistry.registryChanged;

    final columnsByTableId = <int, Map<String, CrdtSchemaColumn>>{};
    for (final column in columnRows) {
      columnsByTableId.putIfAbsent(column.tblId, () => {})[column.name] = column;
    }

    return {
      for (final t in tableRows) t.name: (t.id!, columnsByTableId[t.id!] ?? {}),
    };
  }

  /// CRDT schema ids by table name: `tableName -> (tableId, columnsByName)`.
  @internal
  Map<String, (int, Map<String, CrdtSchemaColumn>)> get schema =>
      _schema ??
      (throw StateError(
        'The CRDT database has not been initialized. Call '
        'OfflineSyncDatabase.initialize() before using CRDT database operations.',
      ));

  /// Returns the local [CrdtSchemaTable] id for [tableName], or null when the
  /// table is not registered for CRDT synchronization.
  @internal
  int? tableIdForName(String tableName) => schema[tableName]?.$1;

  /// Resolves a cached schema identity without requiring initialization.
  @internal
  String? tableNameForId(int id) => _tableNamesById?[id];

  /// Synced tables by table name.
  @internal
  late final Map<String, Table> syncTableByName = {
    for (final t in syncTables) t.tableName: t,
  };

  /// Serverpod table definitions by table name.
  @internal
  late final Map<String, TableDefinition> tableDefinitionsByName = {
    for (final table in _tableDefinitions)
      if (table.schema == 'public') table.name: table,
  };

  /// Column definitions by table name and column name.
  @internal
  late final Map<String, Map<String, ColumnDefinition>> columnsByTableAndName = {
    for (final table in tableDefinitionsByName.values)
      table.name: {for (final column in table.columns) column.name: column},
  };

  /// Column names of every synced table, used to space merge metadata lookups.
  @internal
  late final Map<String, Set<String>> syncedTableColumnNamesForMerge = {
    for (final MapEntry(key: k, value: cols) in columnsByTableAndName.entries)
      if (syncTableByName.containsKey(k))
        k: cols.keys.where((columnName) => columnName != 'spaceId').toSet(),
  };

  final _uniqueIndexesByTableName = <String, List<UniqueIndexConflictRelease>>{};

  /// The unique-index conflict release metadata for [tableDefinition].
  ///
  /// Cached per table for the lifetime of this context.
  @internal
  List<UniqueIndexConflictRelease> uniqueIndexesForTable(
    TableDefinition tableDefinition,
  ) {
    return _uniqueIndexesByTableName.putIfAbsent(
      tableDefinition.name,
      () => syncableUniqueIndexesForTable(
        tableDefinition,
        syncTableByName.keys.toSet(),
      ),
    );
  }

  /// Foreign key relationships derived from the schema.
  late final CrdtForeignKeyGraph foreignKeys = CrdtForeignKeyGraph(this);

  /// Whether the given table name is tracked by CRDT.
  @internal
  bool isCrdtTrackedTableName(String tableName) {
    return syncTableByName.containsKey(tableName);
  }

  /// The CRDT schema column for the given table and column names, if any.
  @internal
  CrdtSchemaColumn? schemaColumn(String tableName, String columnName) =>
      schema[tableName]?.$2[columnName];

  /// The CRDT schema column ids for the given table and column names.
  ///
  /// Columns without a CRDT schema entry are omitted from the result.
  @internal
  Map<String, int> schemaColumnIds(
    String tableName,
    Iterable<String> columnNames,
  ) => {
    for (final columnName in columnNames)
      columnName: ?schemaColumn(tableName, columnName)?.id,
  };

  /// The default value declared for the given column, if usable.
  @internal
  Object? defaultValueForColumn(String tableName, String columnName) =>
      columnsByTableAndName[tableName]?[columnName]?.projectionDefault;
}

/// Persists additional CRDT rows after a mutating ORM operation completes.
///
/// Callbacks receive the underlying database (not the CRDT proxy) and the
/// active transaction. Use that database for follow-up inserts so work is not
/// wrapped again by the proxy.
class CrdtMutationRecorder {
  /// Creates a [CrdtMutationRecorder] instance.
  CrdtMutationRecorder(
    Database db, {
    required OfflineSyncDatabaseContext context,
    required UuidValue? persistentUserId,
  }) : assert(
         db is! OfflineSyncDatabase,
         'The database must be the user database, not the CRDT database. '
         'Passing a CRDT database would cause an infinite recursion.',
       ),
       _db = db,
       _databaseContext = context,
       _context = CrdtRecorderContext(
         db,
         databaseContext: context,
         persistentUserId: persistentUserId,
       );

  final Database _db;
  final OfflineSyncDatabaseContext _databaseContext;
  final CrdtRecorderContext _context;
  late final _foreignKeys = _databaseContext.foreignKeys;
  late final _uniqueResolver = CrdtUniqueConflictResolver(_context);
  late final _foreignKeyProjector = CrdtForeignKeyProjector(
    _context,
    foreignKeys: _foreignKeys,
    uniqueResolver: _uniqueResolver,
  );

  Future<void>? _ensureInitializedFuture;
  var _isInitialized = false;

  DatabaseSession get _session => _context.databaseSession;

  /// Initializes the CRDT recorder.
  ///
  /// Clears this recorder's live space cache, then ensures the shared
  /// [OfflineSyncDatabaseContext] metadata is loaded. The shared schema is loaded only
  /// once per process and is not reloaded here; see [OfflineSyncDatabaseContext] for
  /// the cache lifetime assumptions.
  Future<void> initialize() async {
    _context.spaceManager.clearCache();
    _ensureInitializedFuture = null;
    _isInitialized = false;

    await ensureInitialized();
  }

  /// Ensures the recorder is ready without clearing live per-session caches.
  Future<void> ensureInitialized() async {
    if (_isInitialized) return;

    final initializeFuture = _ensureInitializedFuture ??= _initializeOnce();
    try {
      await initializeFuture;
    } catch (_) {
      if (identical(_ensureInitializedFuture, initializeFuture)) {
        _ensureInitializedFuture = null;
      }
      rethrow;
    }
  }

  Future<void> _initializeOnce() async {
    await _databaseContext.initialize(_session);
    await _databaseContext._rebuildProjectionsOnce(_rebuildProjectionsForAllSpaces);
    if (persistentUserId case final userId?) {
      final space = await _context.spaceManager.getOrCreate(userId);
      final node = await _context.spaceManager.getOrCreateUserNode(userId);
      await _context.spaceManager.ensureParticipation(space, node);
    }
    _isInitialized = true;
  }

  /// Projection allocates no timestamps, so it binds a space without a clock.
  Future<void> _rebuildProjectionsForAllSpaces() async {
    final hash = _databaseContext.syncTablesHash;
    Expression stale(OfflineSyncSpaceTable t) =>
        t.projectionSchemaHash.equals(null) | t.projectionSchemaHash.notEquals(hash);
    final spaces = await OfflineSyncSpace.db.find(_session, where: stale);
    for (final space in spaces) {
      await _databaseContext.watchEffects.transaction(_db, (tx) async {
        // Claim this space under its write lock. Its marker commits with the
        // projected rows, so another opener can skip it and a failure can retry.
        final claimed = await OfflineSyncSpace.db.updateWhere(
          _session,
          where: (t) => t.id.equals(space.id) & stale(t),
          columnValues: (t) => [t.projectionSchemaHash(hash)],
          transaction: tx,
        );
        if (claimed.isEmpty) return;
        spaceForTransaction[tx] = claimed.single;
        try {
          await _foreignKeyProjector.project(tx);
        } finally {
          spaceForTransaction.remove(tx);
        }
      });
    }
  }

  /// The user ID to use for all CRDT operations. This should only be used for
  /// databases operating on the client side, where all data is for the same user.
  /// Otherwise, the user ID must be passed through the transaction.
  UuidValue? get persistentUserId => _context.persistentUserId;

  /// The list of tables to sync with CRDT.
  List<Table> get syncTables => _context.syncTables;

  /// Returns the local [CrdtSchemaTable] id for [tableName], or null when the
  /// table is not registered for CRDT synchronization.
  int? tableIdForName(String tableName) => _context.tableIdForName(tableName);

  /// Whether the given table is tracked by CRDT.
  bool isCrdtTracked<T extends TableRow>([Table? table]) {
    final targetTable = table ?? _db.serializationManager.getTableForType(T);
    if (targetTable == null) return false;
    return _context.isCrdtTrackedTableName(targetTable.tableName);
  }

  /// Returns the user scoping CRDT visibility for queries, or null when no
  /// user is associated with [transaction] and no persistent user exists.
  OfflineSyncSpace? spaceForQueries(Transaction? transaction) {
    if (transaction != null) {
      final user = spaceForTransaction[transaction];
      if (user != null) return user;
    }
    final userId = persistentUserId;
    if (userId == null) return null;
    return _context.spaceManager.getCached(userId);
  }

  /// Returns the [OfflineSyncSpace] for the given space ID, creating it when needed.
  Future<OfflineSyncSpace> getOrCreateSpace(UuidValue spaceId) {
    return _context.spaceManager.getOrCreate(spaceId);
  }

  /// Returns the local node clocking [userId]'s writes, creating it when needed.
  Future<CrdtNode> getOrCreateUserNode(UuidValue userId) {
    return _context.spaceManager.getOrCreateUserNode(userId);
  }

  /// Commits a node row for each source in [uuidNodeIds] before a merge.
  Future<void> ensureSourceNodes(Set<UuidValue> uuidNodeIds) {
    return _context.spaceManager.ensureNodes(uuidNodeIds);
  }

  /// Records that [node] authors in [space], so handshakes report it as local.
  Future<void> ensureParticipation(OfflineSyncSpace space, CrdtNode node) {
    return _context.spaceManager.ensureParticipation(space, node);
  }

  /// Shares the acting user's clock within an atomic scope without reading it yet.
  Future<R> withUserClock<R>(
    Transaction transaction,
    TransactionFunction<R> action,
  ) => _context.withUserClock(transaction, action);

  /// Whether an enclosing scope already shares the acting user's clock.
  bool hasActiveUserClock(Transaction transaction) =>
      _context.hasActiveUserClock(transaction);

  /// Stores the acting user's clock now, inside the caller's savepoint.
  Future<void> persistUserClock(Transaction transaction) =>
      _context.persistUserClock(transaction);

  /// Locks the acting user's clock and the acting space, refreshing the clock.
  Future<void> lockUserClock(Transaction transaction) =>
      _context.lockUserClock(transaction);

  /// Locks the user clock followed by all declared spaces in ID order.
  Future<void> lockUserClockInSpaces(Transaction transaction, Iterable<int> spaceIds) =>
      _context.lockUserClockInSpaces(transaction, spaceIds);

  /// Restores the in-memory clock when a nested savepoint action fails.
  Future<R> withUserClockSavepoint<R>(
    Transaction transaction,
    TransactionFunction<R> action,
  ) => _context.withUserClockSavepoint(transaction, action);

  /// Recomputes FK/unique projection for currently stored rows.
  ///
  /// Used before upsert so hidden unique claims are released before the
  /// physical write can occupy the same index.
  Future<void> projectCurrent(
    String tableName,
    Set<UuidValue> rowIds,
    Transaction transaction,
  ) {
    return _foreignKeyProjector.project(
      transaction,
      seedTables: {tableName},
      seedRows: {for (final rowId in rowIds) (tableName, rowId)},
    );
  }

  /// Captures the materialized values before an upsert so its accepted writes
  /// can replace old attempted values without authoring unchanged projections.
  Future<({bool projectionUnchanged, Map<MergeRowKey, Map<String, Object?>> domain})>
  prepareLocalUpsert<T extends TableRow>(
    List<T> rows,
    List<Column> conflictColumns,
    List<Column>? updateColumns,
    Transaction transaction,
  ) async {
    final tableName = rows.first.table.tableName;
    final rowIds = {
      for (final row in rows)
        if (row.id case final UuidValue rowId) rowId,
    };
    final targetsPrimaryKey =
        conflictColumns.length == 1 && conflictColumns.single.columnName == 'id';
    const emptyDomain = <MergeRowKey, Map<String, Object?>>{};
    if (targetsPrimaryKey && rowIds.length == rows.length) {
      final stored = await _context.findCrdtRows(tableName, rowIds, transaction);
      if (stored.isEmpty &&
          !_foreignKeys.tablesWithDefaultDependencies.contains(tableName)) {
        // The full pass has no persisted seed or default to load. Classification
        // after the physical upsert still reads metadata again.
        validateAuthoredRows(rows, null);
        return (projectionUnchanged: false, domain: emptyDomain);
      }
      if (stored.length == rowIds.length &&
          await _foreignKeyProjector.canLeaveLocalProjectionUnchanged(
            rows,
            transaction,
            inserting: false,
            columns: updateColumns,
          )) {
        validateAuthoredRows(rows, updateColumns);
        return (projectionUnchanged: true, domain: emptyDomain);
      }
    }
    if (!targetsPrimaryKey && _foreignKeyProjector.needsProjection(tableName, null)) {
      rowIds.addAll(
        await _findConflictingRowIds(rows, conflictColumns, transaction),
      );
    }
    final projected = await _foreignKeyProjector.project(
      transaction,
      seedTables: {tableName},
      // Other conflict targets can update an existing row with a different id.
      seedRows: {for (final rowId in rowIds) (tableName, rowId)},
    );
    if (_uniqueResolver.hasReservedUniqueColumns(tableName)) {
      final written = updateColumns?.map((column) => column.columnName).toSet();
      for (final row in rows) {
        final supplied = _authoredValuesFromRow(row, null);
        for (final MapEntry(key: column, value: value) in supplied.entries) {
          if (!_uniqueResolver.isReservedValue(tableName, column, value)) continue;
          final before =
              projected.domain[(tableName, row.id)] ??
              projected.domain.entries
                  .where(
                    (entry) =>
                        entry.key.$1 == tableName &&
                        conflictColumns.every(
                          (key) =>
                              key.columnName == 'spaceId' ||
                              (key.columnName == 'id'
                                  ? entry.key.$2 == row.id
                                  : projectionValuesEqual(
                                      entry.value[key.columnName],
                                      supplied[key.columnName],
                                    )),
                        ),
                  )
                  .firstOrNull
                  ?.value;
          if (before != null &&
              ((written != null && !written.contains(column)) ||
                  projectionValuesEqual(before[column], value))) {
            continue;
          }
          // A new claim must fail before the physical upsert can collide with
          // another row's generated value. Unchanged echoes are checked after
          // the write, when we know whether it updated or restored the row.
          _uniqueResolver.validateAuthoredValue(tableName, column, value);
        }
      }
    }
    return (projectionUnchanged: false, domain: projected.domain);
  }

  /// Plans FK/unique projection for rows that are about to be inserted.
  ///
  /// Releases hidden unique claims first and plans foreign key repairs while
  /// preserving submitted unique values for database constraint enforcement.
  /// Authored values that differ from the planned domain are returned so they
  /// can be stored as attempted values after the insert.
  Future<({List<T> rows, ProjectionAttemptsByField attempts})>
  planLocalInserts<T extends TableRow>(
    List<T> rows,
    Transaction transaction,
  ) async {
    const unplanned = <MergeFieldKey, ProjectionAttempt>{};
    final tableName = rows.firstOrNull?.table.tableName;
    if (tableName == null ||
        !_context.isCrdtTrackedTableName(tableName) ||
        !_foreignKeyProjector.needsProjection(tableName, null)) {
      return (rows: rows, attempts: unplanned);
    }

    validateAuthoredRows(rows, null);

    if (await _foreignKeyProjector.canLeaveLocalProjectionUnchanged(
      rows,
      transaction,
      inserting: true,
      persisted: false,
    )) {
      return (rows: rows, attempts: unplanned);
    }

    final hlcManager = _context.hlcManagerFor(transaction);
    final pendingHlc = hlcManager.peekNext();
    final node = hlcManager.getNode();
    // A row with no id yet takes a database-generated one, so there is nothing
    // to plan against: no stored row can be contesting a claim it cannot name.
    final pending = <PendingProjectionRow>[
      for (final row in rows)
        if (row.id case final UuidValue rowId)
          (
            tableName: tableName,
            rowId: rowId,
            authoredValues: _authoredValuesFromRow(row, null),
            rowHlc: pendingHlc,
            node: node,
            hidden: false,
          ),
    ];
    if (pending.isEmpty) return (rows: rows, attempts: unplanned);

    final planned = await _foreignKeyProjector.project(
      transaction,
      pendingInserts: pending,
      localWrite: true,
      seedTables: {tableName},
      seedRows: {for (final row in pending) (tableName, row.rowId)},
    );
    final attempts = <MergeFieldKey, ProjectionAttempt>{};
    for (final pendingRow in pending) {
      final plannedDomain =
          planned.domain[(pendingRow.tableName, pendingRow.rowId)] ??
          pendingRow.authoredValues;
      for (final MapEntry(key: columnName, value: authored)
          in pendingRow.authoredValues.entries) {
        if (projectionValuesEqual(plannedDomain[columnName], authored)) continue;
        final fieldKey = (pendingRow.tableName, pendingRow.rowId, columnName);
        final reason = planned.reasons[fieldKey];
        // No reason means projection did not choose this value. The planner
        // also returns the stored row for an id the insert will not create
        // (`ignoreConflicts`), and that difference is not an authored attempt.
        if (reason == null) continue;
        attempts[fieldKey] = (value: authored, reason: reason);
      }
    }
    return (
      rows: [
        for (final row in rows)
          if (row.id case final UuidValue rowId)
            _withPlannedDomainValues(row, planned.domain[(tableName, rowId)])
          else
            row,
      ],
      attempts: attempts,
    );
  }

  /// Plans FK/unique projection for rows that are about to be updated.
  Future<({List<T> rows, bool projectionUnchanged, Set<MergeRowKey> projectionRows})>
  planLocalUpdates<T extends TableRow>(
    List<T> rows,
    List<Column>? columns,
    Transaction transaction, {
    bool restoring = false,
  }) async {
    if (rows.isEmpty) {
      return (
        rows: rows,
        projectionUnchanged: true,
        projectionRows: const <MergeRowKey>{},
      );
    }
    final tableName = rows.first.table.tableName;
    if (!_context.isCrdtTrackedTableName(tableName)) {
      return (
        rows: rows,
        projectionUnchanged: true,
        projectionRows: const <MergeRowKey>{},
      );
    }
    final columnNames = columns?.map((column) => column.columnName).toSet();
    if (!_foreignKeyProjector.needsProjection(tableName, columnNames)) {
      return (
        rows: rows,
        projectionUnchanged: true,
        projectionRows: const <MergeRowKey>{},
      );
    }

    if (await _foreignKeyProjector.canLeaveLocalProjectionUnchanged(
      rows,
      transaction,
      inserting: false,
      columns: columns,
    )) {
      return (
        rows: rows,
        projectionUnchanged: true,
        projectionRows: const <MergeRowKey>{},
      );
    }

    final authored = {
      for (final row in rows)
        if (row.id is UuidValue)
          for (final MapEntry(key: columnName, value: value) in _authoredValuesFromRow(
            row,
            columns,
          ).entries)
            (tableName, row.id as UuidValue, columnName): value,
    };
    var overlays = authored;
    if (columns == null) {
      final currentDomain = await _readPlannedDomainValues(
        tableName,
        {
          for (final row in rows)
            if (row.id is UuidValue) row.id as UuidValue,
        },
        {for (final fieldKey in authored.keys) fieldKey.$3},
        transaction,
      );
      overlays = {
        for (final MapEntry(key: fieldKey, value: value) in authored.entries)
          if (!projectionValuesEqual(
            currentDomain[fieldKey.$2]?[fieldKey.$3],
            value,
          ))
            fieldKey: value,
      };
    }
    _uniqueResolver.validateAuthoredFields(overlays);
    final planned = await _foreignKeyProjector.project(
      transaction,
      authoredOverlays: overlays,
      localWrite: true,
      // Leave visibility for the projection that follows the physical write.
      // This plan can hide a row it is about to update; doing that first makes
      // the visibility-filtered update match nothing.
      materializeVisibility: false,
      restoringRows: {
        if (restoring)
          for (final row in rows) (tableName, row.id as UuidValue),
      },
      seedTables: {tableName},
      seedRows: {
        for (final row in rows)
          if (row.id case final UuidValue rowId) (tableName, rowId),
      },
    );
    return (
      projectionUnchanged: false,
      projectionRows: planned.domain.keys.toSet(),
      rows: [
        for (final row in rows)
          _withPlannedDomainValues(
            row,
            planned.domain[(tableName, row.id as UuidValue)],
          ),
      ],
    );
  }

  /// Validates unprojected ORM writes, or projected inserts with their attempts.
  void validateAuthoredRows<T extends TableRow>(
    List<T> rows,
    List<Column>? columns, {
    ProjectionAttemptsByField attempts = const {},
  }) {
    if (rows.isEmpty) return;
    final tableName = rows.first.table.tableName;
    if (!_uniqueResolver.hasReservedUniqueColumns(tableName)) return;
    for (final row in rows) {
      for (final MapEntry(key: columnName, value: value) in _authoredValuesFromRow(
        row,
        columns,
      ).entries) {
        final key = (tableName, row.id, columnName);
        _uniqueResolver.validateAuthoredValue(
          tableName,
          columnName,
          attempts.containsKey(key) ? attempts[key]!.value : value,
        );
      }
    }
  }

  Map<String, Object?> _authoredValuesFromRow<T extends TableRow>(
    T row,
    List<Column>? columns,
  ) {
    final json = row.toJsonForDatabase() as Map<String, dynamic>;
    final columnNames = [
      for (final column in columns ?? _context.syncedColumnsOf(row.table))
        if (column.columnName != 'id' && column.columnName != 'spaceId')
          column.columnName,
    ];
    return {
      for (final columnName in columnNames)
        columnName: canonicalDomainValue(
          json[columnName],
          _context.columnsByTableAndName[row.table.tableName]?[columnName],
        ),
    };
  }

  T _withPlannedDomainValues<T extends TableRow>(
    T row,
    Map<String, Object?>? planned,
  ) {
    if (planned == null || planned.isEmpty) return row;
    // Merge inserts are typed as [TableRow], and generated models are often a
    // private `_*Impl` subclass. Read `__className__` from the payload so
    // explicit nulls (e.g. a missing-parent FK) are applied.
    final data = Map<String, dynamic>.from(row.toJson() as Map);
    for (final column in _context.syncedColumnsOf(row.table).crdtSyncableColumns) {
      if (planned.containsKey(column.columnName)) {
        data[column.fieldName] = planned[column.columnName];
      }
    }
    // Ask the serialization manager for the name it resolves this row by. A
    // model from a shared package writes its own unprefixed `__className__`,
    // while the host protocol only answers to the prefixed form.
    final className =
        _session.db.serializationManager.getClassNameForObject(row) ??
        data['__className__'] as String?;
    data.remove('__className__');
    if (className == null) {
      throw StateError(
        'Cannot apply planned domain values: ${row.runtimeType} has no class name.',
      );
    }
    return _session.db.serializationManager.deserializeByClassName({
      'className': className,
      'data': data,
    }) as T;
  }

  /// Resolves fixed UUID FK defaults for projection planning and conflict keys.
  /// The adapter receives the original rows and applies its database defaults.
  List<T> withForeignKeyInsertDefaults<T extends TableRow>(List<T> rows) => [
    for (final row in rows)
      _withPlannedDomainValues(row, {
        for (final edge
            in _foreignKeys.edgesByChildTable[row.table.tableName] ??
                const <ForeignKeyEdge>[])
          if ((row.toJsonForDatabase() as Map)[edge.childColumn] == null)
            if (_context.defaultValueForColumn(
                  row.table.tableName,
                  edge.childColumn,
                )
                case final UuidValue value)
              edge.childColumn: value,
      }),
  ];

  /// Associates caller values with the rows accepted by the physical upsert.
  ///
  /// A unique conflict target can select an existing row with a different ID.
  /// Match its unchanged conflict columns against the default-resolved inputs;
  /// returned positions cannot be used because `updateWhere` can skip inputs.
  Map<MergeRowKey, Map<String, Object?>> upsertInputsByRow<T extends TableRow>({
    required List<T> suppliedRows,
    required List<T> databaseRows,
    required List<T> updatedRows,
    required List<Column> conflictColumns,
  }) {
    if (updatedRows.isEmpty) return const {};

    if (conflictColumns.length == 1 && conflictColumns.single.columnName == 'id') {
      final inputs = <MergeRowKey, Map<String, Object?>>{};
      for (final row in suppliedRows) {
        if (row.id case final UuidValue rowId) {
          inputs.putIfAbsent(
            (row.table.tableName, rowId),
            () => _authoredValuesFromRow(row, null),
          );
        }
      }
      return inputs;
    }

    final inputsByConflictKey = <String, Map<String, Object?>>{};
    for (final (index, row) in databaseRows.indexed) {
      final key = _upsertConflictKey(row, conflictColumns);
      if (key == null) continue;

      // A repeated target may appear after an accepted update makes
      // `updateWhere` false. Keep the first input, not the later skipped one;
      // the delegate rejects batches that accept the same target twice.
      inputsByConflictKey.putIfAbsent(
        key,
        () => _authoredValuesFromRow(suppliedRows[index], null),
      );
    }
    return {
      for (final row in updatedRows)
        (row.table.tableName, row.id as UuidValue):
            ?inputsByConflictKey[_upsertConflictKey(row, conflictColumns)],
    };
  }

  String? _upsertConflictKey(TableRow row, List<Column> conflictColumns) {
    final values = row.toJsonForDatabase() as Map;
    final parts = <String>[];
    for (final column in conflictColumns) {
      final value = values[column.columnName];
      // A null component makes no unique claim and cannot select an update.
      if (value == null) return null;

      final part = canonicalProjectionValue(value);
      // Length prefixes preserve component boundaries even inside text keys.
      parts.add('${part.length}:$part');
    }
    return parts.join();
  }

  Future<Map<UuidValue, Map<String, Object?>>> _readPlannedDomainValues(
    String tableName,
    Set<UuidValue> rowIds,
    Set<String> columnNames,
    Transaction transaction,
  ) {
    if (rowIds.isEmpty || columnNames.isEmpty) {
      return Future.value(const {});
    }
    return _context.readDomainColumnValues(
      tableName,
      rowIds,
      columnNames.toList(),
      transaction,
    );
  }

  /// Insert the CRDT metadata for the inserted rows.
  Future<void> afterInsert<T extends TableRow>(
    List<T> insertedRows,
    Transaction transaction, {
    ProjectionAttemptsByField attempts = const {},
  }) async {
    if (insertedRows.isEmpty) return;

    _databaseContext.watchEffects.record(
      transaction,
      {insertedRows.first.table.tableName},
    );

    validateAuthoredRows(insertedRows, null, attempts: attempts);
    await _forTrackedRows(insertedRows, transaction, (
      tableName,
      rowIds,
      hlcManager,
    ) async {
      final (tableId, _) = _context.schema[tableName]!;

      await CrdtDataRow.db.insert(
        _session,
        [
          for (final rowId in rowIds)
            _newCrdtDataRow(tableId, rowId, hlcManager, transaction),
        ],
        transaction: transaction,
        ignoreConflicts: true,
      );

      await _foreignKeyProjector.recordInsertAttempts(
        tableName,
        rowIds,
        transaction,
        attempts,
      );
      if (_foreignKeyProjector.needsProjection(tableName, null) &&
          !await _foreignKeyProjector.canLeaveLocalProjectionUnchanged(
            insertedRows,
            transaction,
            inserting: true,
          )) {
        await _maybeProject(tableName, rowIds, null, transaction);
      }
    });
  }

  /// Reads the columns that nobody has written in the rows that a write of
  /// [rows] can change.
  ///
  /// Call it before the write and pass the result to [afterUpdate] or
  /// [afterReinsert]. It's empty when the write names its [columns], because
  /// that writes them whatever their value. [conflictColumns] are those of an
  /// upsert.
  Future<UnwrittenFields> readUnwrittenFields<T extends TableRow>(
    List<T> rows,
    List<Column>? columns,
    Transaction transaction, {
    List<Column> conflictColumns = const [],
  }) async {
    if (columns != null) return const {};
    final tableName = rows.first.table.tableName;
    final (_, schemaColumns) = _context.schema[tableName]!;
    if (!schemaColumns.values.any((column) => column.hasUnwrittenRows)) {
      return const {};
    }

    final rowIds = {
      for (final row in rows)
        if (row.id case final UuidValue rowId) rowId,
    };
    // Other conflict targets can update an existing row with a different id.
    if (conflictColumns.any((column) => column.columnName != 'id')) {
      rowIds.addAll(
        await _findConflictingRowIds(rows, conflictColumns, transaction),
      );
    }
    return _context.readUnwrittenFields(tableName, rowIds, transaction);
  }

  Future<Set<UuidValue>> _findConflictingRowIds<T extends TableRow>(
    List<T> rows,
    List<Column> conflictColumns,
    Transaction transaction,
  ) {
    final tableName = rows.first.table.tableName;
    final suppliedValues = [for (final row in rows) row.toJsonForDatabase() as Map];
    return _context.findDomainRowIdsWhereColumnsIn(
      tableName: tableName,
      valuesByColumn: {
        for (final column in conflictColumns)
          if (column.columnName != 'spaceId')
            column.columnName: {
              for (final values in suppliedValues)
                canonicalDomainValue(
                  values[column.columnName],
                  _context.columnsByTableAndName[tableName]?[column.columnName],
                ),
            },
      },
      transaction: transaction,
    );
  }

  /// Records a row insertion that reused an existing tombstoned domain row.
  Future<void> afterReinsert<T extends TableRow>(
    List<T> reinsertedRows,
    Transaction transaction, {
    UnwrittenFields unwrittenBefore = const {},
  }) async {
    if (reinsertedRows.isEmpty) return;

    _databaseContext.watchEffects.record(
      transaction,
      {reinsertedRows.first.table.tableName},
    );

    await _forTrackedRows(reinsertedRows, transaction, (
      tableName,
      rowIds,
      hlcManager,
    ) async {
      final stillUnwritten = await _context.findStillUnwrittenFields(
        unwrittenBefore,
        transaction,
      );
      final unwritten = {for (final field in stillUnwritten.values) field.id};
      final crdtDataRows = await _touchCrdtRows(
        await _context.findRequiredCrdtRows(
          tableName,
          rowIds,
          'reinserted',
          transaction,
        ),
        hlcManager,
        transaction,
      );
      // A reinsert authors the complete row at its new insertion timestamp.
      // Retain attempted values while projecting, but discard their old ages.
      await _context.resetReinsertedFieldClocks(
        crdtDataRows,
        transaction,
        unwritten: unwritten,
      );
      await _context.markCrdtRowsDeleted(
        crdtDataRows,
        false,
        CrdtDataDeletedReason.userReinsert,
        transaction,
      );
      // Hidden rows already released their old unique claims; seed projection
      // from the restored rows to resolve their new values.
      await _maybeProject(tableName, rowIds, null, transaction);
      // Only projected fields need a metadata row to hold their authored value.
      // All other fields now inherit the insertion timestamp implicitly.
      await CrdtDataField.db.deleteWhere(
        _session,
        where: (t) =>
            t.rowId.inSet(crdtDataRows.map((row) => row.id!).toSet()) &
            t.attemptedValue.id.equals(null) &
            (unwritten.isEmpty ? Constant.bool(true) : t.id.notInSet(unwritten)),
        transaction: transaction,
        noReturn: true,
      );
    });
  }

  /// Captures the old projection closure before a set-based physical update.
  ///
  /// Updating a winning unique tuple can disconnect its released claimants.
  /// Select targets while the write transaction holds the node lock. The
  /// caller must update these identities instead of evaluating a limited
  /// predicate again, which could select different rows without a total order.
  Future<({Set<UuidValue> rowIds, Set<MergeRowKey> projectionRows})?>
  planLocalUpdateWhere<T extends TableRow>(
    List<Column> columns,
    Expression where,
    Transaction transaction, {
    int? limit,
    int? offset,
    Column? orderBy,
    List<Column>? orderByList,
  }) async {
    final table = _session.db.serializationManager.getTableForType(T)!;
    if (!_foreignKeyProjector.needsProjection(
      table.tableName,
      columns.map((column) => column.columnName).toSet(),
    )) {
      return null;
    }

    final rows = await _session.db.find<T>(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy,
      orderByList: orderByList,
      transaction: transaction,
    );
    final rowIds = {for (final row in rows) row.id as UuidValue};
    if (rowIds.isEmpty) {
      return (rowIds: rowIds, projectionRows: const <MergeRowKey>{});
    }

    final plan = await _foreignKeyProjector.project(
      transaction,
      seedTables: {table.tableName},
      seedRows: {for (final rowId in rowIds) (table.tableName, rowId)},
      materialize: false,
    );
    return (rowIds: rowIds, projectionRows: plan.domain.keys.toSet());
  }

  /// Records CRDT field metadata for updated rows.
  ///
  /// [authoredColumnValues] marks a write that reached the domain without a
  /// planning pass, which is the set-based `updateWhere`. Every accepted column
  /// value it carries is authored, so it overlays the attempted value a
  /// projection is holding for the same field. Without the overlay the pass
  /// below would read that stale attempt as the authored value and restore it
  /// over the write.
  ///
  /// [unwrittenBefore] is what [readUnwrittenFields] returned before a write of
  /// whole rows.
  Future<void> afterUpdate<T extends TableRow>(
    List<T> updatedRows,
    List<Column>? columns,
    Transaction transaction, {
    bool projectionUnchanged = false,
    bool authoredColumnValues = false,
    Set<MergeRowKey> projectionRows = const {},
    Map<MergeRowKey, Map<String, Object?>> domainBeforeUpsert = const {},
    Map<MergeRowKey, Map<String, Object?>> upsertInputs = const {},
    Set<String> upsertConflictColumns = const {},
    UnwrittenFields unwrittenBefore = const {},
  }) async {
    if (updatedRows.isEmpty) return;

    _databaseContext.watchEffects.record(
      transaction,
      {updatedRows.first.table.tableName},
    );

    await _foreignKeyProjector.assertVisibleTargets(updatedRows, columns, transaction);

    await _forTrackedRows(updatedRows, transaction, (
      tableName,
      rowIds,
      _,
    ) async {
      // Serverpod's full-row upsert updates only non-conflict columns. Keep
      // the caller's null `columns` separate from this physical write set so
      // unchanged projected values still follow full-row passthrough rules.
      final writtenColumns =
          columns ??
          (upsertConflictColumns.isEmpty
              ? null
              : _context
                    .syncedColumnsOf(updatedRows.first.table)
                    .where((c) => !upsertConflictColumns.contains(c.columnName))
                    .toList());
      final crdtDataRows = await _context.findRequiredCrdtRows(
        tableName,
        rowIds,
        'updated',
        transaction,
      );
      final implicitForeignKeyRepairFields = columns == null
          ? await _foreignKeyProjector.findImplicitRepairFields(
              tableName: tableName,
              rowIds: rowIds,
              transaction: transaction,
            )
          : const <MergeFieldKey>{};
      // A null foreign key is resolved to its column default before the
      // physical upsert, so the stored value can equal a projected default the
      // caller never wrote. Passthrough is about what the caller supplied.
      Object? suppliedValue(UuidValue rowId, String columnName, Object? stored) {
        final input = upsertInputs[(tableName, rowId)];
        if (input == null || !input.containsKey(columnName)) return stored;
        return input[columnName];
      }

      // Explicit columns author even an unchanged null; full-row passthrough
      // keeps the claim behind an unchanged displayed alternative.
      final authoredOverlays = <MergeFieldKey, Object?>{
        if (authoredColumnValues)
          for (final row in updatedRows)
            for (final MapEntry(key: columnName, value: value)
                in _authoredValuesFromRow(row, writtenColumns).entries)
              (tableName, row.id as UuidValue, columnName): value
        else
          // Only rows returned by the physical upsert were accepted by its
          // `updateWhere` predicate.
          for (final row in updatedRows)
            if (domainBeforeUpsert.containsKey((tableName, row.id)))
              for (final MapEntry(key: columnName, value: value)
                  in _authoredValuesFromRow(row, writtenColumns).entries)
                if ((domainBeforeUpsert[(tableName, row.id)]?.containsKey(columnName) ??
                        false) &&
                    (columns != null ||
                        !projectionValuesEqual(
                          domainBeforeUpsert[(tableName, row.id)]![columnName],
                          suppliedValue(row.id as UuidValue, columnName, value),
                        )))
                  (tableName, row.id as UuidValue, columnName): value,
      };
      _uniqueResolver.validateAuthoredFields(authoredOverlays);
      await _recordUpdatedFields(
        updatedRows,
        crdtDataRows,
        writtenColumns,
        transaction,
        skippedFields: {
          ...implicitForeignKeyRepairFields.difference(
            authoredOverlays.keys.toSet(),
          ),
          ...(await _context.findStillUnwrittenFields(
            unwrittenBefore,
            transaction,
          )).keys,
        },
      );
      if (projectionUnchanged &&
          await _foreignKeyProjector.canLeaveLocalProjectionUnchanged(
            updatedRows,
            transaction,
            inserting: false,
            columns: writtenColumns,
          )) {
        return;
      }
      final updatedColumnNames = writtenColumns
          ?.map((column) => column.columnName)
          .toSet();
      await _maybeProject(
        tableName,
        rowIds,
        updatedColumnNames,
        transaction,
        authoredOverlays: authoredOverlays,
        projectionRows: {...projectionRows, ...domainBeforeUpsert.keys},
      );
    });
  }

  Future<void> _maybeProject(
    String tableName,
    Set<UuidValue> rowIds,
    Set<String>? columnNames,
    Transaction transaction, {
    Map<MergeFieldKey, Object?> authoredOverlays = const {},
    Set<MergeRowKey> projectionRows = const {},
  }) async {
    if (_foreignKeyProjector.needsProjection(tableName, columnNames)) {
      await _foreignKeyProjector.project(
        transaction,
        seedTables: {tableName},
        // A physical local write can remove the old tuple from the seed row.
        // Retain its pre-write closure so released claimants are reconsidered.
        seedRows: {...projectionRows, for (final rowId in rowIds) (tableName, rowId)},
        authoredOverlays: authoredOverlays,
      );
    }
  }

  Future<void> _forTrackedRows<T extends TableRow>(
    List<T> rows,
    Transaction transaction,
    Future<void> Function(
      String tableName,
      Set<UuidValue> rowIds,
      HlcManager hlcManager,
    )
    record,
  ) async {
    if (rows.isEmpty) return;
    if (!isCrdtTracked<T>(rows.first.table)) return;

    final hlcManager = _context.hlcManagerFor(transaction);
    await record(
      rows.first.table.tableName,
      rows.uuidRowIds,
      hlcManager,
    );
  }

  CrdtDataRow _newCrdtDataRow(
    int tableId,
    UuidValue rowId,
    HlcManager hlcManager,
    Transaction transaction,
  ) {
    final hlc = hlcManager.increment();

    return CrdtDataRow(
      syncRevision: _context.revisionFor(transaction),
      spaceId: hlcManager.normalizedSpaceId,
      tblId: tableId,
      uuidRowId: rowId,
      nodeId: hlcManager.normalizedNodeId,
      hlcDatetime: hlc.datetime,
      hlcCounter: hlc.counter,
    );
  }

  Future<List<CrdtDataRow>> _touchCrdtRows(
    List<CrdtDataRow> rows,
    HlcManager hlcManager,
    Transaction transaction,
  ) async {
    if (rows.isEmpty) return [];

    return CrdtDataRow.db.update(
      _session,
      [for (final row in rows) _context.withNextHlc(row, hlcManager, transaction)],
      columns: (t) => [
        t.nodeId,
        t.hlcDatetime,
        t.hlcCounter,
        t.syncRevision,
        t.sourcePeerId,
      ],
      transaction: transaction,
    );
  }

  Future<void> _recordUpdatedFields<T extends TableRow>(
    List<T> updatedRows,
    List<CrdtDataRow> crdtDataRows,
    List<Column>? columns,
    Transaction transaction, {
    Set<MergeFieldKey> skippedFields = const {},
  }) async {
    if (updatedRows.isEmpty || crdtDataRows.isEmpty) return;

    final crdtDataRowByUuid = {
      for (final r in crdtDataRows) r.uuidRowId: r,
    };

    final table = updatedRows.first.table;
    final updatedColumnList = (columns ?? _context.syncedColumnsOf(table))
        .crdtSyncableColumns
        .toList();
    if (updatedColumnList.isEmpty) return;

    final (_, colMap) = _context.schema[table.tableName]!;
    final schemaColumns = [
      for (final column in updatedColumnList)
        colMap[column.columnName] ??
            (throw StateError(
              'No CRDT schema column for ${table.tableName}.${column.columnName}',
            )),
    ];
    await _context.upsertCrdtFieldsForRows(
      table.tableName,
      [
        for (final row in updatedRows) crdtDataRowByUuid[row.id as UuidValue]!,
      ],
      schemaColumns,
      transaction,
      skippedFields: skippedFields,
    );
  }

  /// Soft-deletes rows by recording a tombstone instead of removing them.
  ///
  /// Expects a matching [CrdtDataRow] per domain row (`uuidRowId` = domain id).
  Future<void> insteadOfDelete<T extends TableRow>(
    List<T> deletedRows,
    Transaction transaction,
  ) async {
    if (deletedRows.isEmpty) return;
    if (!isCrdtTracked<T>(deletedRows.first.table)) return;
    final tableName = deletedRows.first.table.tableName;
    await _softDeleteRowsByTable(
      tableName,
      deletedRows.uuidRowIds,
      transaction,
      null,
      CrdtDataDeletedReason.userDelete,
    );
    await _maybeProject(
      tableName,
      deletedRows.uuidRowIds,
      null,
      transaction,
    );
  }

  Future<void> _softDeleteRowsByTable(
    String tableName,
    Set<UuidValue> rowIds,
    Transaction transaction,
    Set<String>? processedRowIds,
    CrdtDataDeletedReason reason,
  ) async {
    if (rowIds.isEmpty) return;
    if (!_context.isCrdtTrackedTableName(tableName)) return;

    final processing = processedRowIds ?? {};
    final unprocessedRowIds = rowIds
        .where((rowId) => processing.add('$tableName:$rowId'))
        .toSet();

    if (unprocessedRowIds.isEmpty) return;

    final crdtDataRows = await _context.findRequiredCrdtRows(
      tableName,
      unprocessedRowIds,
      'deleted',
      transaction,
      includeDeleted: true,
    );

    try {
      final visibleCrdtRows = crdtDataRows.where((row) => !row.isHidden).toList();

      if (visibleCrdtRows.isEmpty) return;
      final visibleRowIds = visibleCrdtRows.map((row) => row.uuidRowId).toSet();

      final cascadeDeletes = await _foreignKeyProjector.applyDeleteActions(
        tableName,
        visibleRowIds,
        transaction,
        processing,
      );
      await _context.markCrdtRowsDeleted(visibleCrdtRows, true, reason, transaction);
      for (final MapEntry(key: childTableName, value: childIds)
          in cascadeDeletes.entries) {
        await _softDeleteRowsByTable(
          childTableName,
          childIds,
          transaction,
          processing,
          CrdtDataDeletedReason.userCascadeDelete,
        );
      }
    } finally {
      for (final rowId in unprocessedRowIds) {
        processing.remove('$tableName:$rowId');
      }
    }
  }

  /// IDs of the given rows that are soft-deleted.
  Future<Set<UuidValue>> deletedRowIds<T extends TableRow>(
    List<T> rows,
    Transaction transaction,
  ) async {
    final rowIds = {
      for (final row in rows)
        if (row.id is UuidValue) row.id as UuidValue,
    };
    if (rowIds.isEmpty) return {};

    final table = rows.first.table;
    if (!isCrdtTracked<T>(table)) return {};

    final crdtRows = await _context.findCrdtRows(
      table.tableName,
      rowIds,
      transaction,
    );
    return {
      for (final row in crdtRows)
        if (row.isHidden) row.uuidRowId,
    };
  }
}
