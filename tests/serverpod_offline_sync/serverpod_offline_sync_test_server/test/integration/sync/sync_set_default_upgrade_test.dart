import 'package:serverpod_database/serverpod_database.dart'
    show DatabaseSerializationManager, DatabaseSession, Table, TableDefinition;
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart'
    hide Protocol;
import 'package:serverpod_offline_sync_test_client/serverpod_offline_sync_test_client.dart';
import 'package:test/test.dart';

import '../test_tools/client_session.dart';
import '../test_tools/sync_topology.dart';

void main() {
  initTestClientSession(createSessionPerTest: false);

  group('Given a retained device whose company uses the old fallback town,', () {
    const oldFallback = UuidValue.raw('550e8400-e29b-41d4-a716-446655440000');
    const newFallback = UuidValue.raw('550e8400-e29b-41d4-a716-446655440001');
    late SyncNode device;
    late Company company;

    setUpAll(() async {
      device = await syncNode(await createAdditionalTestSession(), syncTables);
      final peer = await syncNode(await createAdditionalTestSession(), syncTables);
      final original = Town(id: const Uuid().v7obj(), name: 'Original');
      await peer.offlineSync.db.transactionForUser(testCrdtUserId, (tx) async {
        await Town.db.insert(peer.offlineSync, [
          original,
          Town(id: oldFallback, name: 'Old fallback'),
          Town(id: newFallback, name: 'New fallback'),
        ], transaction: tx);
      });
      await syncWithServer(device, peer);
      company = await device.offlineSync.db.transactionForUser(
        testCrdtUserId,
        (tx) => Company.db.insertRow(
          device.offlineSync,
          Company(name: 'Acme', townId: original.id),
          transaction: tx,
        ),
      );
      await peer.offlineSync.db.transactionForUser(
        testCrdtUserId,
        (tx) => Town.db.deleteRow(peer.offlineSync, original, transaction: tx),
      );
      await syncWithServer(device, peer);
      expect(
        (await Company.db.findById(device.offlineSync, company.id!))?.townId,
        oldFallback,
      );
    });

    group('when rebuilding for the new fallback fails and the device reopens,', () {
      Object? failure;
      late Company? retained;
      late Company? replayed;

      setUpAll(() async {
        await device.raw.db.unsafeExecute('''
CREATE TRIGGER fail_rebuild BEFORE UPDATE OF "townId" ON company
BEGIN SELECT RAISE(ABORT, 'interrupted fallback update'); END
''');
        try {
          await _openWithFallback(device.raw, newFallback).db.initialize();
        } on Object catch (error) {
          failure = error;
        } finally {
          await device.raw.db.unsafeExecute('DROP TRIGGER fail_rebuild');
        }
        final upgraded = _openWithFallback(device.raw, newFallback);
        final fresh = _openWithFallback(
          await createAdditionalTestSession(),
          newFallback,
        );
        retained = await Company.db.findById(upgraded, company.id!);
        final changes = await device.sync
            .collectPendingChanges(
              device.raw,
              checkpointsBySpaceUuid: {testCrdtUserId: 0},
            )
            .toList();
        await fresh.db.mergeChanges(changes, userId: testCrdtUserId);
        replayed = await Company.db.findById(fresh, company.id!);
      });

      test('then the interrupted update fails initialization.', () {
        expect(failure.toString(), contains('interrupted fallback update'));
      });

      test(
        'then the retained company and a fresh copy show the new fallback town.',
        () {
          expect([retained?.townId, replayed?.townId], [newFallback, newFallback]);
        },
      );
    });

    test('when the first read after changing back is a watch, '
        'then its first event uses the current fallback.', () async {
      final oldDevice = _openWithFallback(device.raw, oldFallback);
      await oldDevice.db.initialize();
      final reopened = _openWithFallback(device.raw, newFallback);
      final first = await Company.db
          .watch(reopened, where: (t) => t.id.equals(company.id))
          .first;
      expect(first.single.townId, newFallback);
    });
  });
}

OfflineSyncDatabaseSession _openWithFallback(DatabaseSession raw, UuidValue fallback) =>
    OfflineSyncDatabaseSession.wraps(
      raw,
      syncTables: syncTables,
      context: OfflineSyncDatabaseContext(
        syncTables: syncTables,
        serializationManager: _CompanySchema(fallback),
      ),
    );

class _CompanySchema extends DatabaseSerializationManager {
  _CompanySchema(this.fallback);

  final UuidValue fallback;

  @override
  Table? getTableForType(Type type) => Protocol().getTableForType(type);

  @override
  List<TableDefinition> getTargetTableDefinitions() {
    final tables = Protocol().getTargetTableDefinitions();
    final company = tables.singleWhere((t) => t.name == Company.t.tableName);
    company.columns.singleWhere((c) => c.name == 'townId').columnDefault =
        "'$fallback'";
    return tables;
  }
}
