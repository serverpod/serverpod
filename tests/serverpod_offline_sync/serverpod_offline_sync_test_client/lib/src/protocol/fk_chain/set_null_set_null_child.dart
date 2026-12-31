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

import '../fk_chain/set_null_middle.dart' as _izcicqvj;

abstract class FkChainSetNullSetNullChild
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  FkChainSetNullSetNullChild._({
    this.id,
    this.spaceId,
    required this.name,
    this.setNullMiddleId,
    this.setNullMiddle,
  });

  factory FkChainSetNullSetNullChild({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    _isc.UuidValue? setNullMiddleId,
    _izcicqvj.FkChainSetNullMiddle? setNullMiddle,
  }) = _FkChainSetNullSetNullChildImpl;

  factory FkChainSetNullSetNullChild.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return FkChainSetNullSetNullChild(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      setNullMiddleId: jsonSerialization['setNullMiddleId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['setNullMiddleId'],
            ),
      setNullMiddle: jsonSerialization['setNullMiddle'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<_izcicqvj.FkChainSetNullMiddle>(
              jsonSerialization['setNullMiddle'],
            ),
    );
  }

  static final t = FkChainSetNullSetNullChildTable();

  static const db = FkChainSetNullSetNullChildRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  _isc.UuidValue? setNullMiddleId;

  _izcicqvj.FkChainSetNullMiddle? setNullMiddle;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [FkChainSetNullSetNullChild]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FkChainSetNullSetNullChild copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    _isc.UuidValue? setNullMiddleId = const _isc.$UndefinedUuidValue(),
    _izcicqvj.FkChainSetNullMiddle? setNullMiddle =
        const _UndefinedFkChainSetNullSetNullChild$setNullMiddle(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FkChainSetNullSetNullChild',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (setNullMiddleId != null) 'setNullMiddleId': setNullMiddleId?.toJson(),
      if (setNullMiddle != null) 'setNullMiddle': setNullMiddle?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FkChainSetNullSetNullChild',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (setNullMiddleId != null) 'setNullMiddleId': setNullMiddleId?.toJson(),
      if (setNullMiddle != null)
        'setNullMiddle': setNullMiddle?.toJsonForProtocol(),
    };
  }

  static FkChainSetNullSetNullChildInclude include({
    _izcicqvj.FkChainSetNullMiddleInclude? setNullMiddle,
  }) {
    return FkChainSetNullSetNullChildInclude._(setNullMiddle: setNullMiddle);
  }

  static FkChainSetNullSetNullChildIncludeList includeList({
    _isd.WhereExpressionBuilder<FkChainSetNullSetNullChildTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainSetNullSetNullChildTable>? orderBy,
    _isd.OrderByListBuilder<FkChainSetNullSetNullChildTable>? orderByList,
    FkChainSetNullSetNullChildInclude? include,
  }) {
    return FkChainSetNullSetNullChildIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FkChainSetNullSetNullChild.t),
      orderByList: orderByList?.call(FkChainSetNullSetNullChild.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedFkChainSetNullSetNullChild$setNullMiddle
    extends _isc.UndefinedSentinel
    implements _izcicqvj.FkChainSetNullMiddle {
  const _UndefinedFkChainSetNullSetNullChild$setNullMiddle();
}

class _FkChainSetNullSetNullChildImpl extends FkChainSetNullSetNullChild {
  _FkChainSetNullSetNullChildImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    _isc.UuidValue? setNullMiddleId,
    _izcicqvj.FkChainSetNullMiddle? setNullMiddle,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         setNullMiddleId: setNullMiddleId,
         setNullMiddle: setNullMiddle,
       );

  /// Returns a shallow copy of this [FkChainSetNullSetNullChild]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FkChainSetNullSetNullChild copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    _isc.UuidValue? setNullMiddleId = const _isc.$UndefinedUuidValue(),
    _izcicqvj.FkChainSetNullMiddle? setNullMiddle =
        const _UndefinedFkChainSetNullSetNullChild$setNullMiddle(),
  }) {
    return FkChainSetNullSetNullChild(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      setNullMiddleId: setNullMiddleId is _isc.UndefinedSentinel
          ? this.setNullMiddleId
          : setNullMiddleId,
      setNullMiddle: setNullMiddle is _isc.UndefinedSentinel
          ? this.setNullMiddle?.copyWith()
          : setNullMiddle,
    );
  }
}

