/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;

import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:serverpod_database/serverpod_database.dart' as _isd;

abstract class FkChainRoot
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  FkChainRoot._({
    this.id,
    this.spaceId,
    required this.name,
  });

  factory FkChainRoot({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
  }) = _FkChainRootImpl;

  factory FkChainRoot.fromJson(Map<String, dynamic> jsonSerialization) {
    return FkChainRoot(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
    );
  }

  static final t = FkChainRootTable();

  static const db = FkChainRootRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [FkChainRoot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FkChainRoot copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FkChainRoot',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FkChainRoot',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
    };
  }

  static FkChainRootInclude include() {
    return FkChainRootInclude._();
  }

  static FkChainRootIncludeList includeList({
    _isd.WhereExpressionBuilder<FkChainRootTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainRootTable>? orderBy,
    _isd.OrderByListBuilder<FkChainRootTable>? orderByList,
    FkChainRootInclude? include,
  }) {
    return FkChainRootIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FkChainRoot.t),
      orderByList: orderByList?.call(FkChainRoot.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FkChainRootImpl extends FkChainRoot {
  _FkChainRootImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
       );

  /// Returns a shallow copy of this [FkChainRoot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FkChainRoot copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
  }) {
    return FkChainRoot(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
    );
  }
}

class FkChainRootUpdateTable extends _isd.UpdateTable<FkChainRootTable> {
  FkChainRootUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(
    table.name,
    value,
  );
}

class FkChainRootTable extends _isd.Table<_isc.UuidValue?> {
  FkChainRootTable({super.tableRelation}) : super(tableName: 'fk_chain_root') {
    updateTable = FkChainRootUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    name = _isd.ColumnString(
      'name',
      this,
    );
  }

  late final FkChainRootUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString name;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    name,
  ];
}

class FkChainRootInclude extends _isd.IncludeObject {
  FkChainRootInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => FkChainRoot.t;
}

