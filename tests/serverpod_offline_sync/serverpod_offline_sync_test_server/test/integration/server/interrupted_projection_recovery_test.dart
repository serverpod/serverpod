@Timeout(Duration(minutes: 4))
library;

import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart'
    show OfflineSyncDatabaseSession;
import 'package:serverpod_offline_sync_test_client/migrations/migration_registry.dart'
    as client;
import 'package:serverpod_offline_sync_test_server/src/generated/protocol.dart'
    as server;
import 'package:test/test.dart';

import '../test_tools/postgres_migrations.dart';
import '../test_tools/projection_recovery_fixture.dart';
import '../test_tools/serverpod_test_tools.dart';

void main() {
  late String workerExecutable;
  final directory = Directory(
    '${Directory.systemTemp.path}/recovery_${const Uuid().v4()}',
  );

  setUpAll(() async {
    workerExecutable = await buildProjectionRecoveryWorker();
    addTearDown(() async {
      if (directory.existsSync()) await directory.delete(recursive: true);
    });
    await preparePostgresMigrations(directory);
  });

  withServerpod(
    '[PostgreSQL projection recovery]',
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
        maxConnectionCount: 8,
      ),
    ),
    (sessions, _) {
      test(
        'Given a fresh PostgreSQL session, '
        'when a watch is created before initialization, '
        'then the watch reports that PostgreSQL is unsupported.',
        () {
          final session = OfflineSyncDatabaseSession.wraps(
            sessions.build(),
            syncTables: server.syncTables,
          );

          expect(() => server.Unique.db.watch(session), throwsUnsupportedError);
        },
      );

      test(
        'Given two PostgreSQL spaces with conflicting unique names and stale projections, '
        'when processes stop after registry commit, during repair and between spaces, '
        'then a concurrent opener recovers committed facts, projected values and visibility.',
        () async {
          final fixture = await ProjectionRecoveryFixture.open(
            sessions.build(),
            workerExecutable: workerExecutable,
            databasePath: '${directory.path}/postgres',
          );
          final reference = await fixture.rebuildConflictingNamesInTwoSpaces();
          await fixture.leaveStaleProjectionsAndMissingColumn();

          await fixture.interruptReadAfterRegistryCommit();
          await fixture.interruptWriteBeforeSpaceCommit();
          await fixture.interruptCaptureAfterSpaceCommit();
          await fixture.recoverWithCompetingReader();
          final recovered = await fixture.snapshot();
          await fixture.verifyCompetingRegistryWriters();

          expect(recovered, reference);
        },
      );
    },
  );

  test(
    'Given two SQLite spaces with conflicting unique names and stale projections, '
    'when processes stop after registry commit, during repair and between spaces, '
    'then a concurrent opener recovers committed facts, projected values and visibility.',
    () async {
      final path = '${directory.path}/device.db';
      final raw = await ClientDatabaseSession.open(
        path,
        server.Protocol(),
        clientMigrations: client.MigrationRegistry.migrations,
      );
      addTearDown(raw.close);
      final fixture = await ProjectionRecoveryFixture.open(
        raw,
        workerExecutable: workerExecutable,
        databasePath: path,
      );
      final reference = await fixture.rebuildConflictingNamesInTwoSpaces();
      await fixture.leaveStaleProjectionsAndMissingColumn();

      await fixture.interruptReadAfterRegistryCommit();
      await fixture.interruptWriteBeforeSpaceCommit();
      await fixture.interruptCaptureAfterSpaceCommit();
      await fixture.recoverWithCompetingReader();

      expect(await fixture.snapshot(), reference);
    },
  );
}