class FkChainSetNullSetNullChildUpdateTable
    extends _isd.UpdateTable<FkChainSetNullSetNullChildTable> {
  FkChainSetNullSetNullChildUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(
    table.name,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> setNullMiddleId(
    _isc.UuidValue? value,
  ) => _isd.ColumnValue(
    table.setNullMiddleId,
    value,
  );
}

class FkChainSetNullSetNullChildTable extends _isd.Table<_isc.UuidValue?> {
  FkChainSetNullSetNullChildTable({super.tableRelation})
    : super(tableName: 'fk_chain_set_null_set_null_child') {
    updateTable = FkChainSetNullSetNullChildUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    name = _isd.ColumnString(
      'name',
      this,
    );
    setNullMiddleId = _isd.ColumnUuid(
      'setNullMiddleId',
      this,
    );
  }

  late final FkChainSetNullSetNullChildUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString name;

  late final _isd.ColumnUuid setNullMiddleId;

  _izcicqvj.FkChainSetNullMiddleTable? _setNullMiddle;

  _izcicqvj.FkChainSetNullMiddleTable get setNullMiddle {
    if (_setNullMiddle != null) return _setNullMiddle!;
    _setNullMiddle = _isd.createRelationTable(
      relationFieldName: 'setNullMiddle',
      field: FkChainSetNullSetNullChild.t.setNullMiddleId,
      foreignField: _izcicqvj.FkChainSetNullMiddle.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _izcicqvj.FkChainSetNullMiddleTable(
            tableRelation: foreignTableRelation,
          ),
    );
    return _setNullMiddle!;
  }

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    name,
    setNullMiddleId,
  ];

  @override
  _isd.Table? getRelationTable(String relationField) {
    if (relationField == 'setNullMiddle') {
      return setNullMiddle;
    }
    return null;
  }
}

class FkChainSetNullSetNullChildInclude extends _isd.IncludeObject {
  FkChainSetNullSetNullChildInclude._({
    _izcicqvj.FkChainSetNullMiddleInclude? setNullMiddle,
  }) {
    _setNullMiddle = setNullMiddle;
  }

  _izcicqvj.FkChainSetNullMiddleInclude? _setNullMiddle;

  @override
  Map<String, _isd.Include?> get includes => {'setNullMiddle': _setNullMiddle};

  @override
  _isd.Table<_isc.UuidValue?> get table => FkChainSetNullSetNullChild.t;
}

