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
import 'package:serverpod_test_sqlite_server/src/generated/protocol.dart'
    as _i08l111i;

import '../../changed_id_type/many_to_many/enrollment.dart' as _ih6xbg05;

abstract class StudentUuid
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  StudentUuid._({
    this.id,
    required this.name,
    this.enrollments,
  });

  factory StudentUuid({
    _is.UuidValue? id,
    required String name,
    List<_ih6xbg05.EnrollmentInt>? enrollments,
  }) = _StudentUuidImpl;

  factory StudentUuid.fromJson(Map<String, dynamic> jsonSerialization) {
    return StudentUuid(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      name: jsonSerialization['name'] as String,
      enrollments: jsonSerialization['enrollments'] == null
          ? null
          : _i08l111i.Protocol().deserialize<List<_ih6xbg05.EnrollmentInt>>(
              jsonSerialization['enrollments'],
            ),
    );
  }

  static final t = StudentUuidTable();

  static const db = StudentUuidRepository._();

  @override
  _is.UuidValue? id;

  String name;

  List<_ih6xbg05.EnrollmentInt>? enrollments;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [StudentUuid]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  StudentUuid copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    String? name,
    List<_ih6xbg05.EnrollmentInt>? enrollments =
        const _is.$UndefinedList<_ih6xbg05.EnrollmentInt>(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StudentUuid',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      if (enrollments != null)
        'enrollments': enrollments?.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StudentUuid',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      if (enrollments != null)
        'enrollments': enrollments?.toJson(
          valueToJson: (v) => v.toJsonForProtocol(),
        ),
    };
  }

  static StudentUuidInclude include({
    _ih6xbg05.EnrollmentIntIncludeList? enrollments,
  }) {
    return StudentUuidInclude._(enrollments: enrollments);
  }

  static StudentUuidIncludeList includeList({
    _is.WhereExpressionBuilder<StudentUuidTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StudentUuidTable>? orderBy,
    _is.OrderByListBuilder<StudentUuidTable>? orderByList,
    StudentUuidInclude? include,
  }) {
    return StudentUuidIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StudentUuid.t),
      orderByList: orderByList?.call(StudentUuid.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _StudentUuidImpl extends StudentUuid {
  _StudentUuidImpl({
    _is.UuidValue? id,
    required String name,
    List<_ih6xbg05.EnrollmentInt>? enrollments,
  }) : super._(
         id: id,
         name: name,
         enrollments: enrollments,
       );

  /// Returns a shallow copy of this [StudentUuid]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  StudentUuid copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    String? name,
    List<_ih6xbg05.EnrollmentInt>? enrollments =
        const _is.$UndefinedList<_ih6xbg05.EnrollmentInt>(),
  }) {
    return StudentUuid(
      id: id is _is.UndefinedSentinel ? this.id : id,
      name: name ?? this.name,
      enrollments: enrollments is _is.UndefinedSentinel
          ? this.enrollments?.map((e0) => e0.copyWith()).toList()
          : enrollments,
    );
  }
}

class StudentUuidUpdateTable extends _is.UpdateTable<StudentUuidTable> {
  StudentUuidUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );
}

class StudentUuidTable extends _is.Table<_is.UuidValue?> {
  StudentUuidTable({super.tableRelation}) : super(tableName: 'student_uuid') {
    updateTable = StudentUuidUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
    );
  }

  late final StudentUuidUpdateTable updateTable;

  late final _is.ColumnString name;

  _ih6xbg05.EnrollmentIntTable? ___enrollments;

  _is.ManyRelation<_ih6xbg05.EnrollmentIntTable>? _enrollments;

  _ih6xbg05.EnrollmentIntTable get __enrollments {
    if (___enrollments != null) return ___enrollments!;
    ___enrollments = _is.createRelationTable(
      relationFieldName: '__enrollments',
      field: StudentUuid.t.id,
      foreignField: _ih6xbg05.EnrollmentInt.t.studentId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ih6xbg05.EnrollmentIntTable(tableRelation: foreignTableRelation),
    );
    return ___enrollments!;
  }

  _is.ManyRelation<_ih6xbg05.EnrollmentIntTable> get enrollments {
    if (_enrollments != null) return _enrollments!;
    var relationTable = _is.createRelationTable(
      relationFieldName: 'enrollments',
      field: StudentUuid.t.id,
      foreignField: _ih6xbg05.EnrollmentInt.t.studentId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ih6xbg05.EnrollmentIntTable(tableRelation: foreignTableRelation),
    );
    _enrollments = _is.ManyRelation<_ih6xbg05.EnrollmentIntTable>(
      tableWithRelations: relationTable,
      table: _ih6xbg05.EnrollmentIntTable(
        tableRelation: relationTable.tableRelation!.lastRelation,
      ),
    );
    return _enrollments!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    name,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'enrollments') {
      return __enrollments;
    }
    return null;
  }
}

