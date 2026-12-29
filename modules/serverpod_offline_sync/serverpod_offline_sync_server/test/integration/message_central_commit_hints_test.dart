import 'dart:async';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given a message central transport on a server without Redis,', (
    sessionBuilder,
    _,
  ) {
    late Serverpod pod;
    late MessageCentralSyncCommitHints hints;
    late List<Map<UuidValue, int>> received;

    setUp(() {
      pod = sessionBuilder.build().serverpod;
      hints = MessageCentralSyncCommitHints(pod);
      addTearDown(hints.close);
      received = [];
      final subscription = hints.changes.listen(received.add);
      addTearDown(subscription.cancel);
    });

    group('when it publishes committed revisions,', () {
      setUp(() async {
        hints.publish({const Uuid().v7obj(): 1});
        await pumpEventQueue();
      });

      test('then it receives none of its own messages.', () {
        expect(received, isEmpty);
      });
    });

    group('when another process posts a hint on its channel,', () {
      late UuidValue space;

      setUp(() async {
        space = const Uuid().v7obj();
        await pod.server.messageCentral.postMessage(
          hints.channel,
          OfflineSyncCommitHint(origin: 'another process', revisions: {space: 7}),
          scope: MessageScope.local,
        );
        await pumpEventQueue();
      });

      test('then it receives the committed revisions of that hint.', () {
        expect(received, [
          {space: 7},
        ]);
      });
    });

    group('when another process posts a hint with a negative revision,', () {
      setUp(() async {
        await pod.server.messageCentral.postMessage(
          hints.channel,
          OfflineSyncCommitHint(
            origin: 'another process',
            revisions: {const Uuid().v7obj(): -1},
          ),
          scope: MessageScope.local,
        );
        await pumpEventQueue();
      });

      test('then it ignores that hint.', () {
        expect(received, isEmpty);
      });
    });

    group('when it closes before another process posts a hint,', () {
      late bool changesDone;

      setUp(() async {
        changesDone = false;
        unawaited(hints.changes.drain<void>().then((_) => changesDone = true));
        await hints.close();
        await pod.server.messageCentral.postMessage(
          hints.channel,
          OfflineSyncCommitHint(
            origin: 'another process',
            revisions: {const Uuid().v7obj(): 3},
          ),
          scope: MessageScope.local,
        );
        await pumpEventQueue();
      });

      test('then it receives nothing.', () {
        expect(received, isEmpty);
      });

      test('then its changes stream ends.', () {
        expect(changesDone, isTrue);
      });
    });
  });
}
