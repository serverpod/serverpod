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
import 'dart:typed_data' as _idt;

import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:serverpod_database/serverpod_database.dart' as _isd;
import 'package:serverpod_offline_sync_test_client/src/protocol/protocol.dart'
    as _imkb9kra;

import 'sync_document.dart' as _ix6xayzv;
import 'types.dart' as _iwxwszsz;
import 'types_enum.dart' as _ire5m5mj;

abstract class Types
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  Types._({
    this.id,
    this.spaceId,
    required this.aBool,
    required this.aDateTime,
    required this.aText,
    required this.anInt,
    required this.anInt64,
    required this.aReal,
    required this.aBlob,
    this.anEnum,
    this.optionalText,
    this.optionalUuid,
    this.parentId,
    this.parent,
    this.jsonDocument,
    this.jsonbDocument,
    this.jsonbNumbers,
  });

  factory Types({
    _isc.UuidValue? id,
    int? spaceId,
    required bool aBool,
    required DateTime aDateTime,
    required String aText,
    required int anInt,
    required BigInt anInt64,
    required double aReal,
    required _idt.ByteData aBlob,
    _ire5m5mj.TypesEnum? anEnum,
    String? optionalText,
    _isc.UuidValue? optionalUuid,
    _isc.UuidValue? parentId,
    _iwxwszsz.Types? parent,
    _ix6xayzv.SyncDocument? jsonDocument,
    _ix6xayzv.SyncDocument? jsonbDocument,
    List<int>? jsonbNumbers,
  }) = _TypesImpl;

  factory Types.fromJson(Map<String, dynamic> jsonSerialization) {
    return Types(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      aBool: _isc.BoolJsonExtension.fromJson(jsonSerialization['aBool']),
      aDateTime: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['aDateTime'],
      ),
      aText: jsonSerialization['aText'] as String,
      anInt: jsonSerialization['anInt'] as int,
      anInt64: _isc.BigIntJsonExtension.fromJson(jsonSerialization['anInt64']),
      aReal: (jsonSerialization['aReal'] as num).toDouble(),
      aBlob: _isc.ByteDataJsonExtension.fromJson(jsonSerialization['aBlob']),
      anEnum: jsonSerialization['anEnum'] == null
          ? null
          : _ire5m5mj.TypesEnum.fromJson((jsonSerialization['anEnum'] as int)),
      optionalText: jsonSerialization['optionalText'] as String?,
      optionalUuid: jsonSerialization['optionalUuid'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['optionalUuid'],
            ),
      parentId: jsonSerialization['parentId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['parentId']),
      parent: jsonSerialization['parent'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<_iwxwszsz.Types>(
              jsonSerialization['parent'],
            ),
      jsonDocument: jsonSerialization['jsonDocument'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<_ix6xayzv.SyncDocument>(
              jsonSerialization['jsonDocument'],
            ),
      jsonbDocument: jsonSerialization['jsonbDocument'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<_ix6xayzv.SyncDocument>(
              jsonSerialization['jsonbDocument'],
            ),
      jsonbNumbers: jsonSerialization['jsonbNumbers'] == null
          ? null
          : _imkb9kra.Protocol().deserialize<List<int>>(
              jsonSerialization['jsonbNumbers'],
            ),
    );
  }

  static final t = TypesTable();

  static const db = TypesRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  bool aBool;

  DateTime aDateTime;

  String aText;

  int anInt;

  BigInt anInt64;

  double aReal;

  _idt.ByteData aBlob;

  _ire5m5mj.TypesEnum? anEnum;

  String? optionalText;

  _isc.UuidValue? optionalUuid;

  _isc.UuidValue? parentId;

  _iwxwszsz.Types? parent;

  _ix6xayzv.SyncDocument? jsonDocument;

  _ix6xayzv.SyncDocument? jsonbDocument;

  List<int>? jsonbNumbers;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Types]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Types copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    bool? aBool,
    DateTime? aDateTime,
    String? aText,
    int? anInt,
    BigInt? anInt64,
    double? aReal,
    _idt.ByteData? aBlob,
    _ire5m5mj.TypesEnum? anEnum,
    String? optionalText,
    _isc.UuidValue? optionalUuid = const _isc.$UndefinedUuidValue(),
    _isc.UuidValue? parentId = const _isc.$UndefinedUuidValue(),
    _iwxwszsz.Types? parent = const _UndefinedTypes$parent(),
    _ix6xayzv.SyncDocument? jsonDocument = const _UndefinedTypes$jsonDocument(),
    _ix6xayzv.SyncDocument? jsonbDocument =
        const _UndefinedTypes$jsonDocument(),
    List<int>? jsonbNumbers = const _isc.$UndefinedList<int>(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Types',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'aBool': aBool,
      'aDateTime': aDateTime.toJson(),
      'aText': aText,
      'anInt': anInt,
      'anInt64': anInt64.toJson(),
      'aReal': aReal,
      'aBlob': aBlob.toJson(),
      if (anEnum != null) 'anEnum': anEnum?.toJson(),
      if (optionalText != null) 'optionalText': optionalText,
      if (optionalUuid != null) 'optionalUuid': optionalUuid?.toJson(),
      if (parentId != null) 'parentId': parentId?.toJson(),
      if (parent != null) 'parent': parent?.toJson(),
      if (jsonDocument != null) 'jsonDocument': jsonDocument?.toJson(),
      if (jsonbDocument != null) 'jsonbDocument': jsonbDocument?.toJson(),
      if (jsonbNumbers != null) 'jsonbNumbers': jsonbNumbers?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Types',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'aBool': aBool,
      'aDateTime': aDateTime.toJson(),
      'aText': aText,
      'anInt': anInt,
      'anInt64': anInt64.toJson(),
      'aReal': aReal,
      'aBlob': aBlob.toJson(),
      if (anEnum != null) 'anEnum': anEnum?.toJson(),
      if (optionalText != null) 'optionalText': optionalText,
      if (optionalUuid != null) 'optionalUuid': optionalUuid?.toJson(),
      if (parentId != null) 'parentId': parentId?.toJson(),
      if (parent != null) 'parent': parent?.toJsonForProtocol(),
      if (jsonDocument != null)
        'jsonDocument': jsonDocument?.toJsonForProtocol(),
      if (jsonbDocument != null)
        'jsonbDocument': jsonbDocument?.toJsonForProtocol(),
      if (jsonbNumbers != null) 'jsonbNumbers': jsonbNumbers?.toJson(),
    };
  }

  static TypesInclude include({_iwxwszsz.TypesInclude? parent}) {
    return TypesInclude._(parent: parent);
  }

  static TypesIncludeList includeList({
    _isd.WhereExpressionBuilder<TypesTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<TypesTable>? orderBy,
    _isd.OrderByListBuilder<TypesTable>? orderByList,
    TypesInclude? include,
  }) {
    return TypesIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Types.t),
      orderByList: orderByList?.call(Types.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedTypes$parent extends _isc.UndefinedSentinel
    implements _iwxwszsz.Types {
  const _UndefinedTypes$parent();
}

class _UndefinedTypes$jsonDocument extends _isc.UndefinedSentinel
    implements _ix6xayzv.SyncDocument {
  const _UndefinedTypes$jsonDocument();
}

class _TypesImpl extends Types {
  _TypesImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required bool aBool,
    required DateTime aDateTime,
    required String aText,
    required int anInt,
    required BigInt anInt64,
    required double aReal,
    required _idt.ByteData aBlob,
    _ire5m5mj.TypesEnum? anEnum,
    String? optionalText,
    _isc.UuidValue? optionalUuid,
    _isc.UuidValue? parentId,
    _iwxwszsz.Types? parent,
    _ix6xayzv.SyncDocument? jsonDocument,
    _ix6xayzv.SyncDocument? jsonbDocument,
    List<int>? jsonbNumbers,
  }) : super._(
         id: id,
         spaceId: spaceId,
         aBool: aBool,
         aDateTime: aDateTime,
         aText: aText,
         anInt: anInt,
         anInt64: anInt64,
         aReal: aReal,
         aBlob: aBlob,
         anEnum: anEnum,
         optionalText: optionalText,
         optionalUuid: optionalUuid,
         parentId: parentId,
         parent: parent,
         jsonDocument: jsonDocument,
         jsonbDocument: jsonbDocument,
         jsonbNumbers: jsonbNumbers,
       );

  /// Returns a shallow copy of this [Types]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Types copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    bool? aBool,
    DateTime? aDateTime,
    String? aText,
    int? anInt,
    BigInt? anInt64,
    double? aReal,
    _idt.ByteData? aBlob,
    Object? anEnum = _Undefined,
    Object? optionalText = _Undefined,
    _isc.UuidValue? optionalUuid = const _isc.$UndefinedUuidValue(),
    _isc.UuidValue? parentId = const _isc.$UndefinedUuidValue(),
    _iwxwszsz.Types? parent = const _UndefinedTypes$parent(),
    _ix6xayzv.SyncDocument? jsonDocument = const _UndefinedTypes$jsonDocument(),
    _ix6xayzv.SyncDocument? jsonbDocument =
        const _UndefinedTypes$jsonDocument(),
    List<int>? jsonbNumbers = const _isc.$UndefinedList<int>(),
  }) {
    return Types(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      aBool: aBool ?? this.aBool,
      aDateTime: aDateTime ?? this.aDateTime,
      aText: aText ?? this.aText,
      anInt: anInt ?? this.anInt,
      anInt64: anInt64 ?? this.anInt64,
      aReal: aReal ?? this.aReal,
      aBlob: aBlob ?? this.aBlob.clone(),
      anEnum: anEnum is _ire5m5mj.TypesEnum? ? anEnum : this.anEnum,
      optionalText: optionalText is String? ? optionalText : this.optionalText,
      optionalUuid: optionalUuid is _isc.UndefinedSentinel
          ? this.optionalUuid
          : optionalUuid,
      parentId: parentId is _isc.UndefinedSentinel ? this.parentId : parentId,
      parent: parent is _isc.UndefinedSentinel
          ? this.parent?.copyWith()
          : parent,
      jsonDocument: jsonDocument is _isc.UndefinedSentinel
          ? this.jsonDocument?.copyWith()
          : jsonDocument,
      jsonbDocument: jsonbDocument is _isc.UndefinedSentinel
          ? this.jsonbDocument?.copyWith()
          : jsonbDocument,
      jsonbNumbers: jsonbNumbers is _isc.UndefinedSentinel
          ? this.jsonbNumbers?.map((e0) => e0).toList()
          : jsonbNumbers,
    );
  }
}

