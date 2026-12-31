/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_null_comparison

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;

import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_offline_sync_test_server/src/generated/protocol.dart'
    as _ixxccm81;

import 'person.dart' as _iensfz4m;

abstract class RequiredNoActionChild
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  RequiredNoActionChild._({
    this.id,
    this.spaceId,
    required this.name,
    required this.parentId,
    this.parent,
  });

  factory RequiredNoActionChild({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    required _is.UuidValue parentId,
    _iensfz4m.Person? parent,
  }) = _RequiredNoActionChildImpl;

  factory RequiredNoActionChild.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return RequiredNoActionChild(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      parentId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['parentId'],
      ),
      parent: jsonSerialization['parent'] == null
          ? null
          : _ixxccm81.Protocol().deserialize<_iensfz4m.Person>(
              jsonSerialization['parent'],
            ),
    );
  }

  static final t = RequiredNoActionChildTable();

  static const db = RequiredNoActionChildRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  _is.UuidValue parentId;

  _iensfz4m.Person? parent;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [RequiredNoActionChild]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RequiredNoActionChild copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    _is.UuidValue? parentId,
    _iensfz4m.Person? parent = const _UndefinedRequiredNoActionChild$parent(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RequiredNoActionChild',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'parentId': parentId.toJson(),
      if (parent != null) 'parent': parent?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RequiredNoActionChild',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'parentId': parentId.toJson(),
      if (parent != null) 'parent': parent?.toJsonForProtocol(),
    };
  }

  static RequiredNoActionChildInclude include({
    _iensfz4m.PersonInclude? parent,
  }) {
    return RequiredNoActionChildInclude._(parent: parent);
  }

  static RequiredNoActionChildIncludeList includeList({
    _is.WhereExpressionBuilder<RequiredNoActionChildTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RequiredNoActionChildTable>? orderBy,
    _is.OrderByListBuilder<RequiredNoActionChildTable>? orderByList,
    RequiredNoActionChildInclude? include,
  }) {
    return RequiredNoActionChildIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RequiredNoActionChild.t),
      orderByList: orderByList?.call(RequiredNoActionChild.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedRequiredNoActionChild$parent extends _is.UndefinedSentinel
    implements _iensfz4m.Person {
  const _UndefinedRequiredNoActionChild$parent();
}

class _RequiredNoActionChildImpl extends RequiredNoActionChild {
  _RequiredNoActionChildImpl({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    required _is.UuidValue parentId,
    _iensfz4m.Person? parent,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         parentId: parentId,
         parent: parent,
       );

  /// Returns a shallow copy of this [RequiredNoActionChild]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RequiredNoActionChild copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    _is.UuidValue? parentId,
    _iensfz4m.Person? parent = const _UndefinedRequiredNoActionChild$parent(),
  }) {
    return RequiredNoActionChild(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      parentId: parentId ?? this.parentId,
      parent: parent is _is.UndefinedSentinel
          ? this.parent?.copyWith()
          : parent,
    );
  }
}

class RequiredNoActionChildUpdateTable
    extends _is.UpdateTable<RequiredNoActionChildTable> {
  RequiredNoActionChildUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> parentId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.parentId,
        value,
      );
}

class RequiredNoActionChildTable extends _is.Table<_is.UuidValue?> {
  RequiredNoActionChildTable({super.tableRelation})
    : super(tableName: 'required_no_action_child') {
    updateTable = RequiredNoActionChildUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    parentId = _is.ColumnUuid(
      'parentId',
      this,
    );
  }

  late final RequiredNoActionChildUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  late final _is.ColumnString name;

  late final _is.ColumnUuid parentId;

  _iensfz4m.PersonTable? _parent;

  _iensfz4m.PersonTable get parent {
    if (_parent != null) return _parent!;
    _parent = _is.createRelationTable(
      relationFieldName: 'parent',
      field: RequiredNoActionChild.t.parentId,
      foreignField: _iensfz4m.Person.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iensfz4m.PersonTable(tableRelation: foreignTableRelation),
    );
    return _parent!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    name,
    parentId,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'parent') {
      return parent;
    }
    return null;
  }
}

class RequiredNoActionChildInclude extends _is.IncludeObject {
  RequiredNoActionChildInclude._({_iensfz4m.PersonInclude? parent}) {
    _parent = parent;
  }

  _iensfz4m.PersonInclude? _parent;

