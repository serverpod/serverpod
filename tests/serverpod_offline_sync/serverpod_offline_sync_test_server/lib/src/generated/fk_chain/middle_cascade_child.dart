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

import '../fk_chain/restrict_blocker.dart' as _iavpmkia;

abstract class FkChainMiddleCascadeChild
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  FkChainMiddleCascadeChild._({
    this.id,
    this.spaceId,
    required this.name,
    this.restrictBlockerId,
    this.restrictBlocker,
  });

  factory FkChainMiddleCascadeChild({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    _is.UuidValue? restrictBlockerId,
    _iavpmkia.FkChainRestrictBlocker? restrictBlocker,
  }) = _FkChainMiddleCascadeChildImpl;

  factory FkChainMiddleCascadeChild.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return FkChainMiddleCascadeChild(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      restrictBlockerId: jsonSerialization['restrictBlockerId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['restrictBlockerId'],
            ),
      restrictBlocker: jsonSerialization['restrictBlocker'] == null
          ? null
          : _ixxccm81.Protocol().deserialize<_iavpmkia.FkChainRestrictBlocker>(
              jsonSerialization['restrictBlocker'],
            ),
    );
  }

  static final t = FkChainMiddleCascadeChildTable();

  static const db = FkChainMiddleCascadeChildRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  _is.UuidValue? restrictBlockerId;

  _iavpmkia.FkChainRestrictBlocker? restrictBlocker;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [FkChainMiddleCascadeChild]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  FkChainMiddleCascadeChild copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    _is.UuidValue? restrictBlockerId = const _is.$UndefinedUuidValue(),
    _iavpmkia.FkChainRestrictBlocker? restrictBlocker =
        const _UndefinedFkChainMiddleCascadeChild$restrictBlocker(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FkChainMiddleCascadeChild',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (restrictBlockerId != null)
        'restrictBlockerId': restrictBlockerId?.toJson(),
      if (restrictBlocker != null) 'restrictBlocker': restrictBlocker?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FkChainMiddleCascadeChild',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (restrictBlockerId != null)
        'restrictBlockerId': restrictBlockerId?.toJson(),
      if (restrictBlocker != null)
        'restrictBlocker': restrictBlocker?.toJsonForProtocol(),
    };
  }

  static FkChainMiddleCascadeChildInclude include({
    _iavpmkia.FkChainRestrictBlockerInclude? restrictBlocker,
  }) {
    return FkChainMiddleCascadeChildInclude._(restrictBlocker: restrictBlocker);
  }

  static FkChainMiddleCascadeChildIncludeList includeList({
    _is.WhereExpressionBuilder<FkChainMiddleCascadeChildTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FkChainMiddleCascadeChildTable>? orderBy,
    _is.OrderByListBuilder<FkChainMiddleCascadeChildTable>? orderByList,
    FkChainMiddleCascadeChildInclude? include,
  }) {
    return FkChainMiddleCascadeChildIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FkChainMiddleCascadeChild.t),
      orderByList: orderByList?.call(FkChainMiddleCascadeChild.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedFkChainMiddleCascadeChild$restrictBlocker
    extends _is.UndefinedSentinel
    implements _iavpmkia.FkChainRestrictBlocker {
  const _UndefinedFkChainMiddleCascadeChild$restrictBlocker();
}

class _FkChainMiddleCascadeChildImpl extends FkChainMiddleCascadeChild {
  _FkChainMiddleCascadeChildImpl({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    _is.UuidValue? restrictBlockerId,
    _iavpmkia.FkChainRestrictBlocker? restrictBlocker,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         restrictBlockerId: restrictBlockerId,
         restrictBlocker: restrictBlocker,
       );

  /// Returns a shallow copy of this [FkChainMiddleCascadeChild]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  FkChainMiddleCascadeChild copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    _is.UuidValue? restrictBlockerId = const _is.$UndefinedUuidValue(),
    _iavpmkia.FkChainRestrictBlocker? restrictBlocker =
        const _UndefinedFkChainMiddleCascadeChild$restrictBlocker(),
  }) {
    return FkChainMiddleCascadeChild(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      restrictBlockerId: restrictBlockerId is _is.UndefinedSentinel
          ? this.restrictBlockerId
          : restrictBlockerId,
      restrictBlocker: restrictBlocker is _is.UndefinedSentinel
          ? this.restrictBlocker?.copyWith()
          : restrictBlocker,
    );
  }
}

class FkChainMiddleCascadeChildUpdateTable
    extends _is.UpdateTable<FkChainMiddleCascadeChildTable> {
  FkChainMiddleCascadeChildUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> restrictBlockerId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.restrictBlockerId,
    value,
  );
}