class TypesUpdateTable extends _isd.UpdateTable<TypesTable> {
  TypesUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<bool, bool> aBool(bool value) => _isd.ColumnValue(
    table.aBool,
    value,
  );

  _isd.ColumnValue<DateTime, DateTime> aDateTime(DateTime value) =>
      _isd.ColumnValue(
        table.aDateTime,
        value,
      );

  _isd.ColumnValue<String, String> aText(String value) => _isd.ColumnValue(
    table.aText,
    value,
  );

  _isd.ColumnValue<int, int> anInt(int value) => _isd.ColumnValue(
    table.anInt,
    value,
  );

  _isd.ColumnValue<BigInt, BigInt> anInt64(BigInt value) => _isd.ColumnValue(
    table.anInt64,
    value,
  );

  _isd.ColumnValue<double, double> aReal(double value) => _isd.ColumnValue(
    table.aReal,
    value,
  );

  _isd.ColumnValue<_idt.ByteData, _idt.ByteData> aBlob(_idt.ByteData value) =>
      _isd.ColumnValue(
        table.aBlob,
        value,
      );

  _isd.ColumnValue<_ire5m5mj.TypesEnum, _ire5m5mj.TypesEnum> anEnum(
    _ire5m5mj.TypesEnum? value,
  ) => _isd.ColumnValue(
    table.anEnum,
    value,
  );

