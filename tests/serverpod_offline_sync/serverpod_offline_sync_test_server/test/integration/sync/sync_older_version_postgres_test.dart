import 'dart:io';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_offline_sync/src/sync/schema_history.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart';
import 'package:serverpod_offline_sync_test_server/src/generated/protocol.dart';
import 'package:serverpod_offline_sync_test_shared/serverpod_offline_sync_test_shared.dart'
    show SharedChild, SharedFlavor;
import 'package:test/test.dart';

import '../test_tools/older_version.dart';
import '../test_tools/postgres_migrations.dart';
import '../test_tools/serverpod_test_tools.dart';
import '../test_tools/sync_topology.dart';

/// The version of the application before these tables and columns were added.
final _older = OlderVersion({
  'person.surname',
  'shared_child.flavor',
  'types.anEnum',
  'types.optionalUuid',
  'types.jsonDocument',
  'types.jsonbNumbers',
  'unique_nullable',
});

void main() {
  final directory = Directory(
    '${Directory.systemTemp.path}/older_version_postgres_${const Uuid().v4()}',
  );

  setUpAll(() => preparePostgresMigrations(directory));

  tearDownAll(() async {
    if (directory.existsSync()) await directory.delete(recursive: true);
  });

  withServerpod(
    '[PostgreSQL with older versions]',
    rollbackDatabase: RollbackDatabase.disabled,
    serverDirectory: directory,
    configOverride: (config) => config.copyWith(
      apiServer: ServerConfig(
        port: 0,
        publicHost: 'localhost',
        publicPort: 0,
        publicScheme: 'http',
      ),
      database: PostgresDatabaseConfig.embedded(
        dataPath: '${directory.path}/postgres',
        name: 'serverpod_test',
        maxConnectionCount: 6,
      ),
    ),
    (sessions, _) {
      final current = OlderVersion(const {}).schema;
      late SyncNode node;
      late UuidValue space;

      setUpAll(() async {
        space = const Uuid().v7obj();
        node = await openVersion(sessions.build(), currentTables: syncTables);
      });

      Future<T> write<T>(Future<T> Function(Transaction tx) action) =>
          node.offlineSync.db.transactionForUser(space, action);

      Future<T> insert<T extends TableRow>(T row) =>
          write((tx) => node.offlineSync.db.insertRow<T>(row, transaction: tx));

      group('Given a follower that has all revisions of an older version,', () {
        late int revision;
        late Person person;
        late Types types;
        late SharedChild salted;
        late UniqueNullable added;

        setUpAll(() async {
          UuidValue id() => const Uuid().v7obj();
          person = await insert(Person(id: id(), name: 'Ada', surname: 'Lovelace'));
          await insert(Person(id: id(), name: 'Plato'));
          await insert(SharedChild(id: id(), name: 'plain'));
          salted = await insert(
            SharedChild(id: id(), name: 'salted', flavor: SharedFlavor.salted),
          );
          final empty = Types(
            id: id(),
            aBool: true,
            aDateTime: DateTime.utc(2026),
            aText: 'text',
            anInt: 1,
            anInt64: BigInt.one,
            aReal: 0.5,
            aBlob: ByteData(1),
          );
          await insert(empty);
          types = await insert(
            empty.copyWith(
              id: id(),
              anEnum: TypesEnum.values.first,
              optionalUuid: id(),
              jsonDocument: SyncDocument(title: 'title', enabled: true, numbers: [3]),
              jsonbNumbers: [1, 2],
            ),
          );
          added = await insert(UniqueNullable(id: id(), value: 1));
          final everything = await node.sync.captureChanges(
            node.raw,
            checkpointsBySpaceUuid: {space: 0},
          );
          revision = everything.checkpoints.single.revision;
        });

        Future<List<CrdtMergeChange>> capture(
          OfflineSyncSchemaVersion peerSchema, {
          Map<UuidValue, OfflineSyncSchemaVersion?> leftOut = const {},
          int since = 0,
        }) async => (await node.sync.captureChanges(
          node.raw,
          checkpointsBySpaceUuid: {space: since},
          peerSchema: peerSchema,
          leftOut: leftOut,
        )).changes;

        test('when capturing for the older version, '
            'then the new table is left out.', () async {
          final changes = await capture(_older.schema);

          expect(
            changes.map((change) => change.tableName).toSet(),
            {'person', 'shared_child', 'types'},
          );
        });

        test('when capturing for the current version, '
            'then only what adding the fields did not give it is sent.', () async {
          final changes = await capture(
            current,
            leftOut: {space: _older.schema},
            since: revision,
          );

          expect(
            changes.map(
              (change) => (
                change.uuidRowId,
                change is CrdtMergeUpdate ? change.columnName : null,
              ),
            ),
            unorderedEquals([
              (person.id, 'surname'),
              (salted.id, 'flavor'),
              (types.id, 'anEnum'),
              (types.id, 'optionalUuid'),
              (types.id, 'jsonDocument'),
              (types.id, 'jsonbNumbers'),
              (added.id, null),
            ]),
          );
        });
      });

      group('Given a person whose surname field was added after it,', () {
        late Person person;

        setUpAll(() async {
          person = await insert(Person(id: const Uuid().v7obj(), name: 'Grace'));
          await node.raw.db.unsafeExecute(
            'DELETE FROM "crdt_schema_columns" WHERE "name" = \'surname\'',
          );
          node = await openVersion(sessions.build(), currentTables: syncTables);
        });

        Future<List<CrdtDataField>> surnameFields() => CrdtDataField.db.find(
          node.raw,
          where: (t) =>
              t.row.uuidRowId.equals(person.id) & t.column.name.equals('surname'),
        );

        test('when the whole row is saved without a surname, '
            'then the field still counts as written by nobody.', () async {
          await write(
            (tx) => Person.db.updateRow(
              node.offlineSync,
              person.copyWith(name: 'Grace Hopper'),
              transaction: tx,
            ),
          );

          expect((await surnameFields()).map((field) => field.isUnwritten), [true]);
        });

        test('when the whole row is saved with a surname, '
            'then the field counts as written.', () async {
          await write(
            (tx) => Person.db.updateRow(
              node.offlineSync,
              person.copyWith(surname: 'Hopper'),
              transaction: tx,
            ),
          );

          expect((await surnameFields()).map((field) => field.isUnwritten), [false]);
        });
      });
    },
  );
}
