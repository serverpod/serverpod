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

import '../fk_chain/cascade_middle.dart' as _i2nw0ajk;

abstract class FkChainRestrictBlocker
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  FkChainRestrictBlocker._({
    this.id,
    this.spaceId,
    required this.name,
    this.cascadeMiddleId,
    this.cascadeMiddle,
  });

  factory FkChainRestrictBlocker({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    _isc.UuidValue? cascadeMiddleId,
    _i2nw0ajk.FkChainCascadeMiddle? cascadeMiddle,
  }) = _FkChainRestrictBlockerImpl;

  factory FkChainRestrictBlocker.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return FkChainRestrictBlocker(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      cascadeMiddleId: jsonSerialization['cascadeMiddleId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['cascadeMiddleId'],
            ),
      cascadeMiddle: jsonSerialization['cascadeMiddle'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<_i2nw0ajk.FkChainCascadeMiddle>(
              jsonSerialization['cascadeMiddle'],
            ),
    );
  }

  static final t = FkChainRestrictBlockerTable();

  static const db = FkChainRestrictBlockerRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  _isc.UuidValue? cascadeMiddleId;

  _i2nw0ajk.FkChainCascadeMiddle? cascadeMiddle;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [FkChainRestrictBlocker]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FkChainRestrictBlocker copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    _isc.UuidValue? cascadeMiddleId = const _isc.$UndefinedUuidValue(),
    _i2nw0ajk.FkChainCascadeMiddle? cascadeMiddle =
        const _UndefinedFkChainRestrictBlocker$cascadeMiddle(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FkChainRestrictBlocker',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (cascadeMiddleId != null) 'cascadeMiddleId': cascadeMiddleId?.toJson(),
      if (cascadeMiddle != null) 'cascadeMiddle': cascadeMiddle?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FkChainRestrictBlocker',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (cascadeMiddleId != null) 'cascadeMiddleId': cascadeMiddleId?.toJson(),
      if (cascadeMiddle != null)
        'cascadeMiddle': cascadeMiddle?.toJsonForProtocol(),
    };
  }

  static FkChainRestrictBlockerInclude include({
    _i2nw0ajk.FkChainCascadeMiddleInclude? cascadeMiddle,
  }) {
    return FkChainRestrictBlockerInclude._(cascadeMiddle: cascadeMiddle);
  }

  static FkChainRestrictBlockerIncludeList includeList({
    _isd.WhereExpressionBuilder<FkChainRestrictBlockerTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainRestrictBlockerTable>? orderBy,
    _isd.OrderByListBuilder<FkChainRestrictBlockerTable>? orderByList,
    FkChainRestrictBlockerInclude? include,
  }) {
    return FkChainRestrictBlockerIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FkChainRestrictBlocker.t),
      orderByList: orderByList?.call(FkChainRestrictBlocker.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedFkChainRestrictBlocker$cascadeMiddle
    extends _isc.UndefinedSentinel
    implements _i2nw0ajk.FkChainCascadeMiddle {
  const _UndefinedFkChainRestrictBlocker$cascadeMiddle();
}

class _FkChainRestrictBlockerImpl extends FkChainRestrictBlocker {
  _FkChainRestrictBlockerImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    _isc.UuidValue? cascadeMiddleId,
    _i2nw0ajk.FkChainCascadeMiddle? cascadeMiddle,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         cascadeMiddleId: cascadeMiddleId,
         cascadeMiddle: cascadeMiddle,
       );

  /// Returns a shallow copy of this [FkChainRestrictBlocker]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FkChainRestrictBlocker copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    _isc.UuidValue? cascadeMiddleId = const _isc.$UndefinedUuidValue(),
    _i2nw0ajk.FkChainCascadeMiddle? cascadeMiddle =
        const _UndefinedFkChainRestrictBlocker$cascadeMiddle(),
  }) {
    return FkChainRestrictBlocker(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      cascadeMiddleId: cascadeMiddleId is _isc.UndefinedSentinel
          ? this.cascadeMiddleId
          : cascadeMiddleId,
      cascadeMiddle: cascadeMiddle is _isc.UndefinedSentinel
          ? this.cascadeMiddle?.copyWith()
          : cascadeMiddle,
    );
  }
}

