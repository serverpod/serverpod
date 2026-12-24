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
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_test_server/src/generated/protocol.dart'
    as _ik2mg1i3;

abstract class TokenMetadata
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  TokenMetadata._({
    this.id,
    required this.refreshTokenId,
    this.refreshToken,
    required this.deviceName,
    this.ipAddress,
    this.userAgent,
    this.metadata,
  });

  factory TokenMetadata({
    int? id,
    required _is.UuidValue refreshTokenId,
    _iacs.RefreshToken? refreshToken,
    required String deviceName,
    String? ipAddress,
    String? userAgent,
    String? metadata,
  }) = _TokenMetadataImpl;

  factory TokenMetadata.fromJson(Map<String, dynamic> jsonSerialization) {
    return TokenMetadata(
      id: jsonSerialization['id'] as int?,
      refreshTokenId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['refreshTokenId'],
      ),
      refreshToken: jsonSerialization['refreshToken'] == null
          ? null
          : _ik2mg1i3.Protocol().deserialize<_iacs.RefreshToken>(
              jsonSerialization['refreshToken'],
            ),
      deviceName: jsonSerialization['deviceName'] as String,
      ipAddress: jsonSerialization['ipAddress'] as String?,
      userAgent: jsonSerialization['userAgent'] as String?,
      metadata: jsonSerialization['metadata'] as String?,
    );
  }

  static final t = TokenMetadataTable();

  static const db = TokenMetadataRepository._();

  @override
  int? id;

  _is.UuidValue refreshTokenId;

  /// The [RefreshToken] this metadata belongs to
  _iacs.RefreshToken? refreshToken;

  /// Device information for the token
  String deviceName;

  /// IP address from which the token was created
  String? ipAddress;

  /// User agent string
  String? userAgent;

  /// Additional metadata stored as JSON
  String? metadata;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [TokenMetadata]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  TokenMetadata copyWith({
    int? id,
    _is.UuidValue? refreshTokenId,
    _iacs.RefreshToken? refreshToken =
        const _UndefinedTokenMetadata$refreshToken(),
    String? deviceName,
    String? ipAddress,
    String? userAgent,
    String? metadata,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TokenMetadata',
      if (id != null) 'id': id,
      'refreshTokenId': refreshTokenId.toJson(),
      if (refreshToken != null) 'refreshToken': refreshToken?.toJson(),
      'deviceName': deviceName,
      if (ipAddress != null) 'ipAddress': ipAddress,
      if (userAgent != null) 'userAgent': userAgent,
      if (metadata != null) 'metadata': metadata,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static TokenMetadataInclude include({
    _iacs.RefreshTokenInclude? refreshToken,
  }) {
    return TokenMetadataInclude._(refreshToken: refreshToken);
  }

  static TokenMetadataIncludeList includeList({
    _is.WhereExpressionBuilder<TokenMetadataTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TokenMetadataTable>? orderBy,
    _is.OrderByListBuilder<TokenMetadataTable>? orderByList,
    TokenMetadataInclude? include,
  }) {
    return TokenMetadataIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TokenMetadata.t),
      orderByList: orderByList?.call(TokenMetadata.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedTokenMetadata$refreshToken extends _is.UndefinedSentinel
    implements _iacs.RefreshToken {
  const _UndefinedTokenMetadata$refreshToken();
}

class _TokenMetadataImpl extends TokenMetadata {
  _TokenMetadataImpl({
    int? id,
    required _is.UuidValue refreshTokenId,
    _iacs.RefreshToken? refreshToken,
    required String deviceName,
    String? ipAddress,
    String? userAgent,
    String? metadata,
  }) : super._(
         id: id,
         refreshTokenId: refreshTokenId,
         refreshToken: refreshToken,
         deviceName: deviceName,
         ipAddress: ipAddress,
         userAgent: userAgent,
         metadata: metadata,
       );

  /// Returns a shallow copy of this [TokenMetadata]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  TokenMetadata copyWith({
    Object? id = _Undefined,
    _is.UuidValue? refreshTokenId,
    _iacs.RefreshToken? refreshToken =
        const _UndefinedTokenMetadata$refreshToken(),
    String? deviceName,
    Object? ipAddress = _Undefined,
    Object? userAgent = _Undefined,
    Object? metadata = _Undefined,
  }) {
    return TokenMetadata(
      id: id is int? ? id : this.id,
      refreshTokenId: refreshTokenId ?? this.refreshTokenId,
      refreshToken: refreshToken is _is.UndefinedSentinel
          ? this.refreshToken?.copyWith()
          : refreshToken,
      deviceName: deviceName ?? this.deviceName,
      ipAddress: ipAddress is String? ? ipAddress : this.ipAddress,
      userAgent: userAgent is String? ? userAgent : this.userAgent,
      metadata: metadata is String? ? metadata : this.metadata,
    );
  }
}

class TokenMetadataUpdateTable extends _is.UpdateTable<TokenMetadataTable> {
  TokenMetadataUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> refreshTokenId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.refreshTokenId,
    value,
  );

  _is.ColumnValue<String, String> deviceName(String value) => _is.ColumnValue(
    table.deviceName,
    value,
  );

  _is.ColumnValue<String, String> ipAddress(String? value) => _is.ColumnValue(
    table.ipAddress,
    value,
  );

  _is.ColumnValue<String, String> userAgent(String? value) => _is.ColumnValue(
    table.userAgent,
    value,
  );

  _is.ColumnValue<String, String> metadata(String? value) => _is.ColumnValue(
    table.metadata,
    value,
  );
}

