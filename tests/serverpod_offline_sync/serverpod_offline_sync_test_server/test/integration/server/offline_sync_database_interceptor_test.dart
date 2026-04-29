import 'package:serverpod/serverpod.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart';
import 'package:serverpod_offline_sync_test_server/src/generated/protocol.dart'
    as server;
import 'package:test/test.dart';

import '../test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod(
    'Given a Serverpod with CRDT sync initialized,',
    (sessionBuilder, _) {
      late Session session;
      setUpAll(
        () => sessionBuilder.build().serverpod.initializeOfflineSync(
          syncTables: server.syncTables,
        ),
      );
      setUp(() => session = sessionBuilder.build());

      test(
        'when the database interceptor wraps a session database, '
        'then it returns a CRDT-aware database.',
        () {
          final wrapped = offlineSyncDatabaseInterceptor(session, session.db);
          expect(wrapped, isA<OfflineSyncDatabase>());
        },
      );

      test(
        'when the database interceptor wraps an already-wrapped database, '
        'then it returns the same instance.',
        () {
          final wrapped = offlineSyncDatabaseInterceptor(session, session.db);
          final reWrapped = offlineSyncDatabaseInterceptor(session, wrapped);
          expect(identical(reWrapped, wrapped), isTrue);
        },
      );

      test(
        'when resolving the CRDT sync for the pod, '
        'then the configured instance is returned.',
        () {
          expect(session.offlineSync, isNotNull);
        },
      );

      test(
        'when closing a sync wrapper around a server session is attempted, '
        'then it rejects the operation and leaves the server connection open.',
        () async {
          final wrapped = OfflineSyncDatabaseSession.wraps(
            session,
            syncTables: server.syncTables,
          );

          await expectLater(wrapped.close(), throwsUnsupportedError);

          expect(await session.db.testConnection(), isTrue);
        },
      );
    },
  );

  withServerpod(
    'Given a Serverpod without CRDT sync initialized,',
    (sessionBuilder, _) {
      late Session session;
      setUp(() => session = sessionBuilder.build());

      test(
        'when the database interceptor wraps a session database, '
        'then it returns the original database unchanged.',
        () {
          final inner = session.db;
          final result = offlineSyncDatabaseInterceptor(session, inner);
          expect(identical(result, inner), isTrue);
        },
      );

      test(
        'when resolving the CRDT sync for the pod, '
        'then a StateError is thrown.',
        () {
          expect(() => session.offlineSync, throwsStateError);
        },
      );
    },
  );
}
