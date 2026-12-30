import 'dart:io';

import 'package:serverpod_database/serverpod_database.dart';
import 'package:serverpod_database/src/adapters/sqlite/sqlite_pool_manager.dart';
import 'package:serverpod_shared/serverpod_shared.dart';
import 'package:test/test.dart';

void main() {
  late Directory directory;
  late SqlitePoolManager pool;
  late Database db;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('sqlite_script_');
    pool = SqlitePoolManager(
      _SerializationManager(),
      SqliteDatabaseConfig(filePath: '${directory.path}/test.db'),
    );
    db = _Session(pool).db;
  });

  tearDown(() async {
    await pool.stop();
    await directory.delete(recursive: true);
  });

  test(
    'Given a script with semicolons in strings, in comments and in a trigger, '
    'and characters outside the basic multilingual plane between them, '
    'when it is executed, '
    'then each statement runs as it was written.',
    () async {
      await db.unsafeSimpleExecute('''

-- The fleet; 🚢 first.
CREATE TABLE ships (id INTEGER PRIMARY KEY, name TEXT NOT NULL);
CREATE TABLE names (name TEXT NOT NULL);
/* Keeps each name; even 🛶 ones. */
CREATE TRIGGER keep_name AFTER INSERT ON ships BEGIN
  INSERT INTO names (name) VALUES (NEW.name);
  INSERT INTO names (name) VALUES (NEW.name || ';');
END;
INSERT INTO ships (name) VALUES ('🚢; one');;
INSERT INTO ships (name) VALUES ('🛶 two') -- The last; no semicolon.
''');

      final ships = await db.unsafeQuery('SELECT name FROM ships ORDER BY id');
      final names = await db.unsafeQuery('SELECT name FROM names');
      expect(ships.map((row) => row.first), ['🚢; one', '🛶 two']);
      expect(names.map((row) => row.first), [
        '🚢; one',
        '🚢; one;',
        '🛶 two',
        '🛶 two;',
      ]);
    },
  );
}

class _Session implements DatabaseSession {
  _Session(SqlitePoolManager pool) {
    db = DatabaseConstructor.create(session: this, poolManager: pool);
  }

  @override
  late final Database db;

  @override
  Transaction? get transaction => null;

  @override
  LogQueryFunction? get logQuery => null;

  @override
  LogWarningFunction? get logWarning => null;
}

class _SerializationManager extends DatabaseSerializationManager {
  @override
  String getModuleName() => 'test';

  @override
  Table? getTableForType(Type t) => null;

  @override
  List<TableDefinition> getTargetTableDefinitions() => [];
}
