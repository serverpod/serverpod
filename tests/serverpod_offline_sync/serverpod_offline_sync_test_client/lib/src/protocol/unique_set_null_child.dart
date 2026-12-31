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

abstract class UniqueSetNullChild
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  UniqueSetNullChild._({
    this.id,
    this.spaceId,
    required this.name,
    this.parentId,
    this.parent,
  });

  factory UniqueSetNullChild({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    _isc.UuidValue? parentId,
    _iensfz4m.Person? parent,
  }) = _UniqueSetNullChildImpl;

  factory UniqueSetNullChild.fromJson(Map<String, dynamic> jsonSerialization) {
    return UniqueSetNullChild(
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

  static final t = UniqueSetNullChildTable();

  static const db = UniqueSetNullChildRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  _isc.UuidValue? parentId;

  _iensfz4m.Person? parent;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [UniqueSetNullChild]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UniqueSetNullChild copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    _isc.UuidValue? parentId = const _isc.$UndefinedUuidValue(),
    _iensfz4m.Person? parent = const _UndefinedUniqueSetNullChild$parent(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UniqueSetNullChild',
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
      '__className__': 'UniqueSetNullChild',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (parentId != null) 'parentId': parentId?.toJson(),
      if (parent != null) 'parent': parent?.toJsonForProtocol(),
    };
  }

  static UniqueSetNullChildInclude include({_iensfz4m.PersonInclude? parent}) {
    return UniqueSetNullChildInclude._(parent: parent);
  }

  static UniqueSetNullChildIncludeList includeList({
    _isd.WhereExpressionBuilder<UniqueSetNullChildTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<UniqueSetNullChildTable>? orderBy,
    _isd.OrderByListBuilder<UniqueSetNullChildTable>? orderByList,
    UniqueSetNullChildInclude? include,
  }) {
    return UniqueSetNullChildIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UniqueSetNullChild.t),
      orderByList: orderByList?.call(UniqueSetNullChild.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedUniqueSetNullChild$parent extends _isc.UndefinedSentinel
    implements _iensfz4m.Person {
  const _UndefinedUniqueSetNullChild$parent();
}

class _UniqueSetNullChildImpl extends UniqueSetNullChild {
  _UniqueSetNullChildImpl({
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

  /// Returns a shallow copy of this [UniqueSetNullChild]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UniqueSetNullChild copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    _isc.UuidValue? parentId = const _isc.$UndefinedUuidValue(),
    _iensfz4m.Person? parent = const _UndefinedUniqueSetNullChild$parent(),
  }) {
    return UniqueSetNullChild(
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

class UniqueSetNullChildUpdateTable
    extends _isd.UpdateTable<UniqueSetNullChildTable> {
  UniqueSetNullChildUpdateTable(super.table);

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

class UniqueSetNullChildTable extends _isd.Table<_isc.UuidValue?> {
  UniqueSetNullChildTable({super.tableRelation})
    : super(tableName: 'unique_set_null_child') {
    updateTable = UniqueSetNullChildUpdateTable(this);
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

  late final UniqueSetNullChildUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString name;

  late final _isd.ColumnUuid parentId;

  _iensfz4m.PersonTable? _parent;

  _iensfz4m.PersonTable get parent {
    if (_parent != null) return _parent!;
    _parent = _isd.createRelationTable(
      relationFieldName: 'parent',
      field: UniqueSetNullChild.t.parentId,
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

class UniqueSetNullChildInclude extends _isd.IncludeObject {
  UniqueSetNullChildInclude._({_iensfz4m.PersonInclude? parent}) {
    _parent = parent;
  }

  _iensfz4m.PersonInclude? _parent;

  @override
  Map<String, _isd.Include?> get includes => {'parent': _parent};

  @override
  _isd.Table<_isc.UuidValue?> get table => UniqueSetNullChild.t;
}

class UniqueSetNullChildIncludeList extends _isd.IncludeList {
  UniqueSetNullChildIncludeList._({
    _isd.WhereExpressionBuilder<UniqueSetNullChildTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(UniqueSetNullChild.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => UniqueSetNullChild.t;
}

class UniqueSetNullChildRepository {
  const UniqueSetNullChildRepository._();

  final attachRow = const UniqueSetNullChildAttachRowRepository._();

  final detachRow = const UniqueSetNullChildDetachRowRepository._();

  /// Returns a list of [UniqueSetNullChild]s matching the given query parameters.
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
  Future<List<UniqueSetNullChild>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<UniqueSetNullChildTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<UniqueSetNullChildTable>? orderBy,
    _isd.OrderByListBuilder<UniqueSetNullChildTable>? orderByList,
    _isd.Transaction? transaction,
    UniqueSetNullChildInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<UniqueSetNullChild>(
      table: UniqueSetNullChild.t,
      where: where?.call(UniqueSetNullChild.t),
      orderBy: orderBy?.call(UniqueSetNullChild.t),
      orderByList: orderByList?.call(UniqueSetNullChild.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [UniqueSetNullChild]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `UniqueSetNullChild.t`.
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
  _ida.Stream<List<UniqueSetNullChild>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<UniqueSetNullChildTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<UniqueSetNullChildTable>? orderBy,
    _isd.OrderByListBuilder<UniqueSetNullChildTable>? orderByList,
    UniqueSetNullChildInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<UniqueSetNullChild>(
      table: UniqueSetNullChild.t,
      where: where?.call(UniqueSetNullChild.t),
      orderBy: orderBy?.call(UniqueSetNullChild.t),
      orderByList: orderByList?.call(UniqueSetNullChild.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [UniqueSetNullChild] matching the given query parameters.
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
  Future<UniqueSetNullChild?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<UniqueSetNullChildTable>? where,
    int? offset,
    _isd.OrderByBuilder<UniqueSetNullChildTable>? orderBy,
    _isd.OrderByListBuilder<UniqueSetNullChildTable>? orderByList,
    _isd.Transaction? transaction,
    UniqueSetNullChildInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<UniqueSetNullChild>(
      table: UniqueSetNullChild.t,
      where: where?.call(UniqueSetNullChild.t),
      orderBy: orderBy?.call(UniqueSetNullChild.t),
      orderByList: orderByList?.call(UniqueSetNullChild.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [UniqueSetNullChild] by its [id] or null if no such row exists.
  Future<UniqueSetNullChild?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    UniqueSetNullChildInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<UniqueSetNullChild>(
      id,
      table: UniqueSetNullChild.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [UniqueSetNullChild]s in the list and returns the inserted rows.
  ///
  /// The returned [UniqueSetNullChild]s will have their `id` fields set.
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
  Future<List<UniqueSetNullChild>> insert(
    _isd.DatabaseSession session,
    List<UniqueSetNullChild> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<UniqueSetNullChild>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [UniqueSetNullChild] and returns the inserted row.
  ///
  /// The returned [UniqueSetNullChild] will have its `id` field set.
  Future<UniqueSetNullChild> insertRow(
    _isd.DatabaseSession session,
    UniqueSetNullChild row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<UniqueSetNullChild>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [UniqueSetNullChild]s in the list and returns the resulting rows.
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
  /// The returned [UniqueSetNullChild]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UniqueSetNullChild>> upsert(
    _isd.DatabaseSession session,
    List<UniqueSetNullChild> rows, {
    required _isd.ColumnSelections<UniqueSetNullChildTable> conflictColumns,
    _isd.ColumnSelections<UniqueSetNullChildTable>? updateColumns,
    _isd.WhereExpressionBuilder<UniqueSetNullChildTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<UniqueSetNullChild>(
      rows,
      conflictColumns: conflictColumns(UniqueSetNullChild.t),
      updateColumns: updateColumns?.call(UniqueSetNullChild.t),
      updateWhere: updateWhere?.call(UniqueSetNullChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [UniqueSetNullChild] and returns the resulting row.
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
  /// The returned [UniqueSetNullChild] will have its `id` field set.
  Future<UniqueSetNullChild?> upsertRow(
    _isd.DatabaseSession session,
    UniqueSetNullChild row, {
    required _isd.ColumnSelections<UniqueSetNullChildTable> conflictColumns,
    _isd.ColumnSelections<UniqueSetNullChildTable>? updateColumns,
    _isd.WhereExpressionBuilder<UniqueSetNullChildTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<UniqueSetNullChild>(
      row,
      conflictColumns: conflictColumns(UniqueSetNullChild.t),
      updateColumns: updateColumns?.call(UniqueSetNullChild.t),
      updateWhere: updateWhere?.call(UniqueSetNullChild.t),
      transaction: transaction,
    );
  }

  /// Updates all [UniqueSetNullChild]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UniqueSetNullChild>> update(
    _isd.DatabaseSession session,
    List<UniqueSetNullChild> rows, {
    _isd.ColumnSelections<UniqueSetNullChildTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<UniqueSetNullChild>(
      rows,
      columns: columns?.call(UniqueSetNullChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [UniqueSetNullChild]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<UniqueSetNullChild> updateRow(
    _isd.DatabaseSession session,
    UniqueSetNullChild row, {
    _isd.ColumnSelections<UniqueSetNullChildTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<UniqueSetNullChild>(
      row,
      columns: columns?.call(UniqueSetNullChild.t),
      transaction: transaction,
    );
  }

  /// Updates a single [UniqueSetNullChild] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<UniqueSetNullChild?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<UniqueSetNullChildUpdateTable>
    columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<UniqueSetNullChild>(
      id,
      table: UniqueSetNullChild.t,
      columnValues: columnValues(UniqueSetNullChild.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [UniqueSetNullChild]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UniqueSetNullChild>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<UniqueSetNullChildUpdateTable>
    columnValues,
    required _isd.WhereExpressionBuilder<UniqueSetNullChildTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<UniqueSetNullChildTable>? orderBy,
    _isd.OrderByListBuilder<UniqueSetNullChildTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<UniqueSetNullChild>(
      table: UniqueSetNullChild.t,
      columnValues: columnValues(UniqueSetNullChild.t.updateTable),
      where: where(UniqueSetNullChild.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UniqueSetNullChild.t),
      orderByList: orderByList?.call(UniqueSetNullChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [UniqueSetNullChild]s in the list and returns the deleted rows.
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
  Future<List<UniqueSetNullChild>> delete(
    _isd.DatabaseSession session,
    List<UniqueSetNullChild> rows, {
    _isd.OrderByBuilder<UniqueSetNullChildTable>? orderBy,
    _isd.OrderByListBuilder<UniqueSetNullChildTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<UniqueSetNullChild>(
      rows,
      orderBy: orderBy?.call(UniqueSetNullChild.t),
      orderByList: orderByList?.call(UniqueSetNullChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [UniqueSetNullChild].
  Future<UniqueSetNullChild> deleteRow(
    _isd.DatabaseSession session,
    UniqueSetNullChild row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<UniqueSetNullChild>(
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
  Future<List<UniqueSetNullChild>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<UniqueSetNullChildTable> where,
    _isd.OrderByBuilder<UniqueSetNullChildTable>? orderBy,
    _isd.OrderByListBuilder<UniqueSetNullChildTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<UniqueSetNullChild>(
      table: UniqueSetNullChild.t,
      where: where(UniqueSetNullChild.t),
      orderBy: orderBy?.call(UniqueSetNullChild.t),
      orderByList: orderByList?.call(UniqueSetNullChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<UniqueSetNullChildTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<UniqueSetNullChild>(
      table: UniqueSetNullChild.t,
      where: where?.call(UniqueSetNullChild.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [UniqueSetNullChild] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<UniqueSetNullChildTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<UniqueSetNullChild>(
      table: UniqueSetNullChild.t,
      where: where(UniqueSetNullChild.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class UniqueSetNullChildAttachRowRepository {
  const UniqueSetNullChildAttachRowRepository._();

  /// Creates a relation between the given [UniqueSetNullChild] and [Person]
  /// by setting the [UniqueSetNullChild]'s foreign key `parentId` to refer to the [Person].
  Future<void> parent(
    _isd.DatabaseSession session,
    UniqueSetNullChild uniqueSetNullChild,
    _iensfz4m.Person parent, {
    _isd.Transaction? transaction,
  }) async {
    if (uniqueSetNullChild.id == null) {
      throw ArgumentError.notNull('uniqueSetNullChild.id');
    }
    if (parent.id == null) {
      throw ArgumentError.notNull('parent.id');
    }

    var $uniqueSetNullChild = uniqueSetNullChild.copyWith(parentId: parent.id);
    await session.db.updateRow<UniqueSetNullChild>(
      $uniqueSetNullChild,
      columns: [UniqueSetNullChild.t.parentId],
      transaction: transaction,
    );
  }
}

class UniqueSetNullChildDetachRowRepository {
  const UniqueSetNullChildDetachRowRepository._();

  /// Detaches the relation between this [UniqueSetNullChild] and the [Person] set in `parent`
  /// by setting the [UniqueSetNullChild]'s foreign key `parentId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> parent(
    _isd.DatabaseSession session,
    UniqueSetNullChild uniqueSetNullChild, {
    _isd.Transaction? transaction,
  }) async {
    if (uniqueSetNullChild.id == null) {
      throw ArgumentError.notNull('uniqueSetNullChild.id');
    }

    var $uniqueSetNullChild = uniqueSetNullChild.copyWith(parentId: null);
    await session.db.updateRow<UniqueSetNullChild>(
      $uniqueSetNullChild,
      columns: [UniqueSetNullChild.t.parentId],
      transaction: transaction,
    );
  }
}
