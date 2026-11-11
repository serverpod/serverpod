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

import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:serverpod_database/serverpod_database.dart' as _isd;
import 'package:serverpod_offline_sync_test_client/src/protocol/protocol.dart'
    as _imkb9kra;

import 'person.dart' as _iensfz4m;

abstract class UniqueCascadeChild
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  UniqueCascadeChild._({
    this.id,
    this.spaceId,
    required this.name,
    this.parentId,
    this.parent,
  });

  factory UniqueCascadeChild({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    _isc.UuidValue? parentId,
    _iensfz4m.Person? parent,
  }) = _UniqueCascadeChildImpl;

  factory UniqueCascadeChild.fromJson(Map<String, dynamic> jsonSerialization) {
    return UniqueCascadeChild(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      parentId: jsonSerialization['parentId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['parentId']),
      parent: jsonSerialization['parent'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<_iensfz4m.Person>(
              jsonSerialization['parent'],
            ),
    );
  }

  static final t = UniqueCascadeChildTable();

  static const db = UniqueCascadeChildRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  _isc.UuidValue? parentId;

  _iensfz4m.Person? parent;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [UniqueCascadeChild]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UniqueCascadeChild copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    _isc.UuidValue? parentId = const _isc.$UndefinedUuidValue(),
    _iensfz4m.Person? parent = const _UndefinedUniqueCascadeChild$parent(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UniqueCascadeChild',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (parentId != null) 'parentId': parentId?.toJson(),
      if (parent != null) 'parent': parent?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UniqueCascadeChild',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (parentId != null) 'parentId': parentId?.toJson(),
      if (parent != null) 'parent': parent?.toJsonForProtocol(),
    };
  }

  static UniqueCascadeChildInclude include({_iensfz4m.PersonInclude? parent}) {
    return UniqueCascadeChildInclude._(parent: parent);
  }

  static UniqueCascadeChildIncludeList includeList({
    _isd.WhereExpressionBuilder<UniqueCascadeChildTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<UniqueCascadeChildTable>? orderBy,
    _isd.OrderByListBuilder<UniqueCascadeChildTable>? orderByList,
    UniqueCascadeChildInclude? include,
  }) {
    return UniqueCascadeChildIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UniqueCascadeChild.t),
      orderByList: orderByList?.call(UniqueCascadeChild.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedUniqueCascadeChild$parent extends _isc.UndefinedSentinel
    implements _iensfz4m.Person {
  const _UndefinedUniqueCascadeChild$parent();
}

class _UniqueCascadeChildImpl extends UniqueCascadeChild {
  _UniqueCascadeChildImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    _isc.UuidValue? parentId,
    _iensfz4m.Person? parent,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         parentId: parentId,
         parent: parent,
       );

  /// Returns a shallow copy of this [UniqueCascadeChild]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UniqueCascadeChild copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    _isc.UuidValue? parentId = const _isc.$UndefinedUuidValue(),
    _iensfz4m.Person? parent = const _UndefinedUniqueCascadeChild$parent(),
  }) {
    return UniqueCascadeChild(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      parentId: parentId is _isc.UndefinedSentinel ? this.parentId : parentId,
      parent: parent is _isc.UndefinedSentinel
          ? this.parent?.copyWith()
          : parent,
    );
  }
}

class UniqueCascadeChildUpdateTable
    extends _isd.UpdateTable<UniqueCascadeChildTable> {
  UniqueCascadeChildUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(
    table.name,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> parentId(
    _isc.UuidValue? value,
  ) => _isd.ColumnValue(
    table.parentId,
    value,
  );
}

class UniqueCascadeChildTable extends _isd.Table<_isc.UuidValue?> {
  UniqueCascadeChildTable({super.tableRelation})
    : super(tableName: 'unique_cascade_child') {
    updateTable = UniqueCascadeChildUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    name = _isd.ColumnString(
      'name',
      this,
    );
    parentId = _isd.ColumnUuid(
      'parentId',
      this,
    );
  }

  late final UniqueCascadeChildUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString name;

  late final _isd.ColumnUuid parentId;

  _iensfz4m.PersonTable? _parent;

  _iensfz4m.PersonTable get parent {
    if (_parent != null) return _parent!;
    _parent = _isd.createRelationTable(
      relationFieldName: 'parent',
      field: UniqueCascadeChild.t.parentId,
      foreignField: _iensfz4m.Person.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iensfz4m.PersonTable(tableRelation: foreignTableRelation),
    );
    return _parent!;
  }

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    name,
    parentId,
  ];

  @override
  _isd.Table? getRelationTable(String relationField) {
    if (relationField == 'parent') {
      return parent;
    }
    return null;
  }
}

class UniqueCascadeChildInclude extends _isd.IncludeObject {
  UniqueCascadeChildInclude._({_iensfz4m.PersonInclude? parent}) {
    _parent = parent;
  }

  _iensfz4m.PersonInclude? _parent;

  @override
  Map<String, _isd.Include?> get includes => {'parent': _parent};

