import 'dart:typed_data';

import 'package:serverpod_database/serverpod_database.dart'
    show ColumnType, TableDefinition, Transaction;
// Only the migration generator and this test need the SQL of a default.
// ignore: implementation_imports
import 'package:serverpod_database/src/adapters/sqlite/sqlite_default_value.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart'
    hide Protocol;
import 'package:serverpod_offline_sync_test_client/serverpod_offline_sync_test_client.dart';
import 'package:serverpod_offline_sync_test_shared/serverpod_offline_sync_test_shared.dart'
    show SharedChild, SharedFlavor;
import 'package:test/test.dart';

import '../test_tools/client_session.dart';
import '../test_tools/older_version.dart';
import '../test_tools/sync_topology.dart';

/// The version of the application before these tables and columns were added.
final _older = OlderVersion({
  'person.surname',
  'shared_child.flavor',
  'unique_nullable',
  'required_cascade_child',
});

void main() {
  initTestClientSession(createSessionPerTest: false);

  group('Given a server that only added to the version of an app,', () {
    late SyncNode server;
    late SyncNode app;
    late Person person;

    setUpAll(() async {
      server = await _openServer();
      app = await _openApp(_older);
      person = await server.insertPerson('Ada', surname: 'Lovelace');
      await server.insertNewTables(person);
    });

    group('when the app syncs,', () {
      late VersionedSync round;
      late Person sentByApp;

      setUpAll(() async {
        sentByApp = await app.insertPerson('Grace');
        round = await syncVersions(app, server, version: _older);
      });

      test('then both sides complete.', () {
        expect([round.appError, round.serverError], [null, null]);
      });

      test('then the app only receives the tables it has.', () {
        expect(round.toApp.map((change) => (change.tableName, change.uuidRowId)), [
          (Person.t.tableName, person.id),
        ]);
      });

      test('then both sides have both people.', () async {
        for (final node in [app, server]) {
          expect((await node.person(person.id!))?.name, 'Ada');
          expect((await node.person(sentByApp.id!))?.name, 'Grace');
        }
      });
    });

    group('when the server edits a field that the app has and one it does not,', () {
      late VersionedSync round;

      setUpAll(() async {
        await server.write(
          (tx) => Person.db.updateRow(
            server.offlineSync,
            person.copyWith(name: 'Ada King', surname: 'King'),
            columns: (t) => [t.name, t.surname],
            transaction: tx,
          ),
        );
        round = await syncVersions(app, server, version: _older);
      });

      test('then the app only receives the field it has.', () {
        expect(
          round.toApp.map((change) => (change as CrdtMergeUpdate).columnName),
          ['name'],
        );
      });
    });
  });

  final beforeNoAction = OlderVersion({'restrict_child'});
  final beforeBoth = OlderVersion({'restrict_child', 'person.surname'});
  for (final (reason, history, version) in [
    ('from before a new NoAction relation', [beforeNoAction], beforeNoAction),
    (
      'from before an addition that a new NoAction relation follows',
      [beforeNoAction, beforeBoth],
      beforeBoth,
    ),
    ('that the server does not know', [_older], OlderVersion({'types'})),
  ]) {
    group('Given an app on a version $reason,', () {
      late SyncNode server;
      late SyncNode app;

      setUpAll(() async {
        server = await _openServer(history);
        app = await _openApp(version);
      });

      group('when the app syncs,', () {
        late VersionedSync round;

        setUpAll(() async {
          round = await syncVersions(app, server, version: version);
        });

        test('then the server refuses the version of the app.', () {
          expect(
            round.serverError,
            isA<OfflineSyncTablesHashMismatchException>()
                .having((e) => e.received, 'received', app.sync.currentSyncTablesHash)
                .having(
                  (e) => e.expected,
                  'expected',
                  server.sync.currentSyncTablesHash,
                ),
          );
        });

        test('then the app reports the version of the server.', () {
          expect(
            round.appError,
            isA<OfflineSyncTablesHashMismatchException>().having(
              (e) => e.received,
              'received',
              server.sync.currentSyncTablesHash,
            ),
          );
        });
      });
    });
  }

  group('Given an older app that deleted a person with a surname,', () {
    late SyncNode server;
    late SyncNode app;
    late SyncNode current;
    late Person person;

    setUp(() async {
      server = await _openServer();
      app = await _openApp(_older);
      current = await _openApp();
      person = await current.insertPerson('Ada', surname: 'Lovelace');
      await syncVersions(current, server);
      await syncVersions(app, server, version: _older);
      await app.write(
        (tx) => Person.db.deleteRow(app.offlineSync, person, transaction: tx),
      );
      await syncVersions(app, server, version: _older);
      await syncVersions(current, server);
    });

    /// Restores the person the way an app does that has no surname field.
    Future<void> restore() => app.write(
      (tx) => Person.db.insertRow(
        app.offlineSync,
        Person(id: person.id, name: 'Ada again'),
        transaction: tx,
      ),
    );

    test('when it restores the person and everyone syncs, '
        'then the person keeps the surname on the server and other apps.', () async {
      await restore();
      await syncVersions(app, server, version: _older);
      await syncVersions(current, server);

      for (final node in [server, current]) {
        final restored = await node.person(person.id!);
        expect((restored?.name, restored?.surname), ('Ada again', 'Lovelace'));
      }
    });

    test('when it restores the person, updates, and everyone syncs, '
        'then the person keeps the surname everywhere.', () async {
      await restore();
      app = await openVersion(app.raw);
      await syncVersions(app, server);
      await syncVersions(current, server);

      for (final node in [server, current, app]) {
        final restored = await node.person(person.id!);
        expect((restored?.name, restored?.surname), ('Ada again', 'Lovelace'));
      }
    });

    test('when it updates, restores the person without a surname, and syncs, '
        'then the person keeps the surname everywhere.', () async {
      app = await openVersion(app.raw);
      await restore();
      await syncVersions(app, server);
      await syncVersions(current, server);

      for (final node in [server, current, app]) {
        final restored = await node.person(person.id!);
        expect((restored?.name, restored?.surname), ('Ada again', 'Lovelace'));
      }
    });

    test('when it updates, restores the person with another surname, and syncs, '
        'then the person has the new surname everywhere.', () async {
      app = await openVersion(app.raw);
      await app.write(
        (tx) => Person.db.insertRow(
          app.offlineSync,
          Person(id: person.id, name: 'Ada again', surname: 'King'),
          transaction: tx,
        ),
      );
      await syncVersions(app, server);
      await syncVersions(current, server);

      for (final node in [server, current, app]) {
        expect((await node.person(person.id!))?.surname, 'King');
      }
    });
  });

  group('Given an app that synced on an older version and was updated,', () {
    late SyncNode server;
    late SyncNode app;
    late Person person;
    late Person edited;
    late Person withoutSurname;
    late SharedChild plain;
    late SharedChild salted;
    late UniqueNullable newRow;
    late UniqueNullable deletedRow;

    setUp(() async {
      server = await _openServer();
      app = await _openApp(_older);
      person = await server.insertPerson('Ada', surname: 'Lovelace');
      edited = await server.insertPerson('Grace');
      withoutSurname = await app.insertPerson('Plato');
      (newRow, deletedRow) = await server.insertNewTables(person);
      (plain, salted) = await server.write(
        (tx) async => (
          await SharedChild.db.insertRow(
            server.offlineSync,
            SharedChild(id: const Uuid().v7obj(), name: 'plain'),
            transaction: tx,
          ),
          await SharedChild.db.insertRow(
            server.offlineSync,
            SharedChild(
              id: const Uuid().v7obj(),
              name: 'salted',
              flavor: SharedFlavor.salted,
            ),
            transaction: tx,
          ),
        ),
      );
      await syncVersions(app, server, version: _older);
      await server.write((tx) async {
        await Person.db.updateRow(
          server.offlineSync,
          edited.copyWith(surname: 'Hopper'),
          columns: (t) => [t.surname],
          transaction: tx,
        );
        await UniqueNullable.db.deleteRow(
          server.offlineSync,
          deletedRow,
          transaction: tx,
        );
      });
      await syncVersions(app, server, version: _older);
      app = await openVersion(app.raw);
    });

    Future<void> expectServerValues() async {
      expect((await app.person(person.id!))?.surname, 'Lovelace');
      expect((await app.person(edited.id!))?.surname, 'Hopper');
      expect((await app.person(withoutSurname.id!))?.surname, isNull);
      final (children, values, parents) = await app.write(
        (tx) async => (
          await SharedChild.db.find(app.offlineSync, transaction: tx),
          await UniqueNullable.db.find(app.offlineSync, transaction: tx),
          await RequiredCascadeChild.db.find(app.offlineSync, transaction: tx),
        ),
      );
      expect(
        {for (final child in children) child.id: child.flavor},
        {plain.id: SharedFlavor.plain, salted.id: SharedFlavor.salted},
      );
      expect(values.map((row) => (row.id, row.value)), [(newRow.id, 1)]);
      expect(parents.map((row) => row.parentId), [person.id]);
    }

    test('when it syncs, '
        'then it has the new fields and tables of the server.', () async {
      await syncVersions(app, server);

      await expectServerValues();
    });

    test('when it syncs, '
        'then it receives no value that adding the field already gave it.', () async {
      final round = await syncVersions(app, server);

      expect(
        round.toApp.whereType<CrdtMergeUpdate>().map(
          (c) => (c.uuidRowId, c.columnName),
        ),
        unorderedEquals([
          (person.id, 'surname'),
          (edited.id, 'surname'),
          (salted.id, 'flavor'),
        ]),
      );
    });

    test('when it syncs with a server that no longer has its old definition, '
        'then it has the new fields and tables of the server.', () async {
      server = await openVersion(server.raw, olderDefinitions: definitionsOf([]));
      await syncVersions(app, server);

      await expectServerValues();
    });

    test('when it syncs twice, '
        'then the second sync sends nothing.', () async {
      await syncVersions(app, server);
      final second = await syncVersions(app, server);

      expect([...second.toApp, ...second.toServer], isEmpty);
    });

    test('when the server misses the acknowledgement and deletes a new row, '
        'then the next sync leaves the app without that row.', () async {
      final lost = await syncVersions(app, server, loseAcknowledgement: true);
      expect(lost.serverError, isA<OfflineSyncStreamClosedException>());
      await server.write(
        (tx) =>
            UniqueNullable.db.deleteRow(server.offlineSync, newRow, transaction: tx),
      );

      await syncVersions(app, server);

      final values = await app.write(
        (tx) => UniqueNullable.db.find(app.offlineSync, transaction: tx),
      );
      expect(values, isEmpty);
    });

    test('when it saves whole rows before it syncs, '
        'then it keeps the new values of the server.', () async {
      await app.write((tx) async {
        for (final id in [person.id!, edited.id!]) {
          final row = await Person.db.findById(app.offlineSync, id, transaction: tx);
          await Person.db.updateRow(
            app.offlineSync,
            row!.copyWith(name: '${row.name}!'),
            transaction: tx,
          );
        }
        final child = await SharedChild.db.findById(
          app.offlineSync,
          salted.id!,
          transaction: tx,
        );
        await SharedChild.db.updateRow(app.offlineSync, child!, transaction: tx);
      });
      await syncVersions(app, server);

      await expectServerValues();
      final onServer = await server.person(person.id!);
      expect((onServer?.name, onServer?.surname), ('Ada!', 'Lovelace'));
    });

    test('when it clears a new field by name before it syncs, '
        'then the field is empty everywhere.', () async {
      await app.write(
        (tx) => Person.db.updateRow(
          app.offlineSync,
          person.copyWith(surname: null),
          columns: (t) => [t.surname],
          transaction: tx,
        ),
      );
      await syncVersions(app, server);

      for (final node in [app, server]) {
        expect((await node.person(person.id!))?.surname, isNull);
      }
    });

    test('when it sets a new field by saving the whole row before it syncs, '
        'then the field has that value everywhere.', () async {
      await app.write((tx) async {
        final row = await Person.db.findById(
          app.offlineSync,
          person.id!,
          transaction: tx,
        );
        await Person.db.updateRow(
          app.offlineSync,
          row!.copyWith(surname: 'King'),
          transaction: tx,
        );
      });
      await syncVersions(app, server);

      for (final node in [app, server]) {
        expect((await node.person(person.id!))?.surname, 'King');
      }
    });
  });

  group(
    'Given an app from before a field whose default changed after it was added,',
    () {
      late SyncNode server;
      late SyncNode app;
      late SharedChild plain;

      setUp(() async {
        server = await openVersion(
          await createAdditionalTestSession(),
          olderDefinitions: () => Stream.fromIterable([
            _definitionsWithDefaultSalted(),
            _older.getTargetTableDefinitions(),
          ]),
        );
        app = await _openApp(_older);
        plain = await server.write(
          (tx) => SharedChild.db.insertRow(
            server.offlineSync,
            SharedChild(id: const Uuid().v7obj(), name: 'plain'),
            transaction: tx,
          ),
        );
        await syncVersions(app, server, version: _older);

        // The migrations of the app add the field with its first default.
        await app.raw.db.unsafeExecute("UPDATE shared_child SET flavor = 'salted'");
        app = await openVersion(app.raw);
      });

      Future<SharedChild?> child(SyncNode node) => node.write(
        (tx) => SharedChild.db.findById(node.offlineSync, plain.id!, transaction: tx),
      );

      test('when it updates and syncs, '
          'then it has the value of the server.', () async {
        await syncVersions(app, server);

        expect((await child(app))?.flavor, SharedFlavor.plain);
      });

      test('when it updates, saves the whole row, and syncs, '
          'then everyone has the value of the server.', () async {
        final row = await child(app);
        await app.write(
          (tx) => SharedChild.db.updateRow(
            app.offlineSync,
            row!.copyWith(name: 'renamed'),
            transaction: tx,
          ),
        );
        await syncVersions(app, server);

        for (final node in [app, server]) {
          final saved = await child(node);
          expect((saved?.name, saved?.flavor), ('renamed', SharedFlavor.plain));
        }
      });
    },
  );

  group('Given an app that restored a person before it received the surname,', () {
    late SyncNode app;
    late Person person;

    setUp(() async {
      final server = await _openServer();
      app = await _openApp(_older);
      person = await server.insertPerson('Ada', surname: 'Lovelace');
      await syncVersions(app, server, version: _older);
      await app.write(
        (tx) => Person.db.deleteRow(app.offlineSync, person, transaction: tx),
      );
      await app.insertPerson('Ada again', id: person.id);
      app = await openVersion(app.raw);
      await syncVersions(app, server);
    });

    test('when an empty database receives everything from the app, '
        'then it knows that the surname is older than the rest.', () async {
      final empty = await _openApp();
      await pushChanges(app, empty);

      expect((await empty.person(person.id!))?.surname, 'Lovelace');
      final clock = await empty.clockOf('surname', person.id!);
      expect(clock, await app.clockOf('surname', person.id!));
      expect(clock < await empty.clockOf('name', person.id!), isTrue);
    });
  });

  group('Given an app whose update generated its own values for a new field,', () {
    late SyncNode server;
    late SyncNode app;
    late List<Types> rows;

    /// Adds `types.optionalUuid` with the default `random`, the way a
    /// migration does: every row of every database gets another value.
    Future<SyncNode> migrate(SyncNode node, {bool isServer = false}) async {
      final value = ColumnType.uuid.getSqliteColumnDefault('random');
      await node.raw.db.unsafeExecute('UPDATE types SET "optionalUuid" = $value');
      return openVersion(
        node.raw,
        version: _withRandomUuid,
        olderDefinitions: isServer ? definitionsOf([_beforeUuid]) : null,
      );
    }

    setUp(() async {
      server = await openVersion(
        await createAdditionalTestSession(),
        version: _beforeUuid,
        olderDefinitions: definitionsOf([]),
      );
      app = await _openApp(_beforeUuid);
      rows = await server.write(
        (tx) => Types.db.insert(
          server.offlineSync,
          [
            for (final text in ['first', 'second'])
              Types(
                id: const Uuid().v7obj(),
                aBool: false,
                aDateTime: DateTime.utc(2026),
                aText: text,
                anInt: 1,
                anInt64: BigInt.zero,
                aReal: 0,
                aBlob: ByteData(0),
              ),
          ],
          transaction: tx,
        ),
      );
      await syncVersions(app, server, version: _beforeUuid);
    });

    Future<List<Types>> read(SyncNode node) => node.write(
      (tx) => Types.db.find(
        node.offlineSync,
        orderBy: (t) => t.aText,
        transaction: tx,
      ),
    );

    Future<void> expectServerValues() async {
      final onServer = await read(server);
      expect(onServer.map((row) => row.optionalUuid), everyElement(isNotNull));
      expect(
        (await read(app)).map((row) => row.optionalUuid),
        onServer.map((row) => row.optionalUuid),
      );
    }

    test('when it syncs, '
        'then it has the values of the server.', () async {
      server = await migrate(server, isServer: true);
      app = await migrate(app);
      await syncVersions(app, server);

      await expectServerValues();
    });

    test('when it syncs with a server that did not record its version, '
        'then it has the values of the server.', () async {
      await OfflineSyncPeer.db.updateWhere(
        server.raw,
        columnValues: (t) => [t.syncTablesHash(null)],
        where: (t) => t.userUuid.equals(testCrdtUserId),
      );
      server = await migrate(server, isServer: true);
      app = await migrate(app);
      await syncVersions(app, server);

      await expectServerValues();
    });

    test('when it receives a row that another app added before both updated, '
        'then it has the value that the other app gave the server.', () async {
      final other = await _openApp(_beforeUuid);
      await syncVersions(other, server, version: _beforeUuid);
      await other.write(
        (tx) => Types.db.insertRow(
          other.offlineSync,
          rows.first.copyWith(id: const Uuid().v7obj(), aText: 'third'),
          transaction: tx,
        ),
      );
      server = await migrate(server, isServer: true);
      final updated = await migrate(other);
      await syncVersions(updated, server);
      await syncVersions(app, server, version: _beforeUuid);
      app = await migrate(app);
      await syncVersions(app, server);

      final uuids = {
        for (final row in await read(updated)) row.aText: row.optionalUuid,
      };
      expect((await read(server)).last.optionalUuid, uuids['third']);
      await expectServerValues();
    });

    test('when it saves a whole row before it syncs, '
        'then the server keeps the value it accepted.', () async {
      server = await migrate(server, isServer: true);
      final accepted = const Uuid().v4obj();
      await server.write(
        (tx) => Types.db.updateRow(
          server.offlineSync,
          rows.first.copyWith(optionalUuid: accepted),
          columns: (t) => [t.optionalUuid],
          transaction: tx,
        ),
      );
      app = await migrate(app);
      final row = (await read(app)).first;
      await app.write(
        (tx) => Types.db.updateRow(
          app.offlineSync,
          row.copyWith(anInt: 2),
          transaction: tx,
        ),
      );
      await syncVersions(app, server);

      final saved = (await read(server)).first;
      expect((saved.anInt, saved.optionalUuid), (2, accepted));
      await expectServerValues();
    });
  });

  test('Given an updated app with more spaces than a query has terms, '
      'when the server captures what the app lacks, '
      'then it has the new rows of every space.', () async {
    final server = await _openServer();
    final spaces = [for (var index = 0; index < 300; index++) const Uuid().v7obj()];
    for (final space in spaces) {
      await server.offlineSync.db.transactionForUser(
        space,
        (tx) => UniqueNullable.db.insertRow(
          server.offlineSync,
          UniqueNullable(id: const Uuid().v7obj(), value: 1),
          transaction: tx,
        ),
      );
    }

    final acknowledged = await server.sync.captureChanges(
      server.raw,
      checkpointsBySpaceUuid: {for (final space in spaces) space: 0},
      peerSchema: _older.schema,
    );

    final capture = await server.sync.captureChanges(
      server.raw,
      checkpointsBySpaceUuid: {
        for (final checkpoint in acknowledged.checkpoints)
          checkpoint.uuidSpaceId: checkpoint.revision,
      },
      peerSchema: OlderVersion(const {}).schema,
      leftOut: {for (final space in spaces) space: _older.schema},
    );

    expect(acknowledged.changes, isEmpty);
    expect(capture.changes.map((change) => change.uuidSpaceId).toSet(), spaces.toSet());
  });
}

