import 'dart:async';

import 'package:meta/meta.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';
import 'package:serverpod_shared/serverpod_shared.dart';
// We only use the `source_span` package to generated expected inputs for the
// `sqlparser` package, which depends on it for public interfaces.
// ignore: depend_on_referenced_packages
import 'package:sqlite3/common.dart' hide Session;
import 'package:sqlite_async/sqlite_async.dart';
import 'package:sqlparser/sqlparser.dart'
    show
        BaseSelectStatement,
        BeginTransactionStatement,
        CommitStatement,
        DeleteStatement,
        InsertStatement,
        ParserEntrypoint,
        SqlEngine,
        Statement,
        UpdateStatement;

import '../../../serverpod_database.dart';
import '../../concepts/table_relation.dart';
import '../../interface/database_connection.dart';
import '../../util/column_alias_resolver.dart';
import '../../util/query_result_parser.dart';
import '../postgres/sql_query_builder.dart';
import 'sqlite_batch_executor.dart';
import 'sqlite_database_result.dart';
import 'sqlite_pool_manager.dart';
import 'sqlite_query_parameters.dart';
import 'sqlite_statement_batch.dart';
import 'watch_trigger_tables.dart';

/// A connection to the SQLite database.
@internal
class SqliteDatabaseConnection extends DatabaseConnection<SqlitePoolManager> {
  SqliteDatabaseConnection(super.poolManager);

  static final _sqlEngine = SqlEngine();

  Zone? _currentTransactionParentZone;

  Future<SqliteDatabase> get _sqliteConnection => poolManager.database;

  @override
  Future<bool> testConnection() async {
    return poolManager.testConnection();
  }

  @override
  Future<List<T>> find<T extends TableRow>(
    DatabaseSession session, {
    Expression? where,
    int? limit,
    int? offset,
    Column? orderBy,
    List<Column>? orderByList,
    Include? include,
    Transaction? transaction,
    LockMode? lockMode,
    LockBehavior? lockBehavior,
  }) async {
    var table = _getTableOrAssert<T>(session, operation: 'find');
    var orderByCols = _resolveOrderBy(orderByList, orderBy);

    await _warnIfSqliteIgnoresLockBehavior(
      session,
      operation: 'finding rows',
      lockBehavior: lockBehavior,
    );

    var query = SelectQueryBuilder(table: table)
        .withSelectFields(table.columns)
        .withWhere(where)
        .withOrderBy(orderByCols)
        .withLimit(limit)
        .withOffset(offset)
        .withInclude(include)
        .build();

    return _deserializedMappedQuery<T>(
      session,
      query,
      table: table,
      timeoutInSeconds: 60,
      transaction: transaction,
      include: include,
    );
  }

  @override
  Future<T?> findFirstRow<T extends TableRow>(
    DatabaseSession session, {
    Expression? where,
    int? offset,
    Column? orderBy,
    List<Column>? orderByList,
    Transaction? transaction,
    Include? include,
    LockMode? lockMode,
    LockBehavior? lockBehavior,
  }) async {
    _getTableOrAssert<T>(session, operation: 'findRow');
    var rows = await find<T>(
      session,
      where: where,
      offset: offset,
      orderBy: orderBy,
      orderByList: orderByList,
      limit: 1,
      transaction: transaction,
      include: include,
      lockBehavior: lockBehavior,
      lockMode: lockMode,
    );

    if (rows.isEmpty) return null;
    return rows.first;
  }

  @override
  Future<T?> findById<T extends TableRow>(
    DatabaseSession session,
    Object id, {
    Transaction? transaction,
    Include? include,
    LockBehavior? lockBehavior,
    LockMode? lockMode,
  }) async {
    var table = _getTableOrAssert<T>(session, operation: 'findById');
    return await findFirstRow<T>(
      session,
      where: table.id.equals(id),
      transaction: transaction,
      include: include,
      lockBehavior: lockBehavior,
      lockMode: lockMode,
    );
  }

  /// No-op for SQLite.
  ///
  /// Since SQLite allow only one write transaction at a time, locking specific
  /// rows is not necessary - nor supported by the SQLite engine. Given that
  /// [lockRows] require a transaction, the lock will be acquired implicitly.
  ///
  /// This method is no-op to maintain compatibility with code that can also
  /// be run against other databases.
  @override
  Future<void> lockRows<T extends TableRow>(
    DatabaseSession session, {
    required Expression where,
    required LockMode lockMode,
    required Transaction transaction,
    LockBehavior lockBehavior = LockBehavior.wait,
  }) async {
    await _warnIfSqliteIgnoresLockBehavior(
      session,
      operation: 'locking rows',
      lockBehavior: lockBehavior,
    );
  }

  Future<void> _warnIfSqliteIgnoresLockBehavior(
    DatabaseSession session, {
    required String operation,
    LockBehavior? lockBehavior,
  }) async {
    if (lockBehavior == null || lockBehavior == LockBehavior.wait) return;
    await session.logWarning?.call(
      'The lock behavior "$lockBehavior" has no effect when $operation '
      'on SQLite because SQLite does not support concurrent writes and the '
      'transaction will acquire a lock implicitly. To suppress this warning, '
      'either skip locking or use "LockBehavior.wait".',
    );
  }

