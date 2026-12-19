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
import 'package:serverpod/src/generated/protocol.dart' as _ic00rqxb;

import 'future_call_scheduling.dart' as _is8pd350;

/// A serialized future call with bindings to the database.
abstract class FutureCallEntry
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  FutureCallEntry._({
    this.id,
    required this.name,
    required this.time,
    this.serializedObject,
    required this.serverId,
    this.identifier,
    this.scheduling,
    this.serializedRetryPolicy,
    int? failedAttempts,
  }) : failedAttempts = failedAttempts ?? 0;

  factory FutureCallEntry({
    int? id,
    required String name,
    required DateTime time,
    String? serializedObject,
    required String serverId,
    String? identifier,
    _is8pd350.FutureCallScheduling? scheduling,
    String? serializedRetryPolicy,
    int? failedAttempts,
  }) = _FutureCallEntryImpl;

  factory FutureCallEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return FutureCallEntry(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      time: _is.DateTimeJsonExtension.fromJson(jsonSerialization['time']),
      serializedObject: jsonSerialization['serializedObject'] as String?,
      serverId: jsonSerialization['serverId'] as String,
      identifier: jsonSerialization['identifier'] as String?,
      scheduling: jsonSerialization['scheduling'] == null
          ? null
          : _ic00rqxb.Protocol().deserialize<_is8pd350.FutureCallScheduling>(
              jsonSerialization['scheduling'],
            ),
      serializedRetryPolicy:
          jsonSerialization['serializedRetryPolicy'] as String?,
      failedAttempts: jsonSerialization['failedAttempts'] as int?,
    );
  }

  static final t = FutureCallEntryTable();

  static const db = FutureCallEntryRepository._();

  @override
  int? id;

  /// Name of the future call. Used to find the correct method to call.
  String name;

  /// Time to execute the call.
  DateTime time;

  /// The serialized object, used as a parameter to the call.
  String? serializedObject;

  /// The id of the server where the call was created.
  String serverId;

  /// An optional identifier which can be used to cancel the call.
  String? identifier;

  /// Specifies how recurring calls should be scheduled.
  /// This field is null for one-off future calls.
  _is8pd350.FutureCallScheduling? scheduling;

  /// The retry policy and its current state, serialized with its class name.
  /// Null means the call is not retried.
  String? serializedRetryPolicy;

  /// Number of attempts of this entry that have already failed.
  int failedAttempts;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [FutureCallEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  FutureCallEntry copyWith({
    int? id,
    String? name,
    DateTime? time,
    String? serializedObject,
    String? serverId,
    String? identifier,
    _is8pd350.FutureCallScheduling? scheduling,
    String? serializedRetryPolicy,
    int? failedAttempts,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod.FutureCallEntry',
      if (id != null) 'id': id,
      'name': name,
      'time': time.toJson(),
      if (serializedObject != null) 'serializedObject': serializedObject,
      'serverId': serverId,
      if (identifier != null) 'identifier': identifier,
      if (scheduling != null) 'scheduling': scheduling?.toJson(),
      if (serializedRetryPolicy != null)
        'serializedRetryPolicy': serializedRetryPolicy,
      'failedAttempts': failedAttempts,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'serverpod.FutureCallEntry',
      if (id != null) 'id': id,
      'name': name,
      'time': time.toJson(),
      if (serializedObject != null) 'serializedObject': serializedObject,
      'serverId': serverId,
      if (identifier != null) 'identifier': identifier,
      if (scheduling != null) 'scheduling': scheduling?.toJsonForProtocol(),
      if (serializedRetryPolicy != null)
        'serializedRetryPolicy': serializedRetryPolicy,
      'failedAttempts': failedAttempts,
    };
  }

  static FutureCallEntryInclude include() {
    return FutureCallEntryInclude._();
  }

  static FutureCallEntryIncludeList includeList({
    _is.WhereExpressionBuilder<FutureCallEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FutureCallEntryTable>? orderBy,
    _is.OrderByListBuilder<FutureCallEntryTable>? orderByList,
    FutureCallEntryInclude? include,
  }) {
    return FutureCallEntryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FutureCallEntry.t),
      orderByList: orderByList?.call(FutureCallEntry.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FutureCallEntryImpl extends FutureCallEntry {
  _FutureCallEntryImpl({
    int? id,
    required String name,
    required DateTime time,
    String? serializedObject,
    required String serverId,
    String? identifier,
    _is8pd350.FutureCallScheduling? scheduling,
    String? serializedRetryPolicy,
    int? failedAttempts,
  }) : super._(
         id: id,
         name: name,
         time: time,
         serializedObject: serializedObject,
         serverId: serverId,
         identifier: identifier,
         scheduling: scheduling,
         serializedRetryPolicy: serializedRetryPolicy,
         failedAttempts: failedAttempts,
       );

  /// Returns a shallow copy of this [FutureCallEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  FutureCallEntry copyWith({
    Object? id = _Undefined,
    String? name,
    DateTime? time,
    Object? serializedObject = _Undefined,
    String? serverId,
    Object? identifier = _Undefined,
    Object? scheduling = _Undefined,
    Object? serializedRetryPolicy = _Undefined,
    int? failedAttempts,
  }) {
    return FutureCallEntry(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      time: time ?? this.time,
      serializedObject: serializedObject is String?
          ? serializedObject
          : this.serializedObject,
      serverId: serverId ?? this.serverId,
      identifier: identifier is String? ? identifier : this.identifier,
      scheduling: scheduling is _is8pd350.FutureCallScheduling?
          ? scheduling
          : this.scheduling?.copyWith(),
      serializedRetryPolicy: serializedRetryPolicy is String?
          ? serializedRetryPolicy
          : this.serializedRetryPolicy,
      failedAttempts: failedAttempts ?? this.failedAttempts,
    );
  }
}

