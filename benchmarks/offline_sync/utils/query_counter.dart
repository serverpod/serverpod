// Query-counting Database proxy used to report merge query volumes.

import 'package:serverpod_database/serverpod_database.dart';

/// Database proxy that counts every database operation it delegates.
///
/// Each counted operation maps to one query issued by the caller (finds,
/// inserts, updates, deletes, locks and unsafe statements). Transaction
/// control ([transaction] itself) and metadata getters are not counted.
class QueryCountingDatabase implements Database {
  /// Creates a [QueryCountingDatabase] wrapping the [_delegate] database.
  QueryCountingDatabase(this._delegate);

  final Database _delegate;

  /// Number of database operations delegated so far.
  int queryCount = 0;

  /// Top-level rows returned by read APIs, including CRDT metadata and repeated
  /// reads. This is result volume, not SQLite page reads or query-plan scans.
  int rowsRead = 0;

  /// ORM result rows grouped by model type (raw SQL results use `sql`).
  final Map<String, int> rowsReadByType = {};

  void _recordRows(String type, int count) {
    rowsRead += count;
    rowsReadByType.update(type, (value) => value + count, ifAbsent: () => count);
  }

  @override
  DatabaseAnalyzer get analyzer => _delegate.analyzer;

  @override
  DatabaseDialect get dialect => _delegate.dialect;

  @override
  DatabaseSerializationManager get serializationManager =>
      _delegate.serializationManager;

  // Stream queries execute inside Serverpod; count each emitted result rather
  // than claiming to measure its internal SQL statements.
  @override
  Stream<List<T>> watch<T extends TableRow>({
    Table? table,
    Expression? where,
    int? limit,
    int? offset,
    Column? orderBy,
    List<Column>? orderByList,
    Include? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<Table>? alsoTriggerOnTables,
  }) => _delegate
      .watch<T>(
        table: table,
        where: where,
        limit: limit,
        offset: offset,
        orderBy: orderBy,
        orderByList: orderByList,
        include: include,
        throttle: throttle,
        alsoTriggerOnTables: alsoTriggerOnTables,
      )
      .map((rows) {
        queryCount++;
        _recordRows(T.toString(), rows.length);
        return rows;
      });

  @override
  Stream<DatabaseResult> unsafeWatch(
    String query, {
    QueryParameters? parameters,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<String>? triggerOnTables,
  }) => _delegate
      .unsafeWatch(
        query,
        parameters: parameters,
        throttle: throttle,
        triggerOnTables: triggerOnTables,
      )
      .map((rows) {
        queryCount++;
        _recordRows('sql', rows.length);
        return rows;
      });

