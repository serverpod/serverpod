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

abstract class Address
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  Address._({
    this.id,
    this.spaceId,
    required this.street,
    this.inhabitantId,
    this.inhabitant,
  });

  factory Address({
    _is.UuidValue? id,
    int? spaceId,
    required String street,
    _is.UuidValue? inhabitantId,
    _iensfz4m.Person? inhabitant,
  }) = _AddressImpl;

  factory Address.fromJson(Map<String, dynamic> jsonSerialization) {
    return Address(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      street: jsonSerialization['street'] as String,
      inhabitantId: jsonSerialization['inhabitantId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['inhabitantId'],
            ),
      inhabitant: jsonSerialization['inhabitant'] == null
          ? null
          : _ixxccm81.Protocol().deserialize<_iensfz4m.Person>(
              jsonSerialization['inhabitant'],
            ),
    );
  }

  static final t = AddressTable();

  static const db = AddressRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String street;

  _is.UuidValue? inhabitantId;

  _iensfz4m.Person? inhabitant;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Address]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Address copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    String? street,
    _is.UuidValue? inhabitantId = const _is.$UndefinedUuidValue(),
    _iensfz4m.Person? inhabitant = const _UndefinedAddress$inhabitant(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Address',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'street': street,
      if (inhabitantId != null) 'inhabitantId': inhabitantId?.toJson(),
      if (inhabitant != null) 'inhabitant': inhabitant?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Address',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'street': street,
      if (inhabitantId != null) 'inhabitantId': inhabitantId?.toJson(),
      if (inhabitant != null) 'inhabitant': inhabitant?.toJsonForProtocol(),
    };
  }

  static AddressInclude include({_iensfz4m.PersonInclude? inhabitant}) {
    return AddressInclude._(inhabitant: inhabitant);
  }

  static AddressIncludeList includeList({
    _is.WhereExpressionBuilder<AddressTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AddressTable>? orderBy,
    _is.OrderByListBuilder<AddressTable>? orderByList,
    AddressInclude? include,
  }) {
    return AddressIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Address.t),
      orderByList: orderByList?.call(Address.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedAddress$inhabitant extends _is.UndefinedSentinel
    implements _iensfz4m.Person {
  const _UndefinedAddress$inhabitant();
}

class _AddressImpl extends Address {
  _AddressImpl({
    _is.UuidValue? id,
    int? spaceId,
    required String street,
    _is.UuidValue? inhabitantId,
    _iensfz4m.Person? inhabitant,
  }) : super._(
         id: id,
         spaceId: spaceId,
         street: street,
         inhabitantId: inhabitantId,
         inhabitant: inhabitant,
       );

  /// Returns a shallow copy of this [Address]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Address copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? street,
    _is.UuidValue? inhabitantId = const _is.$UndefinedUuidValue(),
    _iensfz4m.Person? inhabitant = const _UndefinedAddress$inhabitant(),
  }) {
    return Address(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      street: street ?? this.street,
      inhabitantId: inhabitantId is _is.UndefinedSentinel
          ? this.inhabitantId
          : inhabitantId,
      inhabitant: inhabitant is _is.UndefinedSentinel
          ? this.inhabitant?.copyWith()
          : inhabitant,
    );
  }
}

class AddressUpdateTable extends _is.UpdateTable<AddressTable> {
  AddressUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<String, String> street(String value) => _is.ColumnValue(
    table.street,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> inhabitantId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.inhabitantId,
    value,
  );
}

class AddressTable extends _is.Table<_is.UuidValue?> {
  AddressTable({super.tableRelation}) : super(tableName: 'address') {
    updateTable = AddressUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    street = _is.ColumnString(
      'street',
      this,
    );
    inhabitantId = _is.ColumnUuid(
      'inhabitantId',
      this,
    );
  }

  late final AddressUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  late final _is.ColumnString street;

  late final _is.ColumnUuid inhabitantId;

  _iensfz4m.PersonTable? _inhabitant;

  _iensfz4m.PersonTable get inhabitant {
    if (_inhabitant != null) return _inhabitant!;
    _inhabitant = _is.createRelationTable(
      relationFieldName: 'inhabitant',
      field: Address.t.inhabitantId,
      foreignField: _iensfz4m.Person.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iensfz4m.PersonTable(tableRelation: foreignTableRelation),
    );
    return _inhabitant!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    street,
    inhabitantId,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'inhabitant') {
      return inhabitant;
    }
    return null;
  }
}

class AddressInclude extends _is.IncludeObject {
  AddressInclude._({_iensfz4m.PersonInclude? inhabitant}) {
    _inhabitant = inhabitant;
  }

  _iensfz4m.PersonInclude? _inhabitant;

  @override
  Map<String, _is.Include?> get includes => {'inhabitant': _inhabitant};

  @override
  _is.Table<_is.UuidValue?> get table => Address.t;
}

