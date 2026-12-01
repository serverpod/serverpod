import 'package:serverpod/serverpod.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart';
import 'package:serverpod_offline_sync_test_server/src/generated/protocol.dart'
    as server;
import 'package:test/test.dart';

import '../test_tools/serverpod_test_tools.dart';

const _channel = 'serverpod_offline_sync.commitHints';

void main() {
  final syncTables = [server.Person.t];

  /// Commits one synchronized row in [user]'s personal space through the
  /// database the server's interceptor gives its sessions.
  Future<void> writeAs(Session session, UuidValue user) {
    final db =
        offlineSyncDatabaseInterceptor(session, session.db) as OfflineSyncDatabase;
    return db.transactionForUser(
      user,
      (tx) => db.insertRow(
        server.Person(id: const Uuid().v7obj(), name: 'hinted'),
        transaction: tx,
      ),
    );
  }

  withServerpod(
    'Given offline sync initialized without a commit hint transport,',
    (sessionBuilder, _) {
      late Session session;
      late List<SerializableModel> posted;

      setUp(() {
        session = sessionBuilder.build();
        session.serverpod.initializeOfflineSync(syncTables: syncTables);
        posted = [];
        session.messages.addListener(_channel, posted.add);
      });

      group('when a synchronized write commits,', () {
        late UuidValue user;
        late int revision;

        setUp(() async {
          user = const Uuid().v7obj();
          await writeAs(session, user);
          await pumpEventQueue();
          revision = (await OfflineSyncSpace.db.findFirstRow(
            session,
            where: (t) => t.uuidSpaceId.equals(user),
          ))!.syncRevision;
        });

        test(
          'then one hint with its space revision is posted on the message central.',
          () {
            expect(
              posted.map((message) => (message as OfflineSyncCommitHint).revisions),
              [
                {user: revision},
              ],
            );
          },
        );
      });
    },
  );

  withServerpod(
    'Given offline sync initialized with commit hints turned off,',
    (sessionBuilder, _) {
      late Session session;
      late List<SerializableModel> posted;

      setUp(() {
        session = sessionBuilder.build();
        session.serverpod.initializeOfflineSync(
          syncTables: syncTables,
          commitHints: OfflineSyncCommitHints.none,
        );
        posted = [];
        session.messages.addListener(_channel, posted.add);
      });

      group('when a synchronized write commits,', () {
        setUp(() async {
          await writeAs(session, const Uuid().v7obj());
          await pumpEventQueue();
        });

        test('then no hint is posted on the message central.', () {
          expect(posted, isEmpty);
        });
      });
    },
  );
}
