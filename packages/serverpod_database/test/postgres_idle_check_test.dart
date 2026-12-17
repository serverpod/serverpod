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
  late _DroppingProxy proxy;

  setUpAll(() async {
    serverDir = Directory.systemTemp.createTempSync('serverpod_idle_check_');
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

  setUp(() async {
    proxy = await _DroppingProxy.start(
      postgres.endpoint.host,
      postgres.endpoint.port,
    );
    addTearDown(proxy.close);
  });

  Future<Database> openDatabase({Duration? idleCheckAfter}) async {
    final poolManager = DatabaseProvider.forDialect(DatabaseDialect.postgres)
        .createPoolManager(
          _TestSerializationManager(),
          null,
          PostgresDatabaseConfig(
            host: InternetAddress.loopbackIPv4.address,
            port: proxy.port,
            user: postgres.endpoint.username!,
            password: postgres.endpoint.password!,
            name: 'serverpod_test',
            idleCheckAfter: idleCheckAfter,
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

  group('Given a pooled connection that was dropped while it was idle,', () {
    test(
      'when a query runs with idleCheckAfter set, '
      'then the connection is replaced and the query succeeds',
      () async {
        final database = await openDatabase(
          idleCheckAfter: const Duration(milliseconds: 1),
        );
        await database.unsafeQuery('SELECT 1');
        proxy.dropOpenConnections();
        await Future<void>.delayed(const Duration(milliseconds: 20));

        final result = await database.unsafeQuery('SELECT 2');

        expect(result.first.first, 2);
        expect(proxy.accepted, 2);
      },
      timeout: const Timeout(Duration(seconds: 180)),
    );

    test(
      'when a query runs without idleCheckAfter, '
      'then the query fails',
      () async {
        final database = await openDatabase();
        await database.unsafeQuery('SELECT 1');
        proxy.dropOpenConnections();

        await expectLater(
          database.unsafeQuery('SELECT 2'),
          throwsA(isA<DatabaseQueryException>()),
        );
      },
      timeout: const Timeout(Duration(seconds: 180)),
    );
  });
}

/// Forwards TCP connections to PostgreSQL, and can close the open ones, as a
/// proxy or a database restart does: the client only notices when it next
/// sends something.
class _DroppingProxy {
  _DroppingProxy._(this._server, this._host, this._port) {
    _server.listen(_forward);
  }

  static Future<_DroppingProxy> start(String host, int port) async =>
      _DroppingProxy._(
        await ServerSocket.bind(InternetAddress.loopbackIPv4, 0),
        host,
        port,
      );

  final ServerSocket _server;
  final String _host;
  final int _port;
  final _open = <Socket>{};
  final _dropped = <Socket>{};

  /// The number of connections clients opened.
  int accepted = 0;

  int get port => _server.port;

  void dropOpenConnections() => _dropped.addAll(_open);

  Future<void> _forward(Socket client) async {
    accepted++;
    _open.add(client);
    final upstream = await Socket.connect(_host, _port);

    void end() {
      _open.remove(client);
      client.destroy();
      upstream.destroy();
    }

    client.listen(
      (data) => _dropped.contains(client) ? end() : upstream.add(data),
      onError: (_) => end(),
      onDone: end,
    );
    upstream.listen(client.add, onError: (_) => end(), onDone: end);
  }

  Future<void> close() async {
    for (final client in _open.toList()) {
      client.destroy();
    }
    await _server.close();
  }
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