class FkChainRestrictBlockerUpdateTable
    extends _isd.UpdateTable<FkChainRestrictBlockerTable> {
  FkChainRestrictBlockerUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(
    table.name,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> cascadeMiddleId(
    _isc.UuidValue? value,
  ) => _isd.ColumnValue(
    table.cascadeMiddleId,
    value,
  );
}

class FkChainRestrictBlockerTable extends _isd.Table<_isc.UuidValue?> {
  FkChainRestrictBlockerTable({super.tableRelation})
    : super(tableName: 'fk_chain_restrict_blocker') {
    updateTable = FkChainRestrictBlockerUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    name = _isd.ColumnString(
      'name',
      this,
    );
    cascadeMiddleId = _isd.ColumnUuid(
      'cascadeMiddleId',
      this,
    );
  }

  late final FkChainRestrictBlockerUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString name;

  late final _isd.ColumnUuid cascadeMiddleId;

  _i2nw0ajk.FkChainCascadeMiddleTable? _cascadeMiddle;

  _i2nw0ajk.FkChainCascadeMiddleTable get cascadeMiddle {
    if (_cascadeMiddle != null) return _cascadeMiddle!;
    _cascadeMiddle = _isd.createRelationTable(
      relationFieldName: 'cascadeMiddle',
      field: FkChainRestrictBlocker.t.cascadeMiddleId,
      foreignField: _i2nw0ajk.FkChainCascadeMiddle.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i2nw0ajk.FkChainCascadeMiddleTable(
            tableRelation: foreignTableRelation,
          ),
    );
    return _cascadeMiddle!;
  }

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    name,
    cascadeMiddleId,
  ];

  @override
  _isd.Table? getRelationTable(String relationField) {
    if (relationField == 'cascadeMiddle') {
      return cascadeMiddle;
    }
    return null;
  }
}

class FkChainRestrictBlockerInclude extends _isd.IncludeObject {
  FkChainRestrictBlockerInclude._({
    _i2nw0ajk.FkChainCascadeMiddleInclude? cascadeMiddle,
  }) {
    _cascadeMiddle = cascadeMiddle;
  }

  _i2nw0ajk.FkChainCascadeMiddleInclude? _cascadeMiddle;

  @override
  Map<String, _isd.Include?> get includes => {'cascadeMiddle': _cascadeMiddle};

  @override
  _isd.Table<_isc.UuidValue?> get table => FkChainRestrictBlocker.t;
}