class TokenMetadataTable extends _is.Table<int?> {
  TokenMetadataTable({super.tableRelation})
    : super(tableName: 'token_metadata') {
    updateTable = TokenMetadataUpdateTable(this);
    refreshTokenId = _is.ColumnUuid(
      'refreshTokenId',
      this,
    );
    deviceName = _is.ColumnString(
      'deviceName',
      this,
    );
    ipAddress = _is.ColumnString(
      'ipAddress',
      this,
    );
    userAgent = _is.ColumnString(
      'userAgent',
      this,
    );
    metadata = _is.ColumnString(
      'metadata',
      this,
    );
  }

  late final TokenMetadataUpdateTable updateTable;

  late final _is.ColumnUuid refreshTokenId;

  /// The [RefreshToken] this metadata belongs to
  _iacs.RefreshTokenTable? _refreshToken;

  /// Device information for the token
  late final _is.ColumnString deviceName;

  /// IP address from which the token was created
  late final _is.ColumnString ipAddress;

  /// User agent string
  late final _is.ColumnString userAgent;

  /// Additional metadata stored as JSON
  late final _is.ColumnString metadata;

  _iacs.RefreshTokenTable get refreshToken {
    if (_refreshToken != null) return _refreshToken!;
    _refreshToken = _is.createRelationTable(
      relationFieldName: 'refreshToken',
      field: TokenMetadata.t.refreshTokenId,
      foreignField: _iacs.RefreshToken.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iacs.RefreshTokenTable(tableRelation: foreignTableRelation),
    );
    return _refreshToken!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    refreshTokenId,
    deviceName,
    ipAddress,
    userAgent,
    metadata,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'refreshToken') {
      return refreshToken;
    }
    return null;
  }
}

class TokenMetadataInclude extends _is.IncludeObject {
  TokenMetadataInclude._({_iacs.RefreshTokenInclude? refreshToken}) {
    _refreshToken = refreshToken;
  }

  _iacs.RefreshTokenInclude? _refreshToken;

  @override
  Map<String, _is.Include?> get includes => {'refreshToken': _refreshToken};

  @override
  _is.Table<int?> get table => TokenMetadata.t;
}