class FkChainSetNullSetNullChildIncludeList extends _isd.IncludeList {
  FkChainSetNullSetNullChildIncludeList._({
    _isd.WhereExpressionBuilder<FkChainSetNullSetNullChildTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(FkChainSetNullSetNullChild.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => FkChainSetNullSetNullChild.t;
}

class FkChainSetNullSetNullChildRepository {
  const FkChainSetNullSetNullChildRepository._();

  final attachRow = const FkChainSetNullSetNullChildAttachRowRepository._();

  final detachRow = const FkChainSetNullSetNullChildDetachRowRepository._();

  /// Returns a list of [FkChainSetNullSetNullChild]s matching the given query parameters.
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
  Future<List<FkChainSetNullSetNullChild>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainSetNullSetNullChildTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainSetNullSetNullChildTable>? orderBy,
    _isd.OrderByListBuilder<FkChainSetNullSetNullChildTable>? orderByList,
    _isd.Transaction? transaction,
    FkChainSetNullSetNullChildInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<FkChainSetNullSetNullChild>(
      table: FkChainSetNullSetNullChild.t,
      where: where?.call(FkChainSetNullSetNullChild.t),
      orderBy: orderBy?.call(FkChainSetNullSetNullChild.t),
      orderByList: orderByList?.call(FkChainSetNullSetNullChild.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [FkChainSetNullSetNullChild]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `FkChainSetNullSetNullChild.t`.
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
  _ida.Stream<List<FkChainSetNullSetNullChild>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainSetNullSetNullChildTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainSetNullSetNullChildTable>? orderBy,
    _isd.OrderByListBuilder<FkChainSetNullSetNullChildTable>? orderByList,
    FkChainSetNullSetNullChildInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<FkChainSetNullSetNullChild>(
      table: FkChainSetNullSetNullChild.t,
      where: where?.call(FkChainSetNullSetNullChild.t),
      orderBy: orderBy?.call(FkChainSetNullSetNullChild.t),
      orderByList: orderByList?.call(FkChainSetNullSetNullChild.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [FkChainSetNullSetNullChild] matching the given query parameters.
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
  Future<FkChainSetNullSetNullChild?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainSetNullSetNullChildTable>? where,
    int? offset,
    _isd.OrderByBuilder<FkChainSetNullSetNullChildTable>? orderBy,
    _isd.OrderByListBuilder<FkChainSetNullSetNullChildTable>? orderByList,
    _isd.Transaction? transaction,
    FkChainSetNullSetNullChildInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<FkChainSetNullSetNullChild>(
      table: FkChainSetNullSetNullChild.t,
      where: where?.call(FkChainSetNullSetNullChild.t),
      orderBy: orderBy?.call(FkChainSetNullSetNullChild.t),
      orderByList: orderByList?.call(FkChainSetNullSetNullChild.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [FkChainSetNullSetNullChild] by its [id] or null if no such row exists.
  Future<FkChainSetNullSetNullChild?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    FkChainSetNullSetNullChildInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<FkChainSetNullSetNullChild>(
      id,
      table: FkChainSetNullSetNullChild.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [FkChainSetNullSetNullChild]s in the list and returns the inserted rows.
  ///
  /// The returned [FkChainSetNullSetNullChild]s will have their `id` fields set.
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
  Future<List<FkChainSetNullSetNullChild>> insert(
    _isd.DatabaseSession session,
    List<FkChainSetNullSetNullChild> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<FkChainSetNullSetNullChild>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [FkChainSetNullSetNullChild] and returns the inserted row.
  ///
  /// The returned [FkChainSetNullSetNullChild] will have its `id` field set.
  Future<FkChainSetNullSetNullChild> insertRow(
    _isd.DatabaseSession session,
    FkChainSetNullSetNullChild row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<FkChainSetNullSetNullChild>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [FkChainSetNullSetNullChild]s in the list and returns the resulting rows.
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
  /// The returned [FkChainSetNullSetNullChild]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainSetNullSetNullChild>> upsert(
    _isd.DatabaseSession session,
    List<FkChainSetNullSetNullChild> rows, {
    required _isd.ColumnSelections<FkChainSetNullSetNullChildTable>
    conflictColumns,
    _isd.ColumnSelections<FkChainSetNullSetNullChildTable>? updateColumns,
    _isd.WhereExpressionBuilder<FkChainSetNullSetNullChildTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<FkChainSetNullSetNullChild>(
      rows,
      conflictColumns: conflictColumns(FkChainSetNullSetNullChild.t),
      updateColumns: updateColumns?.call(FkChainSetNullSetNullChild.t),
      updateWhere: updateWhere?.call(FkChainSetNullSetNullChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [FkChainSetNullSetNullChild] and returns the resulting row.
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
  /// The returned [FkChainSetNullSetNullChild] will have its `id` field set.
  Future<FkChainSetNullSetNullChild?> upsertRow(
    _isd.DatabaseSession session,
    FkChainSetNullSetNullChild row, {
    required _isd.ColumnSelections<FkChainSetNullSetNullChildTable>
    conflictColumns,
    _isd.ColumnSelections<FkChainSetNullSetNullChildTable>? updateColumns,
    _isd.WhereExpressionBuilder<FkChainSetNullSetNullChildTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<FkChainSetNullSetNullChild>(
      row,
      conflictColumns: conflictColumns(FkChainSetNullSetNullChild.t),
      updateColumns: updateColumns?.call(FkChainSetNullSetNullChild.t),
      updateWhere: updateWhere?.call(FkChainSetNullSetNullChild.t),
      transaction: transaction,
    );
  }

  /// Updates all [FkChainSetNullSetNullChild]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainSetNullSetNullChild>> update(
    _isd.DatabaseSession session,
    List<FkChainSetNullSetNullChild> rows, {
    _isd.ColumnSelections<FkChainSetNullSetNullChildTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<FkChainSetNullSetNullChild>(
      rows,
      columns: columns?.call(FkChainSetNullSetNullChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [FkChainSetNullSetNullChild]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<FkChainSetNullSetNullChild> updateRow(
    _isd.DatabaseSession session,
    FkChainSetNullSetNullChild row, {
    _isd.ColumnSelections<FkChainSetNullSetNullChildTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<FkChainSetNullSetNullChild>(
      row,
      columns: columns?.call(FkChainSetNullSetNullChild.t),
      transaction: transaction,
    );
  }

  /// Updates a single [FkChainSetNullSetNullChild] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<FkChainSetNullSetNullChild?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<FkChainSetNullSetNullChildUpdateTable>
    columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<FkChainSetNullSetNullChild>(
      id,
      table: FkChainSetNullSetNullChild.t,
      columnValues: columnValues(FkChainSetNullSetNullChild.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [FkChainSetNullSetNullChild]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainSetNullSetNullChild>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<FkChainSetNullSetNullChildUpdateTable>
    columnValues,
    required _isd.WhereExpressionBuilder<FkChainSetNullSetNullChildTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<FkChainSetNullSetNullChildTable>? orderBy,
    _isd.OrderByListBuilder<FkChainSetNullSetNullChildTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<FkChainSetNullSetNullChild>(
      table: FkChainSetNullSetNullChild.t,
      columnValues: columnValues(FkChainSetNullSetNullChild.t.updateTable),
      where: where(FkChainSetNullSetNullChild.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FkChainSetNullSetNullChild.t),
      orderByList: orderByList?.call(FkChainSetNullSetNullChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [FkChainSetNullSetNullChild]s in the list and returns the deleted rows.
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
  Future<List<FkChainSetNullSetNullChild>> delete(
    _isd.DatabaseSession session,
    List<FkChainSetNullSetNullChild> rows, {
    _isd.OrderByBuilder<FkChainSetNullSetNullChildTable>? orderBy,
    _isd.OrderByListBuilder<FkChainSetNullSetNullChildTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<FkChainSetNullSetNullChild>(
      rows,
      orderBy: orderBy?.call(FkChainSetNullSetNullChild.t),
      orderByList: orderByList?.call(FkChainSetNullSetNullChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [FkChainSetNullSetNullChild].
  Future<FkChainSetNullSetNullChild> deleteRow(
    _isd.DatabaseSession session,
    FkChainSetNullSetNullChild row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<FkChainSetNullSetNullChild>(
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
  Future<List<FkChainSetNullSetNullChild>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<FkChainSetNullSetNullChildTable> where,
    _isd.OrderByBuilder<FkChainSetNullSetNullChildTable>? orderBy,
    _isd.OrderByListBuilder<FkChainSetNullSetNullChildTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<FkChainSetNullSetNullChild>(
      table: FkChainSetNullSetNullChild.t,
      where: where(FkChainSetNullSetNullChild.t),
      orderBy: orderBy?.call(FkChainSetNullSetNullChild.t),
      orderByList: orderByList?.call(FkChainSetNullSetNullChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<FkChainSetNullSetNullChildTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<FkChainSetNullSetNullChild>(
      table: FkChainSetNullSetNullChild.t,
      where: where?.call(FkChainSetNullSetNullChild.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [FkChainSetNullSetNullChild] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<FkChainSetNullSetNullChildTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<FkChainSetNullSetNullChild>(
      table: FkChainSetNullSetNullChild.t,
      where: where(FkChainSetNullSetNullChild.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class FkChainSetNullSetNullChildAttachRowRepository {
  const FkChainSetNullSetNullChildAttachRowRepository._();

  /// Creates a relation between the given [FkChainSetNullSetNullChild] and [FkChainSetNullMiddle]
  /// by setting the [FkChainSetNullSetNullChild]'s foreign key `setNullMiddleId` to refer to the [FkChainSetNullMiddle].
  Future<void> setNullMiddle(
    _isd.DatabaseSession session,
    FkChainSetNullSetNullChild fkChainSetNullSetNullChild,
    _izcicqvj.FkChainSetNullMiddle setNullMiddle, {
    _isd.Transaction? transaction,
  }) async {
    if (fkChainSetNullSetNullChild.id == null) {
      throw ArgumentError.notNull('fkChainSetNullSetNullChild.id');
    }
    if (setNullMiddle.id == null) {
      throw ArgumentError.notNull('setNullMiddle.id');
    }

    var $fkChainSetNullSetNullChild = fkChainSetNullSetNullChild.copyWith(
      setNullMiddleId: setNullMiddle.id,
    );
    await session.db.updateRow<FkChainSetNullSetNullChild>(
      $fkChainSetNullSetNullChild,
      columns: [FkChainSetNullSetNullChild.t.setNullMiddleId],
      transaction: transaction,
    );
  }
}

class FkChainSetNullSetNullChildDetachRowRepository {
  const FkChainSetNullSetNullChildDetachRowRepository._();

  /// Detaches the relation between this [FkChainSetNullSetNullChild] and the [FkChainSetNullMiddle] set in `setNullMiddle`
  /// by setting the [FkChainSetNullSetNullChild]'s foreign key `setNullMiddleId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> setNullMiddle(
    _isd.DatabaseSession session,
    FkChainSetNullSetNullChild fkChainSetNullSetNullChild, {
    _isd.Transaction? transaction,
  }) async {
    if (fkChainSetNullSetNullChild.id == null) {
      throw ArgumentError.notNull('fkChainSetNullSetNullChild.id');
    }

    var $fkChainSetNullSetNullChild = fkChainSetNullSetNullChild.copyWith(
      setNullMiddleId: null,
    );
    await session.db.updateRow<FkChainSetNullSetNullChild>(
      $fkChainSetNullSetNullChild,
      columns: [FkChainSetNullSetNullChild.t.setNullMiddleId],
      transaction: transaction,
    );
  }
}