  @override
  Map<String, _is.Include?> get includes => {'parent': _parent};

  @override
  _is.Table<_is.UuidValue?> get table => RequiredNoActionChild.t;
}

class RequiredNoActionChildIncludeList extends _is.IncludeList {
  RequiredNoActionChildIncludeList._({
    _is.WhereExpressionBuilder<RequiredNoActionChildTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RequiredNoActionChild.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => RequiredNoActionChild.t;
}

class RequiredNoActionChildRepository {
  const RequiredNoActionChildRepository._();

  final attachRow = const RequiredNoActionChildAttachRowRepository._();

  /// Returns a list of [RequiredNoActionChild]s matching the given query parameters.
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
  Future<List<RequiredNoActionChild>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RequiredNoActionChildTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RequiredNoActionChildTable>? orderBy,
    _is.OrderByListBuilder<RequiredNoActionChildTable>? orderByList,
    _is.Transaction? transaction,
    RequiredNoActionChildInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RequiredNoActionChild>(
      table: RequiredNoActionChild.t,
      where: where?.call(RequiredNoActionChild.t),
      orderBy: orderBy?.call(RequiredNoActionChild.t),
      orderByList: orderByList?.call(RequiredNoActionChild.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [RequiredNoActionChild]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `RequiredNoActionChild.t`.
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
  _ida.Stream<List<RequiredNoActionChild>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RequiredNoActionChildTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RequiredNoActionChildTable>? orderBy,
    _is.OrderByListBuilder<RequiredNoActionChildTable>? orderByList,
    RequiredNoActionChildInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<RequiredNoActionChild>(
      table: RequiredNoActionChild.t,
      where: where?.call(RequiredNoActionChild.t),
      orderBy: orderBy?.call(RequiredNoActionChild.t),
      orderByList: orderByList?.call(RequiredNoActionChild.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [RequiredNoActionChild] matching the given query parameters.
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
  Future<RequiredNoActionChild?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RequiredNoActionChildTable>? where,
    int? offset,
    _is.OrderByBuilder<RequiredNoActionChildTable>? orderBy,
    _is.OrderByListBuilder<RequiredNoActionChildTable>? orderByList,
    _is.Transaction? transaction,
    RequiredNoActionChildInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RequiredNoActionChild>(
      table: RequiredNoActionChild.t,
      where: where?.call(RequiredNoActionChild.t),
      orderBy: orderBy?.call(RequiredNoActionChild.t),
      orderByList: orderByList?.call(RequiredNoActionChild.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RequiredNoActionChild] by its [id] or null if no such row exists.
  Future<RequiredNoActionChild?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    RequiredNoActionChildInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RequiredNoActionChild>(
      id,
      table: RequiredNoActionChild.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RequiredNoActionChild]s in the list and returns the inserted rows.
  ///
  /// The returned [RequiredNoActionChild]s will have their `id` fields set.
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
  Future<List<RequiredNoActionChild>> insert(
    _is.DatabaseSession session,
    List<RequiredNoActionChild> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RequiredNoActionChild>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RequiredNoActionChild] and returns the inserted row.
  ///
  /// The returned [RequiredNoActionChild] will have its `id` field set.
  Future<RequiredNoActionChild> insertRow(
    _is.DatabaseSession session,
    RequiredNoActionChild row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RequiredNoActionChild>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RequiredNoActionChild]s in the list and returns the resulting rows.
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
  /// The returned [RequiredNoActionChild]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RequiredNoActionChild>> upsert(
    _is.DatabaseSession session,
    List<RequiredNoActionChild> rows, {
    required _is.ColumnSelections<RequiredNoActionChildTable> conflictColumns,
    _is.ColumnSelections<RequiredNoActionChildTable>? updateColumns,
    _is.WhereExpressionBuilder<RequiredNoActionChildTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RequiredNoActionChild>(
      rows,
      conflictColumns: conflictColumns(RequiredNoActionChild.t),
      updateColumns: updateColumns?.call(RequiredNoActionChild.t),
      updateWhere: updateWhere?.call(RequiredNoActionChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RequiredNoActionChild] and returns the resulting row.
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
  /// The returned [RequiredNoActionChild] will have its `id` field set.
  Future<RequiredNoActionChild?> upsertRow(
    _is.DatabaseSession session,
    RequiredNoActionChild row, {
    required _is.ColumnSelections<RequiredNoActionChildTable> conflictColumns,
    _is.ColumnSelections<RequiredNoActionChildTable>? updateColumns,
    _is.WhereExpressionBuilder<RequiredNoActionChildTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RequiredNoActionChild>(
      row,
      conflictColumns: conflictColumns(RequiredNoActionChild.t),
      updateColumns: updateColumns?.call(RequiredNoActionChild.t),
      updateWhere: updateWhere?.call(RequiredNoActionChild.t),
      transaction: transaction,
    );
  }

  /// Updates all [RequiredNoActionChild]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RequiredNoActionChild>> update(
    _is.DatabaseSession session,
    List<RequiredNoActionChild> rows, {
    _is.ColumnSelections<RequiredNoActionChildTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RequiredNoActionChild>(
      rows,
      columns: columns?.call(RequiredNoActionChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RequiredNoActionChild]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RequiredNoActionChild> updateRow(
    _is.DatabaseSession session,
    RequiredNoActionChild row, {
    _is.ColumnSelections<RequiredNoActionChildTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RequiredNoActionChild>(
      row,
      columns: columns?.call(RequiredNoActionChild.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RequiredNoActionChild] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RequiredNoActionChild?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<RequiredNoActionChildUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RequiredNoActionChild>(
      id,
      table: RequiredNoActionChild.t,
      columnValues: columnValues(RequiredNoActionChild.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RequiredNoActionChild]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RequiredNoActionChild>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RequiredNoActionChildUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<RequiredNoActionChildTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RequiredNoActionChildTable>? orderBy,
    _is.OrderByListBuilder<RequiredNoActionChildTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RequiredNoActionChild>(
      table: RequiredNoActionChild.t,
      columnValues: columnValues(RequiredNoActionChild.t.updateTable),
      where: where(RequiredNoActionChild.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RequiredNoActionChild.t),
      orderByList: orderByList?.call(RequiredNoActionChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RequiredNoActionChild]s in the list and returns the deleted rows.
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
  Future<List<RequiredNoActionChild>> delete(
    _is.DatabaseSession session,
    List<RequiredNoActionChild> rows, {
    _is.OrderByBuilder<RequiredNoActionChildTable>? orderBy,
    _is.OrderByListBuilder<RequiredNoActionChildTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RequiredNoActionChild>(
      rows,
      orderBy: orderBy?.call(RequiredNoActionChild.t),
      orderByList: orderByList?.call(RequiredNoActionChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RequiredNoActionChild].
  Future<RequiredNoActionChild> deleteRow(
    _is.DatabaseSession session,
    RequiredNoActionChild row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RequiredNoActionChild>(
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
  Future<List<RequiredNoActionChild>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RequiredNoActionChildTable> where,
    _is.OrderByBuilder<RequiredNoActionChildTable>? orderBy,
    _is.OrderByListBuilder<RequiredNoActionChildTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RequiredNoActionChild>(
      table: RequiredNoActionChild.t,
      where: where(RequiredNoActionChild.t),
      orderBy: orderBy?.call(RequiredNoActionChild.t),
      orderByList: orderByList?.call(RequiredNoActionChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RequiredNoActionChildTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RequiredNoActionChild>(
      table: RequiredNoActionChild.t,
      where: where?.call(RequiredNoActionChild.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RequiredNoActionChild] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RequiredNoActionChildTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RequiredNoActionChild>(
      table: RequiredNoActionChild.t,
      where: where(RequiredNoActionChild.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class RequiredNoActionChildAttachRowRepository {
  const RequiredNoActionChildAttachRowRepository._();

  /// Creates a relation between the given [RequiredNoActionChild] and [Person]
  /// by setting the [RequiredNoActionChild]'s foreign key `parentId` to refer to the [Person].
  Future<void> parent(
    _is.DatabaseSession session,
    RequiredNoActionChild requiredNoActionChild,
    _iensfz4m.Person parent, {
    _is.Transaction? transaction,
  }) async {
    if (requiredNoActionChild.id == null) {
      throw ArgumentError.notNull('requiredNoActionChild.id');
    }
    if (parent.id == null) {
      throw ArgumentError.notNull('parent.id');
    }

    var $requiredNoActionChild = requiredNoActionChild.copyWith(
      parentId: parent.id,
    );
    await session.db.updateRow<RequiredNoActionChild>(
      $requiredNoActionChild,
      columns: [RequiredNoActionChild.t.parentId],
      transaction: transaction,
    );
  }
}
