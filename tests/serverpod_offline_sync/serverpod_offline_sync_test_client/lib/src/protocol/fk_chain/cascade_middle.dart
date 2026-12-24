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

import '../fk_chain/root.dart' as _iv6n0jeb;

abstract class FkChainCascadeMiddle
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  FkChainCascadeMiddle._({
    this.id,
    this.spaceId,
    required this.name,
    this.rootId,
    this.root,
  });

  factory FkChainCascadeMiddle({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    _isc.UuidValue? rootId,
    _iv6n0jeb.FkChainRoot? root,
  }) = _FkChainCascadeMiddleImpl;

  factory FkChainCascadeMiddle.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return FkChainCascadeMiddle(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      rootId: jsonSerialization['rootId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['rootId']),
      root: jsonSerialization['root'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<_iv6n0jeb.FkChainRoot>(
              jsonSerialization['root'],
            ),
    );
  }

  static final t = FkChainCascadeMiddleTable();

  static const db = FkChainCascadeMiddleRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  _isc.UuidValue? rootId;

  _iv6n0jeb.FkChainRoot? root;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [FkChainCascadeMiddle]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FkChainCascadeMiddle copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    _isc.UuidValue? rootId = const _isc.$UndefinedUuidValue(),
    _iv6n0jeb.FkChainRoot? root = const _UndefinedFkChainCascadeMiddle$root(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FkChainCascadeMiddle',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (rootId != null) 'rootId': rootId?.toJson(),
      if (root != null) 'root': root?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FkChainCascadeMiddle',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (rootId != null) 'rootId': rootId?.toJson(),
      if (root != null) 'root': root?.toJsonForProtocol(),
    };
  }

  static FkChainCascadeMiddleInclude include({
    _iv6n0jeb.FkChainRootInclude? root,
  }) {
    return FkChainCascadeMiddleInclude._(root: root);
  }

  static FkChainCascadeMiddleIncludeList includeList({
    _isd.WhereExpressionBuilder<FkChainCascadeMiddleTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainCascadeMiddleTable>? orderBy,
    _isd.OrderByListBuilder<FkChainCascadeMiddleTable>? orderByList,
    FkChainCascadeMiddleInclude? include,
  }) {
    return FkChainCascadeMiddleIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FkChainCascadeMiddle.t),
      orderByList: orderByList?.call(FkChainCascadeMiddle.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedFkChainCascadeMiddle$root extends _isc.UndefinedSentinel
    implements _iv6n0jeb.FkChainRoot {
  const _UndefinedFkChainCascadeMiddle$root();
}

class _FkChainCascadeMiddleImpl extends FkChainCascadeMiddle {
  _FkChainCascadeMiddleImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    _isc.UuidValue? rootId,
    _iv6n0jeb.FkChainRoot? root,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         rootId: rootId,
         root: root,
       );

  /// Returns a shallow copy of this [FkChainCascadeMiddle]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FkChainCascadeMiddle copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    _isc.UuidValue? rootId = const _isc.$UndefinedUuidValue(),
    _iv6n0jeb.FkChainRoot? root = const _UndefinedFkChainCascadeMiddle$root(),
  }) {
    return FkChainCascadeMiddle(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      rootId: rootId is _isc.UndefinedSentinel ? this.rootId : rootId,
      root: root is _isc.UndefinedSentinel ? this.root?.copyWith() : root,
    );
  }
}

