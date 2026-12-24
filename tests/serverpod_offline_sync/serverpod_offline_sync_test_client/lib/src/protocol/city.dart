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

import 'organization.dart' as _irjtvpke;
import 'person.dart' as _iensfz4m;

abstract class City
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  City._({
    this.id,
    this.spaceId,
    required this.name,
    this.citizens,
    this.organizations,
  });

  factory City({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    List<_iensfz4m.Person>? citizens,
    List<_irjtvpke.Organization>? organizations,
  }) = _CityImpl;

  factory City.fromJson(Map<String, dynamic> jsonSerialization) {
    return City(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      citizens: jsonSerialization['citizens'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<List<_iensfz4m.Person>>(
              jsonSerialization['citizens'],
            ),
      organizations: jsonSerialization['organizations'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<List<_irjtvpke.Organization>>(
              jsonSerialization['organizations'],
            ),
    );
  }

  static final t = CityTable();

  static const db = CityRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  List<_iensfz4m.Person>? citizens;

  List<_irjtvpke.Organization>? organizations;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [City]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  City copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    List<_iensfz4m.Person>? citizens =
        const _isc.$UndefinedList<_iensfz4m.Person>(),
    List<_irjtvpke.Organization>? organizations =
        const _isc.$UndefinedList<_irjtvpke.Organization>(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'City',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (citizens != null)
        'citizens': citizens?.toJson(valueToJson: (v) => v.toJson()),
      if (organizations != null)
        'organizations': organizations?.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'City',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (citizens != null)
        'citizens': citizens?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (organizations != null)
        'organizations': organizations?.toJson(
          valueToJson: (v) => v.toJsonForProtocol(),
        ),
    };
  }

  static CityInclude include({
    _iensfz4m.PersonIncludeList? citizens,
    _irjtvpke.OrganizationIncludeList? organizations,
  }) {
    return CityInclude._(
      citizens: citizens,
      organizations: organizations,
    );
  }

  static CityIncludeList includeList({
    _isd.WhereExpressionBuilder<CityTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<CityTable>? orderBy,
    _isd.OrderByListBuilder<CityTable>? orderByList,
    CityInclude? include,
  }) {
    return CityIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(City.t),
      orderByList: orderByList?.call(City.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CityImpl extends City {
  _CityImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    List<_iensfz4m.Person>? citizens,
    List<_irjtvpke.Organization>? organizations,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         citizens: citizens,
         organizations: organizations,
       );

  /// Returns a shallow copy of this [City]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  City copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    List<_iensfz4m.Person>? citizens =
        const _isc.$UndefinedList<_iensfz4m.Person>(),
    List<_irjtvpke.Organization>? organizations =
        const _isc.$UndefinedList<_irjtvpke.Organization>(),
  }) {
    return City(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      citizens: citizens is _isc.UndefinedSentinel
          ? this.citizens?.map((e0) => e0.copyWith()).toList()
          : citizens,
      organizations: organizations is _isc.UndefinedSentinel
          ? this.organizations?.map((e0) => e0.copyWith()).toList()
          : organizations,
    );
  }
}

class CityUpdateTable extends _isd.UpdateTable<CityTable> {
  CityUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(
    table.name,
    value,
  );
}

class CityTable extends _isd.Table<_isc.UuidValue?> {
  CityTable({super.tableRelation}) : super(tableName: 'city') {
    updateTable = CityUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    name = _isd.ColumnString(
      'name',
      this,
    );
  }

  late final CityUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString name;

  _iensfz4m.PersonTable? ___citizens;

  _isd.ManyRelation<_iensfz4m.PersonTable>? _citizens;

  _irjtvpke.OrganizationTable? ___organizations;

  _isd.ManyRelation<_irjtvpke.OrganizationTable>? _organizations;

  _iensfz4m.PersonTable get __citizens {
    if (___citizens != null) return ___citizens!;
    ___citizens = _isd.createRelationTable(
      relationFieldName: '__citizens',
      field: City.t.id,
      foreignField: _iensfz4m.Person.t.cityId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iensfz4m.PersonTable(tableRelation: foreignTableRelation),
    );
    return ___citizens!;
  }