  _isd.ColumnValue<String, String> optionalText(String? value) =>
      _isd.ColumnValue(
        table.optionalText,
        value,
      );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> optionalUuid(
    _isc.UuidValue? value,
  ) => _isd.ColumnValue(
    table.optionalUuid,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> parentId(
    _isc.UuidValue? value,
  ) => _isd.ColumnValue(
    table.parentId,
    value,
  );

  _isd.ColumnValue<_ix6xayzv.SyncDocument, _ix6xayzv.SyncDocument> jsonDocument(
    _ix6xayzv.SyncDocument? value,
  ) => _isd.ColumnValue(
    table.jsonDocument,
    value,
  );

  _isd.ColumnValue<_ix6xayzv.SyncDocument, _ix6xayzv.SyncDocument>
  jsonbDocument(_ix6xayzv.SyncDocument? value) => _isd.ColumnValue(
    table.jsonbDocument,
    value,
  );

  _isd.ColumnValue<List<int>, List<int>> jsonbNumbers(List<int>? value) =>
      _isd.ColumnValue(
        table.jsonbNumbers,
        value,
      );
}

class TypesTable extends _isd.Table<_isc.UuidValue?> {
  TypesTable({super.tableRelation}) : super(tableName: 'types') {
    updateTable = TypesUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    aBool = _isd.ColumnBool(
      'aBool',
      this,
    );
    aDateTime = _isd.ColumnDateTime(
      'aDateTime',
      this,
    );
    aText = _isd.ColumnString(
      'aText',
      this,
    );
    anInt = _isd.ColumnInt(
      'anInt',
      this,
    );
    anInt64 = _isd.ColumnBigInt(
      'anInt64',
      this,
    );
    aReal = _isd.ColumnDouble(
      'aReal',
      this,
    );
    aBlob = _isd.ColumnByteData(
      'aBlob',
      this,
    );
    anEnum = _isd.ColumnEnum(
      'anEnum',
      this,
      _isd.EnumSerialization.byIndex,
    );
    optionalText = _isd.ColumnString(
      'optionalText',
      this,
    );
    optionalUuid = _isd.ColumnUuid(
      'optionalUuid',
      this,
    );
    parentId = _isd.ColumnUuid(
      'parentId',
      this,
    );
    jsonDocument = _isd.ColumnSerializable<_ix6xayzv.SyncDocument>(
      'jsonDocument',
      this,
    );
    jsonbDocument = _isd.ColumnStructured<_ix6xayzv.SyncDocument>(
      'jsonbDocument',
      this,
    );
    jsonbNumbers = _isd.ColumnStructured<List<int>>(
      'jsonbNumbers',
      this,
    );
  }