class AddressIncludeList extends _is.IncludeList {
  AddressIncludeList._({
    _is.WhereExpressionBuilder<AddressTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Address.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => Address.t;
}

class AddressRepository {
  const AddressRepository._();

  final attachRow = const AddressAttachRowRepository._();

  final detachRow = const AddressDetachRowRepository._();

  /// Returns a list of [Address]s matching the given query parameters.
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
  Future<List<Address>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AddressTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AddressTable>? orderBy,
    _is.OrderByListBuilder<AddressTable>? orderByList,
    _is.Transaction? transaction,
    AddressInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Address>(
      table: Address.t,
      where: where?.call(Address.t),
      orderBy: orderBy?.call(Address.t),
      orderByList: orderByList?.call(Address.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Address]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Address.t`.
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
  _ida.Stream<List<Address>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AddressTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AddressTable>? orderBy,
    _is.OrderByListBuilder<AddressTable>? orderByList,
    AddressInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Address>(
      table: Address.t,
      where: where?.call(Address.t),
      orderBy: orderBy?.call(Address.t),
      orderByList: orderByList?.call(Address.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Address] matching the given query parameters.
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
  Future<Address?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AddressTable>? where,
    int? offset,
    _is.OrderByBuilder<AddressTable>? orderBy,
    _is.OrderByListBuilder<AddressTable>? orderByList,
    _is.Transaction? transaction,
    AddressInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Address>(
      table: Address.t,
      where: where?.call(Address.t),
      orderBy: orderBy?.call(Address.t),
      orderByList: orderByList?.call(Address.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Address] by its [id] or null if no such row exists.
  Future<Address?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    AddressInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Address>(
      id,
      table: Address.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Address]s in the list and returns the inserted rows.
  ///
  /// The returned [Address]s will have their `id` fields set.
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
  Future<List<Address>> insert(
    _is.DatabaseSession session,
    List<Address> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Address>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Address] and returns the inserted row.
  ///
  /// The returned [Address] will have its `id` field set.
  Future<Address> insertRow(
    _is.DatabaseSession session,
    Address row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Address>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Address]s in the list and returns the resulting rows.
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
  /// The returned [Address]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Address>> upsert(
    _is.DatabaseSession session,
    List<Address> rows, {
    required _is.ColumnSelections<AddressTable> conflictColumns,
    _is.ColumnSelections<AddressTable>? updateColumns,
    _is.WhereExpressionBuilder<AddressTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Address>(
      rows,
      conflictColumns: conflictColumns(Address.t),
      updateColumns: updateColumns?.call(Address.t),
      updateWhere: updateWhere?.call(Address.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Address] and returns the resulting row.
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
  /// The returned [Address] will have its `id` field set.
  Future<Address?> upsertRow(
    _is.DatabaseSession session,
    Address row, {
    required _is.ColumnSelections<AddressTable> conflictColumns,
    _is.ColumnSelections<AddressTable>? updateColumns,
    _is.WhereExpressionBuilder<AddressTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Address>(
      row,
      conflictColumns: conflictColumns(Address.t),
      updateColumns: updateColumns?.call(Address.t),
      updateWhere: updateWhere?.call(Address.t),
      transaction: transaction,
    );
  }

  /// Updates all [Address]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Address>> update(
    _is.DatabaseSession session,
    List<Address> rows, {
    _is.ColumnSelections<AddressTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Address>(
      rows,
      columns: columns?.call(Address.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Address]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Address> updateRow(
    _is.DatabaseSession session,
    Address row, {
    _is.ColumnSelections<AddressTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Address>(
      row,
      columns: columns?.call(Address.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Address] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Address?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<AddressUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Address>(
      id,
      table: Address.t,
      columnValues: columnValues(Address.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Address]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Address>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<AddressUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<AddressTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AddressTable>? orderBy,
    _is.OrderByListBuilder<AddressTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Address>(
      table: Address.t,
      columnValues: columnValues(Address.t.updateTable),
      where: where(Address.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Address.t),
      orderByList: orderByList?.call(Address.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Address]s in the list and returns the deleted rows.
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
  Future<List<Address>> delete(
    _is.DatabaseSession session,
    List<Address> rows, {
    _is.OrderByBuilder<AddressTable>? orderBy,
    _is.OrderByListBuilder<AddressTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Address>(
      rows,
      orderBy: orderBy?.call(Address.t),
      orderByList: orderByList?.call(Address.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Address].
  Future<Address> deleteRow(
    _is.DatabaseSession session,
    Address row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Address>(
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
  Future<List<Address>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AddressTable> where,
    _is.OrderByBuilder<AddressTable>? orderBy,
    _is.OrderByListBuilder<AddressTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Address>(
      table: Address.t,
      where: where(Address.t),
      orderBy: orderBy?.call(Address.t),
      orderByList: orderByList?.call(Address.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AddressTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Address>(
      table: Address.t,
      where: where?.call(Address.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Address] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AddressTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Address>(
      table: Address.t,
      where: where(Address.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class AddressAttachRowRepository {
  const AddressAttachRowRepository._();

  /// Creates a relation between the given [Address] and [Person]
  /// by setting the [Address]'s foreign key `inhabitantId` to refer to the [Person].
  Future<void> inhabitant(
    _is.DatabaseSession session,
    Address address,
    _iensfz4m.Person inhabitant, {
    _is.Transaction? transaction,
  }) async {
    if (address.id == null) {
      throw ArgumentError.notNull('address.id');
    }
    if (inhabitant.id == null) {
      throw ArgumentError.notNull('inhabitant.id');
    }

    var $address = address.copyWith(inhabitantId: inhabitant.id);
    await session.db.updateRow<Address>(
      $address,
      columns: [Address.t.inhabitantId],
      transaction: transaction,
    );
  }
}

class AddressDetachRowRepository {
  const AddressDetachRowRepository._();

  /// Detaches the relation between this [Address] and the [Person] set in `inhabitant`
  /// by setting the [Address]'s foreign key `inhabitantId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> inhabitant(
    _is.DatabaseSession session,
    Address address, {
    _is.Transaction? transaction,
  }) async {
    if (address.id == null) {
      throw ArgumentError.notNull('address.id');
    }

    var $address = address.copyWith(inhabitantId: null);
    await session.db.updateRow<Address>(
      $address,
      columns: [Address.t.inhabitantId],
      transaction: transaction,
    );
  }
}