  @override
  Future<List<T>> find<T extends TableRow>({
    Table? table,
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
    queryCount++;
    final result = await _delegate.find<T>(
      table: table,
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy,
      orderByList: orderByList,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
    _recordRows(T.toString(), result.length);
    return result;
  }

  @override
  Future<T?> findById<T extends TableRow>(
    Object id, {
    Table? table,
    Transaction? transaction,
    Include? include,
    LockMode? lockMode,
    LockBehavior? lockBehavior,
  }) async {
    queryCount++;
    final result = await _delegate.findById<T>(
      id,
      table: table,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
    _recordRows(T.toString(), result == null ? 0 : 1);
    return result;
  }

  @override
  Future<T?> findFirstRow<T extends TableRow>({
    Table? table,
    Expression? where,
    int? offset,
    Column? orderBy,
    List<Column>? orderByList,
    Transaction? transaction,
    Include? include,
    LockMode? lockMode,
    LockBehavior? lockBehavior,
  }) async {
    queryCount++;
    final result = await _delegate.findFirstRow<T>(
      table: table,
      where: where,
      offset: offset,
      orderBy: orderBy,
      orderByList: orderByList,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
    _recordRows(T.toString(), result == null ? 0 : 1);
    return result;
  }

  @override
  Future<List<T>> insert<T extends TableRow>(
    List<T> rows, {
    Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    queryCount++;
    return _delegate.insert<T>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  @override
  Future<T> insertRow<T extends TableRow>(
    T row, {
    Transaction? transaction,
  }) async {
    queryCount++;
    return _delegate.insertRow<T>(row, transaction: transaction);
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
    queryCount++;
    return _delegate.upsert<T>(
      rows,
      conflictColumns: conflictColumns,
      updateColumns: updateColumns,
      updateWhere: updateWhere,
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  @override
  Future<T?> upsertRow<T extends TableRow>(
    T row, {
    required List<Column> conflictColumns,
    List<Column>? updateColumns,
    Expression? updateWhere,
    Transaction? transaction,
  }) async {
    queryCount++;
    return _delegate.upsertRow<T>(
      row,
      conflictColumns: conflictColumns,
      updateColumns: updateColumns,
      updateWhere: updateWhere,
      transaction: transaction,
    );
  }

  @override
  Future<List<T>> update<T extends TableRow>(
    List<T> rows, {
    List<Column>? columns,
    Transaction? transaction,
    bool noReturn = false,
  }) async {
    queryCount++;
    return _delegate.update<T>(
      rows,
      columns: columns,
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  @override
  Future<T> updateRow<T extends TableRow>(
    T row, {
    List<Column>? columns,
    Transaction? transaction,
  }) async {
    queryCount++;
    return _delegate.updateRow<T>(row, columns: columns, transaction: transaction);
  }

  @override
  Future<T?> updateById<T extends TableRow>(
    Object id, {
    required List<ColumnValue> columnValues,
    Table? table,
    Transaction? transaction,
  }) async {
    queryCount++;
    return _delegate.updateById<T>(
      id,
      table: table,
      columnValues: columnValues,
      transaction: transaction,
    );
  }

  @override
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
  }) async {
    queryCount++;
    return _delegate.updateWhere<T>(
      table: table,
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

  @override
  Future<List<T>> delete<T extends TableRow>(
    List<T> rows, {
    Column? orderBy,
    List<Column>? orderByList,
    Transaction? transaction,
    bool noReturn = false,
  }) async {
    queryCount++;
    return _delegate.delete<T>(
      rows,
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
    queryCount++;
    return _delegate.deleteRow<T>(row, transaction: transaction);
  }

  @override
  Future<List<T>> deleteWhere<T extends TableRow>({
    required Expression where,
    Table? table,
    Column? orderBy,
    List<Column>? orderByList,
    Transaction? transaction,
    bool noReturn = false,
  }) async {
    queryCount++;
    return _delegate.deleteWhere<T>(
      table: table,
      where: where,
      orderBy: orderBy,
      orderByList: orderByList,
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  @override
  Future<int> count<T extends TableRow>({
    Table? table,
    Expression? where,
    int? limit,
    bool useCache = true,
    Transaction? transaction,
  }) async {
    queryCount++;
    return _delegate.count<T>(
      table: table,
      where: where,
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
    Table? table,
    LockBehavior lockBehavior = LockBehavior.wait,
  }) async {
    queryCount++;
    return _delegate.lockRows<T>(
      table: table,
      where: where,
      lockMode: lockMode,
      transaction: transaction,
      lockBehavior: lockBehavior,
    );
  }

  @override
  Future<DatabaseResult> unsafeQuery(
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
    QueryParameters? parameters,
  }) async {
    queryCount++;
    final result = await _delegate.unsafeQuery(
      query,
      timeoutInSeconds: timeoutInSeconds,
      transaction: transaction,
      parameters: parameters,
    );
    _recordRows('sql', result.length);
    return result;
  }

  @override
  Future<int> unsafeExecute(
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
    QueryParameters? parameters,
  }) async {
    queryCount++;
    return _delegate.unsafeExecute(
      query,
      timeoutInSeconds: timeoutInSeconds,
      transaction: transaction,
      parameters: parameters,
    );
  }

  @override
  Future<DatabaseResult> unsafeSimpleQuery(
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
  }) async {
    queryCount++;
    final result = await _delegate.unsafeSimpleQuery(
      query,
      timeoutInSeconds: timeoutInSeconds,
      transaction: transaction,
    );
    _recordRows('sql', result.length);
    return result;
  }

  @override
  Future<int> unsafeSimpleExecute(
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
  }) async {
    queryCount++;
    return _delegate.unsafeSimpleExecute(
      query,
      timeoutInSeconds: timeoutInSeconds,
      transaction: transaction,
    );
  }

  @override
  Future<R> transaction<R>(
    TransactionFunction<R> transactionFunction, {
    TransactionSettings? settings,
  }) async {
    return _delegate.transaction(transactionFunction, settings: settings);
  }

  @override
  Future<bool> testConnection() => _delegate.testConnection();
}