class FutureCallEntryUpdateTable extends _is.UpdateTable<FutureCallEntryTable> {
  FutureCallEntryUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> time(DateTime value) => _is.ColumnValue(
    table.time,
    value,
  );

  _is.ColumnValue<String, String> serializedObject(String? value) =>
      _is.ColumnValue(
        table.serializedObject,
        value,
      );

  _is.ColumnValue<String, String> serverId(String value) => _is.ColumnValue(
    table.serverId,
    value,
  );

  _is.ColumnValue<String, String> identifier(String? value) => _is.ColumnValue(
    table.identifier,
    value,
  );

  _is.ColumnValue<
    _is8pd350.FutureCallScheduling,
    _is8pd350.FutureCallScheduling
  >
  scheduling(_is8pd350.FutureCallScheduling? value) => _is.ColumnValue(
    table.scheduling,
    value,
  );

  _is.ColumnValue<String, String> serializedRetryPolicy(String? value) =>
      _is.ColumnValue(
        table.serializedRetryPolicy,
        value,
      );

  _is.ColumnValue<int, int> failedAttempts(int value) => _is.ColumnValue(
    table.failedAttempts,
    value,
  );
}

class FutureCallEntryTable extends _is.Table<int?> {
  FutureCallEntryTable({super.tableRelation})
    : super(tableName: 'serverpod_future_call') {
    updateTable = FutureCallEntryUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
    );
    time = _is.ColumnDateTime(
      'time',
      this,
    );
    serializedObject = _is.ColumnString(
      'serializedObject',
      this,
    );
    serverId = _is.ColumnString(
      'serverId',
      this,
    );
    identifier = _is.ColumnString(
      'identifier',
      this,
    );
    scheduling = _is.ColumnSerializable<_is8pd350.FutureCallScheduling>(
      'scheduling',
      this,
    );
    serializedRetryPolicy = _is.ColumnString(
      'serializedRetryPolicy',
      this,
    );
    failedAttempts = _is.ColumnInt(
      'failedAttempts',
      this,
      hasDefault: true,
    );
  }

  late final FutureCallEntryUpdateTable updateTable;

  /// Name of the future call. Used to find the correct method to call.
  late final _is.ColumnString name;

  /// Time to execute the call.
  late final _is.ColumnDateTime time;

  /// The serialized object, used as a parameter to the call.
  late final _is.ColumnString serializedObject;

  /// The id of the server where the call was created.
  late final _is.ColumnString serverId;

  /// An optional identifier which can be used to cancel the call.
  late final _is.ColumnString identifier;

  /// Specifies how recurring calls should be scheduled.
  /// This field is null for one-off future calls.
  late final _is.ColumnSerializable<_is8pd350.FutureCallScheduling> scheduling;

  /// The retry policy and its current state, serialized with its class name.
  /// Null means the call is not retried.
  late final _is.ColumnString serializedRetryPolicy;

  /// Number of attempts of this entry that have already failed.
  late final _is.ColumnInt failedAttempts;

  @override
  List<_is.Column> get columns => [
    id,
    name,
    time,
    serializedObject,
    serverId,
    identifier,
    scheduling,
    serializedRetryPolicy,
    failedAttempts,
  ];
}

