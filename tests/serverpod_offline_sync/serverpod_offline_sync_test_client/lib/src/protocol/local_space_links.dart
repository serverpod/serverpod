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

abstract class LocalSpaceLinks
    implements _isd.TableRow<int?>, _isc.ProtocolSerialization {
  LocalSpaceLinks._({
    this.id,
    this.preferredSpaceId,
    this.activeSpaceId,
    this.sourceSpaceId,
    this.targetSpaceId,
  });

  factory LocalSpaceLinks({
    int? id,
    int? preferredSpaceId,
    int? activeSpaceId,
    int? sourceSpaceId,
    int? targetSpaceId,
  }) = _LocalSpaceLinksImpl;

  factory LocalSpaceLinks.fromJson(Map<String, dynamic> jsonSerialization) {
    return LocalSpaceLinks(
      id: jsonSerialization['id'] as int?,
      preferredSpaceId: jsonSerialization['preferredSpaceId'] as int?,
      activeSpaceId: jsonSerialization['activeSpaceId'] as int?,
      sourceSpaceId: jsonSerialization['sourceSpaceId'] as int?,
      targetSpaceId: jsonSerialization['targetSpaceId'] as int?,
    );
  }

  static final t = LocalSpaceLinksTable();

  static const db = LocalSpaceLinksRepository._();

  @override
  int? id;

  int? preferredSpaceId;

  int? activeSpaceId;

  int? sourceSpaceId;

  int? targetSpaceId;

  @override
  _isd.Table<int?> get table => t;

  /// Returns a shallow copy of this [LocalSpaceLinks]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LocalSpaceLinks copyWith({
    int? id,
    int? preferredSpaceId,
    int? activeSpaceId,
    int? sourceSpaceId,
    int? targetSpaceId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LocalSpaceLinks',
      if (id != null) 'id': id,
      if (preferredSpaceId != null) 'preferredSpaceId': preferredSpaceId,
      if (activeSpaceId != null) 'activeSpaceId': activeSpaceId,
      if (sourceSpaceId != null) 'sourceSpaceId': sourceSpaceId,
      if (targetSpaceId != null) 'targetSpaceId': targetSpaceId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LocalSpaceLinks',
      if (id != null) 'id': id,
      if (preferredSpaceId != null) 'preferredSpaceId': preferredSpaceId,
      if (activeSpaceId != null) 'activeSpaceId': activeSpaceId,
      if (sourceSpaceId != null) 'sourceSpaceId': sourceSpaceId,
      if (targetSpaceId != null) 'targetSpaceId': targetSpaceId,
    };
  }

  static LocalSpaceLinksInclude include() {
    return LocalSpaceLinksInclude._();
  }

  static LocalSpaceLinksIncludeList includeList({
    _isd.WhereExpressionBuilder<LocalSpaceLinksTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<LocalSpaceLinksTable>? orderBy,
    _isd.OrderByListBuilder<LocalSpaceLinksTable>? orderByList,
    LocalSpaceLinksInclude? include,
  }) {
    return LocalSpaceLinksIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LocalSpaceLinks.t),
      orderByList: orderByList?.call(LocalSpaceLinks.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LocalSpaceLinksImpl extends LocalSpaceLinks {
  _LocalSpaceLinksImpl({
    int? id,
    int? preferredSpaceId,
    int? activeSpaceId,
    int? sourceSpaceId,
    int? targetSpaceId,
  }) : super._(
         id: id,
         preferredSpaceId: preferredSpaceId,
         activeSpaceId: activeSpaceId,
         sourceSpaceId: sourceSpaceId,
         targetSpaceId: targetSpaceId,
       );

  /// Returns a shallow copy of this [LocalSpaceLinks]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LocalSpaceLinks copyWith({
    Object? id = _Undefined,
    Object? preferredSpaceId = _Undefined,
    Object? activeSpaceId = _Undefined,
    Object? sourceSpaceId = _Undefined,
    Object? targetSpaceId = _Undefined,
  }) {
    return LocalSpaceLinks(
      id: id is int? ? id : this.id,
      preferredSpaceId: preferredSpaceId is int?
          ? preferredSpaceId
          : this.preferredSpaceId,
      activeSpaceId: activeSpaceId is int? ? activeSpaceId : this.activeSpaceId,
      sourceSpaceId: sourceSpaceId is int? ? sourceSpaceId : this.sourceSpaceId,
      targetSpaceId: targetSpaceId is int? ? targetSpaceId : this.targetSpaceId,
    );
  }
}