  late final TypesUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnBool aBool;

  late final _isd.ColumnDateTime aDateTime;

  late final _isd.ColumnString aText;

  late final _isd.ColumnInt anInt;

  late final _isd.ColumnBigInt anInt64;

  late final _isd.ColumnDouble aReal;

  late final _isd.ColumnByteData aBlob;

  late final _isd.ColumnEnum<_ire5m5mj.TypesEnum> anEnum;

  late final _isd.ColumnString optionalText;

  late final _isd.ColumnUuid optionalUuid;

  late final _isd.ColumnUuid parentId;

  _iwxwszsz.TypesTable? _parent;

  late final _isd.ColumnSerializable<_ix6xayzv.SyncDocument> jsonDocument;

  late final _isd.ColumnStructured<_ix6xayzv.SyncDocument> jsonbDocument;

  late final _isd.ColumnStructured<List<int>> jsonbNumbers;

  _iwxwszsz.TypesTable get parent {
    if (_parent != null) return _parent!;
    _parent = _isd.createRelationTable(
      relationFieldName: 'parent',
      field: Types.t.parentId,
      foreignField: _iwxwszsz.Types.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iwxwszsz.TypesTable(tableRelation: foreignTableRelation),
    );
    return _parent!;
  }

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    aBool,
    aDateTime,
    aText,
    anInt,
    anInt64,
    aReal,
    aBlob,
    anEnum,
    optionalText,
    optionalUuid,
    parentId,
    jsonDocument,
    jsonbDocument,
    jsonbNumbers,
  ];

