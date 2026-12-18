import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';

import '../serverpod_database.dart';

/// Provides a way to export raw data from the database. The data is serialized
/// using JSON. Primarily used for Serverpod Insights.
class DatabaseBulkData {
  /// Exports data from the provided [table].
  ///
  /// Omitting both cursors exports from the beginning, including negative and
  /// zero IDs. [lastIdText] accepts the ID's string representation: ISO 8601 for
  /// DateTime, UUID text, integer milliseconds for Duration, or the String ID
  /// itself. Exported IDs use these same JSON representations on both backends,
  /// so the final row's ID can be reused as the next cursor.
  /// Supply only one of [lastId] and [lastIdText].
  static Future<BulkData> exportTableData({
    required Database database,
    required String table,
    Object? lastId,
    String? lastIdText,
    int limit = 100,
    Filter? filter,
  }) async {
    var liveTableDefinition = await _getLiveTableDefinition(database, table);
    if (liveTableDefinition == null) {
      throw BulkDataException(
        message: 'The "$table" table was not found in the live database.',
      );
    }
    var targetTableDefinition = await _getTargetTableDefinition(
      database,
      table,
    );
    if (targetTableDefinition == null) {
      throw BulkDataException(
        message: 'The "$table" table was not found in the database definition.',
      );
    }

    var mismatches = liveTableDefinition.like(targetTableDefinition);
    if (mismatches.isNotEmpty) {
      throw BulkDataException(
        message:
            'The "$table" table definition does not match the live database:\n'
            '- ${mismatches.join('\n- ')}',
      );
    }

    var columns = liveTableDefinition.columns;
    var columnSelects = <String>[];

    for (var column in columns) {
      if (column.columnType.name == 'bytea') {
        columnSelects.add('octet_length("${column.name}")');
      } else {
        columnSelects.add('"${column.name}"');
      }
    }

    var predicates = <String>[];
    QueryParameters? parameters;
    try {
      if (lastId != null && lastIdText != null) {
        throw ArgumentError('Supply only one ID cursor.');
      }

      var cursor = lastId;
      if (lastIdText != null) {
        var idColumn = targetTableDefinition.columns.singleWhere(
          (column) => column.name == 'id',
        );
        cursor = switch (idColumn.columnType) {
          ColumnType.text => lastIdText,
          // Both int IDs and Duration IDs use bigint; durations are milliseconds.
          ColumnType.bigint => int.parse(lastIdText),
          ColumnType.timestampWithoutTimeZone => DateTime.parse(lastIdText),
          ColumnType.uuid => UuidValue.withFormatValidation(lastIdText),
          _ => throw ArgumentError('Unsupported ID cursor type.'),
        };
      }

      if (cursor != null) {
        if (cursor is UuidValue) {
          cursor = UuidValue.withFormatValidation(cursor.uuid);
        }

        var sqlite = database.dialect == DatabaseDialect.sqlite;
        var value = switch (cursor) {
          DateTime() => sqlite ? cursor.millisecondsSinceEpoch : cursor.toUtc(),
          Duration() => cursor.inMilliseconds,
          UuidValue() => sqlite ? cursor.toBytes() : cursor.uuid,
          _ => cursor,
        };

        parameters = QueryParameters.named({'lastId': value});
        predicates.add('"id" > @lastId');
      }

      if (filter != null) {
        predicates.add('(${filter.toQuery(targetTableDefinition)})');
      }
    } catch (e) {
      throw BulkDataException(
        message: 'Failed to create export query ($e).',
      );
    }

    var whereClause = predicates.isEmpty
        ? ''
        : ' WHERE ${predicates.join(' AND ')}';

    List<List<dynamic>> data;
    var query =
        'SELECT ${columnSelects.join(', ')} '
        'FROM "${liveTableDefinition.schema}"."${liveTableDefinition.name}"'
        '$whereClause ORDER BY "id" LIMIT $limit';
    try {
      data = await database.unsafeQuery(query, parameters: parameters);
    } catch (e) {
      throw BulkDataException(
        message: 'Failed to query database ($e).',
        query: query,
      );
    }

    if (database.dialect == DatabaseDialect.sqlite) {
      var idIndex = columns.indexWhere((column) => column.name == 'id');
      if (idIndex >= 0) {
        data = data.map((row) {
          var normalized = row.toList();
          normalized[idIndex] = switch (columns[idIndex].columnType) {
            ColumnType.timestampWithoutTimeZone =>
              DateTimeJsonExtension.fromJson(
                row[idIndex],
              ),
            ColumnType.uuid => UuidValueJsonExtension.fromJson(row[idIndex]),
            _ => row[idIndex],
          };
          return normalized;
        }).toList();
      }
    }

    return BulkData(
      tableDefinition: targetTableDefinition,
      data: SerializationManager.encode(data),
    );
  }