class LocalSpaceLinksUpdateTable
    extends _isd.UpdateTable<LocalSpaceLinksTable> {
  LocalSpaceLinksUpdateTable(super.table);

  _isd.ColumnValue<int, int> preferredSpaceId(int? value) => _isd.ColumnValue(
    table.preferredSpaceId,
    value,
  );

  _isd.ColumnValue<int, int> activeSpaceId(int? value) => _isd.ColumnValue(
    table.activeSpaceId,
    value,
  );

  _isd.ColumnValue<int, int> sourceSpaceId(int? value) => _isd.ColumnValue(
    table.sourceSpaceId,
    value,
  );

  _isd.ColumnValue<int, int> targetSpaceId(int? value) => _isd.ColumnValue(
    table.targetSpaceId,
    value,
  );
}

class LocalSpaceLinksTable extends _isd.Table<int?> {
  LocalSpaceLinksTable({super.tableRelation})
    : super(tableName: 'local_space_links') {
    updateTable = LocalSpaceLinksUpdateTable(this);
    preferredSpaceId = _isd.ColumnInt(
      'preferredSpaceId',
      this,
    );
    activeSpaceId = _isd.ColumnInt(
      'activeSpaceId',
      this,
    );
    sourceSpaceId = _isd.ColumnInt(
      'sourceSpaceId',
      this,
    );
    targetSpaceId = _isd.ColumnInt(
      'targetSpaceId',
      this,
    );
  }

  late final LocalSpaceLinksUpdateTable updateTable;

  late final _isd.ColumnInt preferredSpaceId;

  late final _isd.ColumnInt activeSpaceId;

  late final _isd.ColumnInt sourceSpaceId;

  late final _isd.ColumnInt targetSpaceId;

  @override
  List<_isd.Column> get columns => [
    id,
    preferredSpaceId,
    activeSpaceId,
    sourceSpaceId,
    targetSpaceId,
  ];
}

class LocalSpaceLinksInclude extends _isd.IncludeObject {
  LocalSpaceLinksInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<int?> get table => LocalSpaceLinks.t;
}

