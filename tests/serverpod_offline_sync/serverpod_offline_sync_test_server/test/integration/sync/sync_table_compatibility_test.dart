import 'package:serverpod/serverpod.dart';
import 'package:serverpod/src/server/server.dart' show ServerInternalMethods;
import 'package:serverpod_database/serverpod_database.dart'
    show DatabaseSerializationManager, TableDefinition;
import 'package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart';
import 'package:serverpod_offline_sync_test_client/serverpod_offline_sync_test_client.dart'
    as client;
import 'package:serverpod_offline_sync_test_server/src/generated/protocol.dart'
    as server;
import 'package:test/test.dart';

import '../test_tools/client_session.dart';
import '../test_tools/serverpod_test_tools.dart';

void main() {
  initTestClientSession(withPersistentUser: true);

  withServerpod(
    'Given initialized server and client CRDT sessions with matching sync tables,',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, _) {
      late Session rawServerSession;
      late client.Client testClient;
      late OfflineSyncDatabaseSession clientSession;
      late OfflineSyncDatabaseSession serverSession;

      setUpAll(() {
        rawServerSession = sessionBuilder.build();
        rawServerSession.serverpod.initializeOfflineSync(syncTables: server.syncTables);
        rawServerSession.server.setAuthenticationHandlerForTesting(
          (session, token) async => AuthenticationInfo(
            testCrdtUserId.toString(),
            <Scope>{},
            authId: const Uuid().v4(),
          ),
        );
      });

      setUp(() async {
        testClient = client.Client(
          'http://localhost:${rawServerSession.server.port}',
        )..authKeyProvider = TestClientAuthKeyProvider();

        clientSession = OfflineSyncDatabaseSession.wraps(
          testSession,
          syncTables: client.syncTables,
          persistentUserId: testCrdtUserId,
        );
        await clientSession.db.initialize();

        serverSession = OfflineSyncDatabaseSession.wraps(
          rawServerSession,
          syncTables: server.syncTables,
        );
        await serverSession.db.initialize();
      });

      tearDown(() async {
        await serverSession.clearUserTables();
      });

      test(
        'when client syncOnce is called, '
        'then synchronization completes.',
        () async {
          await expectLater(
            testClient.offlineSync
                .syncOnce(clientSession)
                .timeout(const Duration(seconds: 3)),
            completes,
          );
        },
      );
    },
  );

  withServerpod(
    'Given initialized server and client CRDT sessions with different sync tables,',
    rollbackDatabase: RollbackDatabase.disabled,
    // Silent mode avoids printing the symmetric hash mismatch from the server.
    // The client-side exception is asserted below.
    testServerOutputMode: TestServerOutputMode.silent,
    (sessionBuilder, _) {
      late Session rawServerSession;
      late client.Client testClient;
      late OfflineSyncDatabaseSession clientSession;
      late OfflineSyncDatabaseSession serverSession;

      final olderClientTables = client.syncTables
          .where((t) => t != client.Unique.t)
          .toList();

      setUpAll(() {
        rawServerSession = sessionBuilder.build();
        rawServerSession.serverpod.initializeOfflineSync(syncTables: server.syncTables);
        rawServerSession.server.setAuthenticationHandlerForTesting(
          (session, token) async => AuthenticationInfo(
            testCrdtUserId.toString(),
            <Scope>{},
            authId: const Uuid().v4(),
          ),
        );
      });

      setUp(() async {
        testClient = client.Client(
          'http://localhost:${rawServerSession.server.port}',
        )..authKeyProvider = TestClientAuthKeyProvider();

        clientSession = OfflineSyncDatabaseSession.wraps(
          testSession,
          syncTables: olderClientTables,
          context: OfflineSyncDatabaseContext(
            syncTables: olderClientTables,
            serializationManager: _OlderClientProtocol(),
          ),
          persistentUserId: testCrdtUserId,
        );
        await clientSession.db.initialize();

        serverSession = OfflineSyncDatabaseSession.wraps(
          rawServerSession,
          syncTables: server.syncTables,
        );
        await serverSession.db.initialize();
      });

      tearDown(() async {
        await serverSession.clearUserTables();
      });

      final expectedHashMismatch = isA<OfflineSyncTablesHashMismatchException>()
          .having(
            (e) => e.toString(),
            'message',
            contains('OfflineSyncTablesHashMismatchException: schema hash mismatch.'),
          )
          .having(
            (e) => e.toString(),
            'message',
            contains(
              'Ensure both sides are on the same schema version before syncing.',
            ),
          );

      test(
        'when client syncOnce is called, '
        'then OfflineSyncTablesHashMismatchException is thrown.',
        () async {
          await expectLater(
            testClient.offlineSync.syncOnce(clientSession),
            throwsA(expectedHashMismatch),
          );
        },
      );

      test(
        'when client syncContinuously is called, '
        'then OfflineSyncTablesHashMismatchException is thrown.',
        () async {
          final syncSession = testClient.offlineSync.syncContinuously(clientSession);
          addTearDown(syncSession.cancel);

          await expectLater(
            syncSession.done,
            throwsA(expectedHashMismatch),
          );
        },
      );
    },
  );

  group('Given a device and server with different SetDefault fallback towns,', () {
    late OfflineSyncConnect connect;

    setUp(() {
      final deviceTables = client.Protocol().getTargetTableDefinitions();
      final company = deviceTables.singleWhere(
        (t) => t.name == client.Company.t.tableName,
      );
      company.columns.singleWhere((c) => c.name == 'townId').columnDefault =
          "'550e8400-e29b-41d4-a716-446655440001'";
      connect = OfflineSyncConnect(
        localNodeId: const Uuid().v7obj(),
        syncTablesHash: OfflineSyncEngine.computeSyncTablesHash(
          client.syncTables,
          tableDefinitions: deviceTables,
        ),
        spaces: [],
      );
    });

    group('when the device sends its sync handshake,', () {
      Object? failure;

      setUp(() async {
        failure = null;
        final handshake = session.db.sync(
          inbound: Stream.value(connect),
          mode: OfflineSyncPeerMode.authoritative,
          once: true,
        );
        try {
          await handshake.drain<void>();
        } on Object catch (error) {
          failure = error;
        }
      });

      test('then it rejects the incompatible schema.', () {
        expect(failure, isA<OfflineSyncTablesHashMismatchException>());
      });
    });
  });
}

class TestClientAuthKeyProvider implements ClientAuthKeyProvider {
  @override
  Future<String?> get authHeaderValue async => 'Bearer token';
}

/// The older application has no Unique model or ownership constraint.
class _OlderClientProtocol extends DatabaseSerializationManager {
  @override
  Table? getTableForType(Type type) => client.Protocol().getTableForType(type);

  @override
  List<TableDefinition> getTargetTableDefinitions() => [
    for (final table in client.Protocol().getTargetTableDefinitions())
      if (table.name != client.Unique.t.tableName) table,
  ];
}
