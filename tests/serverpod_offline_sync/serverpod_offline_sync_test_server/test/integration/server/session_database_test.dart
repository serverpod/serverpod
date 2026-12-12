import 'package:serverpod/serverpod.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart';
import 'package:serverpod_offline_sync_test_server/src/generated/protocol.dart'
    as server;
import 'package:test/test.dart';

import '../test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod(
    'Given a Serverpod whose database interceptor wraps sessions with offline sync,',
    databaseInterceptor: offlineSyncDatabaseInterceptor,
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, _) {
      setUpAll(() {
        sessionBuilder.build().serverpod.initializeOfflineSync(
          syncTables: server.syncTables,
        );
      });

      test(
        'when the offline sync database is read from a test session, '
        'then it is found behind the test database proxy.',
        () {
          final session = sessionBuilder.build();

          expect(session.db, isNot(isA<OfflineSyncDatabase>()));
          expect(session.offlineSyncDb, isA<OfflineSyncDatabase>());
        },
      );

      test(
        'when a row is written with transactionForUser on a test session database, '
        'then the same user reads it back.',
        () async {
          final session = sessionBuilder.build();
          final userId = const Uuid().v7obj();

          final person = await session.db.transactionForUser(
            userId,
            (tx) => server.Person.db.insertRow(
              session,
              server.Person(name: 'written from a test session'),
              transaction: tx,
            ),
          );
          final found = await session.db.transactionForUser(
            userId,
            (tx) => server.Person.db.findById(
              session,
              person.id!,
              transaction: tx,
            ),
          );

          expect(found?.name, 'written from a test session');
        },
      );

      test(
        'when rows are written with transactionForSpaces on a test session database, '
        'then the user reads the rows of both spaces back.',
        () async {
          final session = sessionBuilder.build();
          final userId = const Uuid().v7obj();
          final sharedSpace = await session.offlineSync.spaces.createFor(
            userId,
          );

          await session.db.transactionForSpaces(
            userId,
            {
              userId,
              sharedSpace,
            },
            (spaces) async {
              await spaces.runForSpace(
                userId,
                (tx) => server.Person.db.insertRow(
                  session,
                  server.Person(name: 'personal'),
                  transaction: tx,
                ),
              );
              await spaces.runForSpace(
                sharedSpace,
                (tx) => server.Person.db.insertRow(
                  session,
                  server.Person(name: 'shared'),
                  transaction: tx,
                ),
              );
            },
          );
          final people = await session.db.transactionForUser(
            userId,
            (tx) => server.Person.db.find(session, transaction: tx),
          );

          expect(
            people.map((person) => person.name),
            unorderedEquals(['personal', 'shared']),
          );
        },
      );

      test(
        'when a row is written with transactionForUser on a pod session database, '
        'then the same user reads it back.',
        () async {
          final session = await sessionBuilder.build().serverpod.createSession(
            enableLogging: false,
          );
          addTearDown(session.close);
          final userId = const Uuid().v7obj();

          final person = await session.db.transactionForUser(
            userId,
            (tx) => server.Person.db.insertRow(
              session,
              server.Person(name: 'written from a pod session'),
              transaction: tx,
            ),
          );
          final found = await session.db.transactionForUser(
            userId,
            (tx) => server.Person.db.findById(
              session,
              person.id!,
              transaction: tx,
            ),
          );

          expect(session.db, isA<OfflineSyncDatabase>());
          expect(found?.name, 'written from a pod session');
        },
      );
    },
  );

  withServerpod(
    'Given a Serverpod without the offline sync database interceptor,',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, _) {
      setUpAll(() {
        sessionBuilder.build().serverpod.initializeOfflineSync(
          syncTables: server.syncTables,
        );
      });

      test(
        'when the offline sync database is read from a session, '
        'then a StateError is thrown.',
        () {
          final session = sessionBuilder.build();

          expect(() => session.offlineSyncDb, throwsStateError);
        },
      );

      test(
        'when transactionForUser is called on a session database, '
        'then a StateError is thrown.',
        () async {
          final session = sessionBuilder.build();

          await expectLater(
            () => session.db.transactionForUser(
              const Uuid().v7obj(),
              (_) async {},
            ),
            throwsStateError,
          );
        },
      );
    },
  );
}
