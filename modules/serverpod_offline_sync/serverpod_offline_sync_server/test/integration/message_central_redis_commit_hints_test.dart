import 'dart:async';
import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart';
import 'package:test/test.dart';

/// Runs against the Redis server at `OFFLINE_SYNC_TEST_REDIS_PORT` (and
/// `OFFLINE_SYNC_TEST_REDIS_HOST`, default localhost); skipped without one.
/// `OFFLINE_SYNC_TEST_REDIS_PASSWORD` is sent when the server requires one.
void main() {
  final port = int.tryParse(Platform.environment['OFFLINE_SYNC_TEST_REDIS_PORT'] ?? '');
  final host = Platform.environment['OFFLINE_SYNC_TEST_REDIS_HOST'] ?? 'localhost';
  final password = Platform.environment['OFFLINE_SYNC_TEST_REDIS_PASSWORD'];

  group(
    'Given two servers sharing Redis, each with a message central transport,',
    skip: port == null
        ? 'Set OFFLINE_SYNC_TEST_REDIS_PORT to run against Redis.'
        : false,
    () {
      late MessageCentralSyncCommitHints publisher;
      late List<Map<UuidValue, int>> receivedByPublisher;
      late List<Map<UuidValue, int>> receivedByOther;
      late UuidValue space;

      setUpAll(() async {
        Serverpod server() => Serverpod(
          ['--mode', 'test'],
          Protocol(),
          Endpoints(),
          config: ServerpodConfig(
            apiServer: ServerConfig(
              port: 0,
              publicHost: 'localhost',
              publicPort: 0,
              publicScheme: 'http',
            ),
            redis: RedisConfig(
              enabled: true,
              host: host,
              port: port!,
              password: (password == null || password.isEmpty) ? null : password,
            ),
          ),
        );
        // Two processes of one deployment, reduced to their Redis connections.
        final first = server();
        final second = server();
        await first.redisController!.start();
        await second.redisController!.start();
        addTearDown(() => first.redisController?.stop());
        addTearDown(() => second.redisController?.stop());

        publisher = MessageCentralSyncCommitHints(first);
        final other = MessageCentralSyncCommitHints(second);
        addTearDown(publisher.close);
        addTearDown(other.close);
        receivedByPublisher = [];
        receivedByOther = [];
        publisher.changes.listen(receivedByPublisher.add);
        other.changes.listen(receivedByOther.add);
        space = const Uuid().v7obj();
      });

      group('when one server publishes committed revisions,', () {
        setUpAll(() async {
          // Each subscription confirms asynchronously, so publish until the
          // other server has subscribed and received a hint.
          final deadline = DateTime.now().add(const Duration(seconds: 10));
          while (receivedByOther.isEmpty && DateTime.now().isBefore(deadline)) {
            publisher.publish({space: 5});
            await Future<void>.delayed(const Duration(milliseconds: 100));
          }
          // Redis echoes every publication to the publisher's subscription too.
          await Future<void>.delayed(const Duration(milliseconds: 300));
        });

        test('then the other server receives them.', () {
          expect(receivedByOther, isNotEmpty);
          expect(receivedByOther, everyElement(equals({space: 5})));
        });

        test('then the publishing server receives none of its own.', () {
          expect(receivedByPublisher, isEmpty);
        });
      });
    },
  );
}