  @override
  _isd.Table<_isc.UuidValue?> get table => UniqueCascadeChild.t;
}

class UniqueCascadeChildIncludeList extends _isd.IncludeList {
  UniqueCascadeChildIncludeList._({
    _isd.WhereExpressionBuilder<UniqueCascadeChildTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(UniqueCascadeChild.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => UniqueCascadeChild.t;
}

class UniqueCascadeChildRepository {
  const UniqueCascadeChildRepository._();

  final attachRow = const UniqueCascadeChildAttachRowRepository._();

  final detachRow = const UniqueCascadeChildDetachRowRepository._();

  /// Returns a list of [UniqueCascadeChild]s matching the given query parameters.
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
  Future<List<UniqueCascadeChild>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<UniqueCascadeChildTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<UniqueCascadeChildTable>? orderBy,
    _isd.OrderByListBuilder<UniqueCascadeChildTable>? orderByList,
    _isd.Transaction? transaction,
    UniqueCascadeChildInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<UniqueCascadeChild>(
      table: UniqueCascadeChild.t,
      where: where?.call(UniqueCascadeChild.t),
      orderBy: orderBy?.call(UniqueCascadeChild.t),
      orderByList: orderByList?.call(UniqueCascadeChild.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [UniqueCascadeChild]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `UniqueCascadeChild.t`.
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
  _ida.Stream<List<UniqueCascadeChild>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<UniqueCascadeChildTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<UniqueCascadeChildTable>? orderBy,
    _isd.OrderByListBuilder<UniqueCascadeChildTable>? orderByList,
    UniqueCascadeChildInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<UniqueCascadeChild>(
      table: UniqueCascadeChild.t,
      where: where?.call(UniqueCascadeChild.t),
      orderBy: orderBy?.call(UniqueCascadeChild.t),
      orderByList: orderByList?.call(UniqueCascadeChild.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [UniqueCascadeChild] matching the given query parameters.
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
  Future<UniqueCascadeChild?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<UniqueCascadeChildTable>? where,
    int? offset,
    _isd.OrderByBuilder<UniqueCascadeChildTable>? orderBy,
    _isd.OrderByListBuilder<UniqueCascadeChildTable>? orderByList,
    _isd.Transaction? transaction,
    UniqueCascadeChildInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<UniqueCascadeChild>(
      table: UniqueCascadeChild.t,
      where: where?.call(UniqueCascadeChild.t),
      orderBy: orderBy?.call(UniqueCascadeChild.t),
      orderByList: orderByList?.call(UniqueCascadeChild.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [UniqueCascadeChild] by its [id] or null if no such row exists.
  Future<UniqueCascadeChild?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    UniqueCascadeChildInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<UniqueCascadeChild>(
      id,
      table: UniqueCascadeChild.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [UniqueCascadeChild]s in the list and returns the inserted rows.
  ///
  /// The returned [UniqueCascadeChild]s will have their `id` fields set.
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
  Future<List<UniqueCascadeChild>> insert(
    _isd.DatabaseSession session,
    List<UniqueCascadeChild> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<UniqueCascadeChild>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [UniqueCascadeChild] and returns the inserted row.
  ///
  /// The returned [UniqueCascadeChild] will have its `id` field set.
  Future<UniqueCascadeChild> insertRow(
    _isd.DatabaseSession session,
    UniqueCascadeChild row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<UniqueCascadeChild>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [UniqueCascadeChild]s in the list and returns the resulting rows.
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
  /// The returned [UniqueCascadeChild]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UniqueCascadeChild>> upsert(
    _isd.DatabaseSession session,
    List<UniqueCascadeChild> rows, {
    required _isd.ColumnSelections<UniqueCascadeChildTable> conflictColumns,
    _isd.ColumnSelections<UniqueCascadeChildTable>? updateColumns,
    _isd.WhereExpressionBuilder<UniqueCascadeChildTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<UniqueCascadeChild>(
      rows,
      conflictColumns: conflictColumns(UniqueCascadeChild.t),
      updateColumns: updateColumns?.call(UniqueCascadeChild.t),
      updateWhere: updateWhere?.call(UniqueCascadeChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [UniqueCascadeChild] and returns the resulting row.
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
  /// The returned [UniqueCascadeChild] will have its `id` field set.
  Future<UniqueCascadeChild?> upsertRow(
    _isd.DatabaseSession session,
    UniqueCascadeChild row, {
    required _isd.ColumnSelections<UniqueCascadeChildTable> conflictColumns,
    _isd.ColumnSelections<UniqueCascadeChildTable>? updateColumns,
    _isd.WhereExpressionBuilder<UniqueCascadeChildTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<UniqueCascadeChild>(
      row,
      conflictColumns: conflictColumns(UniqueCascadeChild.t),
      updateColumns: updateColumns?.call(UniqueCascadeChild.t),
      updateWhere: updateWhere?.call(UniqueCascadeChild.t),
      transaction: transaction,
    );
  }

  /// Updates all [UniqueCascadeChild]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UniqueCascadeChild>> update(
    _isd.DatabaseSession session,
    List<UniqueCascadeChild> rows, {
    _isd.ColumnSelections<UniqueCascadeChildTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<UniqueCascadeChild>(
      rows,
      columns: columns?.call(UniqueCascadeChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [UniqueCascadeChild]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<UniqueCascadeChild> updateRow(
    _isd.DatabaseSession session,
    UniqueCascadeChild row, {
    _isd.ColumnSelections<UniqueCascadeChildTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<UniqueCascadeChild>(
      row,
      columns: columns?.call(UniqueCascadeChild.t),
      transaction: transaction,
    );
  }

  /// Updates a single [UniqueCascadeChild] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<UniqueCascadeChild?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<UniqueCascadeChildUpdateTable>
    columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<UniqueCascadeChild>(
      id,
      table: UniqueCascadeChild.t,
      columnValues: columnValues(UniqueCascadeChild.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [UniqueCascadeChild]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UniqueCascadeChild>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<UniqueCascadeChildUpdateTable>
    columnValues,
    required _isd.WhereExpressionBuilder<UniqueCascadeChildTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<UniqueCascadeChildTable>? orderBy,
    _isd.OrderByListBuilder<UniqueCascadeChildTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<UniqueCascadeChild>(
      table: UniqueCascadeChild.t,
      columnValues: columnValues(UniqueCascadeChild.t.updateTable),
      where: where(UniqueCascadeChild.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UniqueCascadeChild.t),
      orderByList: orderByList?.call(UniqueCascadeChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [UniqueCascadeChild]s in the list and returns the deleted rows.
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
  Future<List<UniqueCascadeChild>> delete(
    _isd.DatabaseSession session,
    List<UniqueCascadeChild> rows, {
    _isd.OrderByBuilder<UniqueCascadeChildTable>? orderBy,
    _isd.OrderByListBuilder<UniqueCascadeChildTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<UniqueCascadeChild>(
      rows,
      orderBy: orderBy?.call(UniqueCascadeChild.t),
      orderByList: orderByList?.call(UniqueCascadeChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [UniqueCascadeChild].
  Future<UniqueCascadeChild> deleteRow(
    _isd.DatabaseSession session,
    UniqueCascadeChild row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<UniqueCascadeChild>(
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
  Future<List<UniqueCascadeChild>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<UniqueCascadeChildTable> where,
    _isd.OrderByBuilder<UniqueCascadeChildTable>? orderBy,
    _isd.OrderByListBuilder<UniqueCascadeChildTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<UniqueCascadeChild>(
      table: UniqueCascadeChild.t,
      where: where(UniqueCascadeChild.t),
      orderBy: orderBy?.call(UniqueCascadeChild.t),
      orderByList: orderByList?.call(UniqueCascadeChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<UniqueCascadeChildTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<UniqueCascadeChild>(
      table: UniqueCascadeChild.t,
      where: where?.call(UniqueCascadeChild.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [UniqueCascadeChild] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<UniqueCascadeChildTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<UniqueCascadeChild>(
      table: UniqueCascadeChild.t,
      where: where(UniqueCascadeChild.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class UniqueCascadeChildAttachRowRepository {
  const UniqueCascadeChildAttachRowRepository._();

  /// Creates a relation between the given [UniqueCascadeChild] and [Person]
  /// by setting the [UniqueCascadeChild]'s foreign key `parentId` to refer to the [Person].
  Future<void> parent(
    _isd.DatabaseSession session,
    UniqueCascadeChild uniqueCascadeChild,
    _iensfz4m.Person parent, {
    _isd.Transaction? transaction,
  }) async {
    if (uniqueCascadeChild.id == null) {
      throw ArgumentError.notNull('uniqueCascadeChild.id');
    }
    if (parent.id == null) {
      throw ArgumentError.notNull('parent.id');
    }

    var $uniqueCascadeChild = uniqueCascadeChild.copyWith(parentId: parent.id);
    await session.db.updateRow<UniqueCascadeChild>(
      $uniqueCascadeChild,
      columns: [UniqueCascadeChild.t.parentId],
      transaction: transaction,
    );
  }
}

class UniqueCascadeChildDetachRowRepository {
  const UniqueCascadeChildDetachRowRepository._();

  /// Detaches the relation between this [UniqueCascadeChild] and the [Person] set in `parent`
  /// by setting the [UniqueCascadeChild]'s foreign key `parentId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> parent(
    _isd.DatabaseSession session,
    UniqueCascadeChild uniqueCascadeChild, {
    _isd.Transaction? transaction,
  }) async {
    if (uniqueCascadeChild.id == null) {
      throw ArgumentError.notNull('uniqueCascadeChild.id');
    }

    var $uniqueCascadeChild = uniqueCascadeChild.copyWith(parentId: null);
    await session.db.updateRow<UniqueCascadeChild>(
      $uniqueCascadeChild,
      columns: [UniqueCascadeChild.t.parentId],
      transaction: transaction,
    );
  }
}
