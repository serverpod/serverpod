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

/// Database entity for storing hashed verification codes used in challenge-based
/// authentication flows.
abstract class SecretChallenge
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  SecretChallenge._({
    this.id,
    required this.challengeCodeHash,
  });

  factory SecretChallenge({
    _is.UuidValue? id,
    required String challengeCodeHash,
  }) = _SecretChallengeImpl;

  factory SecretChallenge.fromJson(Map<String, dynamic> jsonSerialization) {
    return SecretChallenge(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      challengeCodeHash: jsonSerialization['challengeCodeHash'] as String,
    );
  }

  static final t = SecretChallengeTable();

  static const db = SecretChallengeRepository._();

  @override
  _is.UuidValue? id;

  /// The hash of the challenge code sent to the user.
  ///
  /// Stored in PHC format: $argon2id$v=19$m={memory},t={iterations},p={lanes}${base64Salt}${base64Hash}
  String challengeCodeHash;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [SecretChallenge]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  SecretChallenge copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    String? challengeCodeHash,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod_auth_idp.SecretChallenge',
      if (id != null) 'id': id?.toJson(),
      'challengeCodeHash': challengeCodeHash,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static SecretChallengeInclude include() {
    return SecretChallengeInclude._();
  }

  static SecretChallengeIncludeList includeList({
    _is.WhereExpressionBuilder<SecretChallengeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SecretChallengeTable>? orderBy,
    _is.OrderByListBuilder<SecretChallengeTable>? orderByList,
    SecretChallengeInclude? include,
  }) {
    return SecretChallengeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SecretChallenge.t),
      orderByList: orderByList?.call(SecretChallenge.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _SecretChallengeImpl extends SecretChallenge {
  _SecretChallengeImpl({
    _is.UuidValue? id,
    required String challengeCodeHash,
  }) : super._(
         id: id,
         challengeCodeHash: challengeCodeHash,
       );

  /// Returns a shallow copy of this [SecretChallenge]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  SecretChallenge copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    String? challengeCodeHash,
  }) {
    return SecretChallenge(
      id: id is _is.UndefinedSentinel ? this.id : id,
      challengeCodeHash: challengeCodeHash ?? this.challengeCodeHash,
    );
  }
}

class SecretChallengeUpdateTable extends _is.UpdateTable<SecretChallengeTable> {
  SecretChallengeUpdateTable(super.table);

  _is.ColumnValue<String, String> challengeCodeHash(String value) =>
      _is.ColumnValue(
        table.challengeCodeHash,
        value,
      );
}

class SecretChallengeTable extends _is.Table<_is.UuidValue?> {
  SecretChallengeTable({super.tableRelation})
    : super(tableName: 'serverpod_auth_idp_secret_challenge') {
    updateTable = SecretChallengeUpdateTable(this);
    challengeCodeHash = _is.ColumnString(
      'challengeCodeHash',
      this,
    );
  }

  late final SecretChallengeUpdateTable updateTable;

  /// The hash of the challenge code sent to the user.
  ///
  /// Stored in PHC format: $argon2id$v=19$m={memory},t={iterations},p={lanes}${base64Salt}${base64Hash}
  late final _is.ColumnString challengeCodeHash;

  @override
  List<_is.Column> get columns => [
    id,
    challengeCodeHash,
  ];
}

class SecretChallengeInclude extends _is.IncludeObject {
  SecretChallengeInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => SecretChallenge.t;
}

