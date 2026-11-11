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

import 'city.dart' as _ior3absd;
import 'person.dart' as _iensfz4m;

abstract class Town
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  Town._({
    this.id,
    this.spaceId,
    required this.name,
    this.cityId,
    this.city,
    this.mayorId,
    this.mayor,
  });

  factory Town({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    _isc.UuidValue? cityId,
    _ior3absd.City? city,
    _isc.UuidValue? mayorId,
    _iensfz4m.Person? mayor,
  }) = _TownImpl;

  factory Town.fromJson(Map<String, dynamic> jsonSerialization) {
    return Town(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      cityId: jsonSerialization['cityId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['cityId']),
      city: jsonSerialization['city'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<_ior3absd.City>(
              jsonSerialization['city'],
            ),
      mayorId: jsonSerialization['mayorId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['mayorId']),
      mayor: jsonSerialization['mayor'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<_iensfz4m.Person>(
              jsonSerialization['mayor'],
            ),
    );
  }

  static final t = TownTable();

  static const db = TownRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  _isc.UuidValue? cityId;

  _ior3absd.City? city;

  _isc.UuidValue? mayorId;

  _iensfz4m.Person? mayor;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Town]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Town copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    _isc.UuidValue? cityId = const _isc.$UndefinedUuidValue(),
    _ior3absd.City? city = const _UndefinedTown$city(),
    _isc.UuidValue? mayorId = const _isc.$UndefinedUuidValue(),
    _iensfz4m.Person? mayor = const _UndefinedTown$mayor(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Town',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (cityId != null) 'cityId': cityId?.toJson(),
      if (city != null) 'city': city?.toJson(),
      if (mayorId != null) 'mayorId': mayorId?.toJson(),
      if (mayor != null) 'mayor': mayor?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Town',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (cityId != null) 'cityId': cityId?.toJson(),
      if (city != null) 'city': city?.toJsonForProtocol(),
      if (mayorId != null) 'mayorId': mayorId?.toJson(),
      if (mayor != null) 'mayor': mayor?.toJsonForProtocol(),
    };
  }

  static TownInclude include({
    _ior3absd.CityInclude? city,
    _iensfz4m.PersonInclude? mayor,
  }) {
    return TownInclude._(
      city: city,
      mayor: mayor,
    );
  }

  static TownIncludeList includeList({
    _isd.WhereExpressionBuilder<TownTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<TownTable>? orderBy,
    _isd.OrderByListBuilder<TownTable>? orderByList,
    TownInclude? include,
  }) {
    return TownIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Town.t),
      orderByList: orderByList?.call(Town.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedTown$city extends _isc.UndefinedSentinel
    implements _ior3absd.City {
  const _UndefinedTown$city();
}

class _UndefinedTown$mayor extends _isc.UndefinedSentinel
    implements _iensfz4m.Person {
  const _UndefinedTown$mayor();
}

class _TownImpl extends Town {
  _TownImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    _isc.UuidValue? cityId,
    _ior3absd.City? city,
    _isc.UuidValue? mayorId,
    _iensfz4m.Person? mayor,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         cityId: cityId,
         city: city,
         mayorId: mayorId,
         mayor: mayor,
       );

  /// Returns a shallow copy of this [Town]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Town copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    _isc.UuidValue? cityId = const _isc.$UndefinedUuidValue(),
    _ior3absd.City? city = const _UndefinedTown$city(),
    _isc.UuidValue? mayorId = const _isc.$UndefinedUuidValue(),
    _iensfz4m.Person? mayor = const _UndefinedTown$mayor(),
  }) {
    return Town(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      cityId: cityId is _isc.UndefinedSentinel ? this.cityId : cityId,
      city: city is _isc.UndefinedSentinel ? this.city?.copyWith() : city,
      mayorId: mayorId is _isc.UndefinedSentinel ? this.mayorId : mayorId,
      mayor: mayor is _isc.UndefinedSentinel ? this.mayor?.copyWith() : mayor,
    );
  }
}

