import 'dart:async';

import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart';
import 'package:serverpod_offline_sync_test_client/serverpod_offline_sync_test_client.dart';
import 'package:serverpod_shared/log.dart';
import 'package:test/test.dart';

import '../test_tools/client_session.dart';

void main() {
  initTestClientSession(createSessionPerTest: false);

  Future<OfflineSyncDatabaseSession> writer(
    void Function(Map<UuidValue, int>) publish, {
    UuidValue? persistentUserId,
  }) async {
    final raw = await createAdditionalTestSession();
    final context = OfflineSyncDatabaseContext(
      syncTables: testSyncTables,
      serializationManager: raw.db.serializationManager,
      onCommittedSpaces: publish,
    );
    final session = OfflineSyncDatabaseSession(
      raw.db,
      syncTables: testSyncTables,
      context: context,
      persistentUserId: persistentUserId,
    );
    await session.db.initialize();
    return session;
  }

  Future<int> revisionOf(OfflineSyncDatabaseSession session, UuidValue space) async =>
      (await OfflineSyncSpace.db.findFirstRow(
        session,
        where: (t) => t.uuidSpaceId.equals(space),
      ))!.syncRevision;

  group('Given two declared spaces writable by one user,', () {
    late List<Map<UuidValue, int>> publications;
    late OfflineSyncDatabaseSession session;
    late Set<UuidValue> ids;

    setUpAll(() async {
      publications = [];
      session = await writer(publications.add);
      final shared = await _grantSpace(session);
      ids = {testCrdtUserId, shared.uuidSpaceId};
    });

    group('when one transaction commits a row in each space,', () {
      late int publishedBeforeCommit;
      late List<OfflineSyncSpace> durableSpaces;
      late List<Person> rows;

      setUpAll(() async {
        await session.db.transactionForSpaces(testCrdtUserId, ids, (spaces) async {
          for (final id in ids) {
            await spaces.runForSpace(
              id,
              (tx) => Person.db.insertRow(
                session,
                Person(name: id.toString()),
                transaction: tx,
              ),
            );
          }
          publishedBeforeCommit = publications.length;
        });
        durableSpaces = await OfflineSyncSpace.db.find(session);
        rows = await Person.db.find(session);
      });

      test('then nothing is published before the commit.', () {
        expect(publishedBeforeCommit, 0);
      });

      test('then one post-commit publication carries both durable revisions.', () {
        expect(publications, [
          {for (final space in durableSpaces) space.uuidSpaceId: space.syncRevision},
        ]);
        expect(publications.single.keys.toSet(), ids);
      });

      test('then each row is stored in its own space.', () {
        expect(
          rows.map((row) => row.spaceId).toSet(),
          durableSpaces.map((s) => s.id).toSet(),
        );
      });
    });
  });

  group('Given a transaction with writes in two declared spaces,', () {
    late List<Map<UuidValue, int>> publications;
    late OfflineSyncDatabaseSession session;
    late Set<UuidValue> ids;

    setUpAll(() async {
      publications = [];
      session = await writer(publications.add);
      final shared = await _grantSpace(session);
      ids = {testCrdtUserId, shared.uuidSpaceId};
    });

    group('when its outer callback throws after both writes,', () {
      late StateError failure;
      late Object? caught;
      late List<Person> rows;

      setUpAll(() async {
        failure = StateError('rollback both spaces');
        caught = null;
        try {
          await session.db.transactionForSpaces<void>(testCrdtUserId, ids, (
            spaces,
          ) async {
            for (final id in ids) {
              await spaces.runForSpace(
                id,
                (tx) => Person.db.insertRow(
                  session,
                  Person(name: id.toString()),
                  transaction: tx,
                ),
              );
            }
            throw failure;
          });
        } on Object catch (error) {
          caught = error;
        }
        rows = await Person.db.find(session);
      });

      test('then the failure reaches the caller.', () {
        expect(caught, same(failure));
      });

      test('then no domain row escapes the rollback.', () {
        expect(rows, isEmpty);
      });

      test('then no revision is published.', () {
        expect(publications, isEmpty);
      });
    });
  });

  group('Given a transaction spanning personal and shared spaces,', () {
    late List<Map<UuidValue, int>> publications;
    late OfflineSyncDatabaseSession session;
    late OfflineSyncSpace shared;

    setUpAll(() async {
      publications = [];
      session = await writer(publications.add);
      shared = await _grantSpace(session);
    });

    group('when its shared scope rolls back and its personal scope commits,', () {
      late StateError failure;
      late Object? caught;
      late int personalRevision;
      late List<Person> rows;

      setUpAll(() async {
        failure = StateError('rollback shared scope');
        caught = null;
        await session.db.transactionForSpaces(
          testCrdtUserId,
          {testCrdtUserId, shared.uuidSpaceId},
          (spaces) async {
            try {
              await spaces.runForSpace<void>(shared.uuidSpaceId, (tx) async {
                await Person.db.insertRow(
                  session,
                  Person(name: 'discard'),
                  transaction: tx,
                );
                throw failure;
              });
            } on Object catch (error) {
              caught = error;
            }
            await spaces.runForSpace(
              testCrdtUserId,
              (tx) =>
                  Person.db.insertRow(session, Person(name: 'keep'), transaction: tx),
            );
          },
        );
        personalRevision = await revisionOf(session, testCrdtUserId);
        rows = await Person.db.find(session);
      });

      test('then the shared scope failure reaches the transaction callback.', () {
        expect(caught, same(failure));
      });

      test('then only the personal row is stored.', () {
        expect(rows.map((row) => row.name), ['keep']);
      });

      test('then only the surviving personal revision is published.', () {
        expect(publications, [
          {testCrdtUserId: personalRevision},
        ]);
      });
    });
  });

  group('Given a persistent transaction with a savepoint before its first write,', () {
    late List<Map<UuidValue, int>> publications;
    late OfflineSyncDatabaseSession session;

    setUpAll(() async {
      publications = [];
      session = await writer(publications.add, persistentUserId: testCrdtUserId);
    });

    group('when the caller rolls back and returns without another write,', () {
      late List<Person> rows;

      setUpAll(() async {
        await session.db.transaction((tx) async {
          final savepoint = await tx.createSavepoint();
          await Person.db.insertRow(session, Person(name: 'discard'), transaction: tx);
          await savepoint.rollback();
        });
        rows = await Person.db.find(session);
      });

      test('then no row is stored.', () {
        expect(rows, isEmpty);
      });

      test('then its discarded revision is not published.', () {
        expect(publications, isEmpty);
      });
    });
  });

  group('Given a persistent transaction that writes before a caller savepoint,', () {
    late List<Map<UuidValue, int>> publications;
    late OfflineSyncDatabaseSession session;

    setUpAll(() async {
      publications = [];
      session = await writer(publications.add, persistentUserId: testCrdtUserId);
    });

    group('when a later write rolls back and the earlier write commits,', () {
      late int revision;
      late List<Person> rows;

      setUpAll(() async {
        await session.db.transaction((tx) async {
          await Person.db.insertRow(session, Person(name: 'earlier'), transaction: tx);
          final savepoint = await tx.createSavepoint();
          await Person.db.insertRow(session, Person(name: 'discard'), transaction: tx);
          await savepoint.rollback();
        });
        revision = await revisionOf(session, testCrdtUserId);
        rows = await Person.db.find(session);
      });

      test('then only the earlier row is stored.', () {
        expect(rows.map((row) => row.name), ['earlier']);
      });

      test('then the earlier surviving revision is published.', () {
        expect(publications, [
          {testCrdtUserId: revision},
        ]);
      });
    });
  });

  group('Given a persistent transaction with a rolled-back first write,', () {
    late List<Map<UuidValue, int>> publications;
    late OfflineSyncDatabaseSession session;

    setUpAll(() async {
      publications = [];
      session = await writer(publications.add, persistentUserId: testCrdtUserId);
    });

    group('when a replacement write commits in the same transaction,', () {
      late int revision;
      late List<Person> rows;

      setUpAll(() async {
        await session.db.transaction((tx) async {
          final savepoint = await tx.createSavepoint();
          await Person.db.insertRow(session, Person(name: 'discard'), transaction: tx);
          await savepoint.rollback();
          await Person.db.insertRow(
            session,
            Person(name: 'replacement'),
            transaction: tx,
          );
        });
        revision = await revisionOf(session, testCrdtUserId);
        rows = await Person.db.find(session);
      });

      test('then only the replacement row is stored.', () {
        expect(rows.map((row) => row.name), ['replacement']);
      });

      test('then only the replacement durable revision is published.', () {
        expect(publications, [
          {testCrdtUserId: revision},
        ]);
      });
    });
  });

  group('Given an owned transaction paused after its row write,', () {
    late List<Map<UuidValue, int>> publications;
    late OfflineSyncDatabaseSession session;
    late Person row;
    late Completer<void> release;
    late Future<void> pending;

    setUpAll(() async {
      publications = [];
      session = await writer(publications.add);
      row = Person(id: const Uuid().v7obj(), name: 'committed');
      final entered = Completer<void>();
      release = Completer<void>();
      addTearDown(() {
        if (!release.isCompleted) release.complete();
      });
      pending = session.db.transactionForUser(testCrdtUserId, (tx) async {
        await Person.db.insertRow(session, row, transaction: tx);
        entered.complete();
        await release.future;
      });
      await entered.future;
    });

    group('when it is released and committed,', () {
      late int publishedWhilePaused;
      late int revision;
      late Person? persisted;

      setUpAll(() async {
        publishedWhilePaused = publications.length;
        release.complete();
        await pending;
        revision = await revisionOf(session, testCrdtUserId);
        persisted = await Person.db.findById(session, row.id!);
      });

      test('then nothing was published while it was paused.', () {
        expect(publishedWhilePaused, 0);
      });

      test('then its durable revision is published after commitment.', () {
        expect(publications, [
          {testCrdtUserId: revision},
        ]);
      });

      test('then its row is stored.', () {
        expect(persisted?.name, row.name);
      });
    });
  });

  group('Given an owned transaction that wrote a synchronized row,', () {
    late List<Map<UuidValue, int>> publications;
    late OfflineSyncDatabaseSession session;
    late Person row;

    setUpAll(() async {
      publications = [];
      session = await writer(publications.add);
      row = Person(id: const Uuid().v7obj(), name: 'rolled back');
    });

    group('when its action fails and rolls back,', () {
      late Object? failure;
      late Person? persisted;

      setUpAll(() async {
        failure = null;
        try {
          await session.db.transactionForUser(testCrdtUserId, (tx) async {
            await Person.db.insertRow(session, row, transaction: tx);
            throw StateError('injected rollback');
          });
        } on Object catch (error) {
          failure = error;
        }
        persisted = await Person.db.findById(session, row.id!);
      });

      test('then the failure reaches the caller.', () {
        expect(failure, isA<StateError>());
      });

      test('then the row does not escape the rollback.', () {
        expect(persisted, isNull);
      });

      test('then no commit hint is published.', () {
        expect(publications, isEmpty);
      });
    });
  });

  group('Given an unavailable hint publisher,', () {
    late int attempts;
    late OfflineSyncDatabaseSession session;

    setUpAll(() async {
      attempts = 0;
      session = await writer((_) {
        attempts++;
        throw StateError('unavailable transport');
      });
    });

    group('when a synchronized transaction commits,', () {
      late Person row;
      late Person? persisted;
      late List<(LogLevel, String)> warnings;

      setUpAll(() async {
        final logs = TestLogWriter();
        logWriter.add(logs);
        addTearDown(() => logWriter.remove(logs));
        row = Person(id: const Uuid().v7obj(), name: 'still durable');

        await session.db.transactionForUser(
          testCrdtUserId,
          (tx) => Person.db.insertRow(session, row, transaction: tx),
        );
        await log.flush();
        persisted = await Person.db.findById(session, row.id!);
        warnings = [
          for (final entry in logs.entries)
            if (entry.message.startsWith('Offline sync')) (entry.level, entry.message),
        ];
      });

      test('then the durable write still succeeds.', () {
        expect(persisted?.name, row.name);
      });

      test('then publication is attempted once.', () {
        expect(attempts, 1);
      });

      test('then the publication failure is logged as a warning.', () {
        expect(warnings, [
          (
            LogLevel.warning,
            'Offline sync could not publish commit hints: '
                'Bad state: unavailable transport. Other processes still see the '
                'changes at their next recovery scan.',
          ),
        ]);
      });
    });
  });
}

Future<OfflineSyncSpace> _grantSpace(OfflineSyncDatabaseSession session) async {
  final space = await OfflineSyncSpace.db.insertRow(
    session,
    OfflineSyncSpace(uuidSpaceId: const Uuid().v7obj()),
  );
  await OfflineSyncSpaceMember.db.insertRow(
    session,
    OfflineSyncSpaceMember(
      spaceId: space.id!,
      userUuid: testCrdtUserId,
      role: OfflineSyncSpaceRole.readWrite,
    ),
  );
  return space;
}