class TokenMetadataIncludeList extends _is.IncludeList {
  TokenMetadataIncludeList._({
    _is.WhereExpressionBuilder<TokenMetadataTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(TokenMetadata.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => TokenMetadata.t;
}

class TokenMetadataRepository {
  const TokenMetadataRepository._();

  final attachRow = const TokenMetadataAttachRowRepository._();

  /// Returns a list of [TokenMetadata]s matching the given query parameters.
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
  Future<List<TokenMetadata>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TokenMetadataTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TokenMetadataTable>? orderBy,
    _is.OrderByListBuilder<TokenMetadataTable>? orderByList,
    _is.Transaction? transaction,
    TokenMetadataInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<TokenMetadata>(
      table: TokenMetadata.t,
      where: where?.call(TokenMetadata.t),
      orderBy: orderBy?.call(TokenMetadata.t),
      orderByList: orderByList?.call(TokenMetadata.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [TokenMetadata]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `TokenMetadata.t`.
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
  _ida.Stream<List<TokenMetadata>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TokenMetadataTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TokenMetadataTable>? orderBy,
    _is.OrderByListBuilder<TokenMetadataTable>? orderByList,
    TokenMetadataInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<TokenMetadata>(
      table: TokenMetadata.t,
      where: where?.call(TokenMetadata.t),
      orderBy: orderBy?.call(TokenMetadata.t),
      orderByList: orderByList?.call(TokenMetadata.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [TokenMetadata] matching the given query parameters.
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
  Future<TokenMetadata?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TokenMetadataTable>? where,
    int? offset,
    _is.OrderByBuilder<TokenMetadataTable>? orderBy,
    _is.OrderByListBuilder<TokenMetadataTable>? orderByList,
    _is.Transaction? transaction,
    TokenMetadataInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<TokenMetadata>(
      table: TokenMetadata.t,
      where: where?.call(TokenMetadata.t),
      orderBy: orderBy?.call(TokenMetadata.t),
      orderByList: orderByList?.call(TokenMetadata.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [TokenMetadata] by its [id] or null if no such row exists.
  Future<TokenMetadata?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    TokenMetadataInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<TokenMetadata>(
      id,
      table: TokenMetadata.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [TokenMetadata]s in the list and returns the inserted rows.
  ///
  /// The returned [TokenMetadata]s will have their `id` fields set.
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
  Future<List<TokenMetadata>> insert(
    _is.DatabaseSession session,
    List<TokenMetadata> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<TokenMetadata>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [TokenMetadata] and returns the inserted row.
  ///
  /// The returned [TokenMetadata] will have its `id` field set.
  Future<TokenMetadata> insertRow(
    _is.DatabaseSession session,
    TokenMetadata row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<TokenMetadata>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [TokenMetadata]s in the list and returns the resulting rows.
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
  /// The returned [TokenMetadata]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TokenMetadata>> upsert(
    _is.DatabaseSession session,
    List<TokenMetadata> rows, {
    required _is.ColumnSelections<TokenMetadataTable> conflictColumns,
    _is.ColumnSelections<TokenMetadataTable>? updateColumns,
    _is.WhereExpressionBuilder<TokenMetadataTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<TokenMetadata>(
      rows,
      conflictColumns: conflictColumns(TokenMetadata.t),
      updateColumns: updateColumns?.call(TokenMetadata.t),
      updateWhere: updateWhere?.call(TokenMetadata.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [TokenMetadata] and returns the resulting row.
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
  /// The returned [TokenMetadata] will have its `id` field set.
  Future<TokenMetadata?> upsertRow(
    _is.DatabaseSession session,
    TokenMetadata row, {
    required _is.ColumnSelections<TokenMetadataTable> conflictColumns,
    _is.ColumnSelections<TokenMetadataTable>? updateColumns,
    _is.WhereExpressionBuilder<TokenMetadataTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<TokenMetadata>(
      row,
      conflictColumns: conflictColumns(TokenMetadata.t),
      updateColumns: updateColumns?.call(TokenMetadata.t),
      updateWhere: updateWhere?.call(TokenMetadata.t),
      transaction: transaction,
    );
  }

  /// Updates all [TokenMetadata]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TokenMetadata>> update(
    _is.DatabaseSession session,
    List<TokenMetadata> rows, {
    _is.ColumnSelections<TokenMetadataTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<TokenMetadata>(
      rows,
      columns: columns?.call(TokenMetadata.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [TokenMetadata]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<TokenMetadata> updateRow(
    _is.DatabaseSession session,
    TokenMetadata row, {
    _is.ColumnSelections<TokenMetadataTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<TokenMetadata>(
      row,
      columns: columns?.call(TokenMetadata.t),
      transaction: transaction,
    );
  }

  /// Updates a single [TokenMetadata] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<TokenMetadata?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<TokenMetadataUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<TokenMetadata>(
      id,
      table: TokenMetadata.t,
      columnValues: columnValues(TokenMetadata.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [TokenMetadata]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TokenMetadata>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<TokenMetadataUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<TokenMetadataTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TokenMetadataTable>? orderBy,
    _is.OrderByListBuilder<TokenMetadataTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<TokenMetadata>(
      table: TokenMetadata.t,
      columnValues: columnValues(TokenMetadata.t.updateTable),
      where: where(TokenMetadata.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TokenMetadata.t),
      orderByList: orderByList?.call(TokenMetadata.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [TokenMetadata]s in the list and returns the deleted rows.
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
  Future<List<TokenMetadata>> delete(
    _is.DatabaseSession session,
    List<TokenMetadata> rows, {
    _is.OrderByBuilder<TokenMetadataTable>? orderBy,
    _is.OrderByListBuilder<TokenMetadataTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<TokenMetadata>(
      rows,
      orderBy: orderBy?.call(TokenMetadata.t),
      orderByList: orderByList?.call(TokenMetadata.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [TokenMetadata].
  Future<TokenMetadata> deleteRow(
    _is.DatabaseSession session,
    TokenMetadata row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<TokenMetadata>(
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
  Future<List<TokenMetadata>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TokenMetadataTable> where,
    _is.OrderByBuilder<TokenMetadataTable>? orderBy,
    _is.OrderByListBuilder<TokenMetadataTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<TokenMetadata>(
      table: TokenMetadata.t,
      where: where(TokenMetadata.t),
      orderBy: orderBy?.call(TokenMetadata.t),
      orderByList: orderByList?.call(TokenMetadata.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TokenMetadataTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<TokenMetadata>(
      table: TokenMetadata.t,
      where: where?.call(TokenMetadata.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [TokenMetadata] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TokenMetadataTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<TokenMetadata>(
      table: TokenMetadata.t,
      where: where(TokenMetadata.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class TokenMetadataAttachRowRepository {
  const TokenMetadataAttachRowRepository._();

  /// Creates a relation between the given [TokenMetadata] and [RefreshToken]
  /// by setting the [TokenMetadata]'s foreign key `refreshTokenId` to refer to the [RefreshToken].
  Future<void> refreshToken(
    _is.DatabaseSession session,
    TokenMetadata tokenMetadata,
    _iacs.RefreshToken refreshToken, {
    _is.Transaction? transaction,
  }) async {
    if (tokenMetadata.id == null) {
      throw ArgumentError.notNull('tokenMetadata.id');
    }
    if (refreshToken.id == null) {
      throw ArgumentError.notNull('refreshToken.id');
    }

    var $tokenMetadata = tokenMetadata.copyWith(
      refreshTokenId: refreshToken.id,
    );
    await session.db.updateRow<TokenMetadata>(
      $tokenMetadata,
      columns: [TokenMetadata.t.refreshTokenId],
      transaction: transaction,
    );
  }
}