class FkChainCascadeMiddleUpdateTable
    extends _isd.UpdateTable<FkChainCascadeMiddleTable> {
  FkChainCascadeMiddleUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(
    table.name,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> rootId(
    _isc.UuidValue? value,
  ) => _isd.ColumnValue(
    table.rootId,
    value,
  );
}

class FkChainCascadeMiddleTable extends _isd.Table<_isc.UuidValue?> {
  FkChainCascadeMiddleTable({super.tableRelation})
    : super(tableName: 'fk_chain_cascade_middle') {
    updateTable = FkChainCascadeMiddleUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    name = _isd.ColumnString(
      'name',
      this,
    );
    rootId = _isd.ColumnUuid(
      'rootId',
      this,
    );
  }

  late final FkChainCascadeMiddleUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString name;

  late final _isd.ColumnUuid rootId;

  _iv6n0jeb.FkChainRootTable? _root;

  _iv6n0jeb.FkChainRootTable get root {
    if (_root != null) return _root!;
    _root = _isd.createRelationTable(
      relationFieldName: 'root',
      field: FkChainCascadeMiddle.t.rootId,
      foreignField: _iv6n0jeb.FkChainRoot.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iv6n0jeb.FkChainRootTable(tableRelation: foreignTableRelation),
    );
    return _root!;
  }

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    name,
    rootId,
  ];

  @override
  _isd.Table? getRelationTable(String relationField) {
    if (relationField == 'root') {
      return root;
    }
    return null;
  }
}

class FkChainCascadeMiddleInclude extends _isd.IncludeObject {
  FkChainCascadeMiddleInclude._({_iv6n0jeb.FkChainRootInclude? root}) {
    _root = root;
  }

  _iv6n0jeb.FkChainRootInclude? _root;

  @override
  Map<String, _isd.Include?> get includes => {'root': _root};

  @override
  _isd.Table<_isc.UuidValue?> get table => FkChainCascadeMiddle.t;
}

