@Tags(['integration'])
library;

import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:serverpod_database/embedded.dart';
import 'package:serverpod_database/serverpod_database.dart';
import 'package:serverpod_embedded_postgres/serverpod_embedded_postgres.dart';
import 'package:serverpod_shared/serverpod_shared.dart';
import 'package:test/test.dart';

void main() {
  late Directory serverDir;
  late EmbeddedPostgres postgres;

  setUpAll(() async {
    serverDir = Directory.systemTemp.createTempSync('serverpod_timeouts_');
    postgres = await EmbeddedPostgres.start(
      EmbeddedPostgresOptions(
        dataDir: Directory(p.join(serverDir.path, 'pgdata')),
        databaseName: 'serverpod_test',
        username: 'postgres',
        transport: const TcpTransport(),
        detach: true,
      ),
    );
  });

  tearDownAll(() async {
    await postgres.stop();
    serverDir.deleteSync(recursive: true);
  });

  Future<Database> openDatabase({
    int? maxConnectionCount,
    Duration? connectionTimeout,
    Duration queryTimeout = PostgresDatabaseConfig.defaultQueryTimeout,
  }) async {
    final poolManager = DatabaseProvider.forDialect(DatabaseDialect.postgres)
        .createPoolManager(
          _TestSerializationManager(),
          null,
          PostgresDatabaseConfig(
            host: postgres.endpoint.host,
            port: postgres.endpoint.port,
            user: postgres.endpoint.username!,
            password: postgres.endpoint.password!,
            name: 'serverpod_test',
            maxConnectionCount: maxConnectionCount,
            connectionTimeout: connectionTimeout,
            queryTimeout: queryTimeout,
          ),
        );
    await poolManager.started;
    addTearDown(() => forceStopDatabasePool(poolManager));
    late Database database;
    return database = DatabaseConstructor.create(
      session: _TestSession(() => database),
      poolManager: poolManager,
    );
  }

  test(
    'Given a database with a short queryTimeout, '
    'when a query runs longer than the timeout, '
    'then the query fails before it completes',
    () async {
      final database = await openDatabase(
        queryTimeout: const Duration(milliseconds: 300),
      );
      final stopwatch = Stopwatch()..start();

      await expectLater(
        database.unsafeQuery('SELECT pg_sleep(5)'),
        throwsA(
          isA<DatabaseQueryException>().having(
            (e) => e.code,
            'code',
            PgErrorCode.queryCanceled,
          ),
        ),
      );

      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 4)));
    },
    timeout: const Timeout(Duration(seconds: 180)),
  );

  test(
    'Given a database with one connection and a short connectionTimeout, '
    'when a query waits for the busy connection, '
    'then it fails before the busy query completes',
    () async {
      final database = await openDatabase(
        maxConnectionCount: 1,
        connectionTimeout: const Duration(milliseconds: 300),
      );
      await database.unsafeQuery('SELECT 1');
      final busy = database.unsafeQuery('SELECT pg_sleep(3)');
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final stopwatch = Stopwatch()..start();

      await expectLater(
        database.unsafeQuery('SELECT 2'),
        throwsA(isA<TimeoutException>()),
      );

      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 2)));
      await busy;
    },
    timeout: const Timeout(Duration(seconds: 180)),
  );
}

class _TestSerializationManager extends DatabaseSerializationManager {
  @override
  String getModuleName() => 'test';

  @override
  Table? getTableForType(Type t) => null;

  @override
  List<TableDefinition> getTargetTableDefinitions() => const [];
}

class _TestSession implements DatabaseSession {
  _TestSession(this._database);

  final Database Function() _database;

  @override
  Database get db => _database();

  @override
  Transaction? get transaction => null;

  @override
  LogQueryFunction? get logQuery => null;

  @override
  LogWarningFunction? get logWarning => null;
}
