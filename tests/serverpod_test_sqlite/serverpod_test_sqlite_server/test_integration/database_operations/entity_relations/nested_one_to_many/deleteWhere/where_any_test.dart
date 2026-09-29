import 'package:serverpod/serverpod.dart' show Session;
import 'package:serverpod_test_sqlite_server/src/generated/protocol.dart';
import 'package:serverpod/database.dart' as db;
import 'package:serverpod_test_sqlite_server/test_util/test_serverpod.dart';
import 'package:test/test.dart';

void main() {
  late Session session;
  setUpAll(() async {
    session = await IntegrationTestServer().session();
  });
  tearDownAll(() => closeTestSession(session));

  group(
    'Given models with one to many relation nested in a one to one relation',
    () {
      tearDown(() async {
        await Player.db.deleteWhere(
          session,
          where: (_) => db.Constant.bool(true),
        );
        await Team.db.deleteWhere(
          session,
          where: (_) => db.Constant.bool(true),
        );
        await Arena.db.deleteWhere(
          session,
          where: (_) => db.Constant.bool(true),
        );
      });

      test(
        'when deleting models filtered on any nested many relation then result is as expected.',
        () async {
          var players = await Player.db.insert(session, [
            Player(name: 'Alex'),
            Player(name: 'Viktor'),
            Player(name: 'Isak'),
          ]);

          var arenas = await Arena.db.insert(session, [
            Arena(name: 'Eagle Stadium'),
            Arena(name: 'Bulls Arena'),
            Arena(name: 'Shark Tank'),
          ]);

          var teams = await Team.db.insert(session, [
            Team(name: 'Eagles', arenaId: arenas[0].id),
            Team(name: 'Bulls', arenaId: arenas[1].id),
            Team(name: 'Sharks', arenaId: arenas[2].id),
          ]);

          // Attach Alex and Viktor to Eagles
          await Team.db.attach.players(
            session,
            teams[0],
            players.sublist(0, 2),
          );
          // Attach Isak to Bulls
          await Team.db.attachRow.players(session, teams[1], players[2]);

          var deletedArenas = await Arena.db.deleteWhere(
            session,
            // Delete all arenas with teams that have any player.
            where: (a) => a.team.players.any(),
          );

          expect(deletedArenas, hasLength(2));
          var deletedArenaIds = deletedArenas.map((c) => c.id).toList();
          expect(
            deletedArenaIds,
            containsAll([
              arenas[0].id, // Eagle Stadium
              arenas[1].id, // Bulls Arena
            ]),
          );
        },
      );

      test(
        'when deleting models filtered on filtered any nested many relation then result is as expected.',
        () async {
          var players = await Player.db.insert(session, [
            Player(name: 'Alex'),
            Player(name: 'Viktor'),
            Player(name: 'Isak'),
          ]);

          var arenas = await Arena.db.insert(session, [
            Arena(name: 'Eagle Stadium'),
            Arena(name: 'Bulls Arena'),
            Arena(name: 'Shark Tank'),
          ]);

          var teams = await Team.db.insert(session, [
            Team(name: 'Eagles', arenaId: arenas[0].id),
            Team(name: 'Bulls', arenaId: arenas[1].id),
            Team(name: 'Sharks', arenaId: arenas[2].id),
          ]);

          // Attach Alex and Viktor to Eagles
          await Team.db.attach.players(
            session,
            teams[0],
            players.sublist(0, 2),
          );
          // Attach Isak to Bulls
          await Team.db.attachRow.players(session, teams[1], players[2]);

          var deletedArenas = await Arena.db.deleteWhere(
            session,
            // Delete all arenas with teams that have any player with a name starting with a.
            where: (a) => a.team.players.any((p) => p.name.ilike('a%')),
          );

          expect(deletedArenas, hasLength(1));
          expect(
            deletedArenas.firstOrNull?.id,
            arenas[0].id, // Eagle Stadium
          );
        },
      );
    },
  );
}