/// The version of the application before `types.optionalUuid` was added.
final _beforeUuid = OlderVersion({'types.optionalUuid'});

/// The current version with a generated default for `types.optionalUuid`.
final _withRandomUuid = OlderVersion(
  const {},
  randomDefaults: {'types.optionalUuid'},
);

/// The definitions of the current version when the default of
/// `shared_child.flavor` was still another one.
List<TableDefinition> _definitionsWithDefaultSalted() => [
  for (final table in OlderVersion(const {}).getTargetTableDefinitions())
    table.copyWith(
      columns: [
        for (final column in table.columns)
          if (table.name == SharedChild.t.tableName && column.name == 'flavor')
            column.copyWith(columnDefault: "'salted'")
          else
            column,
      ],
    ),
];

/// Opens a server on the current version whose migrations hold [history],
/// newest first.
Future<SyncNode> _openServer([List<OlderVersion>? history]) async => openVersion(
  await createAdditionalTestSession(),
  olderDefinitions: definitionsOf(history ?? [_older]),
);

/// Opens a new app on [version], or on the current one if null.
Future<SyncNode> _openApp([OlderVersion? version]) async =>
    openVersion(await createAdditionalTestSession(), version: version);

extension on SyncNode {
  Future<T> write<T>(Future<T> Function(Transaction tx) action) =>
      offlineSync.db.transactionForUser(testCrdtUserId, action);

