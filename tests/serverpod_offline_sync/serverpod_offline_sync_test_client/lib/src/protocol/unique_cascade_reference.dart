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

abstract class UniqueCascadeReference
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  UniqueCascadeReference._({
    this.id,
    this.spaceId,
    required this.name,
    this.parentId,
    this.parent,
  });

  factory UniqueCascadeReference({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    _isc.UuidValue? parentId,
    _iensfz4m.Person? parent,
  }) = _UniqueCascadeReferenceImpl;

  factory UniqueCascadeReference.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return UniqueCascadeReference(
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

  static final t = UniqueCascadeReferenceTable();

  static const db = UniqueCascadeReferenceRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  _isc.UuidValue? parentId;

  _iensfz4m.Person? parent;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [UniqueCascadeReference]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UniqueCascadeReference copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    _isc.UuidValue? parentId = const _isc.$UndefinedUuidValue(),
    _iensfz4m.Person? parent = const _UndefinedUniqueCascadeReference$parent(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UniqueCascadeReference',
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
      '__className__': 'UniqueCascadeReference',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (parentId != null) 'parentId': parentId?.toJson(),
      if (parent != null) 'parent': parent?.toJsonForProtocol(),
    };
  }

  static UniqueCascadeReferenceInclude include({
    _iensfz4m.PersonInclude? parent,
  }) {
    return UniqueCascadeReferenceInclude._(parent: parent);
  }

  static UniqueCascadeReferenceIncludeList includeList({
    _isd.WhereExpressionBuilder<UniqueCascadeReferenceTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<UniqueCascadeReferenceTable>? orderBy,
    _isd.OrderByListBuilder<UniqueCascadeReferenceTable>? orderByList,
    UniqueCascadeReferenceInclude? include,
  }) {
    return UniqueCascadeReferenceIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UniqueCascadeReference.t),
      orderByList: orderByList?.call(UniqueCascadeReference.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedUniqueCascadeReference$parent extends _isc.UndefinedSentinel
    implements _iensfz4m.Person {
  const _UndefinedUniqueCascadeReference$parent();
}

class _UniqueCascadeReferenceImpl extends UniqueCascadeReference {
  _UniqueCascadeReferenceImpl({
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

  /// Returns a shallow copy of this [UniqueCascadeReference]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UniqueCascadeReference copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    _isc.UuidValue? parentId = const _isc.$UndefinedUuidValue(),
    _iensfz4m.Person? parent = const _UndefinedUniqueCascadeReference$parent(),
  }) {
    return UniqueCascadeReference(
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

class UniqueCascadeReferenceUpdateTable
    extends _isd.UpdateTable<UniqueCascadeReferenceTable> {
  UniqueCascadeReferenceUpdateTable(super.table);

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

class UniqueCascadeReferenceTable extends _isd.Table<_isc.UuidValue?> {
  UniqueCascadeReferenceTable({super.tableRelation})
    : super(tableName: 'unique_cascade_reference') {
    updateTable = UniqueCascadeReferenceUpdateTable(this);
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

  late final UniqueCascadeReferenceUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString name;

  late final _isd.ColumnUuid parentId;

  _iensfz4m.PersonTable? _parent;

  _iensfz4m.PersonTable get parent {
    if (_parent != null) return _parent!;
    _parent = _isd.createRelationTable(
      relationFieldName: 'parent',
      field: UniqueCascadeReference.t.parentId,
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

class UniqueCascadeReferenceInclude extends _isd.IncludeObject {
  UniqueCascadeReferenceInclude._({_iensfz4m.PersonInclude? parent}) {
    _parent = parent;
  }

  _iensfz4m.PersonInclude? _parent;

  @override
  Map<String, _isd.Include?> get includes => {'parent': _parent};

  @override
  _isd.Table<_isc.UuidValue?> get table => UniqueCascadeReference.t;
}

class UniqueCascadeReferenceIncludeList extends _isd.IncludeList {
  UniqueCascadeReferenceIncludeList._({
    _isd.WhereExpressionBuilder<UniqueCascadeReferenceTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(UniqueCascadeReference.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => UniqueCascadeReference.t;
}

class UniqueCascadeReferenceRepository {
  const UniqueCascadeReferenceRepository._();

  final attachRow = const UniqueCascadeReferenceAttachRowRepository._();

  final detachRow = const UniqueCascadeReferenceDetachRowRepository._();

  /// Returns a list of [UniqueCascadeReference]s matching the given query parameters.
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
  Future<List<UniqueCascadeReference>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<UniqueCascadeReferenceTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<UniqueCascadeReferenceTable>? orderBy,
    _isd.OrderByListBuilder<UniqueCascadeReferenceTable>? orderByList,
    _isd.Transaction? transaction,
    UniqueCascadeReferenceInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<UniqueCascadeReference>(
      table: UniqueCascadeReference.t,
      where: where?.call(UniqueCascadeReference.t),
      orderBy: orderBy?.call(UniqueCascadeReference.t),
      orderByList: orderByList?.call(UniqueCascadeReference.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [UniqueCascadeReference]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `UniqueCascadeReference.t`.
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
  _ida.Stream<List<UniqueCascadeReference>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<UniqueCascadeReferenceTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<UniqueCascadeReferenceTable>? orderBy,
    _isd.OrderByListBuilder<UniqueCascadeReferenceTable>? orderByList,
    UniqueCascadeReferenceInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<UniqueCascadeReference>(
      table: UniqueCascadeReference.t,
      where: where?.call(UniqueCascadeReference.t),
      orderBy: orderBy?.call(UniqueCascadeReference.t),
      orderByList: orderByList?.call(UniqueCascadeReference.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [UniqueCascadeReference] matching the given query parameters.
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
  Future<UniqueCascadeReference?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<UniqueCascadeReferenceTable>? where,
    int? offset,
    _isd.OrderByBuilder<UniqueCascadeReferenceTable>? orderBy,
    _isd.OrderByListBuilder<UniqueCascadeReferenceTable>? orderByList,
    _isd.Transaction? transaction,
    UniqueCascadeReferenceInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<UniqueCascadeReference>(
      table: UniqueCascadeReference.t,
      where: where?.call(UniqueCascadeReference.t),
      orderBy: orderBy?.call(UniqueCascadeReference.t),
      orderByList: orderByList?.call(UniqueCascadeReference.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [UniqueCascadeReference] by its [id] or null if no such row exists.
  Future<UniqueCascadeReference?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    UniqueCascadeReferenceInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<UniqueCascadeReference>(
      id,
      table: UniqueCascadeReference.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [UniqueCascadeReference]s in the list and returns the inserted rows.
  ///
  /// The returned [UniqueCascadeReference]s will have their `id` fields set.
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
  Future<List<UniqueCascadeReference>> insert(
    _isd.DatabaseSession session,
    List<UniqueCascadeReference> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<UniqueCascadeReference>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [UniqueCascadeReference] and returns the inserted row.
  ///
  /// The returned [UniqueCascadeReference] will have its `id` field set.
  Future<UniqueCascadeReference> insertRow(
    _isd.DatabaseSession session,
    UniqueCascadeReference row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<UniqueCascadeReference>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [UniqueCascadeReference]s in the list and returns the resulting rows.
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
  /// The returned [UniqueCascadeReference]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UniqueCascadeReference>> upsert(
    _isd.DatabaseSession session,
    List<UniqueCascadeReference> rows, {
    required _isd.ColumnSelections<UniqueCascadeReferenceTable> conflictColumns,
    _isd.ColumnSelections<UniqueCascadeReferenceTable>? updateColumns,
    _isd.WhereExpressionBuilder<UniqueCascadeReferenceTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<UniqueCascadeReference>(
      rows,
      conflictColumns: conflictColumns(UniqueCascadeReference.t),
      updateColumns: updateColumns?.call(UniqueCascadeReference.t),
      updateWhere: updateWhere?.call(UniqueCascadeReference.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [UniqueCascadeReference] and returns the resulting row.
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
  /// The returned [UniqueCascadeReference] will have its `id` field set.
  Future<UniqueCascadeReference?> upsertRow(
    _isd.DatabaseSession session,
    UniqueCascadeReference row, {
    required _isd.ColumnSelections<UniqueCascadeReferenceTable> conflictColumns,
    _isd.ColumnSelections<UniqueCascadeReferenceTable>? updateColumns,
    _isd.WhereExpressionBuilder<UniqueCascadeReferenceTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<UniqueCascadeReference>(
      row,
      conflictColumns: conflictColumns(UniqueCascadeReference.t),
      updateColumns: updateColumns?.call(UniqueCascadeReference.t),
      updateWhere: updateWhere?.call(UniqueCascadeReference.t),
      transaction: transaction,
    );
  }

  /// Updates all [UniqueCascadeReference]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UniqueCascadeReference>> update(
    _isd.DatabaseSession session,
    List<UniqueCascadeReference> rows, {
    _isd.ColumnSelections<UniqueCascadeReferenceTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<UniqueCascadeReference>(
      rows,
      columns: columns?.call(UniqueCascadeReference.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [UniqueCascadeReference]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<UniqueCascadeReference> updateRow(
    _isd.DatabaseSession session,
    UniqueCascadeReference row, {
    _isd.ColumnSelections<UniqueCascadeReferenceTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<UniqueCascadeReference>(
      row,
      columns: columns?.call(UniqueCascadeReference.t),
      transaction: transaction,
    );
  }

  /// Updates a single [UniqueCascadeReference] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<UniqueCascadeReference?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<UniqueCascadeReferenceUpdateTable>
    columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<UniqueCascadeReference>(
      id,
      table: UniqueCascadeReference.t,
      columnValues: columnValues(UniqueCascadeReference.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [UniqueCascadeReference]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UniqueCascadeReference>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<UniqueCascadeReferenceUpdateTable>
    columnValues,
    required _isd.WhereExpressionBuilder<UniqueCascadeReferenceTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<UniqueCascadeReferenceTable>? orderBy,
    _isd.OrderByListBuilder<UniqueCascadeReferenceTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<UniqueCascadeReference>(
      table: UniqueCascadeReference.t,
      columnValues: columnValues(UniqueCascadeReference.t.updateTable),
      where: where(UniqueCascadeReference.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UniqueCascadeReference.t),
      orderByList: orderByList?.call(UniqueCascadeReference.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [UniqueCascadeReference]s in the list and returns the deleted rows.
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
  Future<List<UniqueCascadeReference>> delete(
    _isd.DatabaseSession session,
    List<UniqueCascadeReference> rows, {
    _isd.OrderByBuilder<UniqueCascadeReferenceTable>? orderBy,
    _isd.OrderByListBuilder<UniqueCascadeReferenceTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<UniqueCascadeReference>(
      rows,
      orderBy: orderBy?.call(UniqueCascadeReference.t),
      orderByList: orderByList?.call(UniqueCascadeReference.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [UniqueCascadeReference].
  Future<UniqueCascadeReference> deleteRow(
    _isd.DatabaseSession session,
    UniqueCascadeReference row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<UniqueCascadeReference>(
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
  Future<List<UniqueCascadeReference>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<UniqueCascadeReferenceTable> where,
    _isd.OrderByBuilder<UniqueCascadeReferenceTable>? orderBy,
    _isd.OrderByListBuilder<UniqueCascadeReferenceTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<UniqueCascadeReference>(
      table: UniqueCascadeReference.t,
      where: where(UniqueCascadeReference.t),
      orderBy: orderBy?.call(UniqueCascadeReference.t),
      orderByList: orderByList?.call(UniqueCascadeReference.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<UniqueCascadeReferenceTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<UniqueCascadeReference>(
      table: UniqueCascadeReference.t,
      where: where?.call(UniqueCascadeReference.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [UniqueCascadeReference] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<UniqueCascadeReferenceTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<UniqueCascadeReference>(
      table: UniqueCascadeReference.t,
      where: where(UniqueCascadeReference.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class UniqueCascadeReferenceAttachRowRepository {
  const UniqueCascadeReferenceAttachRowRepository._();

  /// Creates a relation between the given [UniqueCascadeReference] and [Person]
  /// by setting the [UniqueCascadeReference]'s foreign key `parentId` to refer to the [Person].
  Future<void> parent(
    _isd.DatabaseSession session,
    UniqueCascadeReference uniqueCascadeReference,
    _iensfz4m.Person parent, {
    _isd.Transaction? transaction,
  }) async {
    if (uniqueCascadeReference.id == null) {
      throw ArgumentError.notNull('uniqueCascadeReference.id');
    }
    if (parent.id == null) {
      throw ArgumentError.notNull('parent.id');
    }

    var $uniqueCascadeReference = uniqueCascadeReference.copyWith(
      parentId: parent.id,
    );
    await session.db.updateRow<UniqueCascadeReference>(
      $uniqueCascadeReference,
      columns: [UniqueCascadeReference.t.parentId],
      transaction: transaction,
    );
  }
}

class UniqueCascadeReferenceDetachRowRepository {
  const UniqueCascadeReferenceDetachRowRepository._();

  /// Detaches the relation between this [UniqueCascadeReference] and the [Person] set in `parent`
  /// by setting the [UniqueCascadeReference]'s foreign key `parentId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> parent(
    _isd.DatabaseSession session,
    UniqueCascadeReference uniqueCascadeReference, {
    _isd.Transaction? transaction,
  }) async {
    if (uniqueCascadeReference.id == null) {
      throw ArgumentError.notNull('uniqueCascadeReference.id');
    }

    var $uniqueCascadeReference = uniqueCascadeReference.copyWith(
      parentId: null,
    );
    await session.db.updateRow<UniqueCascadeReference>(
      $uniqueCascadeReference,
      columns: [UniqueCascadeReference.t.parentId],
      transaction: transaction,
    );
  }
}