  /// Returns the approximate number of rows in the provided [table].
  static Future<int> approximateRowCount({
    required Database database,
    required String table,
  }) async {
    var tableDefinition = await _getLiveTableDefinition(database, table);
    if (tableDefinition == null) {
      throw BulkDataException(
        message: 'The "$table" table was not found in the live database.',
      );
    }

    var query =
        'SELECT reltuples::bigint AS estimate FROM pg_class '
        'JOIN pg_namespace ON pg_namespace.oid = pg_class.relnamespace '
        'WHERE relname = \'${tableDefinition.name}\' '
        'AND nspname = \'${tableDefinition.schema}\'';

    var result = await database.unsafeQuery(query);

    if (result.isEmpty) {
      return 0;
    }
    var count = result.first.first as int;
    return max(count, 0);
  }

  /// Executes a series of queries and returns the last result as a
  /// [BulkQueryResult].
  static Future<BulkQueryResult> executeQueries({
    required Database database,
    required List<String> queries,
  }) async {
    var result = await database.transaction<BulkQueryResult>((
      transaction,
    ) async {
      var stopwatch = Stopwatch()..start();
      DatabaseResult? result;
      int numAffectedRows = 0;

      for (var query in queries) {
        result = await database.unsafeQuery(query, transaction: transaction);
        numAffectedRows += result.affectedRowCount;
      }
      result!;

      var duration = stopwatch.elapsed;

      return BulkQueryResult(
        headers: result.schema.columns
            .map(
              (e) => BulkQueryColumnDescription(
                name: e.columnName ?? '',
              ),
            )
            .toList(),
        data: SerializationManager.encode(result),
        numAffectedRows: numAffectedRows,
        duration: duration,
      );
    });

    return result;
  }

  static Future<TableDefinition?> _getTargetTableDefinition(
    Database database,
    String table,
  ) async {
    var tableDefinitions = database.analyzer.getTargetTableDefinitions();
    var (:schema, :name) = parseQualifiedTableName(table);

    var tableDefinition = tableDefinitions.firstWhereOrNull(
      (e) => e.name == name && (schema == null || e.schema == schema),
    );

    return tableDefinition;
  }

  static Future<TableDefinition?> _getLiveTableDefinition(
    Database database,
    String table,
  ) async {
    var databaseDefinition = await _getLiveDatabaseDefinition(database);
    var (:schema, :name) = parseQualifiedTableName(table);

    return databaseDefinition.findTableNamed(name, schema: schema);
  }

  static DatabaseDefinition? _cachedDatabaseDefinition;

  static Future<DatabaseDefinition> _getLiveDatabaseDefinition(
    Database database,
  ) async {
    if (_cachedDatabaseDefinition == null) {
      _cachedDatabaseDefinition = await database.analyzer.analyze();

      // Invalidate the cache after 1 minute.
      Timer(const Duration(minutes: 1), () {
        _cachedDatabaseDefinition = null;
      });
    }
    return _cachedDatabaseDefinition!;
  }
}