class FkChainCascadeMiddleIncludeList extends _isd.IncludeList {
  FkChainCascadeMiddleIncludeList._({
    _isd.WhereExpressionBuilder<FkChainCascadeMiddleTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(FkChainCascadeMiddle.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => FkChainCascadeMiddle.t;
}

class FkChainCascadeMiddleRepository {
  const FkChainCascadeMiddleRepository._();

  final attachRow = const FkChainCascadeMiddleAttachRowRepository._();

  final detachRow = const FkChainCascadeMiddleDetachRowRepository._();

  /// Returns a list of [FkChainCascadeMiddle]s matching the given query parameters.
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
  Future<List<FkChainCascadeMiddle>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainCascadeMiddleTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainCascadeMiddleTable>? orderBy,
    _isd.OrderByListBuilder<FkChainCascadeMiddleTable>? orderByList,
    _isd.Transaction? transaction,
    FkChainCascadeMiddleInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<FkChainCascadeMiddle>(
      table: FkChainCascadeMiddle.t,
      where: where?.call(FkChainCascadeMiddle.t),
      orderBy: orderBy?.call(FkChainCascadeMiddle.t),
      orderByList: orderByList?.call(FkChainCascadeMiddle.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [FkChainCascadeMiddle]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `FkChainCascadeMiddle.t`.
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
  _ida.Stream<List<FkChainCascadeMiddle>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainCascadeMiddleTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainCascadeMiddleTable>? orderBy,
    _isd.OrderByListBuilder<FkChainCascadeMiddleTable>? orderByList,
    FkChainCascadeMiddleInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<FkChainCascadeMiddle>(
      table: FkChainCascadeMiddle.t,
      where: where?.call(FkChainCascadeMiddle.t),
      orderBy: orderBy?.call(FkChainCascadeMiddle.t),
      orderByList: orderByList?.call(FkChainCascadeMiddle.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [FkChainCascadeMiddle] matching the given query parameters.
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
  Future<FkChainCascadeMiddle?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainCascadeMiddleTable>? where,
    int? offset,
    _isd.OrderByBuilder<FkChainCascadeMiddleTable>? orderBy,
    _isd.OrderByListBuilder<FkChainCascadeMiddleTable>? orderByList,
    _isd.Transaction? transaction,
    FkChainCascadeMiddleInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<FkChainCascadeMiddle>(
      table: FkChainCascadeMiddle.t,
      where: where?.call(FkChainCascadeMiddle.t),
      orderBy: orderBy?.call(FkChainCascadeMiddle.t),
      orderByList: orderByList?.call(FkChainCascadeMiddle.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [FkChainCascadeMiddle] by its [id] or null if no such row exists.
  Future<FkChainCascadeMiddle?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    FkChainCascadeMiddleInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<FkChainCascadeMiddle>(
      id,
      table: FkChainCascadeMiddle.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [FkChainCascadeMiddle]s in the list and returns the inserted rows.
  ///
  /// The returned [FkChainCascadeMiddle]s will have their `id` fields set.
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
  Future<List<FkChainCascadeMiddle>> insert(
    _isd.DatabaseSession session,
    List<FkChainCascadeMiddle> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<FkChainCascadeMiddle>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [FkChainCascadeMiddle] and returns the inserted row.
  ///
  /// The returned [FkChainCascadeMiddle] will have its `id` field set.
  Future<FkChainCascadeMiddle> insertRow(
    _isd.DatabaseSession session,
    FkChainCascadeMiddle row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<FkChainCascadeMiddle>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [FkChainCascadeMiddle]s in the list and returns the resulting rows.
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
  /// The returned [FkChainCascadeMiddle]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainCascadeMiddle>> upsert(
    _isd.DatabaseSession session,
    List<FkChainCascadeMiddle> rows, {
    required _isd.ColumnSelections<FkChainCascadeMiddleTable> conflictColumns,
    _isd.ColumnSelections<FkChainCascadeMiddleTable>? updateColumns,
    _isd.WhereExpressionBuilder<FkChainCascadeMiddleTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<FkChainCascadeMiddle>(
      rows,
      conflictColumns: conflictColumns(FkChainCascadeMiddle.t),
      updateColumns: updateColumns?.call(FkChainCascadeMiddle.t),
      updateWhere: updateWhere?.call(FkChainCascadeMiddle.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [FkChainCascadeMiddle] and returns the resulting row.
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
  /// The returned [FkChainCascadeMiddle] will have its `id` field set.
  Future<FkChainCascadeMiddle?> upsertRow(
    _isd.DatabaseSession session,
    FkChainCascadeMiddle row, {
    required _isd.ColumnSelections<FkChainCascadeMiddleTable> conflictColumns,
    _isd.ColumnSelections<FkChainCascadeMiddleTable>? updateColumns,
    _isd.WhereExpressionBuilder<FkChainCascadeMiddleTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<FkChainCascadeMiddle>(
      row,
      conflictColumns: conflictColumns(FkChainCascadeMiddle.t),
      updateColumns: updateColumns?.call(FkChainCascadeMiddle.t),
      updateWhere: updateWhere?.call(FkChainCascadeMiddle.t),
      transaction: transaction,
    );
  }

  /// Updates all [FkChainCascadeMiddle]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainCascadeMiddle>> update(
    _isd.DatabaseSession session,
    List<FkChainCascadeMiddle> rows, {
    _isd.ColumnSelections<FkChainCascadeMiddleTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<FkChainCascadeMiddle>(
      rows,
      columns: columns?.call(FkChainCascadeMiddle.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [FkChainCascadeMiddle]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<FkChainCascadeMiddle> updateRow(
    _isd.DatabaseSession session,
    FkChainCascadeMiddle row, {
    _isd.ColumnSelections<FkChainCascadeMiddleTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<FkChainCascadeMiddle>(
      row,
      columns: columns?.call(FkChainCascadeMiddle.t),
      transaction: transaction,
    );
  }

  /// Updates a single [FkChainCascadeMiddle] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<FkChainCascadeMiddle?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<FkChainCascadeMiddleUpdateTable>
    columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<FkChainCascadeMiddle>(
      id,
      table: FkChainCascadeMiddle.t,
      columnValues: columnValues(FkChainCascadeMiddle.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [FkChainCascadeMiddle]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainCascadeMiddle>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<FkChainCascadeMiddleUpdateTable>
    columnValues,
    required _isd.WhereExpressionBuilder<FkChainCascadeMiddleTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainCascadeMiddleTable>? orderBy,
    _isd.OrderByListBuilder<FkChainCascadeMiddleTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<FkChainCascadeMiddle>(
      table: FkChainCascadeMiddle.t,
      columnValues: columnValues(FkChainCascadeMiddle.t.updateTable),
      where: where(FkChainCascadeMiddle.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FkChainCascadeMiddle.t),
      orderByList: orderByList?.call(FkChainCascadeMiddle.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [FkChainCascadeMiddle]s in the list and returns the deleted rows.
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
  Future<List<FkChainCascadeMiddle>> delete(
    _isd.DatabaseSession session,
    List<FkChainCascadeMiddle> rows, {
    _isd.OrderByBuilder<FkChainCascadeMiddleTable>? orderBy,
    _isd.OrderByListBuilder<FkChainCascadeMiddleTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<FkChainCascadeMiddle>(
      rows,
      orderBy: orderBy?.call(FkChainCascadeMiddle.t),
      orderByList: orderByList?.call(FkChainCascadeMiddle.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [FkChainCascadeMiddle].
  Future<FkChainCascadeMiddle> deleteRow(
    _isd.DatabaseSession session,
    FkChainCascadeMiddle row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<FkChainCascadeMiddle>(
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
  Future<List<FkChainCascadeMiddle>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<FkChainCascadeMiddleTable> where,
    _isd.OrderByBuilder<FkChainCascadeMiddleTable>? orderBy,
    _isd.OrderByListBuilder<FkChainCascadeMiddleTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<FkChainCascadeMiddle>(
      table: FkChainCascadeMiddle.t,
      where: where(FkChainCascadeMiddle.t),
      orderBy: orderBy?.call(FkChainCascadeMiddle.t),
      orderByList: orderByList?.call(FkChainCascadeMiddle.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainCascadeMiddleTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<FkChainCascadeMiddle>(
      table: FkChainCascadeMiddle.t,
      where: where?.call(FkChainCascadeMiddle.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [FkChainCascadeMiddle] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<FkChainCascadeMiddleTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<FkChainCascadeMiddle>(
      table: FkChainCascadeMiddle.t,
      where: where(FkChainCascadeMiddle.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class FkChainCascadeMiddleAttachRowRepository {
  const FkChainCascadeMiddleAttachRowRepository._();

  /// Creates a relation between the given [FkChainCascadeMiddle] and [FkChainRoot]
  /// by setting the [FkChainCascadeMiddle]'s foreign key `rootId` to refer to the [FkChainRoot].
  Future<void> root(
    _isd.DatabaseSession session,
    FkChainCascadeMiddle fkChainCascadeMiddle,
    _iv6n0jeb.FkChainRoot root, {
    _isd.Transaction? transaction,
  }) async {
    if (fkChainCascadeMiddle.id == null) {
      throw ArgumentError.notNull('fkChainCascadeMiddle.id');
    }
    if (root.id == null) {
      throw ArgumentError.notNull('root.id');
    }

    var $fkChainCascadeMiddle = fkChainCascadeMiddle.copyWith(rootId: root.id);
    await session.db.updateRow<FkChainCascadeMiddle>(
      $fkChainCascadeMiddle,
      columns: [FkChainCascadeMiddle.t.rootId],
      transaction: transaction,
    );
  }
}

class FkChainCascadeMiddleDetachRowRepository {
  const FkChainCascadeMiddleDetachRowRepository._();

  /// Detaches the relation between this [FkChainCascadeMiddle] and the [FkChainRoot] set in `root`
  /// by setting the [FkChainCascadeMiddle]'s foreign key `rootId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> root(
    _isd.DatabaseSession session,
    FkChainCascadeMiddle fkChainCascadeMiddle, {
    _isd.Transaction? transaction,
  }) async {
    if (fkChainCascadeMiddle.id == null) {
      throw ArgumentError.notNull('fkChainCascadeMiddle.id');
    }

    var $fkChainCascadeMiddle = fkChainCascadeMiddle.copyWith(rootId: null);
    await session.db.updateRow<FkChainCascadeMiddle>(
      $fkChainCascadeMiddle,
      columns: [FkChainCascadeMiddle.t.rootId],
      transaction: transaction,
    );
  }
}