  _irjtvpke.OrganizationTable get __organizations {
    if (___organizations != null) return ___organizations!;
    ___organizations = _isd.createRelationTable(
      relationFieldName: '__organizations',
      field: City.t.id,
      foreignField: _irjtvpke.Organization.t.cityId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _irjtvpke.OrganizationTable(tableRelation: foreignTableRelation),
    );
    return ___organizations!;
  }

  _isd.ManyRelation<_iensfz4m.PersonTable> get citizens {
    if (_citizens != null) return _citizens!;
    var relationTable = _isd.createRelationTable(
      relationFieldName: 'citizens',
      field: City.t.id,
      foreignField: _iensfz4m.Person.t.cityId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iensfz4m.PersonTable(tableRelation: foreignTableRelation),
    );
    _citizens = _isd.ManyRelation<_iensfz4m.PersonTable>(
      tableWithRelations: relationTable,
      table: _iensfz4m.PersonTable(
        tableRelation: relationTable.tableRelation!.lastRelation,
      ),
    );
    return _citizens!;
  }

  _isd.ManyRelation<_irjtvpke.OrganizationTable> get organizations {
    if (_organizations != null) return _organizations!;
    var relationTable = _isd.createRelationTable(
      relationFieldName: 'organizations',
      field: City.t.id,
      foreignField: _irjtvpke.Organization.t.cityId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _irjtvpke.OrganizationTable(tableRelation: foreignTableRelation),
    );
    _organizations = _isd.ManyRelation<_irjtvpke.OrganizationTable>(
      tableWithRelations: relationTable,
      table: _irjtvpke.OrganizationTable(
        tableRelation: relationTable.tableRelation!.lastRelation,
      ),
    );
    return _organizations!;
  }

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    name,
  ];

  @override
  _isd.Table? getRelationTable(String relationField) {
    if (relationField == 'citizens') {
      return __citizens;
    }
    if (relationField == 'organizations') {
      return __organizations;
    }
    return null;
  }
}

class CityInclude extends _isd.IncludeObject {
  CityInclude._({
    _iensfz4m.PersonIncludeList? citizens,
    _irjtvpke.OrganizationIncludeList? organizations,
  }) {
    _citizens = citizens;
    _organizations = organizations;
  }

  _iensfz4m.PersonIncludeList? _citizens;

  _irjtvpke.OrganizationIncludeList? _organizations;

  @override
  Map<String, _isd.Include?> get includes => {
    'citizens': _citizens,
    'organizations': _organizations,
  };

  @override
  _isd.Table<_isc.UuidValue?> get table => City.t;
}

