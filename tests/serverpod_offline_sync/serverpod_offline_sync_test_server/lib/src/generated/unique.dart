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

import 'package:serverpod/serverpod.dart' as _is;

abstract class Unique
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  Unique._({
    this.id,
    this.spaceId,
    required this.name,
  });

  factory Unique({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
  }) = _UniqueImpl;

  factory Unique.fromJson(Map<String, dynamic> jsonSerialization) {
    return Unique(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
    );
  }

  static final t = UniqueTable();

  static const db = UniqueRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Unique]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Unique copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Unique',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Unique',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
    };
  }

  static UniqueInclude include() {
    return UniqueInclude._();
  }

  static UniqueIncludeList includeList({
    _is.WhereExpressionBuilder<UniqueTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UniqueTable>? orderBy,
    _is.OrderByListBuilder<UniqueTable>? orderByList,
    UniqueInclude? include,
  }) {
    return UniqueIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Unique.t),
      orderByList: orderByList?.call(Unique.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UniqueImpl extends Unique {
  _UniqueImpl({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
       );

  /// Returns a shallow copy of this [Unique]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Unique copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
  }) {
    return Unique(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
    );
  }
}

class UniqueUpdateTable extends _is.UpdateTable<UniqueTable> {
  UniqueUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );
}

class UniqueTable extends _is.Table<_is.UuidValue?> {
  UniqueTable({super.tableRelation}) : super(tableName: 'unique') {
    updateTable = UniqueUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
  }

  late final UniqueUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  late final _is.ColumnString name;

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    name,
  ];
}

class UniqueInclude extends _is.IncludeObject {
  UniqueInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => Unique.t;
}

class UniqueIncludeList extends _is.IncludeList {
  UniqueIncludeList._({
    _is.WhereExpressionBuilder<UniqueTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Unique.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => Unique.t;
}

class UniqueRepository {
  const UniqueRepository._();

  /// Returns a list of [Unique]s matching the given query parameters.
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
  Future<List<Unique>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UniqueTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UniqueTable>? orderBy,
    _is.OrderByListBuilder<UniqueTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Unique>(
      table: Unique.t,
      where: where?.call(Unique.t),
      orderBy: orderBy?.call(Unique.t),
      orderByList: orderByList?.call(Unique.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Unique]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Unique.t`.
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
  _ida.Stream<List<Unique>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UniqueTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UniqueTable>? orderBy,
    _is.OrderByListBuilder<UniqueTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Unique>(
      table: Unique.t,
      where: where?.call(Unique.t),
      orderBy: orderBy?.call(Unique.t),
      orderByList: orderByList?.call(Unique.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Unique] matching the given query parameters.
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
  Future<Unique?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UniqueTable>? where,
    int? offset,
    _is.OrderByBuilder<UniqueTable>? orderBy,
    _is.OrderByListBuilder<UniqueTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Unique>(
      table: Unique.t,
      where: where?.call(Unique.t),
      orderBy: orderBy?.call(Unique.t),
      orderByList: orderByList?.call(Unique.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Unique] by its [id] or null if no such row exists.
  Future<Unique?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Unique>(
      id,
      table: Unique.t,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Unique]s in the list and returns the inserted rows.
  ///
  /// The returned [Unique]s will have their `id` fields set.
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
  Future<List<Unique>> insert(
    _is.DatabaseSession session,
    List<Unique> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Unique>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Unique] and returns the inserted row.
  ///
  /// The returned [Unique] will have its `id` field set.
  Future<Unique> insertRow(
    _is.DatabaseSession session,
    Unique row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Unique>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Unique]s in the list and returns the resulting rows.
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
  /// The returned [Unique]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Unique>> upsert(
    _is.DatabaseSession session,
    List<Unique> rows, {
    required _is.ColumnSelections<UniqueTable> conflictColumns,
    _is.ColumnSelections<UniqueTable>? updateColumns,
    _is.WhereExpressionBuilder<UniqueTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Unique>(
      rows,
      conflictColumns: conflictColumns(Unique.t),
      updateColumns: updateColumns?.call(Unique.t),
      updateWhere: updateWhere?.call(Unique.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Unique] and returns the resulting row.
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
  /// The returned [Unique] will have its `id` field set.
  Future<Unique?> upsertRow(
    _is.DatabaseSession session,
    Unique row, {
    required _is.ColumnSelections<UniqueTable> conflictColumns,
    _is.ColumnSelections<UniqueTable>? updateColumns,
    _is.WhereExpressionBuilder<UniqueTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Unique>(
      row,
      conflictColumns: conflictColumns(Unique.t),
      updateColumns: updateColumns?.call(Unique.t),
      updateWhere: updateWhere?.call(Unique.t),
      transaction: transaction,
    );
  }

  /// Updates all [Unique]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Unique>> update(
    _is.DatabaseSession session,
    List<Unique> rows, {
    _is.ColumnSelections<UniqueTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Unique>(
      rows,
      columns: columns?.call(Unique.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Unique]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Unique> updateRow(
    _is.DatabaseSession session,
    Unique row, {
    _is.ColumnSelections<UniqueTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Unique>(
      row,
      columns: columns?.call(Unique.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Unique] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Unique?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<UniqueUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Unique>(
      id,
      table: Unique.t,
      columnValues: columnValues(Unique.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Unique]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Unique>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<UniqueUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<UniqueTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UniqueTable>? orderBy,
    _is.OrderByListBuilder<UniqueTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Unique>(
      table: Unique.t,
      columnValues: columnValues(Unique.t.updateTable),
      where: where(Unique.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Unique.t),
      orderByList: orderByList?.call(Unique.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Unique]s in the list and returns the deleted rows.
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
  Future<List<Unique>> delete(
    _is.DatabaseSession session,
    List<Unique> rows, {
    _is.OrderByBuilder<UniqueTable>? orderBy,
    _is.OrderByListBuilder<UniqueTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Unique>(
      rows,
      orderBy: orderBy?.call(Unique.t),
      orderByList: orderByList?.call(Unique.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Unique].
  Future<Unique> deleteRow(
    _is.DatabaseSession session,
    Unique row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Unique>(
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
  Future<List<Unique>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<UniqueTable> where,
    _is.OrderByBuilder<UniqueTable>? orderBy,
    _is.OrderByListBuilder<UniqueTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Unique>(
      table: Unique.t,
      where: where(Unique.t),
      orderBy: orderBy?.call(Unique.t),
      orderByList: orderByList?.call(Unique.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UniqueTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Unique>(
      table: Unique.t,
      where: where?.call(Unique.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Unique] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<UniqueTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Unique>(
      table: Unique.t,
      where: where(Unique.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
