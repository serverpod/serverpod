import 'dart:async';

import 'package:serverpod_database/serverpod_database.dart';
import 'package:serverpod_shared/log.dart' show LogConvenience, log;

import 'engine.dart';

/// Reads the complete table definitions of earlier versions of the
/// application, from the newest to the oldest.
typedef OfflineSyncOlderDefinitions = Stream<List<TableDefinition>> Function();

/// The synchronized tables and columns that one version of the application has.
class OfflineSyncSchemaVersion {
  /// Creates the version with the synchronized [tables].
  OfflineSyncSchemaVersion({
    required this.hash,
    required Iterable<TableDefinition> tables,
  }) : _columnsByTable = {
         for (final table in tables)
           table.name: {for (final column in table.columns) column.name},
       };

  /// The hash an application on this version announces.
  final String hash;

  final Map<String, Set<String>> _columnsByTable;

  /// Whether this version synchronizes [tableName].
  bool hasTable(String tableName) => _columnsByTable.containsKey(tableName);

  /// Whether this version has [columnName] in the synchronized [tableName].
  bool hasColumn(String tableName, String columnName) =>
      _columnsByTable[tableName]?.contains(columnName) ?? false;

  /// The columns of [tableName] that [newer] has and this version doesn't.
  Set<String> columnsAddedBy(OfflineSyncSchemaVersion newer, String tableName) =>
      (newer._columnsByTable[tableName] ?? const {}).difference(
        _columnsByTable[tableName] ?? const {},
      );

  /// Whether this version has every table and column of [other].
  bool includes(OfflineSyncSchemaVersion other) => other._columnsByTable.entries.every(
    (table) => _columnsByTable[table.key]?.containsAll(table.value) ?? false,
  );
}

/// The versions of the synchronized schema that led to the current one.
///
/// Older definitions are only read when an application announces a hash that
/// isn't the current one, and only as far back as needed. Migrations that leave
/// the hash as it is belong to the same version.
class OfflineSyncSchemaHistory {
  /// Creates the history that ends in the current version.
  ///
  /// An older definition doesn't tell which tables were synchronized. A table
  /// with the ownership shape of one counts, unless its name is in [_notSynced],
  /// the ones that have that shape in the current version without being
  /// synchronized. A wrong guess gives a hash that no application announces, so
  /// it can only refuse an application.
  OfflineSyncSchemaHistory({
    required String currentHash,
    required List<TableDefinition> currentTables,
    required this._notSynced,
    OfflineSyncOlderDefinitions? olderDefinitions,
  }) : _older = olderDefinitions == null ? null : StreamIterator(olderDefinitions()),
       _versions = [_ReadVersion(currentHash, currentTables, canSync: true)];

  final Set<String> _notSynced;
  StreamIterator<List<TableDefinition>>? _older;

  /// Newest first.
  final List<_ReadVersion> _versions;
  OfflineSyncSchemaVersion? _unrecorded;
  Future<void> _reading = Future.value();

  /// The current version.
  OfflineSyncSchemaVersion get current => _versions.first.schema;

  /// The version announced by [hash], when an application on it can still sync.
  Future<OfflineSyncSchemaVersion?> findSyncable(String hash) =>
      _find(hash, syncableOnly: true);

  /// The version announced by [hash], whether or not it can still sync.
  Future<OfflineSyncSchemaVersion?> find(String hash) =>
      _find(hash, syncableOnly: false);

