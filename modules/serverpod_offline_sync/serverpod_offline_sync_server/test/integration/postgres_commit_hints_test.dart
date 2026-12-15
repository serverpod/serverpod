import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:postgres/postgres.dart' as pg;
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_database/embedded.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart';
import 'package:test/test.dart';

void main() {
  late Directory directory;
  late ResolvedEmbeddedPostgres database;
  late pg.Endpoint endpoint;
  late pg.Connection control;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('sync-hints-test-');
    database = (await startOrAttachEmbeddedPostgres(
      PostgresDatabaseConfig.embedded(
        dataPath: '${directory.path}/postgres',
        name: 'hints',
      ),
    ))!;
    final config = database.connectivity;
    endpoint = pg.Endpoint(
      host: config.host,
      port: config.port,
      database: config.name,
      username: config.user,
      password: config.password,
      isUnixSocket: config.isUnixSocket,
    );
    control = await pg.Connection.open(
      endpoint,
      settings: const pg.ConnectionSettings(sslMode: pg.SslMode.disable),
    );
  });

  tearDownAll(() async {
    await control.close();
    await database.stop?.call();
    await directory.delete(recursive: true);
  });

  Future<PostgresSyncCommitHints> open(String channel, String name) async {
    final hints = PostgresSyncCommitHints(
      endpoint: endpoint,
      channel: channel,
      settings: pg.ConnectionSettings(
        sslMode: pg.SslMode.disable,
        applicationName: name,
        connectTimeout: const Duration(seconds: 2),
        queryTimeout: const Duration(seconds: 2),
      ),
    );
    addTearDown(hints.close);
    if (!hints.isConnected) {
      await hints.connectionChanges
          .firstWhere((connected) => connected)
          .timeout(
            const Duration(seconds: 10),
          );
    }
    return hints;
  }

  group('Given two independent PostgreSQL listeners on one channel,', () {
    late String channel;
    late PostgresSyncCommitHints sender;
    late PostgresSyncCommitHints receiver;

    setUpAll(() async {
      channel = 'sync_${const Uuid().v4().replaceAll('-', '')}';
      sender = await open(channel, '$channel-sender');
      receiver = await open(channel, '$channel-receiver');
    });

    group('when one publishes 130 committed space revisions,', () {
      late Map<UuidValue, int> expected;
      late Map<UuidValue, int> received;
      late int idleTransactions;

      setUpAll(() async {
        expected = {
          for (var i = 0; i < 130; i++) const Uuid().v7obj(): i + 1,
        };
        received = {};
        final delivered = Completer<void>();
        final subscription = receiver.changes.listen((batch) {
          received.addAll(batch);
          if (received.length == expected.length) delivered.complete();
        });
        addTearDown(subscription.cancel);

        sender.publish(expected);
        await delivered.future.timeout(const Duration(seconds: 10));
        final idle = await control.execute(
          pg.Sql.named(
            'SELECT count(*)::int FROM pg_stat_activity '
            'WHERE application_name IN (@sender, @receiver) '
            "AND state = 'idle in transaction'",
          ),
          parameters: {'sender': '$channel-sender', 'receiver': '$channel-receiver'},
        );
        idleTransactions = idle.single.single! as int;
      });

      test('then every revision crosses bounded notification payloads.', () {
        expect(received, expected);
      });

      test('then the sender drops no revision.', () {
        expect(sender.droppedRevisions, 0);
      });

      test('then neither connection is left idle in a transaction.', () {
        expect(idleTransactions, 0);
      });
    });
  });

  group('Given a connected listener with a known database session,', () {
    late String name;
    late PostgresSyncCommitHints sender;
    late PostgresSyncCommitHints receiver;

    setUpAll(() async {
      final channel = 'sync_${const Uuid().v4().replaceAll('-', '')}';
      name = '$channel-receiver';
      sender = await open(channel, '$channel-sender');
      receiver = await open(channel, name);
    });

    group(
      'when PostgreSQL terminates that session and a revision follows its reconnection,',
      () {
        late Object? terminated;
        late Map<UuidValue, int> expected;
        late Map<UuidValue, int> received;

        setUpAll(() async {
          final disconnected = receiver.connectionChanges.firstWhere(
            (value) => !value,
          );
          final reconnected = receiver.connectionChanges.firstWhere((value) => value);
          final killed = await control.execute(
            pg.Sql.named(
              'SELECT pg_terminate_backend(pid) FROM pg_stat_activity '
              'WHERE application_name = @name',
            ),
            parameters: {'name': name},
          );
          terminated = killed.single.single;
          await disconnected.timeout(const Duration(seconds: 10));
          await reconnected.timeout(const Duration(seconds: 10));

          expected = {const Uuid().v7obj(): 1};
          final delivered = receiver.changes.first;
          sender.publish(expected);
          received = await delivered.timeout(const Duration(seconds: 10));
        });

        test('then PostgreSQL terminated the listener session.', () {
          expect(terminated, isTrue);
        });

        test('then the new revision arrives on the same transport.', () {
          expect(received, expected);
        });

        test('then the transport reports its connection again.', () {
          expect(receiver.isConnected, isTrue);
        });
      },
    );
  });

  group('Given a connected listener,', () {
    late String channel;
    late PostgresSyncCommitHints receiver;

    setUpAll(() async {
      channel = 'sync_${const Uuid().v4().replaceAll('-', '')}';
      receiver = await open(channel, '$channel-receiver');
    });

    group('when malformed external notifications precede a valid revision,', () {
      late Map<UuidValue, int> expected;
      late Map<UuidValue, int> received;

      setUpAll(() async {
        final space = const Uuid().v7obj();
        // This dart:io/PostgreSQL fixture verifies exact 64-bit revisions on the VM.
        // ignore: avoid_js_rounded_ints
        expected = {space: 9007199254740993};
        final delivered = receiver.changes.first;

        for (final payload in [
          'invalid json',
          jsonEncode({
            'origin': 'external',
            'revisions': {'not a uuid': 'bad'},
          }),
          jsonEncode({
            'origin': 'external',
            'revisions': {space.toString(): -1},
          }),
          jsonEncode({
            'origin': 'external',
            'revisions': {space.toString(): 1.5},
          }),
          jsonEncode({
            'origin': 'external',
            'revisions': {space.toString(): 'invalid revision'},
          }),
          jsonEncode({
            'origin': 'external',
            'revisions': {
              for (final entry in expected.entries) entry.key.toString(): entry.value,
            },
          }),
        ]) {
          await control.execute(
            pg.Sql.named('SELECT pg_notify(@channel, @payload)'),
            parameters: {'channel': channel, 'payload': payload},
          );
        }
        received = await delivered.timeout(const Duration(seconds: 10));
      });

      test('then only the valid revision is delivered.', () {
        expect(received, expected);
      });

      test('then the listener stays connected.', () {
        expect(receiver.isConnected, isTrue);
      });
    });
  });

  group('Given a transport whose database port is unavailable,', () {
    late PostgresSyncCommitHints hints;

    setUpAll(() async {
      final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = socket.port;
      await socket.close();
      hints = PostgresSyncCommitHints(
        endpoint: pg.Endpoint(host: '127.0.0.1', port: port, database: 'unavailable'),
        settings: const pg.ConnectionSettings(
          sslMode: pg.SslMode.disable,
          connectTimeout: Duration(seconds: 1),
        ),
      );
    });

    group('when it publishes and is then closed during connection recovery,', () {
      late bool changesEnded;

      setUpAll(() async {
        changesEnded = false;
        final finished = hints.changes.drain<void>().then((_) => changesEnded = true);

        hints.publish({const Uuid().v7obj(): 1});
        await hints.close().timeout(const Duration(seconds: 5));
        await finished;
        await hints.close();
      });

      test('then its changes stream ends.', () {
        expect(changesEnded, isTrue);
      });

      test('then it reports no connection.', () {
        expect(hints.isConnected, isFalse);
      });

      test('then the revision published while disconnected counts as dropped.', () {
        expect(hints.droppedRevisions, 1);
      });
    });
  });
}
