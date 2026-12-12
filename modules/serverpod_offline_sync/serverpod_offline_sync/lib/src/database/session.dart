import 'package:meta/meta.dart';
import 'package:serverpod_database/serverpod_database.dart';
import 'package:uuid/uuid.dart';

import '../sync/engine.dart';
import 'database.dart';
import 'recorder.dart';

/// Wraps a [DatabaseSession] to provide a [OfflineSyncDatabase] as [DatabaseSession.db].
class OfflineSyncDatabaseSession implements DatabaseSession {
  /// Creates a [OfflineSyncDatabaseSession] instance.
  OfflineSyncDatabaseSession(
    Database db, {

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
  }) : _db = db is OfflineSyncDatabase
           ? db
           : OfflineSyncDatabase(
               db,
               syncTables: syncTables,
               context: context,
               syncBatchSize: syncBatchSize,
               continuousSyncInterval: continuousSyncInterval,
               persistentUserId: persistentUserId,
             );

  /// Creates a [OfflineSyncDatabaseSession] instance that wraps a [DatabaseSession].
  factory OfflineSyncDatabaseSession.wraps(
    DatabaseSession session, {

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
  }) => OfflineSyncDatabaseSession(
    session.db,
    syncTables: syncTables,
    context: context,
    syncBatchSize: syncBatchSize,
    continuousSyncInterval: continuousSyncInterval,
    persistentUserId: persistentUserId,
  ).._wrappedSession = session;

  final OfflineSyncDatabase _db;
  DatabaseSession? _wrappedSession;
  Future<void>? _closeFuture;

  /// Closes the underlying client database.
  ///
  /// Supported for sessions created by [OfflineSyncDatabaseSession.wraps] around
  /// a [ClientDatabaseSession], including nested sync-session wrappers and the
  /// sessions returned by the generated client's `createSyncSession` method.
  /// Repeated or concurrent calls share the same close operation.
  ///
  /// Throws [UnsupportedError] for sessions constructed directly from a
  /// [Database] or wrapping a non-client session. Those connections must be
  /// closed through their owner, such as the server.
  Future<void> close() => _closeFuture ??= switch (_wrappedSession) {
    final ClientDatabaseSession session => session.close(),
    final OfflineSyncDatabaseSession session => session.close(),
    _ => Future<void>.error(
      UnsupportedError(
        'Only sync sessions wrapping a ClientDatabaseSession can be closed. '
        'Close the underlying database through its owner.',
      ),
    ),
  };

  @override
  OfflineSyncDatabase get db => _db;

  @override
  LogQueryFunction? get logQuery => null;

  @override
  LogWarningFunction? get logWarning => null;

  @override
  Transaction? transaction;
}

/// Wraps a [Database] to provide a [DatabaseSession] as [DatabaseSession.db].
@internal
class BasicDatabaseSession implements DatabaseSession {
  /// Creates a [BasicDatabaseSession] instance.
  BasicDatabaseSession(this._db);

  final Database _db;

  @override
  Database get db => _db;

  @override
  LogQueryFunction? get logQuery => null;

  @override
  LogWarningFunction? get logWarning => null;

  @override
  Transaction? transaction;
}

@internal
extension DatabaseSessionExtension on Database {
  DatabaseSession get session => BasicDatabaseSession(this);
}

/// Convenience access to a CRDT-aware database from a wrapped session.
extension OfflineSyncDatabaseAccess on DatabaseSession {
  /// Returns the [OfflineSyncDatabase] behind this session's database.
  ///
  /// It is also found behind a proxy that forwards [Database.analyzer], such as
  /// the database that `serverpod_test` gives its sessions.
  OfflineSyncDatabase get offlineSyncDb => _offlineSyncDatabaseBehind(db);
}

/// Offline sync transactions on a database typed as a plain [Database], such
/// as a server session's `db`.
///
/// Each forwards to the [OfflineSyncDatabase] behind the database, found as
/// [OfflineSyncDatabaseAccess.offlineSyncDb] finds it. Where the database is
/// typed as an [OfflineSyncDatabase], its own methods apply instead.
extension OfflineSyncDatabaseTransactions on Database {
  /// Runs [OfflineSyncDatabase.transactionForUser] on the
  /// [OfflineSyncDatabase] behind this database.
  Future<R> transactionForUser<R>(
    UuidValue userId,
    TransactionFunction<R> transactionFunction, {
    UuidValue? spaceId,
    TransactionSettings? settings,
  }) => _offlineSyncDatabaseBehind(this).transactionForUser<R>(
    userId,
    transactionFunction,
    spaceId: spaceId,
    settings: settings,
  );

  /// Runs [OfflineSyncDatabase.transactionForSpaces] on the
  /// [OfflineSyncDatabase] behind this database.
  Future<R> transactionForSpaces<R>(
    UuidValue userId,
    Set<UuidValue> spaceIds,
    Future<R> Function(OfflineSyncSpacesTransaction spaces) action, {
    TransactionSettings? settings,
  }) => _offlineSyncDatabaseBehind(this).transactionForSpaces<R>(
    userId,
    spaceIds,
    action,
    settings: settings,
  );
}

/// The [OfflineSyncDatabase] that [database] is, or that a proxy in front of it
/// hides but forwards the analyzer of.
OfflineSyncDatabase _offlineSyncDatabaseBehind(Database database) {
  if (database is OfflineSyncDatabase) return database;
  final behindProxy = offlineSyncDatabaseByDelegate[database.analyzer.database];
  if (behindProxy != null) return behindProxy;
  throw StateError(
    'This database is not an OfflineSyncDatabase. On a client, open it with '
    'createSyncSession or OfflineSyncDatabaseSession.wraps(...). On a server, '
    'construct Serverpod with '
    '`databaseInterceptor: offlineSyncDatabaseInterceptor` and call '
    '`pod.initializeOfflineSync(...)` before the session is created.',
  );
}