  @override
  _isd.Table? getRelationTable(String relationField) {
    if (relationField == 'parent') {
      return parent;
    }
    return null;
  }
}

class TypesInclude extends _isd.IncludeObject {
  TypesInclude._({_iwxwszsz.TypesInclude? parent}) {
    _parent = parent;
  }

  _iwxwszsz.TypesInclude? _parent;

  @override
  Map<String, _isd.Include?> get includes => {'parent': _parent};

  @override
  _isd.Table<_isc.UuidValue?> get table => Types.t;
}

class TypesIncludeList extends _isd.IncludeList {
  TypesIncludeList._({
    _isd.WhereExpressionBuilder<TypesTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Types.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Types.t;
}

class TypesRepository {
  const TypesRepository._();

  final attachRow = const TypesAttachRowRepository._();

  final detachRow = const TypesDetachRowRepository._();

  /// Returns a list of [Types]s matching the given query parameters.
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
  Future<List<Types>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<TypesTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<TypesTable>? orderBy,
    _isd.OrderByListBuilder<TypesTable>? orderByList,
    _isd.Transaction? transaction,
    TypesInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Types>(
      table: Types.t,
      where: where?.call(Types.t),
      orderBy: orderBy?.call(Types.t),
      orderByList: orderByList?.call(Types.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Types]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Types.t`.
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
  _ida.Stream<List<Types>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<TypesTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<TypesTable>? orderBy,
    _isd.OrderByListBuilder<TypesTable>? orderByList,
    TypesInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Types>(
      table: Types.t,
      where: where?.call(Types.t),
      orderBy: orderBy?.call(Types.t),
      orderByList: orderByList?.call(Types.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Types] matching the given query parameters.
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
  Future<Types?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<TypesTable>? where,
    int? offset,
    _isd.OrderByBuilder<TypesTable>? orderBy,
    _isd.OrderByListBuilder<TypesTable>? orderByList,
    _isd.Transaction? transaction,
    TypesInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Types>(
      table: Types.t,
      where: where?.call(Types.t),
      orderBy: orderBy?.call(Types.t),
      orderByList: orderByList?.call(Types.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Types] by its [id] or null if no such row exists.
  Future<Types?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    TypesInclude? include,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Types>(
      id,
      table: Types.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Types]s in the list and returns the inserted rows.
  ///
  /// The returned [Types]s will have their `id` fields set.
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
  Future<List<Types>> insert(
    _isd.DatabaseSession session,
    List<Types> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Types>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Types] and returns the inserted row.
  ///
  /// The returned [Types] will have its `id` field set.
  Future<Types> insertRow(
    _isd.DatabaseSession session,
    Types row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<Types>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Types]s in the list and returns the resulting rows.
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
  /// The returned [Types]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Types>> upsert(
    _isd.DatabaseSession session,
    List<Types> rows, {
    required _isd.ColumnSelections<TypesTable> conflictColumns,
    _isd.ColumnSelections<TypesTable>? updateColumns,
    _isd.WhereExpressionBuilder<TypesTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Types>(
      rows,
      conflictColumns: conflictColumns(Types.t),
      updateColumns: updateColumns?.call(Types.t),
      updateWhere: updateWhere?.call(Types.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Types] and returns the resulting row.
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
  /// The returned [Types] will have its `id` field set.
  Future<Types?> upsertRow(
    _isd.DatabaseSession session,
    Types row, {
    required _isd.ColumnSelections<TypesTable> conflictColumns,
    _isd.ColumnSelections<TypesTable>? updateColumns,
    _isd.WhereExpressionBuilder<TypesTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Types>(
      row,
      conflictColumns: conflictColumns(Types.t),
      updateColumns: updateColumns?.call(Types.t),
      updateWhere: updateWhere?.call(Types.t),
      transaction: transaction,
    );
  }

  /// Updates all [Types]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Types>> update(
    _isd.DatabaseSession session,
    List<Types> rows, {
    _isd.ColumnSelections<TypesTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Types>(
      rows,
      columns: columns?.call(Types.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Types]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Types> updateRow(
    _isd.DatabaseSession session,
    Types row, {
    _isd.ColumnSelections<TypesTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<Types>(
      row,
      columns: columns?.call(Types.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Types] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Types?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<TypesUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<Types>(
      id,
      table: Types.t,
      columnValues: columnValues(Types.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Types]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Types>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<TypesUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<TypesTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<TypesTable>? orderBy,
    _isd.OrderByListBuilder<TypesTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Types>(
      table: Types.t,
      columnValues: columnValues(Types.t.updateTable),
      where: where(Types.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Types.t),
      orderByList: orderByList?.call(Types.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Types]s in the list and returns the deleted rows.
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
  Future<List<Types>> delete(
    _isd.DatabaseSession session,
    List<Types> rows, {
    _isd.OrderByBuilder<TypesTable>? orderBy,
    _isd.OrderByListBuilder<TypesTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Types>(
      rows,
      orderBy: orderBy?.call(Types.t),
      orderByList: orderByList?.call(Types.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Types].
  Future<Types> deleteRow(
    _isd.DatabaseSession session,
    Types row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Types>(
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
  Future<List<Types>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<TypesTable> where,
    _isd.OrderByBuilder<TypesTable>? orderBy,
    _isd.OrderByListBuilder<TypesTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Types>(
      table: Types.t,
      where: where(Types.t),
      orderBy: orderBy?.call(Types.t),
      orderByList: orderByList?.call(Types.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<TypesTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<Types>(
      table: Types.t,
      where: where?.call(Types.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Types] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<TypesTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Types>(
      table: Types.t,
      where: where(Types.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class TypesAttachRowRepository {
  const TypesAttachRowRepository._();

  /// Creates a relation between the given [Types] and [Types]
  /// by setting the [Types]'s foreign key `parentId` to refer to the [Types].
  Future<void> parent(
    _isd.DatabaseSession session,
    Types types,
    _iwxwszsz.Types parent, {
    _isd.Transaction? transaction,
  }) async {
    if (types.id == null) {
      throw ArgumentError.notNull('types.id');
    }
    if (parent.id == null) {
      throw ArgumentError.notNull('parent.id');
    }

    var $types = types.copyWith(parentId: parent.id);
    await session.db.updateRow<Types>(
      $types,
      columns: [Types.t.parentId],
      transaction: transaction,
    );
  }
}

class TypesDetachRowRepository {
  const TypesDetachRowRepository._();

  /// Detaches the relation between this [Types] and the [Types] set in `parent`
  /// by setting the [Types]'s foreign key `parentId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> parent(
    _isd.DatabaseSession session,
    Types types, {
    _isd.Transaction? transaction,
  }) async {
    if (types.id == null) {
      throw ArgumentError.notNull('types.id');
    }

    var $types = types.copyWith(parentId: null);
    await session.db.updateRow<Types>(
      $types,
      columns: [Types.t.parentId],
      transaction: transaction,
    );
  }
}