class FkChainRootIncludeList extends _isd.IncludeList {
  FkChainRootIncludeList._({
    _isd.WhereExpressionBuilder<FkChainRootTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(FkChainRoot.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => FkChainRoot.t;
}

class FkChainRootRepository {
  const FkChainRootRepository._();

  /// Returns a list of [FkChainRoot]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<FkChainRoot>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainRootTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainRootTable>? orderBy,
    _isd.OrderByListBuilder<FkChainRootTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<FkChainRoot>(
      table: FkChainRoot.t,
      where: where?.call(FkChainRoot.t),
      orderBy: orderBy?.call(FkChainRoot.t),
      orderByList: orderByList?.call(FkChainRoot.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [FkChainRoot]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `FkChainRoot.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<FkChainRoot>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainRootTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainRootTable>? orderBy,
    _isd.OrderByListBuilder<FkChainRootTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<FkChainRoot>(
      table: FkChainRoot.t,
      where: where?.call(FkChainRoot.t),
      orderBy: orderBy?.call(FkChainRoot.t),
      orderByList: orderByList?.call(FkChainRoot.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [FkChainRoot] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<FkChainRoot?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainRootTable>? where,
    int? offset,
    _isd.OrderByBuilder<FkChainRootTable>? orderBy,
    _isd.OrderByListBuilder<FkChainRootTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<FkChainRoot>(
      table: FkChainRoot.t,
      where: where?.call(FkChainRoot.t),
      orderBy: orderBy?.call(FkChainRoot.t),
      orderByList: orderByList?.call(FkChainRoot.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [FkChainRoot] by its [id] or null if no such row exists.
  Future<FkChainRoot?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<FkChainRoot>(
      id,
      table: FkChainRoot.t,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [FkChainRoot]s in the list and returns the inserted rows.
  ///
  /// The returned [FkChainRoot]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainRoot>> insert(
    _isd.DatabaseSession session,
    List<FkChainRoot> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<FkChainRoot>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [FkChainRoot] and returns the inserted row.
  ///
  /// The returned [FkChainRoot] will have its `id` field set.
  Future<FkChainRoot> insertRow(
    _isd.DatabaseSession session,
    FkChainRoot row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<FkChainRoot>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [FkChainRoot]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [FkChainRoot]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainRoot>> upsert(
    _isd.DatabaseSession session,
    List<FkChainRoot> rows, {
    required _isd.ColumnSelections<FkChainRootTable> conflictColumns,
    _isd.ColumnSelections<FkChainRootTable>? updateColumns,
    _isd.WhereExpressionBuilder<FkChainRootTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<FkChainRoot>(
      rows,
      conflictColumns: conflictColumns(FkChainRoot.t),
      updateColumns: updateColumns?.call(FkChainRoot.t),
      updateWhere: updateWhere?.call(FkChainRoot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [FkChainRoot] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [FkChainRoot] will have its `id` field set.
  Future<FkChainRoot?> upsertRow(
    _isd.DatabaseSession session,
    FkChainRoot row, {
    required _isd.ColumnSelections<FkChainRootTable> conflictColumns,
    _isd.ColumnSelections<FkChainRootTable>? updateColumns,
    _isd.WhereExpressionBuilder<FkChainRootTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<FkChainRoot>(
      row,
      conflictColumns: conflictColumns(FkChainRoot.t),
      updateColumns: updateColumns?.call(FkChainRoot.t),
      updateWhere: updateWhere?.call(FkChainRoot.t),
      transaction: transaction,
    );
  }

  /// Updates all [FkChainRoot]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainRoot>> update(
    _isd.DatabaseSession session,
    List<FkChainRoot> rows, {
    _isd.ColumnSelections<FkChainRootTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<FkChainRoot>(
      rows,
      columns: columns?.call(FkChainRoot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [FkChainRoot]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<FkChainRoot> updateRow(
    _isd.DatabaseSession session,
    FkChainRoot row, {
    _isd.ColumnSelections<FkChainRootTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<FkChainRoot>(
      row,
      columns: columns?.call(FkChainRoot.t),
      transaction: transaction,
    );
  }

  /// Updates a single [FkChainRoot] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<FkChainRoot?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<FkChainRootUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<FkChainRoot>(
      id,
      table: FkChainRoot.t,
      columnValues: columnValues(FkChainRoot.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [FkChainRoot]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainRoot>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<FkChainRootUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<FkChainRootTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainRootTable>? orderBy,
    _isd.OrderByListBuilder<FkChainRootTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<FkChainRoot>(
      table: FkChainRoot.t,
      columnValues: columnValues(FkChainRoot.t.updateTable),
      where: where(FkChainRoot.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FkChainRoot.t),
      orderByList: orderByList?.call(FkChainRoot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [FkChainRoot]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainRoot>> delete(
    _isd.DatabaseSession session,
    List<FkChainRoot> rows, {
    _isd.OrderByBuilder<FkChainRootTable>? orderBy,
    _isd.OrderByListBuilder<FkChainRootTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<FkChainRoot>(
      rows,
      orderBy: orderBy?.call(FkChainRoot.t),
      orderByList: orderByList?.call(FkChainRoot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [FkChainRoot].
  Future<FkChainRoot> deleteRow(
    _isd.DatabaseSession session,
    FkChainRoot row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<FkChainRoot>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainRoot>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<FkChainRootTable> where,
    _isd.OrderByBuilder<FkChainRootTable>? orderBy,
    _isd.OrderByListBuilder<FkChainRootTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<FkChainRoot>(
      table: FkChainRoot.t,
      where: where(FkChainRoot.t),
      orderBy: orderBy?.call(FkChainRoot.t),
      orderByList: orderByList?.call(FkChainRoot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainRootTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<FkChainRoot>(
      table: FkChainRoot.t,
      where: where?.call(FkChainRoot.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [FkChainRoot] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<FkChainRootTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<FkChainRoot>(
      table: FkChainRoot.t,
      where: where(FkChainRoot.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