  /// Stands for what an application holds that last synchronized before the
  /// server recorded versions.
  ///
  /// It had the version of the server then, so it received every fact since. It
  /// only lacks the values that the server's own migrations generated for its
  /// rows, such as for the default `now`, because the migrations of the
  /// application generate others.
  Future<OfflineSyncSchemaVersion> findUnrecorded() {
    final found = _reading.then((_) async {
      if (_unrecorded case final version?) return version;
      while (await _readOlder()) {}
      final generated = <(String, String)>{};
      for (var index = 1; index < _versions.length; index++) {
        final older = _versions[index].schema;
        for (final table in _versions[index - 1].oldestTables) {
          if (!older.hasTable(table.name)) continue;
          for (final column in table.columns) {
            if (!older.hasColumn(table.name, column.name) &&
                column.addedValueSql(DatabaseDialect.sqlite) == null) {
              generated.add((table.name, column.name));
            }
          }
        }
      }
      return _unrecorded = OfflineSyncSchemaVersion(
        hash: 'unrecorded',
        tables: [
          for (final table in _versions.first.tables)
            table.copyWith(
              columns: [
                for (final column in table.columns)
                  if (!generated.contains((table.name, column.name))) column,
              ],
            ),
        ],
      );
    });
    _reading = found.then((_) {});
    return found;
  }

  /// The definition that an application on the [held] version gets for a column
  /// when it updates. Later migrations can change its default, but not the value
  /// that adding the column gave to the rows of the application.
  ColumnDefinition? columnWhenAdded(
    OfflineSyncSchemaVersion held,
    String tableName,
    String columnName,
  ) {
    final newer = _versions.takeWhile((version) => version.schema.hash != held.hash);
    for (final version in newer.toList().reversed) {
      for (final table in version.oldestTables) {
        if (table.name != tableName) continue;
        for (final column in table.columns) {
          if (column.name == columnName) return column;
        }
      }
    }
    return null;
  }

  Future<OfflineSyncSchemaVersion?> _find(String hash, {required bool syncableOnly}) {
    final found = _reading.then((_) async {
      for (var index = 0; ; index++) {
        if (index == _versions.length && !await _readOlder()) return null;
        final version = _versions[index];
        final isFound = version.schema.hash == hash;
        // Older migrations with the same hash can still rule the version out.
        if (isFound && syncableOnly && index > 0 && index == _versions.length - 1) {
          await _readOlder();
        }
        // A change that isn't additive stops every version before it.
        if (syncableOnly && !version.canSync) return null;
        if (isFound) return version.schema;
      }
    });
    _reading = found.then((_) {});
    return found;
  }

  /// Adds the next older version that differs from the oldest one read.
  Future<bool> _readOlder() async {
    bool isAdditive(List<TableDefinition> older, List<TableDefinition> newer) =>
        findBreakingSyncChanges(older: older, newer: newer).isEmpty;
    try {
      while (await _older?.moveNext() ?? false) {
        final tables = findSyncTableDefinitions(
          _older!.current,
          notSynced: _notSynced,
        );
        final hash = OfflineSyncEngine.hashSyncTableDefinitions(tables);
        final newer = _versions.last;
        if (hash == newer.schema.hash) {
          newer.oldestTables = tables;
          // The hash doesn't cover a renamed class, so an application that
          // announces it can have either name.
          if (newer != _versions.first && !isAdditive(tables, newer.tables)) {
            newer.canSync = false;
          }
          continue;
        }

        // Each step has to be additive, because a column can be removed and
        // added again. So does the whole way, because a later step can remove
        // the default that rows without the column need.
        _versions.add(
          _ReadVersion(
            hash,
            tables,
            canSync:
                newer.canSync &&
                isAdditive(tables, newer.tables) &&
                isAdditive(tables, _versions.first.tables),
          ),
        );
        return true;
      }
    } on Object catch (error) {
      // An unreadable migration ends the history. Applications older than it
      // are refused, as they are without a history.
      log.warning(
        'Offline sync could not read an earlier database definition, so apps '
        'from before it have to update to sync: $error',
      );
    }
    _older = null;
    return false;
  }
}

class _ReadVersion {
  _ReadVersion(String hash, this.tables, {required this.canSync})
    : schema = OfflineSyncSchemaVersion(hash: hash, tables: tables),
      oldestTables = tables;

  final OfflineSyncSchemaVersion schema;

  /// Whether applications on this version can sync with the current one.
  bool canSync;

  /// The definitions of the newest migration with this version.
  final List<TableDefinition> tables;

  /// The definitions of the oldest migration read with this version.
  List<TableDefinition> oldestTables;
}
