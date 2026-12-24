import 'package:serverpod_serialization/serverpod_serialization.dart';

import '../../serverpod_database.dart';
import 'table_relation.dart';

/// Holds data corresponding to a row in the database. Concrete classes are
/// typically generated. Instances of [TableRow] can also be serialized and
/// either passed to clients or cached.
abstract interface class TableRow<T_ID> implements SerializableModel {
  TableRow();

  /// The id column of the row. Can be null if this row is not yet stored in
  /// the database.
  T_ID get id;

  /// The table that this row belongs to.
  Table<T_ID> get table;
}

/// Extension on a [TableRow] to ensure database serialization matches the
/// expected naming of the column in the database
extension TableRowDatabaseJsonExtension on TableRow {
  /// Returns the json representation to be sent to the database for storage
  dynamic toJsonForDatabase() {
    final json = toJson();
    if (json is! Map<String, dynamic>) return json;

    final dbJson = <String, dynamic>{};
    for (final column in table.columns) {
      // Eliminate non persistent fields
      if (!json.containsKey(column.fieldName)) continue;

      dbJson[column.columnName] = json[column.fieldName];
    }
    return dbJson;
  }
}

/// Splits a `schema.table` name. The schema is null for unqualified names.
({String? schema, String name}) parseQualifiedTableName(String tableName) {
  var separator = tableName.indexOf('.');
  if (separator == -1) return (schema: null, name: tableName);
  return (
    schema: tableName.substring(0, separator),
    name: tableName.substring(separator + 1),
  );
}

/// Represents a database table.
class Table<T_ID> {
  /// Name of the table as used in the database, optionally qualified as
  /// `schema.table`.
  final String tableName;

  /// Schema part of [tableName], or null when the name is unqualified.
  late final String? schema = parseQualifiedTableName(tableName).schema;

  /// [tableName] with the schema removed.
  late final String unqualifiedTableName = parseQualifiedTableName(
    tableName,
  ).name;

  /// [tableName] quoted for the current dialect. Prefer it over [tableName] in
  /// raw SQL, since dialects quote schemas differently.
  String get quotedTableName => ValueEncoder.instance.quoteTableName(tableName);

  /// The database id.
  late final ColumnComparable<T_ID> id;

  /// List of [Column] used by the table.
  List<Column> get columns => [id];

  /// List of [Column] that are managed by this table.
  /// This is mostly used to exclude columns created by implicit relations.
  List<Column> get managedColumns => columns;

  /// Query prefix for [Column]s of the table.
  String get queryPrefix => _queryPrefix;

  // [tableRelation] and [tableName] are final, and the prefix is read for
  // every column of every query, so it is built once.
  late final String _queryPrefix =
      tableRelation?.relationQueryAlias ?? tableName;

  /// Table relation for [Column]s of the table.
  final TableRelation? tableRelation;

  /// Cached flag indicating whether any columns have explicit column names
  /// that differ from their field names. Computed lazily on first access.
  late final bool hasColumnMapping = _computeHasColumnMapping();

  /// Creates a new [Table]. Typically, this is done only by generated code.
  Table({
    required this.tableName,
    this.tableRelation,
    bool idHasDefault = true,
  }) {
    if (T_ID == dynamic) {
      throw Exception(
        'Can not create a table without passing an id type. Use the format '
        'Table<int?>(...) or Table<UuidValue>(...) to specify the id type.',
      );
    }
    if (equalsType<T_ID, int>()) {
      id = ColumnInt(
        'id',
        this,
        hasDefault: idHasDefault,
      ) as ColumnComparable<T_ID>;
    } else if (equalsType<T_ID, UuidValue>()) {
      id = ColumnUuid(
        'id',
        this,
        hasDefault: idHasDefault,
      ) as ColumnComparable<T_ID>;
    } else if (equalsType<T_ID, String>()) {
      id = ColumnString(
        'id',
        this,
        hasDefault: idHasDefault,
      ) as ColumnComparable<T_ID>;
    } else if (equalsType<T_ID, DateTime>()) {
      id = ColumnDateTime(
        'id',
        this,
        hasDefault: idHasDefault,
      ) as ColumnComparable<T_ID>;
    } else if (equalsType<T_ID, Duration>()) {
      id = ColumnDuration(
        'id',
        this,
        hasDefault: idHasDefault,
      ) as ColumnComparable<T_ID>;
    } else {
      throw Exception('Unsupported id type: $T_ID');
    }
  }

  /// Checks if any columns have explicit column names that differ from field names.
  bool _computeHasColumnMapping() {
    for (final column in columns) {
      if (column.columnName != column.fieldName) {
        return true;
      }
    }
    return false;
  }

  /// Returns [TableColumnRelation] for the given [relationField]. If no relation
  /// exists, returns null. The return must be dynamic to allow for relations
  /// with different id types.
  Table? getRelationTable(String relationField) {
    return null;
  }

  @override
  String toString() {
    var str = '$tableName\n';
    for (var col in columns) {
      str += '  ${col.columnName} (${col.type})\n';
    }
    return str;
  }
}

/// Creates a new [Table] containing [TableRelation] with information
/// about how the tables are joined.
///
/// [relationFieldName] is the reference name of the table join.
/// [field] is the [Column] of the table that is used to join the tables.
/// [foreignField] is the [Column] of the foreign table that is used to join
/// table.
/// [tableRelation] is the [TableRelation] of the table that is used to join
/// the tables.
T createRelationTable<T>({
  required String relationFieldName,
  required Column field,
  required Column foreignField,
  TableRelation? tableRelation,
  required T Function(
    TableRelation foreignTableRelation,
  )
  createTable,
}) {
  var relationDefinition = TableRelationEntry(
    relationAlias: relationFieldName,
    field: field,
    foreignField: foreignField,
  );

  if (tableRelation == null) {
    return createTable(TableRelation([relationDefinition]));
  }

  return createTable(
    tableRelation.copyAndAppend(relationDefinition),
  );
}

/// Checks if the type [T] is equal to type [Y] (nullable or non-nullable).
bool equalsType<T_ID, Y>() => _equalsType<T_ID, Y>() || _equalsType<T_ID, Y?>();
bool _equalsType<T, Y>() => T == Y;