  Future<Person> insertPerson(String name, {String? surname, UuidValue? id}) => write(
    (tx) => Person.db.insertRow(
      offlineSync,
      Person(id: id ?? const Uuid().v7obj(), name: name, surname: surname),
      transaction: tx,
    ),
  );

  /// When [columnName] was written in the person with [id].
  Future<Hlc> clockOf(String columnName, UuidValue id) async {
    final row = await CrdtDataRow.db.findFirstRow(
      raw,
      where: (t) => t.uuidRowId.equals(id),
      include: CrdtDataRow.include(node: CrdtNode.include()),
    );
    final field = await CrdtDataField.db.findFirstRow(
      raw,
      where: (t) => t.rowId.equals(row!.id) & t.column.name.equals(columnName),
      include: CrdtDataField.include(node: CrdtNode.include()),
    );
    return field?.hlc ?? row!.hlc;
  }

  Future<Person?> person(UuidValue id) =>
      write((tx) => Person.db.findById(offlineSync, id, transaction: tx));

  /// Inserts two rows of a new table, and one of a new table that refers to
  /// [parent].
  Future<(UniqueNullable, UniqueNullable)> insertNewTables(Person parent) =>
      write((tx) async {
        await RequiredCascadeChild.db.insertRow(
          offlineSync,
          RequiredCascadeChild(
            id: const Uuid().v7obj(),
            name: 'child',
            parentId: parent.id!,
          ),
          transaction: tx,
        );
        final [first, second] = await UniqueNullable.db.insert(
          offlineSync,
          [
            UniqueNullable(id: const Uuid().v7obj(), value: 1),
            UniqueNullable(id: const Uuid().v7obj(), value: 2),
          ],
          transaction: tx,
        );
        return (first, second);
      });
}