class TownUpdateTable extends _isd.UpdateTable<TownTable> {
  TownUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(
    table.name,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> cityId(
    _isc.UuidValue? value,
  ) => _isd.ColumnValue(
    table.cityId,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> mayorId(
    _isc.UuidValue? value,
  ) => _isd.ColumnValue(
    table.mayorId,
    value,
  );
}

class TownTable extends _isd.Table<_isc.UuidValue?> {
  TownTable({super.tableRelation}) : super(tableName: 'town') {
    updateTable = TownUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    name = _isd.ColumnString(
      'name',
      this,
    );
    cityId = _isd.ColumnUuid(
      'cityId',
      this,
    );
    mayorId = _isd.ColumnUuid(
      'mayorId',
      this,
    );
  }

  late final TownUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString name;

  late final _isd.ColumnUuid cityId;

  _ior3absd.CityTable? _city;

  late final _isd.ColumnUuid mayorId;

  _iensfz4m.PersonTable? _mayor;

  _ior3absd.CityTable get city {
    if (_city != null) return _city!;
    _city = _isd.createRelationTable(
      relationFieldName: 'city',
      field: Town.t.cityId,
      foreignField: _ior3absd.City.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ior3absd.CityTable(tableRelation: foreignTableRelation),
    );
    return _city!;
  }

  _iensfz4m.PersonTable get mayor {
    if (_mayor != null) return _mayor!;
    _mayor = _isd.createRelationTable(
      relationFieldName: 'mayor',
      field: Town.t.mayorId,
      foreignField: _iensfz4m.Person.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iensfz4m.PersonTable(tableRelation: foreignTableRelation),
    );
    return _mayor!;
  }

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    name,
    cityId,
    mayorId,
  ];

  @override
  _isd.Table? getRelationTable(String relationField) {
    if (relationField == 'city') {
      return city;
    }
    if (relationField == 'mayor') {
      return mayor;
    }
    return null;
  }
}

class TownInclude extends _isd.IncludeObject {
  TownInclude._({
    _ior3absd.CityInclude? city,
    _iensfz4m.PersonInclude? mayor,
  }) {
    _city = city;
    _mayor = mayor;
  }

  _ior3absd.CityInclude? _city;

  _iensfz4m.PersonInclude? _mayor;

  @override
  Map<String, _isd.Include?> get includes => {
    'city': _city,
    'mayor': _mayor,
  };