class FutureCallEntryInclude extends _is.IncludeObject {
  FutureCallEntryInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => FutureCallEntry.t;
}

class FutureCallEntryIncludeList extends _is.IncludeList {
  FutureCallEntryIncludeList._({
    _is.WhereExpressionBuilder<FutureCallEntryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(FutureCallEntry.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => FutureCallEntry.t;
}

class FutureCallEntryRepository {
  const FutureCallEntryRepository._();

  /// Returns a list of [FutureCallEntry]s matching the given query parameters.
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
  Future<List<FutureCallEntry>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FutureCallEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FutureCallEntryTable>? orderBy,
    _is.OrderByListBuilder<FutureCallEntryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<FutureCallEntry>(
      table: FutureCallEntry.t,
      where: where?.call(FutureCallEntry.t),
      orderBy: orderBy?.call(FutureCallEntry.t),
      orderByList: orderByList?.call(FutureCallEntry.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [FutureCallEntry]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `FutureCallEntry.t`.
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
  _ida.Stream<List<FutureCallEntry>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FutureCallEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FutureCallEntryTable>? orderBy,
    _is.OrderByListBuilder<FutureCallEntryTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<FutureCallEntry>(
      table: FutureCallEntry.t,
      where: where?.call(FutureCallEntry.t),
      orderBy: orderBy?.call(FutureCallEntry.t),
      orderByList: orderByList?.call(FutureCallEntry.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [FutureCallEntry] matching the given query parameters.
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
  Future<FutureCallEntry?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FutureCallEntryTable>? where,
    int? offset,
    _is.OrderByBuilder<FutureCallEntryTable>? orderBy,
    _is.OrderByListBuilder<FutureCallEntryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<FutureCallEntry>(
      table: FutureCallEntry.t,
      where: where?.call(FutureCallEntry.t),
      orderBy: orderBy?.call(FutureCallEntry.t),
      orderByList: orderByList?.call(FutureCallEntry.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [FutureCallEntry] by its [id] or null if no such row exists.
  Future<FutureCallEntry?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<FutureCallEntry>(
      id,
      table: FutureCallEntry.t,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [FutureCallEntry]s in the list and returns the inserted rows.
  ///
  /// The returned [FutureCallEntry]s will have their `id` fields set.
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
  Future<List<FutureCallEntry>> insert(
    _is.DatabaseSession session,
    List<FutureCallEntry> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<FutureCallEntry>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [FutureCallEntry] and returns the inserted row.
  ///
  /// The returned [FutureCallEntry] will have its `id` field set.
  Future<FutureCallEntry> insertRow(
    _is.DatabaseSession session,
    FutureCallEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<FutureCallEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [FutureCallEntry]s in the list and returns the resulting rows.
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
  /// The returned [FutureCallEntry]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FutureCallEntry>> upsert(
    _is.DatabaseSession session,
    List<FutureCallEntry> rows, {
    required _is.ColumnSelections<FutureCallEntryTable> conflictColumns,
    _is.ColumnSelections<FutureCallEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<FutureCallEntryTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<FutureCallEntry>(
      rows,
      conflictColumns: conflictColumns(FutureCallEntry.t),
      updateColumns: updateColumns?.call(FutureCallEntry.t),
      updateWhere: updateWhere?.call(FutureCallEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [FutureCallEntry] and returns the resulting row.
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
  /// The returned [FutureCallEntry] will have its `id` field set.
  Future<FutureCallEntry?> upsertRow(
    _is.DatabaseSession session,
    FutureCallEntry row, {
    required _is.ColumnSelections<FutureCallEntryTable> conflictColumns,
    _is.ColumnSelections<FutureCallEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<FutureCallEntryTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<FutureCallEntry>(
      row,
      conflictColumns: conflictColumns(FutureCallEntry.t),
      updateColumns: updateColumns?.call(FutureCallEntry.t),
      updateWhere: updateWhere?.call(FutureCallEntry.t),
      transaction: transaction,
    );
  }

  /// Updates all [FutureCallEntry]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FutureCallEntry>> update(
    _is.DatabaseSession session,
    List<FutureCallEntry> rows, {
    _is.ColumnSelections<FutureCallEntryTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<FutureCallEntry>(
      rows,
      columns: columns?.call(FutureCallEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [FutureCallEntry]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<FutureCallEntry> updateRow(
    _is.DatabaseSession session,
    FutureCallEntry row, {
    _is.ColumnSelections<FutureCallEntryTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<FutureCallEntry>(
      row,
      columns: columns?.call(FutureCallEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [FutureCallEntry] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<FutureCallEntry?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<FutureCallEntryUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<FutureCallEntry>(
      id,
      table: FutureCallEntry.t,
      columnValues: columnValues(FutureCallEntry.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [FutureCallEntry]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FutureCallEntry>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<FutureCallEntryUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<FutureCallEntryTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FutureCallEntryTable>? orderBy,
    _is.OrderByListBuilder<FutureCallEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<FutureCallEntry>(
      table: FutureCallEntry.t,
      columnValues: columnValues(FutureCallEntry.t.updateTable),
      where: where(FutureCallEntry.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FutureCallEntry.t),
      orderByList: orderByList?.call(FutureCallEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [FutureCallEntry]s in the list and returns the deleted rows.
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
  Future<List<FutureCallEntry>> delete(
    _is.DatabaseSession session,
    List<FutureCallEntry> rows, {
    _is.OrderByBuilder<FutureCallEntryTable>? orderBy,
    _is.OrderByListBuilder<FutureCallEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<FutureCallEntry>(
      rows,
      orderBy: orderBy?.call(FutureCallEntry.t),
      orderByList: orderByList?.call(FutureCallEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [FutureCallEntry].
  Future<FutureCallEntry> deleteRow(
    _is.DatabaseSession session,
    FutureCallEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<FutureCallEntry>(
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
  Future<List<FutureCallEntry>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FutureCallEntryTable> where,
    _is.OrderByBuilder<FutureCallEntryTable>? orderBy,
    _is.OrderByListBuilder<FutureCallEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<FutureCallEntry>(
      table: FutureCallEntry.t,
      where: where(FutureCallEntry.t),
      orderBy: orderBy?.call(FutureCallEntry.t),
      orderByList: orderByList?.call(FutureCallEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FutureCallEntryTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<FutureCallEntry>(
      table: FutureCallEntry.t,
      where: where?.call(FutureCallEntry.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [FutureCallEntry] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FutureCallEntryTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<FutureCallEntry>(
      table: FutureCallEntry.t,
      where: where(FutureCallEntry.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