class LocalSpaceLinksIncludeList extends _isd.IncludeList {
  LocalSpaceLinksIncludeList._({
    _isd.WhereExpressionBuilder<LocalSpaceLinksTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(LocalSpaceLinks.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<int?> get table => LocalSpaceLinks.t;
}

class LocalSpaceLinksRepository {
  const LocalSpaceLinksRepository._();

  /// Returns a list of [LocalSpaceLinks]s matching the given query parameters.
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
  Future<List<LocalSpaceLinks>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<LocalSpaceLinksTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<LocalSpaceLinksTable>? orderBy,
    _isd.OrderByListBuilder<LocalSpaceLinksTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<LocalSpaceLinks>(
      table: LocalSpaceLinks.t,
      where: where?.call(LocalSpaceLinks.t),
      orderBy: orderBy?.call(LocalSpaceLinks.t),
      orderByList: orderByList?.call(LocalSpaceLinks.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [LocalSpaceLinks]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `LocalSpaceLinks.t`.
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
  _ida.Stream<List<LocalSpaceLinks>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<LocalSpaceLinksTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<LocalSpaceLinksTable>? orderBy,
    _isd.OrderByListBuilder<LocalSpaceLinksTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<LocalSpaceLinks>(
      table: LocalSpaceLinks.t,
      where: where?.call(LocalSpaceLinks.t),
      orderBy: orderBy?.call(LocalSpaceLinks.t),
      orderByList: orderByList?.call(LocalSpaceLinks.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [LocalSpaceLinks] matching the given query parameters.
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
  Future<LocalSpaceLinks?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<LocalSpaceLinksTable>? where,
    int? offset,
    _isd.OrderByBuilder<LocalSpaceLinksTable>? orderBy,
    _isd.OrderByListBuilder<LocalSpaceLinksTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<LocalSpaceLinks>(
      table: LocalSpaceLinks.t,
      where: where?.call(LocalSpaceLinks.t),
      orderBy: orderBy?.call(LocalSpaceLinks.t),
      orderByList: orderByList?.call(LocalSpaceLinks.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [LocalSpaceLinks] by its [id] or null if no such row exists.
  Future<LocalSpaceLinks?> findById(
    _isd.DatabaseSession session,
    int id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<LocalSpaceLinks>(
      id,
      table: LocalSpaceLinks.t,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [LocalSpaceLinks]s in the list and returns the inserted rows.
  ///
  /// The returned [LocalSpaceLinks]s will have their `id` fields set.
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
  Future<List<LocalSpaceLinks>> insert(
    _isd.DatabaseSession session,
    List<LocalSpaceLinks> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<LocalSpaceLinks>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [LocalSpaceLinks] and returns the inserted row.
  ///
  /// The returned [LocalSpaceLinks] will have its `id` field set.
  Future<LocalSpaceLinks> insertRow(
    _isd.DatabaseSession session,
    LocalSpaceLinks row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<LocalSpaceLinks>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [LocalSpaceLinks]s in the list and returns the resulting rows.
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
  /// The returned [LocalSpaceLinks]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LocalSpaceLinks>> upsert(
    _isd.DatabaseSession session,
    List<LocalSpaceLinks> rows, {
    required _isd.ColumnSelections<LocalSpaceLinksTable> conflictColumns,
    _isd.ColumnSelections<LocalSpaceLinksTable>? updateColumns,
    _isd.WhereExpressionBuilder<LocalSpaceLinksTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<LocalSpaceLinks>(
      rows,
      conflictColumns: conflictColumns(LocalSpaceLinks.t),
      updateColumns: updateColumns?.call(LocalSpaceLinks.t),
      updateWhere: updateWhere?.call(LocalSpaceLinks.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [LocalSpaceLinks] and returns the resulting row.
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
  /// The returned [LocalSpaceLinks] will have its `id` field set.
  Future<LocalSpaceLinks?> upsertRow(
    _isd.DatabaseSession session,
    LocalSpaceLinks row, {
    required _isd.ColumnSelections<LocalSpaceLinksTable> conflictColumns,
    _isd.ColumnSelections<LocalSpaceLinksTable>? updateColumns,
    _isd.WhereExpressionBuilder<LocalSpaceLinksTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<LocalSpaceLinks>(
      row,
      conflictColumns: conflictColumns(LocalSpaceLinks.t),
      updateColumns: updateColumns?.call(LocalSpaceLinks.t),
      updateWhere: updateWhere?.call(LocalSpaceLinks.t),
      transaction: transaction,
    );
  }

  /// Updates all [LocalSpaceLinks]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LocalSpaceLinks>> update(
    _isd.DatabaseSession session,
    List<LocalSpaceLinks> rows, {
    _isd.ColumnSelections<LocalSpaceLinksTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<LocalSpaceLinks>(
      rows,
      columns: columns?.call(LocalSpaceLinks.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [LocalSpaceLinks]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<LocalSpaceLinks> updateRow(
    _isd.DatabaseSession session,
    LocalSpaceLinks row, {
    _isd.ColumnSelections<LocalSpaceLinksTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<LocalSpaceLinks>(
      row,
      columns: columns?.call(LocalSpaceLinks.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LocalSpaceLinks] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<LocalSpaceLinks?> updateById(
    _isd.DatabaseSession session,
    int id, {
    required _isd.ColumnValueListBuilder<LocalSpaceLinksUpdateTable>
    columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<LocalSpaceLinks>(
      id,
      table: LocalSpaceLinks.t,
      columnValues: columnValues(LocalSpaceLinks.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [LocalSpaceLinks]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LocalSpaceLinks>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<LocalSpaceLinksUpdateTable>
    columnValues,
    required _isd.WhereExpressionBuilder<LocalSpaceLinksTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<LocalSpaceLinksTable>? orderBy,
    _isd.OrderByListBuilder<LocalSpaceLinksTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<LocalSpaceLinks>(
      table: LocalSpaceLinks.t,
      columnValues: columnValues(LocalSpaceLinks.t.updateTable),
      where: where(LocalSpaceLinks.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LocalSpaceLinks.t),
      orderByList: orderByList?.call(LocalSpaceLinks.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [LocalSpaceLinks]s in the list and returns the deleted rows.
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
  Future<List<LocalSpaceLinks>> delete(
    _isd.DatabaseSession session,
    List<LocalSpaceLinks> rows, {
    _isd.OrderByBuilder<LocalSpaceLinksTable>? orderBy,
    _isd.OrderByListBuilder<LocalSpaceLinksTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<LocalSpaceLinks>(
      rows,
      orderBy: orderBy?.call(LocalSpaceLinks.t),
      orderByList: orderByList?.call(LocalSpaceLinks.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [LocalSpaceLinks].
  Future<LocalSpaceLinks> deleteRow(
    _isd.DatabaseSession session,
    LocalSpaceLinks row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<LocalSpaceLinks>(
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
  Future<List<LocalSpaceLinks>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<LocalSpaceLinksTable> where,
    _isd.OrderByBuilder<LocalSpaceLinksTable>? orderBy,
    _isd.OrderByListBuilder<LocalSpaceLinksTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<LocalSpaceLinks>(
      table: LocalSpaceLinks.t,
      where: where(LocalSpaceLinks.t),
      orderBy: orderBy?.call(LocalSpaceLinks.t),
      orderByList: orderByList?.call(LocalSpaceLinks.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<LocalSpaceLinksTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<LocalSpaceLinks>(
      table: LocalSpaceLinks.t,
      where: where?.call(LocalSpaceLinks.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [LocalSpaceLinks] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<LocalSpaceLinksTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<LocalSpaceLinks>(
      table: LocalSpaceLinks.t,
      where: where(LocalSpaceLinks.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