  @override
  _isd.Table<_isc.UuidValue?> get table => Town.t;
}

class TownIncludeList extends _isd.IncludeList {
  TownIncludeList._({
    _isd.WhereExpressionBuilder<TownTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Town.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Town.t;
}

class TownRepository {
  const TownRepository._();

  final attachRow = const TownAttachRowRepository._();

  final detachRow = const TownDetachRowRepository._();

  /// Returns a list of [Town]s matching the given query parameters.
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
  Future<List<Town>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<TownTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<TownTable>? orderBy,
    _isd.OrderByListBuilder<TownTable>? orderByList,
    _isd.Transaction? transaction,
    TownInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Town>(
      table: Town.t,
      where: where?.call(Town.t),
      orderBy: orderBy?.call(Town.t),
      orderByList: orderByList?.call(Town.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Town]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Town.t`.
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
  _ida.Stream<List<Town>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<TownTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<TownTable>? orderBy,
    _isd.OrderByListBuilder<TownTable>? orderByList,
    TownInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Town>(
      table: Town.t,
      where: where?.call(Town.t),
      orderBy: orderBy?.call(Town.t),
      orderByList: orderByList?.call(Town.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Town] matching the given query parameters.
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
  Future<Town?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<TownTable>? where,
    int? offset,
    _isd.OrderByBuilder<TownTable>? orderBy,
    _isd.OrderByListBuilder<TownTable>? orderByList,
    _isd.Transaction? transaction,
    TownInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Town>(
      table: Town.t,
      where: where?.call(Town.t),
      orderBy: orderBy?.call(Town.t),
      orderByList: orderByList?.call(Town.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Town] by its [id] or null if no such row exists.
  Future<Town?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    TownInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Town>(
      id,
      table: Town.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Town]s in the list and returns the inserted rows.
  ///
  /// The returned [Town]s will have their `id` fields set.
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
  Future<List<Town>> insert(
    _isd.DatabaseSession session,
    List<Town> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Town>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Town] and returns the inserted row.
  ///
  /// The returned [Town] will have its `id` field set.
  Future<Town> insertRow(
    _isd.DatabaseSession session,
    Town row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<Town>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Town]s in the list and returns the resulting rows.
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
  /// The returned [Town]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Town>> upsert(
    _isd.DatabaseSession session,
    List<Town> rows, {
    required _isd.ColumnSelections<TownTable> conflictColumns,
    _isd.ColumnSelections<TownTable>? updateColumns,
    _isd.WhereExpressionBuilder<TownTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Town>(
      rows,
      conflictColumns: conflictColumns(Town.t),
      updateColumns: updateColumns?.call(Town.t),
      updateWhere: updateWhere?.call(Town.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Town] and returns the resulting row.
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
  /// The returned [Town] will have its `id` field set.
  Future<Town?> upsertRow(
    _isd.DatabaseSession session,
    Town row, {
    required _isd.ColumnSelections<TownTable> conflictColumns,
    _isd.ColumnSelections<TownTable>? updateColumns,
    _isd.WhereExpressionBuilder<TownTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Town>(
      row,
      conflictColumns: conflictColumns(Town.t),
      updateColumns: updateColumns?.call(Town.t),
      updateWhere: updateWhere?.call(Town.t),
      transaction: transaction,
    );
  }

  /// Updates all [Town]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Town>> update(
    _isd.DatabaseSession session,
    List<Town> rows, {
    _isd.ColumnSelections<TownTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Town>(
      rows,
      columns: columns?.call(Town.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Town]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Town> updateRow(
    _isd.DatabaseSession session,
    Town row, {
    _isd.ColumnSelections<TownTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<Town>(
      row,
      columns: columns?.call(Town.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Town] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Town?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<TownUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<Town>(
      id,
      table: Town.t,
      columnValues: columnValues(Town.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Town]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Town>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<TownUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<TownTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<TownTable>? orderBy,
    _isd.OrderByListBuilder<TownTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Town>(
      table: Town.t,
      columnValues: columnValues(Town.t.updateTable),
      where: where(Town.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Town.t),
      orderByList: orderByList?.call(Town.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Town]s in the list and returns the deleted rows.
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
  Future<List<Town>> delete(
    _isd.DatabaseSession session,
    List<Town> rows, {
    _isd.OrderByBuilder<TownTable>? orderBy,
    _isd.OrderByListBuilder<TownTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Town>(
      rows,
      orderBy: orderBy?.call(Town.t),
      orderByList: orderByList?.call(Town.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Town].
  Future<Town> deleteRow(
    _isd.DatabaseSession session,
    Town row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Town>(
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
  Future<List<Town>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<TownTable> where,
    _isd.OrderByBuilder<TownTable>? orderBy,
    _isd.OrderByListBuilder<TownTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Town>(
      table: Town.t,
      where: where(Town.t),
      orderBy: orderBy?.call(Town.t),
      orderByList: orderByList?.call(Town.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<TownTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<Town>(
      table: Town.t,
      where: where?.call(Town.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Town] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<TownTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Town>(
      table: Town.t,
      where: where(Town.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class TownAttachRowRepository {
  const TownAttachRowRepository._();

  /// Creates a relation between the given [Town] and [City]
  /// by setting the [Town]'s foreign key `cityId` to refer to the [City].
  Future<void> city(
    _isd.DatabaseSession session,
    Town town,
    _ior3absd.City city, {
    _isd.Transaction? transaction,
  }) async {
    if (town.id == null) {
      throw ArgumentError.notNull('town.id');
    }
    if (city.id == null) {
      throw ArgumentError.notNull('city.id');
    }

    var $town = town.copyWith(cityId: city.id);
    await session.db.updateRow<Town>(
      $town,
      columns: [Town.t.cityId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [Town] and [Person]
  /// by setting the [Town]'s foreign key `mayorId` to refer to the [Person].
  Future<void> mayor(
    _isd.DatabaseSession session,
    Town town,
    _iensfz4m.Person mayor, {
    _isd.Transaction? transaction,
  }) async {
    if (town.id == null) {
      throw ArgumentError.notNull('town.id');
    }
    if (mayor.id == null) {
      throw ArgumentError.notNull('mayor.id');
    }

    var $town = town.copyWith(mayorId: mayor.id);
    await session.db.updateRow<Town>(
      $town,
      columns: [Town.t.mayorId],
      transaction: transaction,
    );
  }
}

class TownDetachRowRepository {
  const TownDetachRowRepository._();

  /// Detaches the relation between this [Town] and the [City] set in `city`
  /// by setting the [Town]'s foreign key `cityId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> city(
    _isd.DatabaseSession session,
    Town town, {
    _isd.Transaction? transaction,
  }) async {
    if (town.id == null) {
      throw ArgumentError.notNull('town.id');
    }

    var $town = town.copyWith(cityId: null);
    await session.db.updateRow<Town>(
      $town,
      columns: [Town.t.cityId],
      transaction: transaction,
    );
  }

  /// Detaches the relation between this [Town] and the [Person] set in `mayor`
  /// by setting the [Town]'s foreign key `mayorId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> mayor(
    _isd.DatabaseSession session,
    Town town, {
    _isd.Transaction? transaction,
  }) async {
    if (town.id == null) {
      throw ArgumentError.notNull('town.id');
    }

    var $town = town.copyWith(mayorId: null);
    await session.db.updateRow<Town>(
      $town,
      columns: [Town.t.mayorId],
      transaction: transaction,
    );
  }
}
