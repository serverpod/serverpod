import 'package:serverpod_database/serverpod_database.dart'
    show DatabaseSerializationManager, Table, TableDefinition;
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart'
    hide Protocol;
import 'package:serverpod_offline_sync_test_client/serverpod_offline_sync_test_client.dart'
    as app;
import 'package:test/test.dart';

import '../test_tools/client_session.dart';

class _SchemaWithAuditAddress extends DatabaseSerializationManager {
  @override
  Table? getTableForType(Type type) => app.Protocol().getTableForType(type);

  @override
  List<TableDefinition> getTargetTableDefinitions() {
    final schema = app.Protocol().getTargetTableDefinitions();
    final address = schema.singleWhere(
      (t) => t.name == 'address' && t.schema == 'public',
    );
    return [
      ...schema,
      address.copyWith(
        schema: 'audit',
        dartName: 'HistoricalAddress',
        foreignKeys: [],
        indexes: [],
      ),
    ];
  }
}

void main() {
  initTestClientSession(createSessionPerTest: false);

  test('Given a unique foreign key to an untracked person, '
      'when initializing, '
      'then the diagnostic identifies the foreign key and both endpoints.', () async {
    final session = OfflineSyncDatabaseSession.wraps(
      await createAdditionalTestSession(),
      syncTables: [app.Address.t],
    );
    await expectLater(
      session.db.initialize(),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'constraint',
          contains('address_fk_1: public.address(inhabitantId) -> public.person(id)'),
        ),
      ),
    );
  });

  test(
    'Given the generated public address schema, '
    'when an unrelated audit schema also defines address, '
    'then the sync tables hash stays the same.',
    () {
      final publicHash = OfflineSyncEngine.computeSyncTablesHash(
        app.syncTables,
        tableDefinitions: app.Protocol().getTargetTableDefinitions(),
      );
      final hashWithAudit = OfflineSyncEngine.computeSyncTablesHash(
        app.syncTables,
        tableDefinitions: _SchemaWithAuditAddress().getTargetTableDefinitions(),
      );

      expect(hashWithAudit, publicHash);
    },
  );

  final rejectedByAddress = throwsA(
    isA<Exception>().having(
      (error) => error.toString(),
      'referencing column',
      contains('address.inhabitantId references it'),
    ),
  );

  group('Given a public address with an inhabitant,', () {
    late OfflineSyncDatabaseSession session;
    late app.Person person;
    late app.Address address;

    setUpAll(() async {
      (session, person, address) = await _addressWithInhabitant(app.Protocol());
    });

    test(
      'when deleting the inhabitant, '
      'then the deletion is rejected and the address keeps its inhabitant.',
      () async {
        await expectLater(
          session.db.transactionForUser(
            testCrdtUserId,
            (tx) => app.Person.db.deleteRow(session, person, transaction: tx),
          ),
          rejectedByAddress,
        );
        expect(
          (await app.Address.db.findById(session, address.id!))!.inhabitantId,
          person.id,
        );
      },
    );
  });

  group('Given a public address with an inhabitant and a same-named audit table,', () {
    late OfflineSyncDatabaseSession session;
    late app.Person person;
    late app.Address address;

    setUpAll(() async {
      (session, person, address) = await _addressWithInhabitant(
        _SchemaWithAuditAddress(),
      );
    });

    test(
      'when deleting the inhabitant, '
      'then the deletion is rejected and the address keeps its inhabitant.',
      () async {
        await expectLater(
          session.db.transactionForUser(
            testCrdtUserId,
            (tx) => app.Person.db.deleteRow(session, person, transaction: tx),
          ),
          rejectedByAddress,
        );
        expect(
          (await app.Address.db.findById(session, address.id!))!.inhabitantId,
          person.id,
        );
      },
    );
  });
}

Future<(OfflineSyncDatabaseSession, app.Person, app.Address)> _addressWithInhabitant(
  DatabaseSerializationManager protocol,
) async {
  final session = OfflineSyncDatabaseSession.wraps(
    await createAdditionalTestSession(),
    syncTables: app.syncTables,
    context: OfflineSyncDatabaseContext(
      syncTables: app.syncTables,
      serializationManager: protocol,
    ),
  );
  await session.db.initialize();
  final person = await session.db.transactionForUser(
    testCrdtUserId,
    (tx) =>
        app.Person.db.insertRow(session, app.Person(name: 'occupant'), transaction: tx),
  );
  final address = await session.db.transactionForUser(
    testCrdtUserId,
    (tx) => app.Address.db.insertRow(
      session,
      app.Address(street: 'Oak', inhabitantId: person.id),
      transaction: tx,
    ),
  );
  return (session, person, address);
}
