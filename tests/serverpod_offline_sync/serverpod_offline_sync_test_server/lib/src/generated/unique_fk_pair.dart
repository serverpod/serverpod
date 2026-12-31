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

abstract class UniqueFkPair
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  UniqueFkPair._({
    this.id,
    this.spaceId,
    required this.name,
    this.leftId,
    this.left,
    this.rightId,
    this.right,
  });

  factory UniqueFkPair({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    _is.UuidValue? leftId,
    _iensfz4m.Person? left,
    _is.UuidValue? rightId,
    _iensfz4m.Person? right,
  }) = _UniqueFkPairImpl;

  factory UniqueFkPair.fromJson(Map<String, dynamic> jsonSerialization) {
    return UniqueFkPair(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      leftId: jsonSerialization['leftId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['leftId']),
      left: jsonSerialization['left'] == null
          ? null
          : _ixxccm81.Protocol().deserialize<_iensfz4m.Person>(
              jsonSerialization['left'],
            ),
      rightId: jsonSerialization['rightId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['rightId']),
      right: jsonSerialization['right'] == null
          ? null
          : _ixxccm81.Protocol().deserialize<_iensfz4m.Person>(
              jsonSerialization['right'],
            ),
    );
  }

  static final t = UniqueFkPairTable();

  static const db = UniqueFkPairRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  _is.UuidValue? leftId;

  _iensfz4m.Person? left;

  _is.UuidValue? rightId;

  _iensfz4m.Person? right;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [UniqueFkPair]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  UniqueFkPair copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    _is.UuidValue? leftId = const _is.$UndefinedUuidValue(),
    _iensfz4m.Person? left = const _UndefinedUniqueFkPair$left(),
    _is.UuidValue? rightId = const _is.$UndefinedUuidValue(),
    _iensfz4m.Person? right = const _UndefinedUniqueFkPair$left(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UniqueFkPair',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (leftId != null) 'leftId': leftId?.toJson(),
      if (left != null) 'left': left?.toJson(),
      if (rightId != null) 'rightId': rightId?.toJson(),
      if (right != null) 'right': right?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UniqueFkPair',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (leftId != null) 'leftId': leftId?.toJson(),
      if (left != null) 'left': left?.toJsonForProtocol(),
      if (rightId != null) 'rightId': rightId?.toJson(),
      if (right != null) 'right': right?.toJsonForProtocol(),
    };
  }

  static UniqueFkPairInclude include({
    _iensfz4m.PersonInclude? left,
    _iensfz4m.PersonInclude? right,
  }) {
    return UniqueFkPairInclude._(
      left: left,
      right: right,
    );
  }

  static UniqueFkPairIncludeList includeList({
    _is.WhereExpressionBuilder<UniqueFkPairTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UniqueFkPairTable>? orderBy,
    _is.OrderByListBuilder<UniqueFkPairTable>? orderByList,
    UniqueFkPairInclude? include,
  }) {
    return UniqueFkPairIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UniqueFkPair.t),
      orderByList: orderByList?.call(UniqueFkPair.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedUniqueFkPair$left extends _is.UndefinedSentinel
    implements _iensfz4m.Person {
  const _UndefinedUniqueFkPair$left();
}

class _UniqueFkPairImpl extends UniqueFkPair {
  _UniqueFkPairImpl({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    _is.UuidValue? leftId,
    _iensfz4m.Person? left,
    _is.UuidValue? rightId,
    _iensfz4m.Person? right,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         leftId: leftId,
         left: left,
         rightId: rightId,
         right: right,
       );

  /// Returns a shallow copy of this [UniqueFkPair]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  UniqueFkPair copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    _is.UuidValue? leftId = const _is.$UndefinedUuidValue(),
    _iensfz4m.Person? left = const _UndefinedUniqueFkPair$left(),
    _is.UuidValue? rightId = const _is.$UndefinedUuidValue(),
    _iensfz4m.Person? right = const _UndefinedUniqueFkPair$left(),
  }) {
    return UniqueFkPair(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      leftId: leftId is _is.UndefinedSentinel ? this.leftId : leftId,
      left: left is _is.UndefinedSentinel ? this.left?.copyWith() : left,
      rightId: rightId is _is.UndefinedSentinel ? this.rightId : rightId,
      right: right is _is.UndefinedSentinel ? this.right?.copyWith() : right,
    );
  }
}

class UniqueFkPairUpdateTable extends _is.UpdateTable<UniqueFkPairTable> {
  UniqueFkPairUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> leftId(_is.UuidValue? value) =>
      _is.ColumnValue(
        table.leftId,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> rightId(_is.UuidValue? value) =>
      _is.ColumnValue(
        table.rightId,
        value,
      );
}

class UniqueFkPairTable extends _is.Table<_is.UuidValue?> {
  UniqueFkPairTable({super.tableRelation})
    : super(tableName: 'unique_fk_pair') {
    updateTable = UniqueFkPairUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    leftId = _is.ColumnUuid(
      'leftId',
      this,
    );
    rightId = _is.ColumnUuid(
      'rightId',
      this,
    );
  }

  late final UniqueFkPairUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  late final _is.ColumnString name;

  late final _is.ColumnUuid leftId;

  _iensfz4m.PersonTable? _left;

  late final _is.ColumnUuid rightId;

  _iensfz4m.PersonTable? _right;

  _iensfz4m.PersonTable get left {
    if (_left != null) return _left!;
    _left = _is.createRelationTable(
      relationFieldName: 'left',
      field: UniqueFkPair.t.leftId,
      foreignField: _iensfz4m.Person.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iensfz4m.PersonTable(tableRelation: foreignTableRelation),
    );
    return _left!;
  }

  _iensfz4m.PersonTable get right {
    if (_right != null) return _right!;
    _right = _is.createRelationTable(
      relationFieldName: 'right',
      field: UniqueFkPair.t.rightId,
      foreignField: _iensfz4m.Person.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iensfz4m.PersonTable(tableRelation: foreignTableRelation),
    );
    return _right!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    name,
    leftId,
    rightId,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'left') {
      return left;
    }
    if (relationField == 'right') {
      return right;
    }
    return null;
  }
}

class UniqueFkPairInclude extends _is.IncludeObject {
  UniqueFkPairInclude._({
    _iensfz4m.PersonInclude? left,
    _iensfz4m.PersonInclude? right,
  }) {
    _left = left;
    _right = right;
  }

  _iensfz4m.PersonInclude? _left;

  _iensfz4m.PersonInclude? _right;

  @override
  Map<String, _is.Include?> get includes => {
    'left': _left,
    'right': _right,
  };

  @override
  _is.Table<_is.UuidValue?> get table => UniqueFkPair.t;
}

class UniqueFkPairIncludeList extends _is.IncludeList {
  UniqueFkPairIncludeList._({
    _is.WhereExpressionBuilder<UniqueFkPairTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(UniqueFkPair.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => UniqueFkPair.t;
}

class UniqueFkPairRepository {
  const UniqueFkPairRepository._();

  final attachRow = const UniqueFkPairAttachRowRepository._();

  final detachRow = const UniqueFkPairDetachRowRepository._();

  /// Returns a list of [UniqueFkPair]s matching the given query parameters.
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
  Future<List<UniqueFkPair>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UniqueFkPairTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UniqueFkPairTable>? orderBy,
    _is.OrderByListBuilder<UniqueFkPairTable>? orderByList,
    _is.Transaction? transaction,
    UniqueFkPairInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<UniqueFkPair>(
      table: UniqueFkPair.t,
      where: where?.call(UniqueFkPair.t),
      orderBy: orderBy?.call(UniqueFkPair.t),
      orderByList: orderByList?.call(UniqueFkPair.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [UniqueFkPair]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `UniqueFkPair.t`.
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
  _ida.Stream<List<UniqueFkPair>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UniqueFkPairTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UniqueFkPairTable>? orderBy,
    _is.OrderByListBuilder<UniqueFkPairTable>? orderByList,
    UniqueFkPairInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<UniqueFkPair>(
      table: UniqueFkPair.t,
      where: where?.call(UniqueFkPair.t),
      orderBy: orderBy?.call(UniqueFkPair.t),
      orderByList: orderByList?.call(UniqueFkPair.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [UniqueFkPair] matching the given query parameters.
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
  Future<UniqueFkPair?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UniqueFkPairTable>? where,
    int? offset,
    _is.OrderByBuilder<UniqueFkPairTable>? orderBy,
    _is.OrderByListBuilder<UniqueFkPairTable>? orderByList,
    _is.Transaction? transaction,
    UniqueFkPairInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<UniqueFkPair>(
      table: UniqueFkPair.t,
      where: where?.call(UniqueFkPair.t),
      orderBy: orderBy?.call(UniqueFkPair.t),
      orderByList: orderByList?.call(UniqueFkPair.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [UniqueFkPair] by its [id] or null if no such row exists.
  Future<UniqueFkPair?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    UniqueFkPairInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<UniqueFkPair>(
      id,
      table: UniqueFkPair.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [UniqueFkPair]s in the list and returns the inserted rows.
  ///
  /// The returned [UniqueFkPair]s will have their `id` fields set.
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
  Future<List<UniqueFkPair>> insert(
    _is.DatabaseSession session,
    List<UniqueFkPair> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<UniqueFkPair>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [UniqueFkPair] and returns the inserted row.
  ///
  /// The returned [UniqueFkPair] will have its `id` field set.
  Future<UniqueFkPair> insertRow(
    _is.DatabaseSession session,
    UniqueFkPair row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<UniqueFkPair>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [UniqueFkPair]s in the list and returns the resulting rows.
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
  /// The returned [UniqueFkPair]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UniqueFkPair>> upsert(
    _is.DatabaseSession session,
    List<UniqueFkPair> rows, {
    required _is.ColumnSelections<UniqueFkPairTable> conflictColumns,
    _is.ColumnSelections<UniqueFkPairTable>? updateColumns,
    _is.WhereExpressionBuilder<UniqueFkPairTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<UniqueFkPair>(
      rows,
      conflictColumns: conflictColumns(UniqueFkPair.t),
      updateColumns: updateColumns?.call(UniqueFkPair.t),
      updateWhere: updateWhere?.call(UniqueFkPair.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [UniqueFkPair] and returns the resulting row.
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
  /// The returned [UniqueFkPair] will have its `id` field set.
  Future<UniqueFkPair?> upsertRow(
    _is.DatabaseSession session,
    UniqueFkPair row, {
    required _is.ColumnSelections<UniqueFkPairTable> conflictColumns,
    _is.ColumnSelections<UniqueFkPairTable>? updateColumns,
    _is.WhereExpressionBuilder<UniqueFkPairTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<UniqueFkPair>(
      row,
      conflictColumns: conflictColumns(UniqueFkPair.t),
      updateColumns: updateColumns?.call(UniqueFkPair.t),
      updateWhere: updateWhere?.call(UniqueFkPair.t),
      transaction: transaction,
    );
  }

  /// Updates all [UniqueFkPair]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UniqueFkPair>> update(
    _is.DatabaseSession session,
    List<UniqueFkPair> rows, {
    _is.ColumnSelections<UniqueFkPairTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<UniqueFkPair>(
      rows,
      columns: columns?.call(UniqueFkPair.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [UniqueFkPair]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<UniqueFkPair> updateRow(
    _is.DatabaseSession session,
    UniqueFkPair row, {
    _is.ColumnSelections<UniqueFkPairTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<UniqueFkPair>(
      row,
      columns: columns?.call(UniqueFkPair.t),
      transaction: transaction,
    );
  }

  /// Updates a single [UniqueFkPair] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<UniqueFkPair?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<UniqueFkPairUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<UniqueFkPair>(
      id,
      table: UniqueFkPair.t,
      columnValues: columnValues(UniqueFkPair.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [UniqueFkPair]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UniqueFkPair>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<UniqueFkPairUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<UniqueFkPairTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UniqueFkPairTable>? orderBy,
    _is.OrderByListBuilder<UniqueFkPairTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<UniqueFkPair>(
      table: UniqueFkPair.t,
      columnValues: columnValues(UniqueFkPair.t.updateTable),
      where: where(UniqueFkPair.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UniqueFkPair.t),
      orderByList: orderByList?.call(UniqueFkPair.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [UniqueFkPair]s in the list and returns the deleted rows.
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
  Future<List<UniqueFkPair>> delete(
    _is.DatabaseSession session,
    List<UniqueFkPair> rows, {
    _is.OrderByBuilder<UniqueFkPairTable>? orderBy,
    _is.OrderByListBuilder<UniqueFkPairTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<UniqueFkPair>(
      rows,
      orderBy: orderBy?.call(UniqueFkPair.t),
      orderByList: orderByList?.call(UniqueFkPair.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [UniqueFkPair].
  Future<UniqueFkPair> deleteRow(
    _is.DatabaseSession session,
    UniqueFkPair row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<UniqueFkPair>(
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
  Future<List<UniqueFkPair>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<UniqueFkPairTable> where,
    _is.OrderByBuilder<UniqueFkPairTable>? orderBy,
    _is.OrderByListBuilder<UniqueFkPairTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<UniqueFkPair>(
      table: UniqueFkPair.t,
      where: where(UniqueFkPair.t),
      orderBy: orderBy?.call(UniqueFkPair.t),
      orderByList: orderByList?.call(UniqueFkPair.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UniqueFkPairTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<UniqueFkPair>(
      table: UniqueFkPair.t,
      where: where?.call(UniqueFkPair.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [UniqueFkPair] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<UniqueFkPairTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<UniqueFkPair>(
      table: UniqueFkPair.t,
      where: where(UniqueFkPair.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class UniqueFkPairAttachRowRepository {
  const UniqueFkPairAttachRowRepository._();

  /// Creates a relation between the given [UniqueFkPair] and [Person]
  /// by setting the [UniqueFkPair]'s foreign key `leftId` to refer to the [Person].
  Future<void> left(
    _is.DatabaseSession session,
    UniqueFkPair uniqueFkPair,
    _iensfz4m.Person left, {
    _is.Transaction? transaction,
  }) async {
    if (uniqueFkPair.id == null) {
      throw ArgumentError.notNull('uniqueFkPair.id');
    }
    if (left.id == null) {
      throw ArgumentError.notNull('left.id');
    }

    var $uniqueFkPair = uniqueFkPair.copyWith(leftId: left.id);
    await session.db.updateRow<UniqueFkPair>(
      $uniqueFkPair,
      columns: [UniqueFkPair.t.leftId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [UniqueFkPair] and [Person]
  /// by setting the [UniqueFkPair]'s foreign key `rightId` to refer to the [Person].
  Future<void> right(
    _is.DatabaseSession session,
    UniqueFkPair uniqueFkPair,
    _iensfz4m.Person right, {
    _is.Transaction? transaction,
  }) async {
    if (uniqueFkPair.id == null) {
      throw ArgumentError.notNull('uniqueFkPair.id');
    }
    if (right.id == null) {
      throw ArgumentError.notNull('right.id');
    }

    var $uniqueFkPair = uniqueFkPair.copyWith(rightId: right.id);
    await session.db.updateRow<UniqueFkPair>(
      $uniqueFkPair,
      columns: [UniqueFkPair.t.rightId],
      transaction: transaction,
    );
  }
}

class UniqueFkPairDetachRowRepository {
  const UniqueFkPairDetachRowRepository._();

  /// Detaches the relation between this [UniqueFkPair] and the [Person] set in `left`
  /// by setting the [UniqueFkPair]'s foreign key `leftId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> left(
    _is.DatabaseSession session,
    UniqueFkPair uniqueFkPair, {
    _is.Transaction? transaction,
  }) async {
    if (uniqueFkPair.id == null) {
      throw ArgumentError.notNull('uniqueFkPair.id');
    }

    var $uniqueFkPair = uniqueFkPair.copyWith(leftId: null);
    await session.db.updateRow<UniqueFkPair>(
      $uniqueFkPair,
      columns: [UniqueFkPair.t.leftId],
      transaction: transaction,
    );
  }

  /// Detaches the relation between this [UniqueFkPair] and the [Person] set in `right`
  /// by setting the [UniqueFkPair]'s foreign key `rightId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> right(
    _is.DatabaseSession session,
    UniqueFkPair uniqueFkPair, {
    _is.Transaction? transaction,
  }) async {
    if (uniqueFkPair.id == null) {
      throw ArgumentError.notNull('uniqueFkPair.id');
    }

    var $uniqueFkPair = uniqueFkPair.copyWith(rightId: null);
    await session.db.updateRow<UniqueFkPair>(
      $uniqueFkPair,
      columns: [UniqueFkPair.t.rightId],
      transaction: transaction,
    );
  }
}
