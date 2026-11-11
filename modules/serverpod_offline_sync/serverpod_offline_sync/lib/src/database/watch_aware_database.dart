import 'package:meta/meta.dart';
import 'package:serverpod_database/serverpod_database.dart';

import '../generated/data/row.dart';
import 'recorder.dart';

/// Forwards the writes Offline Sync passes through without tracking, and keeps
/// watches correct when those writes change Offline Sync metadata.
///
/// Offline Sync records the tables its own writes change, so watches can skip
/// metadata events that leave their results unchanged. Writes through this
/// class are not recorded: a write to `CrdtDataRow` marks its transaction as
/// uncertain, which makes every watch query again.
/// Offline Sync's own metadata writes use the wrapped database directly.
@internal
class WatchAwareDatabase {
  /// Shares the watch bookkeeping of every wrapper over [_delegate].
  WatchAwareDatabase(this._delegate, this._context) {
    _context.bindWatchEffects(_delegate);
  }

  final Database _delegate;
  final OfflineSyncDatabaseContext _context;

  /// Forwards [Database.insert].
  Future<List<T>> insert<T extends TableRow>(
    List<T> rows, {
    Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) => _write(
    rows.firstOrNull?.table,
    transaction,
    () => _delegate.insert<T>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    ),
  );

  /// Forwards [Database.upsert].
  Future<List<T>> upsert<T extends TableRow>(
    List<T> rows, {
    required List<Column> conflictColumns,
    List<Column>? updateColumns,
    Expression? updateWhere,
    Transaction? transaction,
    bool noReturn = false,
  }) => _write(
    rows.firstOrNull?.table,
    transaction,
    () => _delegate.upsert<T>(
      rows,
      conflictColumns: conflictColumns,
      updateColumns: updateColumns,
      updateWhere: updateWhere,
      transaction: transaction,
      noReturn: noReturn,
    ),
  );

  /// Forwards [Database.update].
  Future<List<T>> update<T extends TableRow>(
    List<T> rows, {
    List<Column>? columns,
    Transaction? transaction,
    bool noReturn = false,
  }) => _write(
    rows.firstOrNull?.table,
    transaction,
    () => _delegate.update<T>(
      rows,
      columns: columns,
      transaction: transaction,
      noReturn: noReturn,
    ),
  );

  /// Forwards [Database.updateRow].
  Future<T> updateRow<T extends TableRow>(
    T row, {
    List<Column>? columns,
    Transaction? transaction,
  }) => _write(
    row.table,
    transaction,
    () => _delegate.updateRow<T>(row, columns: columns, transaction: transaction),
  );

  /// Forwards [Database.updateWhere].
  Future<List<T>> updateWhere<T extends TableRow>({
    required List<ColumnValue> columnValues,
    required Expression where,
    Table? table,
    int? limit,
    int? offset,
    Column? orderBy,
    List<Column>? orderByList,
    Transaction? transaction,
    bool noReturn = false,
  }) => _write(
    table ?? _delegate.serializationManager.getTableForType(T),
    transaction,
    () => _delegate.updateWhere<T>(
      table: table,
      columnValues: columnValues,
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy,
      orderByList: orderByList,
      transaction: transaction,
      noReturn: noReturn,
    ),
  );

  /// Forwards [Database.deleteWhere].
  Future<List<T>> deleteWhere<T extends TableRow>({
    required Expression where,
    Table? table,
    Column? orderBy,
    List<Column>? orderByList,
    Transaction? transaction,
    bool noReturn = false,
  }) => _write(
    table ?? _delegate.serializationManager.getTableForType(T),
    transaction,
    () => _delegate.deleteWhere<T>(
      table: table,
      where: where,
      orderBy: orderBy,
      orderByList: orderByList,
      transaction: transaction,
      noReturn: noReturn,
    ),
  );

  /// Forwards [Database.unsafeQuery].
  Future<DatabaseResult> unsafeQuery(
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
    QueryParameters? parameters,
  }) => _sql(
    query,
    transaction,
    () => _delegate.unsafeQuery(
      query,
      timeoutInSeconds: timeoutInSeconds,
      transaction: transaction,
      parameters: parameters,
    ),
  );

  /// Forwards [Database.unsafeExecute].
  Future<int> unsafeExecute(
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
    QueryParameters? parameters,
  }) => _sql(
    query,
    transaction,
    () => _delegate.unsafeExecute(
      query,
      timeoutInSeconds: timeoutInSeconds,
      transaction: transaction,
      parameters: parameters,
    ),
  );

  /// Forwards [Database.unsafeSimpleQuery].
  Future<DatabaseResult> unsafeSimpleQuery(
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
  }) => _sql(
    query,
    transaction,
    () => _delegate.unsafeSimpleQuery(
      query,
      timeoutInSeconds: timeoutInSeconds,
      transaction: transaction,
    ),
  );

  /// Forwards [Database.unsafeSimpleExecute].
  Future<int> unsafeSimpleExecute(
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
  }) => _sql(
    query,
    transaction,
    () => _delegate.unsafeSimpleExecute(
      query,
      timeoutInSeconds: timeoutInSeconds,
      transaction: transaction,
    ),
  );

  /// Bounds uncertainty for direct metadata writes to their operation lifetime.
  /// Other typed writes already have unfiltered native notification paths.
  Future<R> _write<R>(
    Table? table,
    Transaction? transaction,
    Future<R> Function() write,
  ) => _run(
    transaction,
    write,
    uncertain: table?.unqualifiedTableName == CrdtDataRow.t.tableName,
  );

  /// Conservatively recognizes direct metadata SQL without parsing statements.
  /// Reads, comments, and literals may also cause a temporary uncertain effect.
  /// Indirect metadata writers must explicitly disable filtering in the context.
  Future<R> _sql<R>(
    String query,
    Transaction? transaction,
    Future<R> Function() execute,
  ) => _run(
    transaction,
    execute,
    uncertain: query.toLowerCase().contains(CrdtDataRow.t.tableName.toLowerCase()),
  );

  Future<R> _run<R>(
    Transaction? transaction,
    Future<R> Function() execute, {
    required bool uncertain,
  }) async {
    if (!uncertain) return execute();
    final effects = _context.watchEffects;
    if (transaction != null) {
      effects.unknown(transaction);
      return execute();
    }

    // Standalone calls finish their autocommit (or driver-owned transaction)
    // before returning. Seal first: the native event can arrive before then.
    final operation = Object();
    effects
      ..begin(operation)
      ..unknown(operation)
      ..seal(operation);
    try {
      return await execute();
    } finally {
      // Errors such as SQLite OR FAIL can retain earlier row changes. Publishing
      // uncertainty is safe even when the statement changed nothing or rolled back.
      effects.committed(operation);
    }
  }
}