class FkChainMiddleCascadeChildTable extends _is.Table<_is.UuidValue?> {
  FkChainMiddleCascadeChildTable({super.tableRelation})
    : super(tableName: 'fk_chain_middle_cascade_child') {
    updateTable = FkChainMiddleCascadeChildUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    restrictBlockerId = _is.ColumnUuid(
      'restrictBlockerId',
      this,
    );
  }

  late final FkChainMiddleCascadeChildUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  late final _is.ColumnString name;

  late final _is.ColumnUuid restrictBlockerId;

  _iavpmkia.FkChainRestrictBlockerTable? _restrictBlocker;

  _iavpmkia.FkChainRestrictBlockerTable get restrictBlocker {
    if (_restrictBlocker != null) return _restrictBlocker!;
    _restrictBlocker = _is.createRelationTable(
      relationFieldName: 'restrictBlocker',
      field: FkChainMiddleCascadeChild.t.restrictBlockerId,
      foreignField: _iavpmkia.FkChainRestrictBlocker.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iavpmkia.FkChainRestrictBlockerTable(
            tableRelation: foreignTableRelation,
          ),
    );
    return _restrictBlocker!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    name,
    restrictBlockerId,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'restrictBlocker') {
      return restrictBlocker;
    }
    return null;
  }
}

class FkChainMiddleCascadeChildInclude extends _is.IncludeObject {
  FkChainMiddleCascadeChildInclude._({
    _iavpmkia.FkChainRestrictBlockerInclude? restrictBlocker,
  }) {
    _restrictBlocker = restrictBlocker;
  }

  _iavpmkia.FkChainRestrictBlockerInclude? _restrictBlocker;

  @override
  Map<String, _is.Include?> get includes => {
    'restrictBlocker': _restrictBlocker,
  };

  @override
  _is.Table<_is.UuidValue?> get table => FkChainMiddleCascadeChild.t;
}