class CityIncludeList extends _isd.IncludeList {
  CityIncludeList._({
    _isd.WhereExpressionBuilder<CityTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(City.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => City.t;
}

class CityRepository {
  const CityRepository._();

  final attach = const CityAttachRepository._();

  final attachRow = const CityAttachRowRepository._();

  final detach = const CityDetachRepository._();

  final detachRow = const CityDetachRowRepository._();

  /// Returns a list of [City]s matching the given query parameters.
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
  Future<List<City>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<CityTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<CityTable>? orderBy,
    _isd.OrderByListBuilder<CityTable>? orderByList,
    _isd.Transaction? transaction,
    CityInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<City>(
      table: City.t,
      where: where?.call(City.t),
      orderBy: orderBy?.call(City.t),
      orderByList: orderByList?.call(City.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [City]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `City.t`.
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
  _ida.Stream<List<City>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<CityTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<CityTable>? orderBy,
    _isd.OrderByListBuilder<CityTable>? orderByList,
    CityInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<City>(
      table: City.t,
      where: where?.call(City.t),
      orderBy: orderBy?.call(City.t),
      orderByList: orderByList?.call(City.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [City] matching the given query parameters.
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
  Future<City?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<CityTable>? where,
    int? offset,
    _isd.OrderByBuilder<CityTable>? orderBy,
    _isd.OrderByListBuilder<CityTable>? orderByList,
    _isd.Transaction? transaction,
    CityInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<City>(
      table: City.t,
      where: where?.call(City.t),
      orderBy: orderBy?.call(City.t),
      orderByList: orderByList?.call(City.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [City] by its [id] or null if no such row exists.
  Future<City?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    CityInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<City>(
      id,
      table: City.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [City]s in the list and returns the inserted rows.
  ///
  /// The returned [City]s will have their `id` fields set.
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
  Future<List<City>> insert(
    _isd.DatabaseSession session,
    List<City> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<City>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [City] and returns the inserted row.
  ///
  /// The returned [City] will have its `id` field set.
  Future<City> insertRow(
    _isd.DatabaseSession session,
    City row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<City>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [City]s in the list and returns the resulting rows.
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
  /// The returned [City]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<City>> upsert(
    _isd.DatabaseSession session,
    List<City> rows, {
    required _isd.ColumnSelections<CityTable> conflictColumns,
    _isd.ColumnSelections<CityTable>? updateColumns,
    _isd.WhereExpressionBuilder<CityTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<City>(
      rows,
      conflictColumns: conflictColumns(City.t),
      updateColumns: updateColumns?.call(City.t),
      updateWhere: updateWhere?.call(City.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [City] and returns the resulting row.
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
  /// The returned [City] will have its `id` field set.
  Future<City?> upsertRow(
    _isd.DatabaseSession session,
    City row, {
    required _isd.ColumnSelections<CityTable> conflictColumns,
    _isd.ColumnSelections<CityTable>? updateColumns,
    _isd.WhereExpressionBuilder<CityTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<City>(
      row,
      conflictColumns: conflictColumns(City.t),
      updateColumns: updateColumns?.call(City.t),
      updateWhere: updateWhere?.call(City.t),
      transaction: transaction,
    );
  }

  /// Updates all [City]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<City>> update(
    _isd.DatabaseSession session,
    List<City> rows, {
    _isd.ColumnSelections<CityTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<City>(
      rows,
      columns: columns?.call(City.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [City]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<City> updateRow(
    _isd.DatabaseSession session,
    City row, {
    _isd.ColumnSelections<CityTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<City>(
      row,
      columns: columns?.call(City.t),
      transaction: transaction,
    );
  }

  /// Updates a single [City] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<City?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<CityUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<City>(
      id,
      table: City.t,
      columnValues: columnValues(City.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [City]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<City>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<CityUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<CityTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<CityTable>? orderBy,
    _isd.OrderByListBuilder<CityTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<City>(
      table: City.t,
      columnValues: columnValues(City.t.updateTable),
      where: where(City.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(City.t),
      orderByList: orderByList?.call(City.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [City]s in the list and returns the deleted rows.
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
  Future<List<City>> delete(
    _isd.DatabaseSession session,
    List<City> rows, {
    _isd.OrderByBuilder<CityTable>? orderBy,
    _isd.OrderByListBuilder<CityTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<City>(
      rows,
      orderBy: orderBy?.call(City.t),
      orderByList: orderByList?.call(City.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [City].
  Future<City> deleteRow(
    _isd.DatabaseSession session,
    City row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<City>(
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
  Future<List<City>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<CityTable> where,
    _isd.OrderByBuilder<CityTable>? orderBy,
    _isd.OrderByListBuilder<CityTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<City>(
      table: City.t,
      where: where(City.t),
      orderBy: orderBy?.call(City.t),
      orderByList: orderByList?.call(City.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<CityTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<City>(
      table: City.t,
      where: where?.call(City.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [City] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<CityTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<City>(
      table: City.t,
      where: where(City.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class CityAttachRepository {
  const CityAttachRepository._();

  /// Creates a relation between this [City] and the given [Person]s
  /// by setting each [Person]'s foreign key `cityId` to refer to this [City].
  Future<void> citizens(
    _isd.DatabaseSession session,
    City city,
    List<_iensfz4m.Person> person, {
    _isd.Transaction? transaction,
  }) async {
    if (person.any((e) => e.id == null)) {
      throw ArgumentError.notNull('person.id');
    }
    if (city.id == null) {
      throw ArgumentError.notNull('city.id');
    }

    var $person = person.map((e) => e.copyWith(cityId: city.id)).toList();
    await session.db.update<_iensfz4m.Person>(
      $person,
      columns: [_iensfz4m.Person.t.cityId],
      transaction: transaction,
    );
  }

  /// Creates a relation between this [City] and the given [Organization]s
  /// by setting each [Organization]'s foreign key `cityId` to refer to this [City].
  Future<void> organizations(
    _isd.DatabaseSession session,
    City city,
    List<_irjtvpke.Organization> organization, {
    _isd.Transaction? transaction,
  }) async {
    if (organization.any((e) => e.id == null)) {
      throw ArgumentError.notNull('organization.id');
    }
    if (city.id == null) {
      throw ArgumentError.notNull('city.id');
    }

    var $organization = organization
        .map((e) => e.copyWith(cityId: city.id))
        .toList();
    await session.db.update<_irjtvpke.Organization>(
      $organization,
      columns: [_irjtvpke.Organization.t.cityId],
      transaction: transaction,
    );
  }
}

class CityAttachRowRepository {
  const CityAttachRowRepository._();

  /// Creates a relation between this [City] and the given [Person]
  /// by setting the [Person]'s foreign key `cityId` to refer to this [City].
  Future<void> citizens(
    _isd.DatabaseSession session,
    City city,
    _iensfz4m.Person person, {
    _isd.Transaction? transaction,
  }) async {
    if (person.id == null) {
      throw ArgumentError.notNull('person.id');
    }
    if (city.id == null) {
      throw ArgumentError.notNull('city.id');
    }

    var $person = person.copyWith(cityId: city.id);
    await session.db.updateRow<_iensfz4m.Person>(
      $person,
      columns: [_iensfz4m.Person.t.cityId],
      transaction: transaction,
    );
  }

  /// Creates a relation between this [City] and the given [Organization]
  /// by setting the [Organization]'s foreign key `cityId` to refer to this [City].
  Future<void> organizations(
    _isd.DatabaseSession session,
    City city,
    _irjtvpke.Organization organization, {
    _isd.Transaction? transaction,
  }) async {
    if (organization.id == null) {
      throw ArgumentError.notNull('organization.id');
    }
    if (city.id == null) {
      throw ArgumentError.notNull('city.id');
    }

    var $organization = organization.copyWith(cityId: city.id);
    await session.db.updateRow<_irjtvpke.Organization>(
      $organization,
      columns: [_irjtvpke.Organization.t.cityId],
      transaction: transaction,
    );
  }
}

class CityDetachRepository {
  const CityDetachRepository._();

  /// Detaches the relation between this [City] and the given [Person]
  /// by setting the [Person]'s foreign key `cityId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> citizens(
    _isd.DatabaseSession session,
    List<_iensfz4m.Person> person, {
    _isd.Transaction? transaction,
  }) async {
    if (person.any((e) => e.id == null)) {
      throw ArgumentError.notNull('person.id');
    }

    var $person = person.map((e) => e.copyWith(cityId: null)).toList();
    await session.db.update<_iensfz4m.Person>(
      $person,
      columns: [_iensfz4m.Person.t.cityId],
      transaction: transaction,
    );
  }

  /// Detaches the relation between this [City] and the given [Organization]
  /// by setting the [Organization]'s foreign key `cityId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> organizations(
    _isd.DatabaseSession session,
    List<_irjtvpke.Organization> organization, {
    _isd.Transaction? transaction,
  }) async {
    if (organization.any((e) => e.id == null)) {
      throw ArgumentError.notNull('organization.id');
    }

    var $organization = organization
        .map((e) => e.copyWith(cityId: null))
        .toList();
    await session.db.update<_irjtvpke.Organization>(
      $organization,
      columns: [_irjtvpke.Organization.t.cityId],
      transaction: transaction,
    );
  }
}

class CityDetachRowRepository {
  const CityDetachRowRepository._();

  /// Detaches the relation between this [City] and the given [Person]
  /// by setting the [Person]'s foreign key `cityId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> citizens(
    _isd.DatabaseSession session,
    _iensfz4m.Person person, {
    _isd.Transaction? transaction,
  }) async {
    if (person.id == null) {
      throw ArgumentError.notNull('person.id');
    }

    var $person = person.copyWith(cityId: null);
    await session.db.updateRow<_iensfz4m.Person>(
      $person,
      columns: [_iensfz4m.Person.t.cityId],
      transaction: transaction,
    );
  }

  /// Detaches the relation between this [City] and the given [Organization]
  /// by setting the [Organization]'s foreign key `cityId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> organizations(
    _isd.DatabaseSession session,
    _irjtvpke.Organization organization, {
    _isd.Transaction? transaction,
  }) async {
    if (organization.id == null) {
      throw ArgumentError.notNull('organization.id');
    }

    var $organization = organization.copyWith(cityId: null);
    await session.db.updateRow<_irjtvpke.Organization>(
      $organization,
      columns: [_irjtvpke.Organization.t.cityId],
      transaction: transaction,
    );
  }
}