  @override
  Future<List<T>> insert<T extends TableRow>(
    DatabaseSession session,
    List<T> rows, {
    Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    final defaultIdExpressions = <String, String>{};
    return _executeRowWrites(
      session,
      rows,
      (row, tx) => _parameterizedInsert(
        session,
        row,
        transaction: tx,
        onConflict: ignoreConflicts ? ' ON CONFLICT DO NOTHING' : '',
        returning: noReturn ? Returning.none : Returning.all,
        defaultIdExpressions: defaultIdExpressions,
      ),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  FutureOr<SqliteBatchStatement> _parameterizedInsert(
    DatabaseSession session,
    TableRow row, {
    required Transaction? transaction,
    required String onConflict,
    required Returning returning,
    required Map<String, String> defaultIdExpressions,
  }) {
    final table = row.table;
    final json = row.toJsonForDatabase() as Map<String, dynamic>;
    final columns = table.columns.where((column) {
      if (column.columnName == 'id' && row.id == null) return false;
      return json[column.columnName] != null || !column.hasDefault;
    }).toList();
    SqliteBatchStatement build(List<String> values, List<Object?> parameters) {
      return SqliteBatchStatement(
        _buildSqlSingleRowInsert(
          table: table,
          columns: columns,
          encodedValues: values,
          onConflict: onConflict,
          returning: returning,
        ),
        parameters,
      );
    }

    if (columns.isNotEmpty || onConflict.isEmpty) {
      return build(columns.map(_columnPlaceholder).toList(), [
        for (final column in columns)
          poolManager.encoder.encodeColumnParameter(
            column,
            json[column.columnName],
          ),
      ]);
    }

    // SQLite does not allow ON CONFLICT after DEFAULT VALUES. Supplying the
    // generated id leaves every other column omitted. NULL generates a rowid;
    // UUID ids instead need their actual database default expression.
    columns.add(table.id);
    if (table.id is ColumnInt) return build(['NULL'], []);

    final cached = defaultIdExpressions[table.tableName];
    if (cached != null) return build([cached], []);

    return _runGeneratedQuery(
      session,
      'SELECT dflt_value FROM pragma_table_xinfo(?) WHERE name = ?',
      parameters: [table.tableName, table.id.columnName],
      transaction: transaction,
      readOnly: true,
    ).then((metadata) {
      // Cache SQL, not its evaluated value, and only for this operation.
      final expression = metadata.single['dflt_value'] as String? ?? 'NULL';
      defaultIdExpressions[table.tableName] = expression;
      return build([expression], []);
    });
  }

  SqliteBatchStatement _parameterizedUpdate(
    TableRow row,
    List<Column>? columns, {
    required bool noReturn,
  }) {
    final table = row.table;
    final selected = (columns ?? table.managedColumns).toSet();
    if (columns != null) {
      _validateColumnsExists(selected, table.columns.toSet());
    }
    selected.removeWhere((column) => column.columnName == 'id');
    // Preserve updates that deliberately select only the id column.
    if (selected.isEmpty) selected.add(table.id);
    final json = row.toJsonForDatabase() as Map<String, dynamic>;
    return SqliteBatchStatement(
      _buildSqlUpdateWhereId(
        table: table,
        setClause: selected
            .map(
              (column) =>
                  '"${column.columnName}" = ${_columnPlaceholder(column)}',
            )
            .join(', '),
        idSqlValue: '?',
        noReturn: noReturn,
      ),
      [
        for (final column in selected)
          poolManager.encoder.encodeColumnParameter(
            column,
            json[column.columnName],
          ),
        poolManager.encoder.encodeColumnParameter(table.id, row.id),
      ],
    );
  }

  static String _columnPlaceholder(Column column) =>
      column is ColumnStructured ? 'jsonb(?)' : '?';

  Future<List<T>> _executeRowWrites<T extends TableRow>(
    DatabaseSession session,
    List<T> rows,
    FutureOr<SqliteBatchStatement> Function(T row, Transaction? transaction)
    statementForRow, {
    Transaction? transaction,
    required bool noReturn,
    bool rejectDuplicateTargets = false,
  }) async {
    if (rows.isEmpty) return [];

    final executor = _SqliteRowWriteExecutor<T>(
      connection: this,
      session: session,
      rows: rows,
      statementForRow: statementForRow,
      noReturn: noReturn,
      rejectDuplicateTargets: rejectDuplicateTargets,
    );

    return rows.length == 1
        ? executor.execute(transaction)
        : DatabaseUtil.runInTransactionOrSavepoint(
            session.db,
            transaction,
            executor.execute,
          );
  }

  Future<List<ResultSet>> _executeStatementBatch(
    DatabaseSession session,
    List<SqliteBatchStatement> statements,
    Transaction transaction, {
    required bool discardResults,
  }) async {
    final sqliteTx = _castToSqliteTransaction(transaction)!;
    if (sqliteTx._isCancelled) {
      return [for (final _ in statements) ResultSet([], null, [])];
    }
    final stopwatch = Stopwatch()..start();
    final uniformSql = statements.every(
      (statement) => statement.sql == statements.first.sql,
    );
    final sql = uniformSql
        ? statements.first.sql
        : statements.map((statement) => statement.sql).join(';\n');
    poolManager.lastDatabaseOperationTime = DateTime.now();

    try {
      final List<ResultSet> result;
      if (discardResults && uniformSql) {
        // Keep the driver's lean path when there are no result slots to
        // correlate. Mixed shapes still use one ordered worker exchange.
        await sqliteTx._ctx.executeBatch(sql, [
          for (final statement in statements) statement.parameters,
        ]);
        result = const [];
      } else {
        result = await executeSqliteBatch(sqliteTx._ctx, statements);
      }
      _logQuery(
        session,
        sql,
        stopwatch,
        numRowsAffected: result.fold<int>(
          0,
          (total, rows) => total + rows.length,
        ),
      );
      return result;
    } catch (error, trace) {
      final exception = error is DatabaseQueryException
          ? error
          : _queryExceptionFromSqliteException(error);
      _logQuery(session, sql, stopwatch, exception: exception, trace: trace);
      Error.throwWithStackTrace(exception, trace);
    }
  }

  @override
  Future<T> insertRow<T extends TableRow>(
    DatabaseSession session,
    T row, {
    Transaction? transaction,
  }) async {
    var result = await insert<T>(session, [row], transaction: transaction);

    if (result.length != 1) {
      throw DatabaseUnexpectedResultException(
        'Failed to insert row, updated number of rows is ${result.length} != 1',
      );
    }

    return result.first;
  }

  @override
  Future<List<T>> upsert<T extends TableRow>(
    DatabaseSession session,
    List<T> rows, {
    required List<Column> conflictColumns,
    List<Column>? updateColumns,
    Expression? updateWhere,
    Transaction? transaction,
    bool noReturn = false,
  }) async {
    if (rows.isEmpty) return [];

    final table = rows.first.table;
    final onConflict = InsertQueryBuilder(
      table: table,
      rows: rows,
      conflictColumns: conflictColumns,
      updateColumns: updateColumns,
      updateWhere: updateWhere,
    ).buildOnConflictClause(table.columns);
    final defaultIdExpressions = <String, String>{};
    final returning = noReturn
        ? (rows.length > 1 ? Returning.id : Returning.none)
        : Returning.all;

    return _executeRowWrites(
      session,
      rows,
      (row, tx) => _parameterizedInsert(
        session,
        row,
        transaction: tx,
        onConflict: onConflict,
        returning: returning,
        defaultIdExpressions: defaultIdExpressions,
      ),
      transaction: transaction,
      noReturn: noReturn,
      // Skipped updateWhere inputs return no id and do not count as affected.
      rejectDuplicateTargets: rows.length > 1,
    );
  }

  @override
  Future<T?> upsertRow<T extends TableRow>(
    DatabaseSession session,
    T row, {
    required List<Column> conflictColumns,
    List<Column>? updateColumns,
    Expression? updateWhere,
    Transaction? transaction,
  }) async {
    var result = await upsert<T>(
      session,
      [row],
      conflictColumns: conflictColumns,
      updateColumns: updateColumns,
      updateWhere: updateWhere,
      transaction: transaction,
    );

    if (result.isEmpty) {
      return null;
    }

    // Defensive: upsertRow passes a single row, so the underlying upsert can
    // never return more than one row. Guards against future adapter bugs.
    if (result.length > 1) {
      throw DatabaseUnexpectedResultException(
        'Failed to upsert row, affected number of rows is ${result.length} != 1',
      );
    }

    return result.first;
  }

  @override
  Future<List<T>> update<T extends TableRow>(
    DatabaseSession session,
    List<T> rows, {
    List<Column>? columns,
    Transaction? transaction,
    bool noReturn = false,
  }) async {
    if (rows.any((row) => row.id == null)) {
      throw ArgumentError.notNull('row.id');
    }
    return _executeRowWrites(
      session,
      rows,
      (row, _) => _parameterizedUpdate(row, columns, noReturn: noReturn),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  @override
  Future<T> updateRow<T extends TableRow>(
    DatabaseSession session,
    T row, {
    List<Column>? columns,
    Transaction? transaction,
  }) async {
    var updated = await update<T>(
      session,
      [row],
      columns: columns,
      transaction: transaction,
    );

    if (updated.isEmpty) {
      throw DatabaseUnexpectedResultException(
        'Failed to update row, no rows updated',
      );
    }

    return updated.first;
  }

  @override
  Future<T> updateById<T extends TableRow>(
    DatabaseSession session,
    Object id, {
    required List<ColumnValue> columnValues,
    Transaction? transaction,
  }) async {
    var table = _getTableOrAssert<T>(session, operation: 'updateById');

    if (columnValues.isEmpty) {
      throw ArgumentError('columnValues cannot be empty');
    }

    var encoder = poolManager.encoder;
    var setClause = _buildSetClause(columnValues);

    var result = await _mappedResultsQuery(
      session,
      _buildSqlUpdateWhereId(
        table: table,
        setClause: setClause,
        idSqlValue: encoder.convert(id),
      ),
      transaction: transaction,
      table: table,
    );

    if (result.isEmpty) {
      throw DatabaseUnexpectedResultException(
        'Failed to update row, no rows updated',
      );
    }

    return poolManager.serializationManager.deserialize<T>(result.first);
  }

  @override
  Future<List<T>> updateWhere<T extends TableRow>(
    DatabaseSession session, {
    required List<ColumnValue> columnValues,
    required Expression where,
    int? limit,
    int? offset,
    Column? orderBy,
    List<Column>? orderByList,
    Transaction? transaction,
    bool noReturn = false,
  }) async {
    var table = _getTableOrAssert<T>(session, operation: 'updateWhere');

    if (columnValues.isEmpty) {
      throw ArgumentError('columnValues cannot be empty');
    }

    var requiresFilteredSubquery =
        limit != null ||
        offset != null ||
        orderBy != null ||
        orderByList != null;

    String selectQuery;
    if (requiresFilteredSubquery) {
      var orders = _resolveOrderBy(orderByList, orderBy);
      // SQLite requires LIMIT if using OFFSET. In this case, use a large limit.
      var effectiveLimit = limit ?? (offset != null ? 0x7fffffff : null);
      selectQuery = SelectQueryBuilder(table: table)
          .withSelectFields([table.id])
          .withWhere(where)
          .withOrderBy(orders)
          .withLimit(effectiveLimit)
          .withOffset(offset)
          .build();
    } else {
      selectQuery = SelectQueryBuilder(
        table: table,
      ).withSelectFields([table.id]).withWhere(where).build();
    }

    // Without returned rows there is no ordering to restore in Dart. Keep the
    // selection (including pagination) inside the same SQLite statement.
    if (noReturn) {
      await _runGeneratedQuery(
        session,
        _buildSqlUpdateWhereIdIn(
          table: table,
          setClause: _buildSetClause(columnValues),
          idListSql: selectQuery,
          noReturn: true,
        ),
        transaction: transaction,
      );
      return [];
    }

    // Get ids to update, then UPDATE ... WHERE id IN (...)
    var idResult = await _mappedResultsQuery(
      session,
      selectQuery,
      transaction: transaction,
      table: table,
      prefixedColumns: true,
      readOnly: true,
    );
    if (idResult.isEmpty) return [];

    // Select result may use column or field name depending on query/engine.
    var idQueryKey = truncateIdentifier(
      table.id.fieldQueryAlias,
      DatabaseConstants.pgsqlMaxNameLimitation,
    );

    var idKey = table.id.columnName;
    var idKeyAlt = table.id.fieldName;
    var ids = idResult
        .map((r) => r[idQueryKey] ?? r[idKey] ?? r[idKeyAlt])
        .whereType<Object>()
        .toList();

    var idList = ids.map(poolManager.encoder.convert).join(', ');

    var result = await _mappedResultsQuery(
      session,
      _buildSqlUpdateWhereIdIn(
        table: table,
        setClause: _buildSetClause(columnValues),
        idListSql: idList,
        noReturn: noReturn,
      ),
      transaction: transaction,
      table: table,
    );
    if (requiresFilteredSubquery) {
      result = _restoreOperationWhereSelectionOrder(result, table, ids);
    }

    return result.map(poolManager.serializationManager.deserialize<T>).toList();
  }

  @override
  Future<List<T>> delete<T extends TableRow>(
    DatabaseSession session,
    List<T> rows, {
    Column? orderBy,
    List<Column>? orderByList,
    Transaction? transaction,
    bool noReturn = false,
  }) async {
    if (rows.isEmpty) return [];
    if (rows.any((r) => r.id == null)) {
      throw ArgumentError.notNull('row.id');
    }

    var table = rows.first.table;
    var ids = rows.map((row) => row.id!).castToIdType().toSet();
    _castToSqliteTransaction(transaction);

    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (tx) async {
        var deletedRows = await deleteWhere<T>(
          session,
          table.id.inSet(ids),
          orderBy: orderBy,
          orderByList: orderByList,
          transaction: tx,
          noReturn: noReturn,
        );

        var deletedRowCount = noReturn
            ? await _sqliteChangesFromTransaction(tx)
            : deletedRows.length;

        if (deletedRowCount != ids.length) {
          var message = deletedRowCount == 0
              ? 'Failed to delete rows, no rows deleted.'
              : 'Failed to delete rows, only $deletedRowCount of '
                    '${ids.length} rows deleted.';
          throw DatabaseUnexpectedResultException(message);
        }

        return deletedRows;
      },
    );
  }

  @override
  Future<T> deleteRow<T extends TableRow>(
    DatabaseSession session,
    T row, {
    Transaction? transaction,
  }) async {
    List<T> result;
    try {
      result = await delete<T>(session, [row], transaction: transaction);
    } on DatabaseUnexpectedResultException {
      throw DatabaseUnexpectedResultException(
        'Failed to delete row, no rows deleted.',
      );
    }

    if (result.isEmpty) {
      throw DatabaseUnexpectedResultException(
        'Failed to delete row, no rows deleted.',
      );
    }

    return result.first;
  }

  @override
  Future<List<T>> deleteWhere<T extends TableRow>(
    DatabaseSession session,
    Expression where, {
    Column? orderBy,
    List<Column>? orderByList,
    Transaction? transaction,
    bool noReturn = false,
  }) async {
    var table = _getTableOrAssert<T>(session, operation: 'deleteWhere');
    // Ordering applies to the returned deleted rows, so it is irrelevant when
    // nothing is returned.
    var orderByCols = noReturn ? null : _resolveOrderBy(orderByList, orderBy);

    // SQLite does not support DELETE ... USING. Use subquery to get ids first.
    var selectIdsQuery = SelectQueryBuilder(table: table)
        .withSelectFields([table.id])
        .withWhere(where)
        .withOrderBy(orderByCols)
        .build();

    // It is not possible to use data-modifying CTEs with delete on SQLite to
    // order the deleted rows, so we need to first select the ids and then
    // delete the rows. For the operation to be atomic, it runs inside a
    // transaction or savepoint.
    if (orderByCols != null) {
      return await DatabaseUtil.runInTransactionOrSavepoint(
        session.db,
        transaction,
        (tx) async {
          final orderedIds =
              (await _mappedResultsQuery(
                session,
                selectIdsQuery,
                readOnly: true,
                transaction: tx,
              )).map((row) {
                return poolManager.encoder.coerceColumnValue(
                  table.id,
                  row.values.first,
                ) as Object;
              }).toList();

          return await _deleteWhereOrdered<T>(
            session,
            table,
            selectIdsQuery,
            where,
            orderedIds: orderedIds,
            transaction: tx,
          );
        },
      );
    }

    return await _deleteWhereOrdered<T>(
      session,
      table,
      selectIdsQuery,
      where,
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  Future<List<T>> _deleteWhereOrdered<T extends TableRow>(
    DatabaseSession session,
    Table table,
    String selectIdsQuery,
    Expression where, {
    List<Object>? orderedIds,
    Transaction? transaction,
    bool noReturn = false,
  }) async {
    var deleteQuery =
        'DELETE FROM "${table.tableName}" '
        'WHERE "${table.id.columnName}" IN ($selectIdsQuery)'
        '${noReturn ? '' : ' RETURNING *'}';

    var result = await _mappedResultsQuery(
      session,
      deleteQuery,
      transaction: transaction,
      table: table,
    );

    if (orderedIds != null) {
      result = _restoreOperationWhereSelectionOrder(result, table, orderedIds);
    }

    return result.map(poolManager.serializationManager.deserialize<T>).toList();
  }

  @override
  Future<int> count<T extends TableRow>(
    DatabaseSession session, {
    Expression? where,
    int? limit,
    Transaction? transaction,
  }) async {
    var table = _getTableOrAssert<T>(session, operation: 'count');

    var query = CountQueryBuilder(
      table: table,
    ).withCountAlias('c').withWhere(where).withLimit(limit).build();

    var result = await _runGeneratedQuery(
      session,
      query,
      transaction: transaction,
      readOnly: true,
    );

    if (result.isEmpty) return 0;
    if (result.length != 1) return 0;

    var firstRow = result.first;
    var val = firstRow.columnAt(0);
    if (val is int) return val;
    return 0;
  }

  @override
  Future<SqliteDatabaseResult> simpleQuery(
    DatabaseSession session,
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
  }) async {
    return this.query(
      session,
      query,
      timeoutInSeconds: timeoutInSeconds,
      transaction: transaction,
      parameters: null,
    );
  }

  @override
  Future<SqliteDatabaseResult> query(
    DatabaseSession session,
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
    QueryParameters? parameters,
  }) async {
    var (sql, params) = convertQueryParametersForSqlite(query, parameters);
    var result = await _runQuery(
      session,
      sql,
      parameters: params,
      transaction: transaction,
    );
    return SqliteDatabaseResult(result);
  }

  @override
  Future<int> execute(
    DatabaseSession session,
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
    QueryParameters? parameters,
  }) async {
    var (sql, params) = convertQueryParametersForSqlite(query, parameters);

    final script = _parseSqlScriptForBatch(sql);
    if (script.length > 1 && params.isNotEmpty) {
      throw UnsupportedError(
        'Parameters are not supported for multiple statements in SQLite. To '
        'run the statements atomically, use a transaction and pass the '
        'parameters for each statement individually.',
      );
    }

    // For INSERT/UPDATE/DELETE, sqlite_async's execute() returns ResultSet with
    // 0 rows, so we need to read the affected row count via SELECT changes().
    //
    // The statements share one write lock rather than direct access to the
    // database object (`computeWithDatabase`): on the web the database lives in
    // a worker, where that access cannot be handed out. A write lock serializes
    // the statements against other writers just the same, and leaves each of
    // them auto-committing individually, as before.
    if (script.any((s) => s.isWriteStatement) && transaction == null) {
      final connection = await _sqliteConnection;
      return connection.writeLock((context) async {
        var updatedRows = 0;
        for (final statement in script) {
          await context.execute(statement.text, params);
          updatedRows += await _sqliteChangesFromContext(context);
        }
        return updatedRows;
      });
    }

    var result = await _runQueryWithScript(
      session,
      script,
      parameters: params,
      transaction: transaction,
    );

    // For INSERT/UPDATE/DELETE, sqlite_async's execute() returns ResultSet with
    // 0 rows, so we need to read the affected row count via SELECT changes().
    if (result.isEmpty && transaction != null) {
      return _sqliteChangesFromTransaction(transaction);
    }

    // This is required to match Postgres execute() behavior, which returns the
    // number of rows affected by the last statement, even if it is a SELECT
    // statement.
    return result.length;
  }

  @override
  Future<int> simpleExecute(
    DatabaseSession session,
    String query, {
    int? timeoutInSeconds,
    Transaction? transaction,
  }) async {
    return execute(
      session,
      query,
      timeoutInSeconds: timeoutInSeconds,
      transaction: transaction,
      parameters: null,
    );
  }

  @override
  Stream<List<T>> watch<T extends TableRow>(
    DatabaseSession session, {
    Expression? where,
    int? limit,
    int? offset,
    Column? orderBy,
    List<Column>? orderByList,
    Include? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<Table>? alsoTriggerOnTables,
  }) {
    var table = _getTableOrAssert<T>(session, operation: 'watch');
    var orderByCols = _resolveOrderBy(orderByList, orderBy);

    var query = SelectQueryBuilder(table: table)
        .withSelectFields(table.columns)
        .withWhere(where)
        .withOrderBy(orderByCols)
        // SQLite requires LIMIT when OFFSET is used. LIMIT -1 means no cap.
        .withLimit(offset != null ? (limit ?? -1) : limit)
        .withOffset(offset)
        .withInclude(include)
        .build();

    return _watchOutsideTransaction(
      () =>
          _unsafeWatchResultSets(
            query,
            throttle: throttle,
            triggerOnTables: collectWatchTriggerTables(
              table: table,
              where: where,
              orderBy: orderByCols,
              include: include,
              extraTables: alsoTriggerOnTables,
            ),
          ).asyncMap(
            (result) => _deserializeMappedResultSet<T>(
              session,
              result,
              table: table,
              include: include,
            ),
          ),
    );
  }

  @override
  Stream<DatabaseResult> unsafeWatch(
    DatabaseSession session,
    String query, {
    QueryParameters? parameters,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<String>? triggerOnTables,
  }) {
    var (sql, params) = convertQueryParametersForSqlite(query, parameters);
    return _watchOutsideTransaction(
      () => _unsafeWatchResultSets(
        sql,
        parameters: params,
        throttle: throttle,
        triggerOnTables: triggerOnTables,
      ).map(SqliteDatabaseResult.new),
    );
  }

  Stream<T> _watchOutsideTransaction<T>(Stream<T> Function() createStream) {
    final creationZone = _currentTransactionParentZone ?? Zone.current;
    late StreamController<T> controller;
    controller = StreamController<T>(
      onListen: () {
        // Both creating and listening to the watch may happen inside a write
        // transaction. Keep queries and included-list loading outside its lock
        // guard zone, including after the transaction has completed.
        final watchZone = _currentTransactionParentZone ?? creationZone;
        watchZone.fork().run(() {
          final subscription = createStream().listen(
            controller.add,
            onError: controller.addError,
            onDone: controller.close,
          );
          controller
            ..onPause = subscription.pause
            ..onResume = subscription.resume
            ..onCancel = subscription.cancel;
        });
      },
    );
    return controller.stream;
  }

  Stream<ResultSet> _unsafeWatchResultSets(
    String sql, {
    List<Object?> parameters = const [],
    Duration? throttle,
    Iterable<String>? triggerOnTables,
  }) {
    // Re-queries go through sqlite_async and are not logged via _logQuery
    // or stamped on lastDatabaseOperationTime. Polling every throttle
    // interval would flood session logs and treat continuous watches as
    // health-check database activity.
    return Stream.fromFuture(_sqliteConnection)
        .asyncExpand((connection) {
          return connection.watch(
            sql,
            parameters: parameters,
            throttle: throttle,
            triggerOnTables: triggerOnTables,
          );
        })
        .handleError((Object error, StackTrace trace) {
          final serverpodException = error is DatabaseQueryException
              ? error
              : _queryExceptionFromSqliteException(error);
          Error.throwWithStackTrace(serverpodException, trace);
        });
  }

  @override
  Future<R> transaction<R>(
    TransactionFunction<R> transactionFunction, {
    required TransactionSettings settings,
    required DatabaseSession session,
  }) async {
    try {
      // Set a reference to the parent zone (outside the transaction) to allow
      // for concurrent reads to operate while a write lock is held. Will skip
      // assigning if already set to preserve the highest parent zone.
      _currentTransactionParentZone ??= Zone.current;
      final connection = await _sqliteConnection;
      return await connection.writeTransaction<R>((tx) async {
        var transaction = _SqliteTransaction(tx, session);
        if (settings.deferConstraints) {
          await transaction._execute('PRAGMA defer_foreign_keys = ON');
        }
        final result = await transactionFunction(transaction);
        if (transaction._isCancelled) {
          throw _TransactionCancelledException(result);
        }
        return result;
      });
    } on _TransactionCancelledException catch (e) {
      return e.result;
    } on DatabaseException {
      rethrow;
    } on SqliteException catch (exception, trace) {
      Error.throwWithStackTrace(
        _queryExceptionFromSqliteException(exception),
        trace,
      );
    } finally {
      _currentTransactionParentZone = null;
    }
  }

  List<_ParsedSqlStatement> _parseSqlScriptForBatch(String sql) =>
      _parseSqlScript(sql)
          .where((statement) => !statement.isEmpty)
          .where((statement) => !statement.shouldSkipInBatchQuery)
          .toList();

  Future<ResultSet> _runGeneratedQuery(
    DatabaseSession session,
    String query, {
    List<Object?>? parameters,
    Transaction? transaction,
    bool readOnly = false,
  }) {
    return _runSingleStatementQuery(
      session,
      _ParsedSqlStatement.generated(query, isSelectStatement: readOnly),
      parameters: parameters,
      sqliteTx: _castToSqliteTransaction(transaction),
    );
  }

  Future<ResultSet> _runQuery(
    DatabaseSession session,
    String query, {
    List<Object?>? parameters,
    Transaction? transaction,
  }) {
    return _runQueryWithScript(
      session,
      _parseSqlScriptForBatch(query),
      parameters: parameters,
      transaction: transaction,
    );
  }

  Future<ResultSet> _runQueryWithScript(
    DatabaseSession session,
    List<_ParsedSqlStatement> script, {
    List<Object?>? parameters,
    Transaction? transaction,
  }) async {
    // If the query contain multiple statements and at least one of them is a
    // write statement, we must wrap it in a transaction or savepoint to ensure
    // it is executed atomically.
    if (script.length > 1 &&
        script.any((statement) => statement.isWriteStatement)) {
      return DatabaseUtil.runInTransactionOrSavepoint(
        session.db,
        transaction,
        (tx) => _runParsedSqlScript(
          session,
          script,
          parameters ?? const [],
          _castToSqliteTransaction(tx),
        ),
      );
    }

    return _runParsedSqlScript(
      session,
      script,
      parameters ?? const [],
      _castToSqliteTransaction(transaction),
    );
  }

  Future<ResultSet> _runParsedSqlScript(
    DatabaseSession session,
    List<_ParsedSqlStatement> script,
    List<Object?> parameters,
    _SqliteTransaction? sqliteTx,
  ) async {
    ResultSet? result;
    for (final statement in script) {
      result = await _runSingleStatementQuery(
        session,
        statement,
        parameters: parameters,
        sqliteTx: sqliteTx,
      );
    }

    return result ?? ResultSet([], null, []);
  }

  Future<ResultSet> _runSingleStatementQuery(
    DatabaseSession session,
    _ParsedSqlStatement parsed, {
    List<Object?>? parameters,
    _SqliteTransaction? sqliteTx,
  }) async {
    var startTime = DateTime.now();
    var stopwatch = Stopwatch()..start();
    parameters ??= const [];
    final statement = parsed.text.trim();
    if (statement.isEmpty) {
      return ResultSet([], null, []);
    }

    try {
      late ResultSet result;

      poolManager.lastDatabaseOperationTime = startTime;

      if (sqliteTx != null) {
        result = parsed.isSelectStatement
            ? await sqliteTx.getAll(statement, parameters)
            : await sqliteTx.execute(statement, parameters);
      } else {
        Future<ResultSet> runQuery() async {
          final connection = await _sqliteConnection;
          return parsed.isSelectStatement
              ? await connection.getAll(statement, parameters ?? const [])
              : await connection.execute(statement, parameters ?? const []);
        }

        final transactionParentZone = _currentTransactionParentZone;
        result = (parsed.isSelectStatement && transactionParentZone != null)
            ? await transactionParentZone.fork().run(runQuery)
            : await runQuery();
      }

      _logQuery(session, statement, stopwatch, numRowsAffected: result.length);
      return result;
    } catch (exception, trace) {
      final serverpodException = exception is DatabaseQueryException
          ? exception
          : _queryExceptionFromSqliteException(exception);
      _logQuery(
        session,
        statement,
        stopwatch,
        exception: serverpodException,
        trace: trace,
      );
      Error.throwWithStackTrace(serverpodException, trace);
    }
  }

  /// Maps a row from database column names to protocol field names when the
  /// table has explicit column names. Required so RETURNING * deserialization
  /// matches what Protocol expects (field names).
  static Map<String, dynamic> _rowDbColumnNamesToFieldNames(
    Table table,
    Map<String, dynamic> row,
  ) {
    if (!table.hasColumnMapping) return row;
    var result = <String, dynamic>{};
    for (var col in table.columns) {
      if (row.containsKey(col.columnName)) {
        result[col.fieldName] = row[col.columnName];
      }
    }
    return result;
  }

  Map<String, dynamic> _normalizeQueryResultRow(
    Map<String, dynamic> row,
    Table table, {
    Include? include,
    bool prefixedColumns = false,
    ColumnAliasResolver? aliasResolver,
  }) {
    if (!prefixedColumns) {
      final fieldNamedRow = table.hasColumnMapping
          ? _rowDbColumnNamesToFieldNames(table, row)
          : row;

      return {
        for (final column in table.columns)
          if (fieldNamedRow.containsKey(column.fieldName))
            column.fieldName: poolManager.encoder.coerceColumnValue(
              column,
              fieldNamedRow[column.fieldName],
            ),
      };
    }

    final normalized = Map<String, dynamic>.from(row);
    _normalizePrefixedColumns(
      normalized,
      table,
      include: include,
      aliasResolver:
          aliasResolver ?? ColumnAliasResolver.forQuery(table, include),
    );
    return normalized;
  }

  void _normalizePrefixedColumns(
    Map<String, dynamic> row,
    Table table, {
    Include? include,
    required ColumnAliasResolver aliasResolver,
  }) {
    for (final column in table.columns) {
      final key = aliasResolver.resolve(column);
      if (row.containsKey(key)) {
        row[key] = poolManager.encoder.coerceColumnValue(
          column,
          row[key],
        );
      }
    }

    include?.includes.forEach((relationField, relationInclude) {
      if (relationInclude == null || relationInclude is IncludeList) return;
      final relationTable = table.getRelationTable(relationField);
      if (relationTable == null) return;
      _normalizePrefixedColumns(
        row,
        relationTable,
        include: relationInclude,
        aliasResolver: aliasResolver,
      );
    });
  }

  String _buildSetClause(List<ColumnValue> columnValues) {
    return columnValues
        .map((columnValue) {
          return _buildSetExpression(
            columnValue.column,
            columnValue.value,
          );
        })
        .join(', ');
  }

  String _buildSetExpression(Column column, dynamic value) {
    final encodedValue = poolManager.encoder.encodeColumnValue(column, value);
    return '"${column.columnName}" = $encodedValue';
  }

  /// SQLite applies `ORDER BY`, `LIMIT`, and `OFFSET` in the preliminary
  /// `SELECT id ...` used by `updateWhere`, but the subsequent
  /// `UPDATE ... WHERE id IN (...) RETURNING *` does not preserve that row
  /// order. Re-apply the selected id order so `updateWhere` returns rows in the
  /// same order implied by the caller's query options. The same applies to
  /// delete operations, in which the result order is arbitrary. A pre-selected
  /// list of ids is then provided to restore the order.
  static Iterable<Map<String, dynamic>> _restoreOperationWhereSelectionOrder(
    Iterable<Map<String, dynamic>> rows,
    Table table,
    List<Object> ids,
  ) {
    final orderById = <Object, int>{
      for (var index = 0; index < ids.length; index++) ids[index]: index,
    };
    final sortedRows = rows.toList();
    sortedRows.sort((a, b) {
      final aIndex = orderById[a[table.id.fieldName]] ?? ids.length;
      final bIndex = orderById[b[table.id.fieldName]] ?? ids.length;
      return aIndex.compareTo(bIndex);
    });
    return sortedRows;
  }

  Future<Iterable<Map<String, dynamic>>> _mappedResultsQuery(
    DatabaseSession session,
    String query, {
    List<Object?>? parameters,
    Transaction? transaction,
    Table? table,
    Include? include,
    bool prefixedColumns = false,
    bool readOnly = false,
  }) async {
    var result = await _runGeneratedQuery(
      session,
      query,
      parameters: parameters,
      readOnly: readOnly,
      transaction: transaction,
    );

    var rows = result.map((row) => Map<String, dynamic>.from(row));
    if (table != null) {
      var aliasResolver = ColumnAliasResolver.forQuery(table, include);
      rows = rows.map(
        (row) => _normalizeQueryResultRow(
          row,
          table,
          include: include,
          prefixedColumns: prefixedColumns,
          aliasResolver: aliasResolver,
        ),
      );
    }
    // Included-list loading traverses these rows to collect parent ids before
    // deserialization traverses them again. Materialize only when rows are
    // reused, including lists nested through object relations.
    return _hasIncludedLists(include) ? rows.toList() : rows;
  }

  static bool _hasIncludedLists(Include? include) {
    if (include == null) return false;

    for (final nestedInclude in include.includes.values) {
      if (nestedInclude is IncludeList || _hasIncludedLists(nestedInclude)) {
        return true;
      }
    }

    return false;
  }

  Future<List<T>> _deserializedMappedQuery<T extends TableRow>(
    DatabaseSession session,
    String query, {
    required Table table,
    int? timeoutInSeconds,
    required Transaction? transaction,
    Include? include,
  }) async {
    var result = await _mappedResultsQuery(
      session,
      query,
      transaction: transaction,
      table: table,
      include: include,
      prefixedColumns: true,
      readOnly: true,
    );

    return _deserializeNormalizedRows<T>(
      session,
      result,
      table: table,
      include: include,
      transaction: transaction,
    );
  }

  Future<List<T>> _deserializeMappedResultSet<T extends TableRow>(
    DatabaseSession session,
    ResultSet result, {
    required Table table,
    Include? include,
  }) {
    var aliasResolver = ColumnAliasResolver.forQuery(table, include);
    var rows = result
        .map(
          (row) => _normalizeQueryResultRow(
            Map<String, dynamic>.from(row),
            table,
            include: include,
            prefixedColumns: true,
            aliasResolver: aliasResolver,
          ),
        )
        .toList();

    return _deserializeNormalizedRows<T>(
      session,
      rows,
      table: table,
      include: include,
    );
  }

  Future<List<T>> _deserializeNormalizedRows<T extends TableRow>(
    DatabaseSession session,
    Iterable<Map<String, dynamic>> result, {
    required Table table,
    Include? include,
    Transaction? transaction,
  }) async {
    var resolvedListRelations = await _queryIncludedLists(
      session,
      table,
      include,
      result,
      transaction,
    );

    var aliasResolver = ColumnAliasResolver.forQuery(table, include);

    return result
        .map(
          (rawRow) => resolvePrefixedQueryRow(
            table,
            rawRow,
            resolvedListRelations,
            include: include,
            aliasResolver: aliasResolver,
          ),
        )
        .whereType<Map<String, dynamic>>()
        .map(poolManager.serializationManager.deserialize<T>)
        .toList();
  }

  static void _logQuery(
    DatabaseSession session,
    String query,
    Stopwatch stopwatch, {
    int? numRowsAffected,
    dynamic exception,
    StackTrace? trace,
  }) {
    stopwatch.stop();
    trace ??= StackTrace.current;
    session.logQuery?.call(
      query: query,
      duration: stopwatch.elapsed,
      numRowsAffected: numRowsAffected,
      error: exception?.toString(),
      stackTrace: trace,
    );
  }

  Future<Map<String, Map<Object, List<Map<String, dynamic>>>>>
  _queryIncludedLists(
    DatabaseSession session,
    Table table,
    Include? include,
    Iterable<Map<String, dynamic>> previousResultSet,
    Transaction? transaction,
  ) async {
    if (include == null) return {};

    Map<String, Map<Object, List<Map<String, dynamic>>>> resolvedListRelations =
        {};

    for (var entry in include.includes.entries) {
      var nestedInclude = entry.value;
      var relationFieldName = entry.key;

      var relativeRelationTable = table.getRelationTable(relationFieldName);
      var tableRelation = relativeRelationTable?.tableRelation;
      if (relativeRelationTable == null || tableRelation == null) {
        throw StateError('Relation table is null.');
      }

      if (nestedInclude is IncludeList) {
        var ids = _extractPrimaryKeyForRelation<Object>(
          previousResultSet,
          tableRelation,
        );

        if (ids.isEmpty) continue;

        var relationTable = nestedInclude.table;

        var orderBy = _resolveOrderBy(
          nestedInclude.orderByList,
          nestedInclude.orderBy,
        );

        var query = SelectQueryBuilder(table: relationTable)
            .withSelectFields(relationTable.columns)
            .withWhere(nestedInclude.where)
            .withOrderBy(orderBy)
            .withLimit(nestedInclude.limit)
            .withOffset(nestedInclude.offset)
            .withWhereRelationInResultSet(ids, relativeRelationTable)
            .withInclude(nestedInclude.include)
            .build();

        var includeListResult = await _mappedResultsQuery(
          session,
          query,
          transaction: transaction,
          table: relationTable,
          include: nestedInclude,
          prefixedColumns: true,
          readOnly: true,
        );

        var resolvedLists = await _queryIncludedLists(
          session,
          nestedInclude.table,
          nestedInclude,
          includeListResult,
          transaction,
        );

        var listAliasResolver = ColumnAliasResolver.forQuery(
          relationTable,
          nestedInclude,
        );
        var resolvedList = includeListResult
            .map(
              (rawRow) => resolvePrefixedQueryRow(
                relationTable,
                rawRow,
                resolvedLists,
                include: nestedInclude,
                aliasResolver: listAliasResolver,
              ),
            )
            .whereType<Map<String, dynamic>>()
            .toList();

        resolvedListRelations.addAll(
          mapListToQueryById(
            resolvedList,
            relativeRelationTable,
            tableRelation.foreignFieldName,
          ),
        );
      } else {
        var resolvedNestedListRelations = await _queryIncludedLists(
          session,
          relativeRelationTable,
          nestedInclude,
          previousResultSet,
          transaction,
        );

        resolvedListRelations.addAll(resolvedNestedListRelations);
      }
    }

    return resolvedListRelations;
  }

  void _validateColumnsExists(Set<Column> columns, Set<Column> tableColumns) {
    var additionalColumns = columns.difference(tableColumns);
    if (additionalColumns.isNotEmpty) {
      throw ArgumentError.value(
        additionalColumns.toList().toString(),
        'columns',
        'Columns do not exist in table',
      );
    }
  }

  List<Order>? _resolveOrderBy(
    List<Column>? orderByList,
    Column<dynamic>? orderBy,
  ) {
    assert(orderByList == null || orderBy == null);
    if (orderBy != null) {
      return [orderBy is Order ? orderBy : orderBy.asc()];
    }
    if (orderByList == null || orderByList.isEmpty) return null;
    return orderByList.asOrderBy();
  }

  /// Parses [sql] into statements using [SqlEngine.parse] (tokenizer
  /// aware of comments and strings). If that does not yield statements, runs
  /// the whole script as a single statement so SQLite still executes it (no
  /// character-level splitting).
  static List<_ParsedSqlStatement> _parseSqlScript(String sql) {
    final trimmed = sql.trim();
    if (trimmed.isEmpty) return [];
    if (!trimmed.contains(';')) {
      return [_parseOneStatement(trimmed)];
    }
    final result = _sqlEngine.parse(ParserEntrypoint.multiple, trimmed);

    final out = <_ParsedSqlStatement>[];
    for (final stmt in result.rootNode.statements) {
      // Cut from the script itself, as [ParseResult.lexemeOfNode] copies the
      // whole of it for each statement.
      final text = _stripTrailingSemicolon(
        trimmed.substring(stmt.firstPosition, stmt.lastPosition),
      );
      if (text.isEmpty) continue;
      out.add(_ParsedSqlStatement(text: text, ast: stmt));
    }
    if (out.isNotEmpty) return out;
    return [_parseOneStatement(trimmed)];
  }

  static _ParsedSqlStatement _parseOneStatement(String sql) {
    final result = _sqlEngine.parse(ParserEntrypoint.statement, sql);
    final root = result.rootNode;
    return _ParsedSqlStatement(text: sql, ast: root);
  }

  static String _stripTrailingSemicolon(String sql) {
    return sql.trim().replaceFirst(RegExp(r'(?:;|\s)+$'), '');
  }
}

/// Owns the planning and result state for one ordered row-write operation.
class _SqliteRowWriteExecutor<T extends TableRow> {
  _SqliteRowWriteExecutor({
    required this.connection,
    required this.session,
    required this.rows,
    required this.statementForRow,
    required this.noReturn,
    required this.rejectDuplicateTargets,
  });

  final SqliteDatabaseConnection connection;
  final DatabaseSession session;
  final List<T> rows;
  final FutureOr<SqliteBatchStatement> Function(T row, Transaction? transaction)
  statementForRow;
  final bool noReturn;
  final bool rejectDuplicateTargets;

  final _results = <T>[];
  final _affectedIds = <Object?>{};
  var _affectedCount = 0;
  var _offset = 0;
  var _statements = <SqliteBatchStatement>[];
  var _bytes = 0;

  Future<List<T>> execute(Transaction? transaction) async {
    for (final row in rows) {
      final pending = statementForRow(row, transaction);
      final statement = pending is Future<SqliteBatchStatement>
          ? await pending
          : pending;
      final statementBytes = _estimateStatementBytes(statement);

      // Bound input transport and preparation memory. An individual large
      // row still travels alone; result slots always retain the input order.
      if (_statements.length == 256 ||
          (_statements.isNotEmpty && _bytes + statementBytes > 1024 * 1024)) {
        await _flush(transaction);
      }

      _statements.add(statement);
      _bytes += statementBytes;
    }

    await _flush(transaction);
    _validateAffectedTargets();
    return _results;
  }

  Future<void> _flush(Transaction? transaction) async {
    if (_statements.isEmpty) return;

    final List<ResultSet> returned;
    if (rows.length == 1) {
      final statement = _statements.single;
      returned = [
        await connection._runGeneratedQuery(
          session,
          statement.sql,
          parameters: statement.parameters,
          transaction: transaction,
        ),
      ];
    } else {
      returned = await connection._executeStatementBatch(
        session,
        _statements,
        transaction!,
        discardResults: noReturn && !rejectDuplicateTargets,
      );
    }

    _collectResults(returned);
    _offset += _statements.length;
    _statements = [];
    _bytes = 0;
  }

  void _collectResults(List<ResultSet> returned) {
    for (var index = 0; index < returned.length; index++) {
      final input = rows[_offset + index];
      for (final row in returned[index]) {
        final normalized = connection._normalizeQueryResultRow(
          Map<String, dynamic>.from(row),
          input.table,
        );

        if (rejectDuplicateTargets) {
          _affectedIds.add(normalized[input.table.id.fieldName]);
          _affectedCount++;
        }

        if (!noReturn) {
          _results.add(
            connection.poolManager.serializationManager.deserialize<T>(
              <String, dynamic>{
                ...input.toJson(),
                ...normalized,
              },
            ),
          );
        }
      }
    }
  }

  void _validateAffectedTargets() {
    if (rejectDuplicateTargets && _affectedIds.length != _affectedCount) {
      throw DatabaseQueryException(
        'ON CONFLICT DO UPDATE command cannot affect row a second time',
        code: SqliteErrorCode.integrityConstraintViolation,
        hint:
            'Ensure that no rows proposed for insertion within the '
            'same command have duplicate constrained values.',
      );
    }
  }

  static int _estimateStatementBytes(SqliteBatchStatement statement) {
    var bytes = statement.sql.length * 2;
    for (final value in statement.parameters) {
      bytes += switch (value) {
        String() => value.length * 2,
        List<int>() => value.length,
        _ => 8,
      };
    }
    return bytes;
  }
}

/// Statement classification for connection routing and script atomicity.
class _ParsedSqlStatement {
  _ParsedSqlStatement({required String text, required Statement ast})
    : text = text.trim(),
      isSelectStatement = ast is BaseSelectStatement,
      isWriteStatement =
          ast is InsertStatement ||
          ast is UpdateStatement ||
          ast is DeleteStatement,
      shouldSkipInBatchQuery =
          ast is BeginTransactionStatement || ast is CommitStatement;

  // Builders already know the kind of statement they generate. Execution still
  // uses the driver's single-statement API; raw scripts always use the parser.
  _ParsedSqlStatement.generated(this.text, {required this.isSelectStatement})
    : isWriteStatement = !isSelectStatement,
      shouldSkipInBatchQuery = false;

  final String text;
  final bool isSelectStatement;
  final bool isWriteStatement;
  final bool shouldSkipInBatchQuery;

  bool get isEmpty => text.isEmpty;
}

/// Single-row INSERT with bound placeholders or schema default expressions.
///
/// Used when each row may list a different set of columns (for example omitting
/// columns so the database applies column defaults).
String _buildSqlSingleRowInsert({
  required Table table,
  required List<Column> columns,
  required List<String> encodedValues,
  required String onConflict,
  required Returning returning,
}) {
  final returnClause = switch (returning) {
    Returning.none => '',
    Returning.id => ' RETURNING "${table.id.columnName}"',
    Returning.all => ' RETURNING *',
  };
  if (columns.isEmpty) {
    return 'INSERT INTO "${table.tableName}" DEFAULT VALUES'
        '$onConflict$returnClause';
  }
  final columnNames = columns.map((c) => '"${c.columnName}"').join(', ');
  final values = encodedValues.join(', ');
  return 'INSERT INTO "${table.tableName}" ($columnNames) VALUES ($values)'
      '$onConflict$returnClause';
}

String _buildSqlUpdateWhereId({
  required Table table,
  required String setClause,
  required String idSqlValue,
  bool noReturn = false,
}) {
  final returning = noReturn ? '' : ' RETURNING *';
  return 'UPDATE "${table.tableName}" SET $setClause '
      'WHERE "${table.id.columnName}" = $idSqlValue'
      '$returning';
}

String _buildSqlUpdateWhereIdIn({
  required Table table,
  required String setClause,
  required String idListSql,
  bool noReturn = false,
}) {
  final returning = noReturn ? '' : ' RETURNING *';
  return 'UPDATE "${table.tableName}" SET $setClause '
      'WHERE "${table.id.columnName}" IN ($idListSql)'
      '$returning';
}

Table _getTableOrAssert<T>(
  DatabaseSession session, {
  required String operation,
}) {
  var table = session.db.serializationManager.getTableForType(T);
  assert(table is Table, '''
You need to specify a template type that is a subclass of TableRow.
E.g. myRows = await session.db.$operation<MyTableClass>(where: ...);
Current type was $T''');
  return table!;
}

_SqliteTransaction? _castToSqliteTransaction(Transaction? transaction) {
  if (transaction == null) return null;
  if (transaction is! _SqliteTransaction) {
    throw ArgumentError.value(
      transaction,
      'transaction',
      'Transaction type does not match the required database transaction type, '
          '_SqliteTransaction. You need to create the transaction from the '
          'database by calling session.db.transaction();',
    );
  }
  return transaction;
}

/// Returns the number of rows changed by the last statement, using SQLite's
/// `changes()` function.
///
/// After INSERT/UPDATE/DELETE inside a transaction, the async driver will
/// return a [ResultSet] with 0 rows if no RETURNING is used. `SELECT changes()`
/// matches the native SQLite count for that connection.
Future<int> _sqliteChangesFromTransaction(Transaction transaction) async {
  final sqliteTx = _castToSqliteTransaction(transaction)!;
  return _rowCountFromChanges(await sqliteTx.execute('SELECT changes()', []));
}

/// Returns the number of rows changed by the last statement run on [context],
/// using SQLite's `changes()` function.
///
/// Like [_sqliteChangesFromTransaction], but for statements run under a plain
/// write lock rather than inside a transaction.
Future<int> _sqliteChangesFromContext(SqliteWriteContext context) async {
  return _rowCountFromChanges(await context.execute('SELECT changes()'));
}

/// Reads the result of a `SELECT changes()` query as a row count.
int _rowCountFromChanges(ResultSet changesResult) {
  if (changesResult.isEmpty) return 0;
  final n = changesResult.first.columnAt(0);
  return n is int ? n : int.tryParse(n.toString()) ?? 0;
}

class _SqliteSavepoint implements Savepoint {
  @override
  final String id;
  final _SqliteTransaction _transaction;

  _SqliteSavepoint(this.id, this._transaction);

  @override
  Future<void> release() async {
    await _transaction._execute('RELEASE SAVEPOINT $id');
  }

  @override
  Future<void> rollback() async {
    await _transaction._execute('ROLLBACK TO SAVEPOINT $id');
  }
}

class _SqliteTransaction implements Transaction {
  final SqliteWriteContext _ctx;
  bool _isCancelled = false;

  @override
  final Map<String, dynamic> runtimeParameters = {};

  _SqliteTransaction(this._ctx, DatabaseSession session);

  @override
  Future<void> cancel() async {
    if (_isCancelled) return;
    _isCancelled = true;
    await _ctx.execute('ROLLBACK');
  }

  Future<ResultSet> getAll(
    String query, [
    List<Object?> parameters = const [],
  ]) {
    return _ctx.getAll(query, parameters);
  }

  Future<ResultSet> execute(
    String query, [
    List<Object?> parameters = const [],
  ]) {
    if (_isCancelled) {
      return Future.value(ResultSet([], null, []));
    }
    return _ctx.execute(query, parameters);
  }

  Future<void> _execute(
    String sql, [
    List<Object?> parameters = const [],
  ]) async {
    try {
      await _ctx.execute(sql, parameters);
    } catch (exception, trace) {
      final serverpodException = exception is DatabaseQueryException
          ? exception
          : _queryExceptionFromSqliteException(exception);
      Error.throwWithStackTrace(serverpodException, trace);
    }
  }

  @override
  Future<Savepoint> createSavepoint() async {
    var id = 'savepoint_${const Uuid().v4().replaceAll(RegExp(r'-'), '_')}';
    await _execute('SAVEPOINT $id');
    return _SqliteSavepoint(id, this);
  }

  @override
  Future<void> setRuntimeParameters(
    RuntimeParametersListBuilder builder,
  ) async {
    // SQLite has no SET LOCAL or current_setting; only store options so
    // transaction.runtimeParameters is still populated for callers that read it.
    final parameters = builder(RuntimeParametersBuilder());
    for (var group in parameters) {
      runtimeParameters.addAll(group.options);
    }
  }
}

Set<T> _extractPrimaryKeyForRelation<T>(
  Iterable<Map<String, dynamic>> resultSet,
  TableRelation tableRelation,
) {
  var idFieldName = tableRelation.fieldQueryAliasWithJoins;
  return resultSet.map((e) => e[idFieldName] as T?).whereType<T>().toSet();
}

class _TransactionCancelledException<R> implements Exception {
  _TransactionCancelledException(this.result);

  /// The result of the transaction.
  final R result;
}

DatabaseQueryException _queryExceptionFromSqliteException(Object e) {
  if (e is! SqliteException) {
    var isLocked = [
      'recursive lock',
      'LockError',
    ].any((s) => e.toString().contains(s));

    if (isLocked) {
      return SqliteDatabaseLockedException(
        e.toString(),
        code: SqliteErrorCode.objectInUse,
      );
    }

    return DatabaseQueryException(e.toString());
  }

  var code = e.extendedResultCode;
  if (e.resultCode == 19 && e.message.contains('FOREIGN KEY')) {
    code = 787;
  }

  final codeString = code.toString();
  final builder = switch (codeString) {
    SqliteErrorCode.uniqueViolation => DatabaseUniqueViolationException.new,
    SqliteErrorCode.foreignKeyViolation =>
      DatabaseForeignKeyViolationException.new,
    SqliteErrorCode.objectInUse => SqliteDatabaseLockedException.new,
    _ => DatabaseQueryException.new,
  };

  return builder(e.message, code: codeString, detail: e.explanation);
}