class FkChainMiddleCascadeChildIncludeList extends _is.IncludeList {
  FkChainMiddleCascadeChildIncludeList._({
    _is.WhereExpressionBuilder<FkChainMiddleCascadeChildTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(FkChainMiddleCascadeChild.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => FkChainMiddleCascadeChild.t;
}

class FkChainMiddleCascadeChildRepository {
  const FkChainMiddleCascadeChildRepository._();

  final attachRow = const FkChainMiddleCascadeChildAttachRowRepository._();

  final detachRow = const FkChainMiddleCascadeChildDetachRowRepository._();

  /// Returns a list of [FkChainMiddleCascadeChild]s matching the given query parameters.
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
  Future<List<FkChainMiddleCascadeChild>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FkChainMiddleCascadeChildTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FkChainMiddleCascadeChildTable>? orderBy,
    _is.OrderByListBuilder<FkChainMiddleCascadeChildTable>? orderByList,
    _is.Transaction? transaction,
    FkChainMiddleCascadeChildInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<FkChainMiddleCascadeChild>(
      table: FkChainMiddleCascadeChild.t,
      where: where?.call(FkChainMiddleCascadeChild.t),
      orderBy: orderBy?.call(FkChainMiddleCascadeChild.t),
      orderByList: orderByList?.call(FkChainMiddleCascadeChild.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [FkChainMiddleCascadeChild]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `FkChainMiddleCascadeChild.t`.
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
  _ida.Stream<List<FkChainMiddleCascadeChild>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FkChainMiddleCascadeChildTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FkChainMiddleCascadeChildTable>? orderBy,
    _is.OrderByListBuilder<FkChainMiddleCascadeChildTable>? orderByList,
    FkChainMiddleCascadeChildInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<FkChainMiddleCascadeChild>(
      table: FkChainMiddleCascadeChild.t,
      where: where?.call(FkChainMiddleCascadeChild.t),
      orderBy: orderBy?.call(FkChainMiddleCascadeChild.t),
      orderByList: orderByList?.call(FkChainMiddleCascadeChild.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [FkChainMiddleCascadeChild] matching the given query parameters.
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
  Future<FkChainMiddleCascadeChild?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FkChainMiddleCascadeChildTable>? where,
    int? offset,
    _is.OrderByBuilder<FkChainMiddleCascadeChildTable>? orderBy,
    _is.OrderByListBuilder<FkChainMiddleCascadeChildTable>? orderByList,
    _is.Transaction? transaction,
    FkChainMiddleCascadeChildInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<FkChainMiddleCascadeChild>(
      table: FkChainMiddleCascadeChild.t,
      where: where?.call(FkChainMiddleCascadeChild.t),
      orderBy: orderBy?.call(FkChainMiddleCascadeChild.t),
      orderByList: orderByList?.call(FkChainMiddleCascadeChild.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [FkChainMiddleCascadeChild] by its [id] or null if no such row exists.
  Future<FkChainMiddleCascadeChild?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    FkChainMiddleCascadeChildInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<FkChainMiddleCascadeChild>(
      id,
      table: FkChainMiddleCascadeChild.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [FkChainMiddleCascadeChild]s in the list and returns the inserted rows.
  ///
  /// The returned [FkChainMiddleCascadeChild]s will have their `id` fields set.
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
  Future<List<FkChainMiddleCascadeChild>> insert(
    _is.DatabaseSession session,
    List<FkChainMiddleCascadeChild> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<FkChainMiddleCascadeChild>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [FkChainMiddleCascadeChild] and returns the inserted row.
  ///
  /// The returned [FkChainMiddleCascadeChild] will have its `id` field set.
  Future<FkChainMiddleCascadeChild> insertRow(
    _is.DatabaseSession session,
    FkChainMiddleCascadeChild row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<FkChainMiddleCascadeChild>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [FkChainMiddleCascadeChild]s in the list and returns the resulting rows.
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
  /// The returned [FkChainMiddleCascadeChild]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainMiddleCascadeChild>> upsert(
    _is.DatabaseSession session,
    List<FkChainMiddleCascadeChild> rows, {
    required _is.ColumnSelections<FkChainMiddleCascadeChildTable>
    conflictColumns,
    _is.ColumnSelections<FkChainMiddleCascadeChildTable>? updateColumns,
    _is.WhereExpressionBuilder<FkChainMiddleCascadeChildTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<FkChainMiddleCascadeChild>(
      rows,
      conflictColumns: conflictColumns(FkChainMiddleCascadeChild.t),
      updateColumns: updateColumns?.call(FkChainMiddleCascadeChild.t),
      updateWhere: updateWhere?.call(FkChainMiddleCascadeChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [FkChainMiddleCascadeChild] and returns the resulting row.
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
  /// The returned [FkChainMiddleCascadeChild] will have its `id` field set.
  Future<FkChainMiddleCascadeChild?> upsertRow(
    _is.DatabaseSession session,
    FkChainMiddleCascadeChild row, {
    required _is.ColumnSelections<FkChainMiddleCascadeChildTable>
    conflictColumns,
    _is.ColumnSelections<FkChainMiddleCascadeChildTable>? updateColumns,
    _is.WhereExpressionBuilder<FkChainMiddleCascadeChildTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<FkChainMiddleCascadeChild>(
      row,
      conflictColumns: conflictColumns(FkChainMiddleCascadeChild.t),
      updateColumns: updateColumns?.call(FkChainMiddleCascadeChild.t),
      updateWhere: updateWhere?.call(FkChainMiddleCascadeChild.t),
      transaction: transaction,
    );
  }

  /// Updates all [FkChainMiddleCascadeChild]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainMiddleCascadeChild>> update(
    _is.DatabaseSession session,
    List<FkChainMiddleCascadeChild> rows, {
    _is.ColumnSelections<FkChainMiddleCascadeChildTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<FkChainMiddleCascadeChild>(
      rows,
      columns: columns?.call(FkChainMiddleCascadeChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [FkChainMiddleCascadeChild]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<FkChainMiddleCascadeChild> updateRow(
    _is.DatabaseSession session,
    FkChainMiddleCascadeChild row, {
    _is.ColumnSelections<FkChainMiddleCascadeChildTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<FkChainMiddleCascadeChild>(
      row,
      columns: columns?.call(FkChainMiddleCascadeChild.t),
      transaction: transaction,
    );
  }

  /// Updates a single [FkChainMiddleCascadeChild] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<FkChainMiddleCascadeChild?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<FkChainMiddleCascadeChildUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<FkChainMiddleCascadeChild>(
      id,
      table: FkChainMiddleCascadeChild.t,
      columnValues: columnValues(FkChainMiddleCascadeChild.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [FkChainMiddleCascadeChild]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FkChainMiddleCascadeChild>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<FkChainMiddleCascadeChildUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<FkChainMiddleCascadeChildTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FkChainMiddleCascadeChildTable>? orderBy,
    _is.OrderByListBuilder<FkChainMiddleCascadeChildTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<FkChainMiddleCascadeChild>(
      table: FkChainMiddleCascadeChild.t,
      columnValues: columnValues(FkChainMiddleCascadeChild.t.updateTable),
      where: where(FkChainMiddleCascadeChild.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FkChainMiddleCascadeChild.t),
      orderByList: orderByList?.call(FkChainMiddleCascadeChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [FkChainMiddleCascadeChild]s in the list and returns the deleted rows.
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
  Future<List<FkChainMiddleCascadeChild>> delete(
    _is.DatabaseSession session,
    List<FkChainMiddleCascadeChild> rows, {
    _is.OrderByBuilder<FkChainMiddleCascadeChildTable>? orderBy,
    _is.OrderByListBuilder<FkChainMiddleCascadeChildTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<FkChainMiddleCascadeChild>(
      rows,
      orderBy: orderBy?.call(FkChainMiddleCascadeChild.t),
      orderByList: orderByList?.call(FkChainMiddleCascadeChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [FkChainMiddleCascadeChild].
  Future<FkChainMiddleCascadeChild> deleteRow(
    _is.DatabaseSession session,
    FkChainMiddleCascadeChild row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<FkChainMiddleCascadeChild>(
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
  Future<List<FkChainMiddleCascadeChild>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FkChainMiddleCascadeChildTable> where,
    _is.OrderByBuilder<FkChainMiddleCascadeChildTable>? orderBy,
    _is.OrderByListBuilder<FkChainMiddleCascadeChildTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<FkChainMiddleCascadeChild>(
      table: FkChainMiddleCascadeChild.t,
      where: where(FkChainMiddleCascadeChild.t),
      orderBy: orderBy?.call(FkChainMiddleCascadeChild.t),
      orderByList: orderByList?.call(FkChainMiddleCascadeChild.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FkChainMiddleCascadeChildTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<FkChainMiddleCascadeChild>(
      table: FkChainMiddleCascadeChild.t,
      where: where?.call(FkChainMiddleCascadeChild.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [FkChainMiddleCascadeChild] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FkChainMiddleCascadeChildTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<FkChainMiddleCascadeChild>(
      table: FkChainMiddleCascadeChild.t,
      where: where(FkChainMiddleCascadeChild.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class FkChainMiddleCascadeChildAttachRowRepository {
  const FkChainMiddleCascadeChildAttachRowRepository._();

  /// Creates a relation between the given [FkChainMiddleCascadeChild] and [FkChainRestrictBlocker]
  /// by setting the [FkChainMiddleCascadeChild]'s foreign key `restrictBlockerId` to refer to the [FkChainRestrictBlocker].
  Future<void> restrictBlocker(
    _is.DatabaseSession session,
    FkChainMiddleCascadeChild fkChainMiddleCascadeChild,
    _iavpmkia.FkChainRestrictBlocker restrictBlocker, {
    _is.Transaction? transaction,
  }) async {
    if (fkChainMiddleCascadeChild.id == null) {
      throw ArgumentError.notNull('fkChainMiddleCascadeChild.id');
    }
    if (restrictBlocker.id == null) {
      throw ArgumentError.notNull('restrictBlocker.id');
    }

    var $fkChainMiddleCascadeChild = fkChainMiddleCascadeChild.copyWith(
      restrictBlockerId: restrictBlocker.id,
    );
    await session.db.updateRow<FkChainMiddleCascadeChild>(
      $fkChainMiddleCascadeChild,
      columns: [FkChainMiddleCascadeChild.t.restrictBlockerId],
      transaction: transaction,
    );
  }
}

class FkChainMiddleCascadeChildDetachRowRepository {
  const FkChainMiddleCascadeChildDetachRowRepository._();

  /// Detaches the relation between this [FkChainMiddleCascadeChild] and the [FkChainRestrictBlocker] set in `restrictBlocker`
  /// by setting the [FkChainMiddleCascadeChild]'s foreign key `restrictBlockerId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> restrictBlocker(
    _is.DatabaseSession session,
    FkChainMiddleCascadeChild fkChainMiddleCascadeChild, {
    _is.Transaction? transaction,
  }) async {
    if (fkChainMiddleCascadeChild.id == null) {
      throw ArgumentError.notNull('fkChainMiddleCascadeChild.id');
    }

    var $fkChainMiddleCascadeChild = fkChainMiddleCascadeChild.copyWith(
      restrictBlockerId: null,
    );
    await session.db.updateRow<FkChainMiddleCascadeChild>(
      $fkChainMiddleCascadeChild,
      columns: [FkChainMiddleCascadeChild.t.restrictBlockerId],
      transaction: transaction,
    );
  }
}
