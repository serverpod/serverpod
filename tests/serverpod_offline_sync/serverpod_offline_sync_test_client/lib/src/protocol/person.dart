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

import 'address.dart' as _ilb4pipw;
import 'city.dart' as _ior3absd;
import 'company.dart' as _i6pnc270;
import 'organization.dart' as _irjtvpke;

abstract class Person
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  Person._({
    this.id,
    this.spaceId,
    required this.name,
    this.surname,
    this.address,
    this.organizationId,
    this.organization,
    this.oldCompanyId,
    this.oldCompany,
    this.cityId,
    this.city,
  });

  factory Person({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    String? surname,
    _ilb4pipw.Address? address,
    _isc.UuidValue? organizationId,
    _irjtvpke.Organization? organization,
    _isc.UuidValue? oldCompanyId,
    _i6pnc270.Company? oldCompany,
    _isc.UuidValue? cityId,
    _ior3absd.City? city,
  }) = _PersonImpl;

  factory Person.fromJson(Map<String, dynamic> jsonSerialization) {
    return Person(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      surname: jsonSerialization['surname'] as String?,
      address: jsonSerialization['address'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<_ilb4pipw.Address>(
              jsonSerialization['address'],
            ),
      organizationId: jsonSerialization['organizationId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['organizationId'],
            ),
      organization: jsonSerialization['organization'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<_irjtvpke.Organization>(
              jsonSerialization['organization'],
            ),
      oldCompanyId: jsonSerialization['oldCompanyId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['oldCompanyId'],
            ),
      oldCompany: jsonSerialization['oldCompany'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<_i6pnc270.Company>(
              jsonSerialization['oldCompany'],
            ),
      cityId: jsonSerialization['cityId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['cityId']),
      city: jsonSerialization['city'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<_ior3absd.City>(
              jsonSerialization['city'],
            ),
    );
  }

  static final t = PersonTable();

  static const db = PersonRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  String? surname;

  _ilb4pipw.Address? address;

  _isc.UuidValue? organizationId;

  _irjtvpke.Organization? organization;

  _isc.UuidValue? oldCompanyId;

  _i6pnc270.Company? oldCompany;

  _isc.UuidValue? cityId;

  _ior3absd.City? city;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Person]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Person copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    String? surname,
    _ilb4pipw.Address? address = const _UndefinedPerson$address(),
    _isc.UuidValue? organizationId = const _isc.$UndefinedUuidValue(),
    _irjtvpke.Organization? organization =
        const _UndefinedPerson$organization(),
    _isc.UuidValue? oldCompanyId = const _isc.$UndefinedUuidValue(),
    _i6pnc270.Company? oldCompany = const _UndefinedPerson$oldCompany(),
    _isc.UuidValue? cityId = const _isc.$UndefinedUuidValue(),
    _ior3absd.City? city = const _UndefinedPerson$city(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Person',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (surname != null) 'surname': surname,
      if (address != null) 'address': address?.toJson(),
      if (organizationId != null) 'organizationId': organizationId?.toJson(),
      if (organization != null) 'organization': organization?.toJson(),
      if (oldCompanyId != null) 'oldCompanyId': oldCompanyId?.toJson(),
      if (oldCompany != null) 'oldCompany': oldCompany?.toJson(),
      if (cityId != null) 'cityId': cityId?.toJson(),
      if (city != null) 'city': city?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Person',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      if (surname != null) 'surname': surname,
      if (address != null) 'address': address?.toJsonForProtocol(),
      if (organizationId != null) 'organizationId': organizationId?.toJson(),
      if (organization != null)
        'organization': organization?.toJsonForProtocol(),
      if (oldCompanyId != null) 'oldCompanyId': oldCompanyId?.toJson(),
      if (oldCompany != null) 'oldCompany': oldCompany?.toJsonForProtocol(),
      if (cityId != null) 'cityId': cityId?.toJson(),
      if (city != null) 'city': city?.toJsonForProtocol(),
    };
  }

  static PersonInclude include({
    _ilb4pipw.AddressInclude? address,
    _irjtvpke.OrganizationInclude? organization,
    _i6pnc270.CompanyInclude? oldCompany,
    _ior3absd.CityInclude? city,
  }) {
    return PersonInclude._(
      address: address,
      organization: organization,
      oldCompany: oldCompany,
      city: city,
    );
  }

  static PersonIncludeList includeList({
    _isd.WhereExpressionBuilder<PersonTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<PersonTable>? orderBy,
    _isd.OrderByListBuilder<PersonTable>? orderByList,
    PersonInclude? include,
  }) {
    return PersonIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Person.t),
      orderByList: orderByList?.call(Person.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedPerson$address extends _isc.UndefinedSentinel
    implements _ilb4pipw.Address {
  const _UndefinedPerson$address();
}

class _UndefinedPerson$organization extends _isc.UndefinedSentinel
    implements _irjtvpke.Organization {
  const _UndefinedPerson$organization();
}

class _UndefinedPerson$oldCompany extends _isc.UndefinedSentinel
    implements _i6pnc270.Company {
  const _UndefinedPerson$oldCompany();
}

class _UndefinedPerson$city extends _isc.UndefinedSentinel
    implements _ior3absd.City {
  const _UndefinedPerson$city();
}

class _PersonImpl extends Person {
  _PersonImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    String? surname,
    _ilb4pipw.Address? address,
    _isc.UuidValue? organizationId,
    _irjtvpke.Organization? organization,
    _isc.UuidValue? oldCompanyId,
    _i6pnc270.Company? oldCompany,
    _isc.UuidValue? cityId,
    _ior3absd.City? city,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         surname: surname,
         address: address,
         organizationId: organizationId,
         organization: organization,
         oldCompanyId: oldCompanyId,
         oldCompany: oldCompany,
         cityId: cityId,
         city: city,
       );

  /// Returns a shallow copy of this [Person]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Person copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    Object? surname = _Undefined,
    _ilb4pipw.Address? address = const _UndefinedPerson$address(),
    _isc.UuidValue? organizationId = const _isc.$UndefinedUuidValue(),
    _irjtvpke.Organization? organization =
        const _UndefinedPerson$organization(),
    _isc.UuidValue? oldCompanyId = const _isc.$UndefinedUuidValue(),
    _i6pnc270.Company? oldCompany = const _UndefinedPerson$oldCompany(),
    _isc.UuidValue? cityId = const _isc.$UndefinedUuidValue(),
    _ior3absd.City? city = const _UndefinedPerson$city(),
  }) {
    return Person(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      surname: surname is String? ? surname : this.surname,
      address: address is _isc.UndefinedSentinel
          ? this.address?.copyWith()
          : address,
      organizationId: organizationId is _isc.UndefinedSentinel
          ? this.organizationId
          : organizationId,
      organization: organization is _isc.UndefinedSentinel
          ? this.organization?.copyWith()
          : organization,
      oldCompanyId: oldCompanyId is _isc.UndefinedSentinel
          ? this.oldCompanyId
          : oldCompanyId,
      oldCompany: oldCompany is _isc.UndefinedSentinel
          ? this.oldCompany?.copyWith()
          : oldCompany,
      cityId: cityId is _isc.UndefinedSentinel ? this.cityId : cityId,
      city: city is _isc.UndefinedSentinel ? this.city?.copyWith() : city,
    );
  }
}

class PersonUpdateTable extends _isd.UpdateTable<PersonTable> {
  PersonUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(
    table.name,
    value,
  );

  _isd.ColumnValue<String, String> surname(String? value) => _isd.ColumnValue(
    table.surname,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> organizationId(
    _isc.UuidValue? value,
  ) => _isd.ColumnValue(
    table.organizationId,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> oldCompanyId(
    _isc.UuidValue? value,
  ) => _isd.ColumnValue(
    table.oldCompanyId,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> cityId(
    _isc.UuidValue? value,
  ) => _isd.ColumnValue(
    table.cityId,
    value,
  );
}

class PersonTable extends _isd.Table<_isc.UuidValue?> {
  PersonTable({super.tableRelation}) : super(tableName: 'person') {
    updateTable = PersonUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    name = _isd.ColumnString(
      'name',
      this,
    );
    surname = _isd.ColumnString(
      'surname',
      this,
    );
    organizationId = _isd.ColumnUuid(
      'organizationId',
      this,
    );
    oldCompanyId = _isd.ColumnUuid(
      'oldCompanyId',
      this,
    );
    cityId = _isd.ColumnUuid(
      'cityId',
      this,
    );
  }

  late final PersonUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString name;

  late final _isd.ColumnString surname;

  _ilb4pipw.AddressTable? _address;

  late final _isd.ColumnUuid organizationId;

  _irjtvpke.OrganizationTable? _organization;

  late final _isd.ColumnUuid oldCompanyId;

  _i6pnc270.CompanyTable? _oldCompany;

  late final _isd.ColumnUuid cityId;

  _ior3absd.CityTable? _city;

  _ilb4pipw.AddressTable get address {
    if (_address != null) return _address!;
    _address = _isd.createRelationTable(
      relationFieldName: 'address',
      field: Person.t.id,
      foreignField: _ilb4pipw.Address.t.inhabitantId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ilb4pipw.AddressTable(tableRelation: foreignTableRelation),
    );
    return _address!;
  }

  _irjtvpke.OrganizationTable get organization {
    if (_organization != null) return _organization!;
    _organization = _isd.createRelationTable(
      relationFieldName: 'organization',
      field: Person.t.organizationId,
      foreignField: _irjtvpke.Organization.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _irjtvpke.OrganizationTable(tableRelation: foreignTableRelation),
    );
    return _organization!;
  }

  _i6pnc270.CompanyTable get oldCompany {
    if (_oldCompany != null) return _oldCompany!;
    _oldCompany = _isd.createRelationTable(
      relationFieldName: 'oldCompany',
      field: Person.t.oldCompanyId,
      foreignField: _i6pnc270.Company.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i6pnc270.CompanyTable(tableRelation: foreignTableRelation),
    );
    return _oldCompany!;
  }

  _ior3absd.CityTable get city {
    if (_city != null) return _city!;
    _city = _isd.createRelationTable(
      relationFieldName: 'city',
      field: Person.t.cityId,
      foreignField: _ior3absd.City.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ior3absd.CityTable(tableRelation: foreignTableRelation),
    );
    return _city!;
  }

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    name,
    surname,
    organizationId,
    oldCompanyId,
    cityId,
  ];

  @override
  _isd.Table? getRelationTable(String relationField) {
    if (relationField == 'address') {
      return address;
    }
    if (relationField == 'organization') {
      return organization;
    }
    if (relationField == 'oldCompany') {
      return oldCompany;
    }
    if (relationField == 'city') {
      return city;
    }
    return null;
  }
}

class PersonInclude extends _isd.IncludeObject {
  PersonInclude._({
    _ilb4pipw.AddressInclude? address,
    _irjtvpke.OrganizationInclude? organization,
    _i6pnc270.CompanyInclude? oldCompany,
    _ior3absd.CityInclude? city,
  }) {
    _address = address;
    _organization = organization;
    _oldCompany = oldCompany;
    _city = city;
  }

  _ilb4pipw.AddressInclude? _address;

  _irjtvpke.OrganizationInclude? _organization;

  _i6pnc270.CompanyInclude? _oldCompany;

  _ior3absd.CityInclude? _city;

  @override
  Map<String, _isd.Include?> get includes => {
    'address': _address,
    'organization': _organization,
    'oldCompany': _oldCompany,
    'city': _city,
  };

  @override
  _isd.Table<_isc.UuidValue?> get table => Person.t;
}

class PersonIncludeList extends _isd.IncludeList {
  PersonIncludeList._({
    _isd.WhereExpressionBuilder<PersonTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Person.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Person.t;
}

class PersonRepository {
  const PersonRepository._();

  final attachRow = const PersonAttachRowRepository._();

  final detachRow = const PersonDetachRowRepository._();

  /// Returns a list of [Person]s matching the given query parameters.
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
  Future<List<Person>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<PersonTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<PersonTable>? orderBy,
    _isd.OrderByListBuilder<PersonTable>? orderByList,
    _isd.Transaction? transaction,
    PersonInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Person>(
      table: Person.t,
      where: where?.call(Person.t),
      orderBy: orderBy?.call(Person.t),
      orderByList: orderByList?.call(Person.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Person]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Person.t`.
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
  _ida.Stream<List<Person>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<PersonTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<PersonTable>? orderBy,
    _isd.OrderByListBuilder<PersonTable>? orderByList,
    PersonInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Person>(
      table: Person.t,
      where: where?.call(Person.t),
      orderBy: orderBy?.call(Person.t),
      orderByList: orderByList?.call(Person.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Person] matching the given query parameters.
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
  Future<Person?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<PersonTable>? where,
    int? offset,
    _isd.OrderByBuilder<PersonTable>? orderBy,
    _isd.OrderByListBuilder<PersonTable>? orderByList,
    _isd.Transaction? transaction,
    PersonInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Person>(
      table: Person.t,
      where: where?.call(Person.t),
      orderBy: orderBy?.call(Person.t),
      orderByList: orderByList?.call(Person.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Person] by its [id] or null if no such row exists.
  Future<Person?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    PersonInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Person>(
      id,
      table: Person.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Person]s in the list and returns the inserted rows.
  ///
  /// The returned [Person]s will have their `id` fields set.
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
  Future<List<Person>> insert(
    _isd.DatabaseSession session,
    List<Person> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Person>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Person] and returns the inserted row.
  ///
  /// The returned [Person] will have its `id` field set.
  Future<Person> insertRow(
    _isd.DatabaseSession session,
    Person row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<Person>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Person]s in the list and returns the resulting rows.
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
  /// The returned [Person]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Person>> upsert(
    _isd.DatabaseSession session,
    List<Person> rows, {
    required _isd.ColumnSelections<PersonTable> conflictColumns,
    _isd.ColumnSelections<PersonTable>? updateColumns,
    _isd.WhereExpressionBuilder<PersonTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Person>(
      rows,
      conflictColumns: conflictColumns(Person.t),
      updateColumns: updateColumns?.call(Person.t),
      updateWhere: updateWhere?.call(Person.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Person] and returns the resulting row.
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
  /// The returned [Person] will have its `id` field set.
  Future<Person?> upsertRow(
    _isd.DatabaseSession session,
    Person row, {
    required _isd.ColumnSelections<PersonTable> conflictColumns,
    _isd.ColumnSelections<PersonTable>? updateColumns,
    _isd.WhereExpressionBuilder<PersonTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Person>(
      row,
      conflictColumns: conflictColumns(Person.t),
      updateColumns: updateColumns?.call(Person.t),
      updateWhere: updateWhere?.call(Person.t),
      transaction: transaction,
    );
  }

  /// Updates all [Person]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Person>> update(
    _isd.DatabaseSession session,
    List<Person> rows, {
    _isd.ColumnSelections<PersonTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Person>(
      rows,
      columns: columns?.call(Person.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Person]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Person> updateRow(
    _isd.DatabaseSession session,
    Person row, {
    _isd.ColumnSelections<PersonTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<Person>(
      row,
      columns: columns?.call(Person.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Person] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Person?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<PersonUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<Person>(
      id,
      table: Person.t,
      columnValues: columnValues(Person.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Person]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Person>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<PersonUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<PersonTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<PersonTable>? orderBy,
    _isd.OrderByListBuilder<PersonTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Person>(
      table: Person.t,
      columnValues: columnValues(Person.t.updateTable),
      where: where(Person.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Person.t),
      orderByList: orderByList?.call(Person.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Person]s in the list and returns the deleted rows.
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
  Future<List<Person>> delete(
    _isd.DatabaseSession session,
    List<Person> rows, {
    _isd.OrderByBuilder<PersonTable>? orderBy,
    _isd.OrderByListBuilder<PersonTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Person>(
      rows,
      orderBy: orderBy?.call(Person.t),
      orderByList: orderByList?.call(Person.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Person].
  Future<Person> deleteRow(
    _isd.DatabaseSession session,
    Person row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Person>(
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
  Future<List<Person>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<PersonTable> where,
    _isd.OrderByBuilder<PersonTable>? orderBy,
    _isd.OrderByListBuilder<PersonTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Person>(
      table: Person.t,
      where: where(Person.t),
      orderBy: orderBy?.call(Person.t),
      orderByList: orderByList?.call(Person.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<PersonTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<Person>(
      table: Person.t,
      where: where?.call(Person.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Person] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<PersonTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Person>(
      table: Person.t,
      where: where(Person.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class PersonAttachRowRepository {
  const PersonAttachRowRepository._();

  /// Creates a relation between the given [Person] and [Address]
  /// by setting the [Person]'s foreign key `id` to refer to the [Address].
  Future<void> address(
    _isd.DatabaseSession session,
    Person person,
    _ilb4pipw.Address address, {
    _isd.Transaction? transaction,
  }) async {
    if (address.id == null) {
      throw ArgumentError.notNull('address.id');
    }
    if (person.id == null) {
      throw ArgumentError.notNull('person.id');
    }

    var $address = address.copyWith(inhabitantId: person.id);
    await session.db.updateRow<_ilb4pipw.Address>(
      $address,
      columns: [_ilb4pipw.Address.t.inhabitantId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [Person] and [Organization]
  /// by setting the [Person]'s foreign key `organizationId` to refer to the [Organization].
  Future<void> organization(
    _isd.DatabaseSession session,
    Person person,
    _irjtvpke.Organization organization, {
    _isd.Transaction? transaction,
  }) async {
    if (person.id == null) {
      throw ArgumentError.notNull('person.id');
    }
    if (organization.id == null) {
      throw ArgumentError.notNull('organization.id');
    }

    var $person = person.copyWith(organizationId: organization.id);
    await session.db.updateRow<Person>(
      $person,
      columns: [Person.t.organizationId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [Person] and [Company]
  /// by setting the [Person]'s foreign key `oldCompanyId` to refer to the [Company].
  Future<void> oldCompany(
    _isd.DatabaseSession session,
    Person person,
    _i6pnc270.Company oldCompany, {
    _isd.Transaction? transaction,
  }) async {
    if (person.id == null) {
      throw ArgumentError.notNull('person.id');
    }
    if (oldCompany.id == null) {
      throw ArgumentError.notNull('oldCompany.id');
    }

    var $person = person.copyWith(oldCompanyId: oldCompany.id);
    await session.db.updateRow<Person>(
      $person,
      columns: [Person.t.oldCompanyId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [Person] and [City]
  /// by setting the [Person]'s foreign key `cityId` to refer to the [City].
  Future<void> city(
    _isd.DatabaseSession session,
    Person person,
    _ior3absd.City city, {
    _isd.Transaction? transaction,
  }) async {
    if (person.id == null) {
      throw ArgumentError.notNull('person.id');
    }
    if (city.id == null) {
      throw ArgumentError.notNull('city.id');
    }

    var $person = person.copyWith(cityId: city.id);
    await session.db.updateRow<Person>(
      $person,
      columns: [Person.t.cityId],
      transaction: transaction,
    );
  }
}

class PersonDetachRowRepository {
  const PersonDetachRowRepository._();

  /// Detaches the relation between this [Person] and the [Address] set in `address`
  /// by setting the [Person]'s foreign key `id` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> address(
    _isd.DatabaseSession session,
    Person person, {
    _isd.Transaction? transaction,
  }) async {
    var $address = person.address;

    if ($address == null) {
      throw ArgumentError.notNull('person.address');
    }
    if ($address.id == null) {
      throw ArgumentError.notNull('person.address.id');
    }
    if (person.id == null) {
      throw ArgumentError.notNull('person.id');
    }

    var $$address = $address.copyWith(inhabitantId: null);
    await session.db.updateRow<_ilb4pipw.Address>(
      $$address,
      columns: [_ilb4pipw.Address.t.inhabitantId],
      transaction: transaction,
    );
  }

  /// Detaches the relation between this [Person] and the [Organization] set in `organization`
  /// by setting the [Person]'s foreign key `organizationId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> organization(
    _isd.DatabaseSession session,
    Person person, {
    _isd.Transaction? transaction,
  }) async {
    if (person.id == null) {
      throw ArgumentError.notNull('person.id');
    }

    var $person = person.copyWith(organizationId: null);
    await session.db.updateRow<Person>(
      $person,
      columns: [Person.t.organizationId],
      transaction: transaction,
    );
  }

  /// Detaches the relation between this [Person] and the [Company] set in `oldCompany`
  /// by setting the [Person]'s foreign key `oldCompanyId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> oldCompany(
    _isd.DatabaseSession session,
    Person person, {
    _isd.Transaction? transaction,
  }) async {
    if (person.id == null) {
      throw ArgumentError.notNull('person.id');
    }

    var $person = person.copyWith(oldCompanyId: null);
    await session.db.updateRow<Person>(
      $person,
      columns: [Person.t.oldCompanyId],
      transaction: transaction,
    );
  }

  /// Detaches the relation between this [Person] and the [City] set in `city`
  /// by setting the [Person]'s foreign key `cityId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> city(
    _isd.DatabaseSession session,
    Person person, {
    _isd.Transaction? transaction,
  }) async {
    if (person.id == null) {
      throw ArgumentError.notNull('person.id');
    }

    var $person = person.copyWith(cityId: null);
    await session.db.updateRow<Person>(
      $person,
      columns: [Person.t.cityId],
      transaction: transaction,
    );
  }
}