class StudentUuidInclude extends _is.IncludeObject {
  StudentUuidInclude._({_ih6xbg05.EnrollmentIntIncludeList? enrollments}) {
    _enrollments = enrollments;
  }

  _ih6xbg05.EnrollmentIntIncludeList? _enrollments;

  @override
  Map<String, _is.Include?> get includes => {'enrollments': _enrollments};

  @override
  _is.Table<_is.UuidValue?> get table => StudentUuid.t;
}

class StudentUuidIncludeList extends _is.IncludeList {
  StudentUuidIncludeList._({
    _is.WhereExpressionBuilder<StudentUuidTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(StudentUuid.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => StudentUuid.t;
}

class StudentUuidRepository {
  const StudentUuidRepository._();

  final attach = const StudentUuidAttachRepository._();

  final attachRow = const StudentUuidAttachRowRepository._();

  /// Returns a list of [StudentUuid]s matching the given query parameters.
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
  Future<List<StudentUuid>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StudentUuidTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StudentUuidTable>? orderBy,
    _is.OrderByListBuilder<StudentUuidTable>? orderByList,
    _is.Transaction? transaction,
    StudentUuidInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<StudentUuid>(
      table: StudentUuid.t,
      where: where?.call(StudentUuid.t),
      orderBy: orderBy?.call(StudentUuid.t),
      orderByList: orderByList?.call(StudentUuid.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [StudentUuid]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `StudentUuid.t`.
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
  _ida.Stream<List<StudentUuid>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StudentUuidTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StudentUuidTable>? orderBy,
    _is.OrderByListBuilder<StudentUuidTable>? orderByList,
    StudentUuidInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<StudentUuid>(
      table: StudentUuid.t,
      where: where?.call(StudentUuid.t),
      orderBy: orderBy?.call(StudentUuid.t),
      orderByList: orderByList?.call(StudentUuid.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [StudentUuid] matching the given query parameters.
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
  Future<StudentUuid?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StudentUuidTable>? where,
    int? offset,
    _is.OrderByBuilder<StudentUuidTable>? orderBy,
    _is.OrderByListBuilder<StudentUuidTable>? orderByList,
    _is.Transaction? transaction,
    StudentUuidInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<StudentUuid>(
      table: StudentUuid.t,
      where: where?.call(StudentUuid.t),
      orderBy: orderBy?.call(StudentUuid.t),
      orderByList: orderByList?.call(StudentUuid.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [StudentUuid] by its [id] or null if no such row exists.
  Future<StudentUuid?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    StudentUuidInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<StudentUuid>(
      id,
      table: StudentUuid.t,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [StudentUuid]s in the list and returns the inserted rows.
  ///
  /// The returned [StudentUuid]s will have their `id` fields set.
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
  Future<List<StudentUuid>> insert(
    _is.DatabaseSession session,
    List<StudentUuid> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<StudentUuid>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [StudentUuid] and returns the inserted row.
  ///
  /// The returned [StudentUuid] will have its `id` field set.
  Future<StudentUuid> insertRow(
    _is.DatabaseSession session,
    StudentUuid row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<StudentUuid>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [StudentUuid]s in the list and returns the resulting rows.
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
  /// The returned [StudentUuid]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StudentUuid>> upsert(
    _is.DatabaseSession session,
    List<StudentUuid> rows, {
    required _is.ColumnSelections<StudentUuidTable> conflictColumns,
    _is.ColumnSelections<StudentUuidTable>? updateColumns,
    _is.WhereExpressionBuilder<StudentUuidTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<StudentUuid>(
      rows,
      conflictColumns: conflictColumns(StudentUuid.t),
      updateColumns: updateColumns?.call(StudentUuid.t),
      updateWhere: updateWhere?.call(StudentUuid.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [StudentUuid] and returns the resulting row.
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
  /// The returned [StudentUuid] will have its `id` field set.
  Future<StudentUuid?> upsertRow(
    _is.DatabaseSession session,
    StudentUuid row, {
    required _is.ColumnSelections<StudentUuidTable> conflictColumns,
    _is.ColumnSelections<StudentUuidTable>? updateColumns,
    _is.WhereExpressionBuilder<StudentUuidTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<StudentUuid>(
      row,
      conflictColumns: conflictColumns(StudentUuid.t),
      updateColumns: updateColumns?.call(StudentUuid.t),
      updateWhere: updateWhere?.call(StudentUuid.t),
      transaction: transaction,
    );
  }

  /// Updates all [StudentUuid]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StudentUuid>> update(
    _is.DatabaseSession session,
    List<StudentUuid> rows, {
    _is.ColumnSelections<StudentUuidTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<StudentUuid>(
      rows,
      columns: columns?.call(StudentUuid.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [StudentUuid]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<StudentUuid> updateRow(
    _is.DatabaseSession session,
    StudentUuid row, {
    _is.ColumnSelections<StudentUuidTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<StudentUuid>(
      row,
      columns: columns?.call(StudentUuid.t),
      transaction: transaction,
    );
  }

  /// Updates a single [StudentUuid] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<StudentUuid?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<StudentUuidUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<StudentUuid>(
      id,
      table: StudentUuid.t,
      columnValues: columnValues(StudentUuid.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [StudentUuid]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StudentUuid>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<StudentUuidUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<StudentUuidTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StudentUuidTable>? orderBy,
    _is.OrderByListBuilder<StudentUuidTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<StudentUuid>(
      table: StudentUuid.t,
      columnValues: columnValues(StudentUuid.t.updateTable),
      where: where(StudentUuid.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StudentUuid.t),
      orderByList: orderByList?.call(StudentUuid.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [StudentUuid]s in the list and returns the deleted rows.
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
  Future<List<StudentUuid>> delete(
    _is.DatabaseSession session,
    List<StudentUuid> rows, {
    _is.OrderByBuilder<StudentUuidTable>? orderBy,
    _is.OrderByListBuilder<StudentUuidTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<StudentUuid>(
      rows,
      orderBy: orderBy?.call(StudentUuid.t),
      orderByList: orderByList?.call(StudentUuid.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [StudentUuid].
  Future<StudentUuid> deleteRow(
    _is.DatabaseSession session,
    StudentUuid row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<StudentUuid>(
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
  Future<List<StudentUuid>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StudentUuidTable> where,
    _is.OrderByBuilder<StudentUuidTable>? orderBy,
    _is.OrderByListBuilder<StudentUuidTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<StudentUuid>(
      table: StudentUuid.t,
      where: where(StudentUuid.t),
      orderBy: orderBy?.call(StudentUuid.t),
      orderByList: orderByList?.call(StudentUuid.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StudentUuidTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<StudentUuid>(
      table: StudentUuid.t,
      where: where?.call(StudentUuid.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [StudentUuid] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StudentUuidTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<StudentUuid>(
      table: StudentUuid.t,
      where: where(StudentUuid.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class StudentUuidAttachRepository {
  const StudentUuidAttachRepository._();

  /// Creates a relation between this [StudentUuid] and the given [EnrollmentInt]s
  /// by setting each [EnrollmentInt]'s foreign key `studentId` to refer to this [StudentUuid].
  Future<void> enrollments(
    _is.DatabaseSession session,
    StudentUuid studentUuid,
    List<_ih6xbg05.EnrollmentInt> enrollmentInt, {
    _is.Transaction? transaction,
  }) async {
    if (enrollmentInt.any((e) => e.id == null)) {
      throw ArgumentError.notNull('enrollmentInt.id');
    }
    if (studentUuid.id == null) {
      throw ArgumentError.notNull('studentUuid.id');
    }

    var $enrollmentInt = enrollmentInt
        .map((e) => e.copyWith(studentId: studentUuid.id))
        .toList();
    await session.db.update<_ih6xbg05.EnrollmentInt>(
      $enrollmentInt,
      columns: [_ih6xbg05.EnrollmentInt.t.studentId],
      transaction: transaction,
    );
  }
}

class StudentUuidAttachRowRepository {
  const StudentUuidAttachRowRepository._();

  /// Creates a relation between this [StudentUuid] and the given [EnrollmentInt]
  /// by setting the [EnrollmentInt]'s foreign key `studentId` to refer to this [StudentUuid].
  Future<void> enrollments(
    _is.DatabaseSession session,
    StudentUuid studentUuid,
    _ih6xbg05.EnrollmentInt enrollmentInt, {
    _is.Transaction? transaction,
  }) async {
    if (enrollmentInt.id == null) {
      throw ArgumentError.notNull('enrollmentInt.id');
    }
    if (studentUuid.id == null) {
      throw ArgumentError.notNull('studentUuid.id');
    }

    var $enrollmentInt = enrollmentInt.copyWith(studentId: studentUuid.id);
    await session.db.updateRow<_ih6xbg05.EnrollmentInt>(
      $enrollmentInt,
      columns: [_ih6xbg05.EnrollmentInt.t.studentId],
      transaction: transaction,
    );
  }
}