class FkChainRestrictBlockerIncludeList extends _isd.IncludeList {
  FkChainRestrictBlockerIncludeList._({
    _isd.WhereExpressionBuilder<FkChainRestrictBlockerTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(FkChainRestrictBlocker.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => FkChainRestrictBlocker.t;
}

class FkChainRestrictBlockerRepository {
  const FkChainRestrictBlockerRepository._();

  final attachRow = const FkChainRestrictBlockerAttachRowRepository._();

  final detachRow = const FkChainRestrictBlockerDetachRowRepository._();

  /// Returns a list of [FkChainRestrictBlocker]s matching the given query parameters.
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
  Future<List<FkChainRestrictBlocker>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainRestrictBlockerTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainRestrictBlockerTable>? orderBy,
    _isd.OrderByListBuilder<FkChainRestrictBlockerTable>? orderByList,
    _isd.Transaction? transaction,
    FkChainRestrictBlockerInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<FkChainRestrictBlocker>(
      table: FkChainRestrictBlocker.t,
      where: where?.call(FkChainRestrictBlocker.t),
      orderBy: orderBy?.call(FkChainRestrictBlocker.t),
      orderByList: orderByList?.call(FkChainRestrictBlocker.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [FkChainRestrictBlocker]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `FkChainRestrictBlocker.t`.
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
  _ida.Stream<List<FkChainRestrictBlocker>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainRestrictBlockerTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainRestrictBlockerTable>? orderBy,
    _isd.OrderByListBuilder<FkChainRestrictBlockerTable>? orderByList,
    FkChainRestrictBlockerInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<FkChainRestrictBlocker>(
      table: FkChainRestrictBlocker.t,
      where: where?.call(FkChainRestrictBlocker.t),
      orderBy: orderBy?.call(FkChainRestrictBlocker.t),
      orderByList: orderByList?.call(FkChainRestrictBlocker.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [FkChainRestrictBlocker] matching the given query parameters.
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
  Future<FkChainRestrictBlocker?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainRestrictBlockerTable>? where,
    int? offset,
    _isd.OrderByBuilder<FkChainRestrictBlockerTable>? orderBy,
    _isd.OrderByListBuilder<FkChainRestrictBlockerTable>? orderByList,
    _isd.Transaction? transaction,
    FkChainRestrictBlockerInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<FkChainRestrictBlocker>(
      table: FkChainRestrictBlocker.t,
      where: where?.call(FkChainRestrictBlocker.t),
      orderBy: orderBy?.call(FkChainRestrictBlocker.t),
      orderByList: orderByList?.call(FkChainRestrictBlocker.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [FkChainRestrictBlocker] by its [id] or null if no such row exists.
  Future<FkChainRestrictBlocker?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    FkChainRestrictBlockerInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<FkChainRestrictBlocker>(
      id,
      table: FkChainRestrictBlocker.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [FkChainRestrictBlocker]s in the list and returns the inserted rows.
  ///
  /// The returned [FkChainRestrictBlocker]s will have their `id` fields set.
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
  Future<List<FkChainRestrictBlocker>> insert(
    _isd.DatabaseSession session,
    List<FkChainRestrictBlocker> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<FkChainRestrictBlocker>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [FkChainRestrictBlocker] and returns the inserted row.
  ///
  /// The returned [FkChainRestrictBlocker] will have its `id` field set.
  Future<FkChainRestrictBlocker> insertRow(
    _isd.DatabaseSession session,
    FkChainRestrictBlocker row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<FkChainRestrictBlocker>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [FkChainRestrictBlocker]s in the list and returns the resulting rows.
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
  /// The returned [FkChainRestrictBlocker]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainRestrictBlocker>> upsert(
    _isd.DatabaseSession session,
    List<FkChainRestrictBlocker> rows, {
    required _isd.ColumnSelections<FkChainRestrictBlockerTable> conflictColumns,
    _isd.ColumnSelections<FkChainRestrictBlockerTable>? updateColumns,
    _isd.WhereExpressionBuilder<FkChainRestrictBlockerTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<FkChainRestrictBlocker>(
      rows,
      conflictColumns: conflictColumns(FkChainRestrictBlocker.t),
      updateColumns: updateColumns?.call(FkChainRestrictBlocker.t),
      updateWhere: updateWhere?.call(FkChainRestrictBlocker.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [FkChainRestrictBlocker] and returns the resulting row.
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
  /// The returned [FkChainRestrictBlocker] will have its `id` field set.
  Future<FkChainRestrictBlocker?> upsertRow(
    _isd.DatabaseSession session,
    FkChainRestrictBlocker row, {
    required _isd.ColumnSelections<FkChainRestrictBlockerTable> conflictColumns,
    _isd.ColumnSelections<FkChainRestrictBlockerTable>? updateColumns,
    _isd.WhereExpressionBuilder<FkChainRestrictBlockerTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<FkChainRestrictBlocker>(
      row,
      conflictColumns: conflictColumns(FkChainRestrictBlocker.t),
      updateColumns: updateColumns?.call(FkChainRestrictBlocker.t),
      updateWhere: updateWhere?.call(FkChainRestrictBlocker.t),
      transaction: transaction,
    );
  }

  /// Updates all [FkChainRestrictBlocker]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainRestrictBlocker>> update(
    _isd.DatabaseSession session,
    List<FkChainRestrictBlocker> rows, {
    _isd.ColumnSelections<FkChainRestrictBlockerTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<FkChainRestrictBlocker>(
      rows,
      columns: columns?.call(FkChainRestrictBlocker.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [FkChainRestrictBlocker]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<FkChainRestrictBlocker> updateRow(
    _isd.DatabaseSession session,
    FkChainRestrictBlocker row, {
    _isd.ColumnSelections<FkChainRestrictBlockerTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<FkChainRestrictBlocker>(
      row,
      columns: columns?.call(FkChainRestrictBlocker.t),
      transaction: transaction,
    );
  }

  /// Updates a single [FkChainRestrictBlocker] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<FkChainRestrictBlocker?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<FkChainRestrictBlockerUpdateTable>
    columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<FkChainRestrictBlocker>(
      id,
      table: FkChainRestrictBlocker.t,
      columnValues: columnValues(FkChainRestrictBlocker.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [FkChainRestrictBlocker]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainRestrictBlocker>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<FkChainRestrictBlockerUpdateTable>
    columnValues,
    required _isd.WhereExpressionBuilder<FkChainRestrictBlockerTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainRestrictBlockerTable>? orderBy,
    _isd.OrderByListBuilder<FkChainRestrictBlockerTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<FkChainRestrictBlocker>(
      table: FkChainRestrictBlocker.t,
      columnValues: columnValues(FkChainRestrictBlocker.t.updateTable),
      where: where(FkChainRestrictBlocker.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FkChainRestrictBlocker.t),
      orderByList: orderByList?.call(FkChainRestrictBlocker.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [FkChainRestrictBlocker]s in the list and returns the deleted rows.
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
  Future<List<FkChainRestrictBlocker>> delete(
    _isd.DatabaseSession session,
    List<FkChainRestrictBlocker> rows, {
    _isd.OrderByBuilder<FkChainRestrictBlockerTable>? orderBy,
    _isd.OrderByListBuilder<FkChainRestrictBlockerTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<FkChainRestrictBlocker>(
      rows,
      orderBy: orderBy?.call(FkChainRestrictBlocker.t),
      orderByList: orderByList?.call(FkChainRestrictBlocker.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [FkChainRestrictBlocker].
  Future<FkChainRestrictBlocker> deleteRow(
    _isd.DatabaseSession session,
    FkChainRestrictBlocker row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<FkChainRestrictBlocker>(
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
  Future<List<FkChainRestrictBlocker>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<FkChainRestrictBlockerTable> where,
    _isd.OrderByBuilder<FkChainRestrictBlockerTable>? orderBy,
    _isd.OrderByListBuilder<FkChainRestrictBlockerTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<FkChainRestrictBlocker>(
      table: FkChainRestrictBlocker.t,
      where: where(FkChainRestrictBlocker.t),
      orderBy: orderBy?.call(FkChainRestrictBlocker.t),
      orderByList: orderByList?.call(FkChainRestrictBlocker.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainRestrictBlockerTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<FkChainRestrictBlocker>(
      table: FkChainRestrictBlocker.t,
      where: where?.call(FkChainRestrictBlocker.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [FkChainRestrictBlocker] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<FkChainRestrictBlockerTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<FkChainRestrictBlocker>(
      table: FkChainRestrictBlocker.t,
      where: where(FkChainRestrictBlocker.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class FkChainRestrictBlockerAttachRowRepository {
  const FkChainRestrictBlockerAttachRowRepository._();

  /// Creates a relation between the given [FkChainRestrictBlocker] and [FkChainCascadeMiddle]
  /// by setting the [FkChainRestrictBlocker]'s foreign key `cascadeMiddleId` to refer to the [FkChainCascadeMiddle].
  Future<void> cascadeMiddle(
    _isd.DatabaseSession session,
    FkChainRestrictBlocker fkChainRestrictBlocker,
    _i2nw0ajk.FkChainCascadeMiddle cascadeMiddle, {
    _isd.Transaction? transaction,
  }) async {
    if (fkChainRestrictBlocker.id == null) {
      throw ArgumentError.notNull('fkChainRestrictBlocker.id');
    }
    if (cascadeMiddle.id == null) {
      throw ArgumentError.notNull('cascadeMiddle.id');
    }

    var $fkChainRestrictBlocker = fkChainRestrictBlocker.copyWith(
      cascadeMiddleId: cascadeMiddle.id,
    );
    await session.db.updateRow<FkChainRestrictBlocker>(
      $fkChainRestrictBlocker,
      columns: [FkChainRestrictBlocker.t.cascadeMiddleId],
      transaction: transaction,
    );
  }
}

class FkChainRestrictBlockerDetachRowRepository {
  const FkChainRestrictBlockerDetachRowRepository._();

  /// Detaches the relation between this [FkChainRestrictBlocker] and the [FkChainCascadeMiddle] set in `cascadeMiddle`
  /// by setting the [FkChainRestrictBlocker]'s foreign key `cascadeMiddleId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> cascadeMiddle(
    _isd.DatabaseSession session,
    FkChainRestrictBlocker fkChainRestrictBlocker, {
    _isd.Transaction? transaction,
  }) async {
    if (fkChainRestrictBlocker.id == null) {
      throw ArgumentError.notNull('fkChainRestrictBlocker.id');
    }

    var $fkChainRestrictBlocker = fkChainRestrictBlocker.copyWith(
      cascadeMiddleId: null,
    );
    await session.db.updateRow<FkChainRestrictBlocker>(
      $fkChainRestrictBlocker,
      columns: [FkChainRestrictBlocker.t.cascadeMiddleId],
      transaction: transaction,
    );
  }
}