class SecretChallengeIncludeList extends _is.IncludeList {
  SecretChallengeIncludeList._({
    _is.WhereExpressionBuilder<SecretChallengeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SecretChallenge.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => SecretChallenge.t;
}

class SecretChallengeRepository {
  const SecretChallengeRepository._();

  /// Returns a list of [SecretChallenge]s matching the given query parameters.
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
  Future<List<SecretChallenge>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SecretChallengeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SecretChallengeTable>? orderBy,
    _is.OrderByListBuilder<SecretChallengeTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SecretChallenge>(
      table: SecretChallenge.t,
      where: where?.call(SecretChallenge.t),
      orderBy: orderBy?.call(SecretChallenge.t),
      orderByList: orderByList?.call(SecretChallenge.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SecretChallenge]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SecretChallenge.t`.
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
  _ida.Stream<List<SecretChallenge>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SecretChallengeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SecretChallengeTable>? orderBy,
    _is.OrderByListBuilder<SecretChallengeTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SecretChallenge>(
      table: SecretChallenge.t,
      where: where?.call(SecretChallenge.t),
      orderBy: orderBy?.call(SecretChallenge.t),
      orderByList: orderByList?.call(SecretChallenge.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SecretChallenge] matching the given query parameters.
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
  Future<SecretChallenge?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SecretChallengeTable>? where,
    int? offset,
    _is.OrderByBuilder<SecretChallengeTable>? orderBy,
    _is.OrderByListBuilder<SecretChallengeTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SecretChallenge>(
      table: SecretChallenge.t,
      where: where?.call(SecretChallenge.t),
      orderBy: orderBy?.call(SecretChallenge.t),
      orderByList: orderByList?.call(SecretChallenge.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SecretChallenge] by its [id] or null if no such row exists.
  Future<SecretChallenge?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SecretChallenge>(
      id,
      table: SecretChallenge.t,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SecretChallenge]s in the list and returns the inserted rows.
  ///
  /// The returned [SecretChallenge]s will have their `id` fields set.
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
  Future<List<SecretChallenge>> insert(
    _is.DatabaseSession session,
    List<SecretChallenge> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SecretChallenge>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SecretChallenge] and returns the inserted row.
  ///
  /// The returned [SecretChallenge] will have its `id` field set.
  Future<SecretChallenge> insertRow(
    _is.DatabaseSession session,
    SecretChallenge row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<SecretChallenge>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [SecretChallenge]s in the list and returns the resulting rows.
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
  /// The returned [SecretChallenge]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SecretChallenge>> upsert(
    _is.DatabaseSession session,
    List<SecretChallenge> rows, {
    required _is.ColumnSelections<SecretChallengeTable> conflictColumns,
    _is.ColumnSelections<SecretChallengeTable>? updateColumns,
    _is.WhereExpressionBuilder<SecretChallengeTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SecretChallenge>(
      rows,
      conflictColumns: conflictColumns(SecretChallenge.t),
      updateColumns: updateColumns?.call(SecretChallenge.t),
      updateWhere: updateWhere?.call(SecretChallenge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SecretChallenge] and returns the resulting row.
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
  /// The returned [SecretChallenge] will have its `id` field set.
  Future<SecretChallenge?> upsertRow(
    _is.DatabaseSession session,
    SecretChallenge row, {
    required _is.ColumnSelections<SecretChallengeTable> conflictColumns,
    _is.ColumnSelections<SecretChallengeTable>? updateColumns,
    _is.WhereExpressionBuilder<SecretChallengeTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SecretChallenge>(
      row,
      conflictColumns: conflictColumns(SecretChallenge.t),
      updateColumns: updateColumns?.call(SecretChallenge.t),
      updateWhere: updateWhere?.call(SecretChallenge.t),
      transaction: transaction,
    );
  }

  /// Updates all [SecretChallenge]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SecretChallenge>> update(
    _is.DatabaseSession session,
    List<SecretChallenge> rows, {
    _is.ColumnSelections<SecretChallengeTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SecretChallenge>(
      rows,
      columns: columns?.call(SecretChallenge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SecretChallenge]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SecretChallenge> updateRow(
    _is.DatabaseSession session,
    SecretChallenge row, {
    _is.ColumnSelections<SecretChallengeTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<SecretChallenge>(
      row,
      columns: columns?.call(SecretChallenge.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SecretChallenge] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SecretChallenge?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<SecretChallengeUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<SecretChallenge>(
      id,
      table: SecretChallenge.t,
      columnValues: columnValues(SecretChallenge.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SecretChallenge]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SecretChallenge>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SecretChallengeUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<SecretChallengeTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SecretChallengeTable>? orderBy,
    _is.OrderByListBuilder<SecretChallengeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SecretChallenge>(
      table: SecretChallenge.t,
      columnValues: columnValues(SecretChallenge.t.updateTable),
      where: where(SecretChallenge.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SecretChallenge.t),
      orderByList: orderByList?.call(SecretChallenge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SecretChallenge]s in the list and returns the deleted rows.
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
  Future<List<SecretChallenge>> delete(
    _is.DatabaseSession session,
    List<SecretChallenge> rows, {
    _is.OrderByBuilder<SecretChallengeTable>? orderBy,
    _is.OrderByListBuilder<SecretChallengeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SecretChallenge>(
      rows,
      orderBy: orderBy?.call(SecretChallenge.t),
      orderByList: orderByList?.call(SecretChallenge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SecretChallenge].
  Future<SecretChallenge> deleteRow(
    _is.DatabaseSession session,
    SecretChallenge row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SecretChallenge>(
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
  Future<List<SecretChallenge>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SecretChallengeTable> where,
    _is.OrderByBuilder<SecretChallengeTable>? orderBy,
    _is.OrderByListBuilder<SecretChallengeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SecretChallenge>(
      table: SecretChallenge.t,
      where: where(SecretChallenge.t),
      orderBy: orderBy?.call(SecretChallenge.t),
      orderByList: orderByList?.call(SecretChallenge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SecretChallengeTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<SecretChallenge>(
      table: SecretChallenge.t,
      where: where?.call(SecretChallenge.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SecretChallenge] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SecretChallengeTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SecretChallenge>(
      table: SecretChallenge.t,
      where: where(SecretChallenge.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
