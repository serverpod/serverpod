import 'dart:async';

import 'package:serverpod_database/serverpod_database.dart' as database;
import 'package:serverpod_offline_sync/diagnostics.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart';
import 'package:serverpod_offline_sync_test_client/serverpod_offline_sync_test_client.dart';
import 'package:test/test.dart';

import '../test_tools/client_session.dart';
import '../test_tools/framed_sync_peer.dart';
import '../test_tools/sync_topology.dart';

void main() {
  initTestClientSession(createSessionPerTest: false);

  group('Given a continuous follower held while reading an adopted space cursor,', () {
    late _HoldCursorDatabase gate;
    late _Peer peer;
    late OfflineSyncDatabaseContext context;
    late Completer<void> joining;
    late Completer<int> recoverySubscribers;
    late List<Timer> periodicTimers;
    late UuidValue sharedSpace;

    setUpAll(() async {
      final raw = await createAdditionalTestSession();
      context = OfflineSyncDatabaseContext(
        syncTables: syncTables,
        serializationManager: raw.db.serializationManager,
      );
      gate = _HoldCursorDatabase(raw.db, syncTables: syncTables, context: context);
      final wrapped = OfflineSyncDatabaseSession(gate, syncTables: syncTables);
      await gate.initialize();
      final node = (
        raw: wrapped,
        offlineSync: wrapped,
        sync: OfflineSyncEngine(
          syncTables: syncTables,
          serializationManager: raw.db.serializationManager,
          databaseContext: context,
        ),
      );
      joining = Completer<void>();
      recoverySubscribers = Completer<int>();
      periodicTimers = [];
      sharedSpace = const Uuid().v7obj();
      peer = await runZoned(
        () => OfflineSyncDiagnostics.run((event) {
          if (event['name'] == 'sync.peer') gate.holdNextCursor = true;
          if (event['name'] == 'sync.stage' &&
              (event['data']! as Map)['phase'] == 'cleanup.join') {
            joining.complete();
          }
          if (event['name'] == 'sync.recoveryScan' &&
              event['kind'] == 'start' &&
              !recoverySubscribers.isCompleted) {
            recoverySubscribers.complete(
              (event['data']! as Map)['subscriptions'] as int,
            );
          }
        }, () => _Peer.start(node: node, mode: OfflineSyncPeerMode.follower)),
        zoneSpecification: ZoneSpecification(
          createPeriodicTimer: (self, parent, zone, duration, callback) {
            final timer = parent.createPeriodicTimer(zone, duration, callback);
            periodicTimers.add(timer);
            return timer;
          },
        ),
      );
      addTearDown(() {
        if (!gate.release.isCompleted) gate.release.complete();
        for (final timer in periodicTimers) {
          timer.cancel();
        }
      });
      final hello = await peer.waitFor<OfflineSyncConnect>();
      peer.send(
        OfflineSyncConnect(
          localNodeId: const Uuid().v7obj(),
          syncTablesHash: hello.syncTablesHash,
          spaces: [
            OfflineSyncSpaceGrant(
              uuidSpaceId: testCrdtUserId,
              role: OfflineSyncSpaceRole.readWrite,
            ),
            OfflineSyncSpaceGrant(
              uuidSpaceId: sharedSpace,
              role: OfflineSyncSpaceRole.readWrite,
            ),
          ],
        ),
      );
      await gate.entered.future.timeout(const Duration(seconds: 5));
    });

    group('when output cancellation starts before that cursor read resumes,', () {
      late bool completedBeforeRelease;
      late int remainingTimers;
      late int notifiedListeners;
      late int nextScanSubscribers;
      late List<OfflineSyncReady> readyFrames;

      setUpAll(() async {
        var completed = false;
        final closing = peer.subscription.cancel().then((_) => completed = true);
        await joining.future.timeout(const Duration(seconds: 5));
        completedBeforeRelease = completed;
        gate.release.complete();
        await closing.timeout(const Duration(seconds: 5));
        remainingTimers = periodicTimers.where((timer) => timer.isActive).length;
        readyFrames = peer.events.whereType<OfflineSyncReady>().toList();

        // A real commit after cancellation must find no listener from the peer.
        notifiedListeners = -1;
        await OfflineSyncDiagnostics.run(
          (event) {
            if (event['name'] == 'sync.commitNotification') {
              notifiedListeners = (event['data']! as Map)['listenersNotified'] as int;
            }
          },
          () => gate.transactionForUser(
            testCrdtUserId,
            (tx) => Unique.db.insertRow(
              peer.node.offlineSync,
              Unique(id: const Uuid().v7obj(), name: 'after cancellation'),
              transaction: tx,
            ),
          ),
        );

        // The next live stream must be the only owner of a recovery scan.
        final next = await FramedSyncPeer.open(
          peer.node,
          onDiagnostic: (event) {
            if (event['name'] == 'sync.recoveryScan' &&
                event['kind'] == 'start' &&
                !recoverySubscribers.isCompleted) {
              recoverySubscribers.complete(
                (event['data']! as Map)['subscriptions'] as int,
              );
            }
          },
        );
        nextScanSubscribers = await recoverySubscribers.future.timeout(
          const Duration(seconds: 5),
        );
        await next.close();
      });

      test('then cancellation joins cursor work without announcing readiness.', () {
        expect(completedBeforeRelease, isFalse);
        expect(readyFrames, isEmpty);
      });

      test('then no periodic recovery timer or local commit listener remains.', () {
        expect(remainingTimers, 0);
        expect(notifiedListeners, 0);
      });

      test('then the next recovery scan contains only its live subscriber.', () {
        expect(nextScanSubscribers, 1);
      });
    });
  });

  group('Given a continuous peer held in its committed acknowledgement callback,', () {
    late _Peer peer;
    late Completer<void> entered;
    late Completer<void> release;
    late Completer<void> joining;
    late bool callbackCompleted;
    late List<String> callbackRows;

    setUpAll(() async {
      final node = await syncNode(await createAdditionalTestSession(), syncTables);
      await node.offlineSync.db.mergeChanges([
        _insert('acknowledged row'),
      ], userId: testCrdtUserId);
      entered = Completer<void>();
      release = Completer<void>();
      joining = Completer<void>();
      callbackCompleted = false;
      callbackRows = [];
      peer = await OfflineSyncDiagnostics.run(
        (event) {
          if (event['name'] == 'sync.stage' &&
              (event['data']! as Map)['phase'] == 'cleanup.join') {
            joining.complete();
          }
        },
        () => _Peer.open(
          node: node,
          onMergeSuccess: (_) async {
            entered.complete();
            await release.future;
            callbackRows = (await Unique.db.find(
              node.raw,
            )).map((row) => row.name).toList();
            callbackCompleted = true;
          },
        ),
      );
      addTearDown(() {
        if (!release.isCompleted) release.complete();
      });
      final batch = await peer.waitFor<OfflineSyncEndOfBatch>();
      peer.send(OfflineSyncCommitted(batchId: batch.batchId));
      await entered.future.timeout(const Duration(seconds: 5));
    });

    group('when output cancellation starts before the callback resumes,', () {
      late bool completedBeforeRelease;
      late bool callbackCompletedAtCancellation;
      late List<String> rowsAtCancellation;

      setUpAll(() async {
        var completed = false;
        final closing = peer.subscription.cancel().then((_) => completed = true);
        await joining.future.timeout(const Duration(seconds: 5));
        completedBeforeRelease = completed;
        release.complete();
        await closing.timeout(const Duration(seconds: 5));
        callbackCompletedAtCancellation = callbackCompleted;
        rowsAtCancellation = List.of(callbackRows);
      });

      test('then cancellation joins the callback and its final database read.', () {
        expect(completedBeforeRelease, isFalse);
        expect(callbackCompletedAtCancellation, isTrue);
        expect(rowsAtCancellation, ['acknowledged row']);
      });
    });
  });

  group(
    'Given a continuous follower whose peer advertised an empty checkpoint vector,',
    () {
      late _Peer peer;
      late CrdtMergeInsert downloaded;
      late List<(UuidValue, Hlc)> reports;
      late List<Unique?> callbackRows;
      late List<int> callbackCheckpoints;

      setUpAll(() async {
        final node = await syncNode(
          await createAdditionalTestSession(),
          syncTables,
        );
        downloaded = _insert('first server row');
        reports = [];
        callbackRows = [];
        callbackCheckpoints = [];
        peer = await _Peer.open(
          node: node,
          mode: OfflineSyncPeerMode.follower,
          onMergeSuccess: (event) async {
            final spaceId = event.spaceUuid;
            reports.add((spaceId, event.syncedHlc));
            callbackRows.add(await Unique.db.findById(node.raw, downloaded.uuidRowId));
            final cursor = await node.sync.createSyncSinceRevision(
              node.raw,
              userId: testCrdtUserId,
              spaceId: spaceId,
            );
            callbackCheckpoints.addAll(
              cursor.nodeCheckpoints
                  .where(
                    (checkpoint) => checkpoint.uuidNodeId == peer.hello.localNodeId,
                  )
                  .map((checkpoint) => checkpoint.revision),
            );
          },
        );
      });

      group(
        'when it commits an empty batch followed by the first server-authored row,',
        () {
          late List<(UuidValue, Hlc)> emptyBatchReports;

          setUpAll(() async {
            peer.send(_boundary(batchId: 1, finalForOnce: false));
            await peer.waitFor<OfflineSyncCommitted>(
              where: (event) => event.batchId == 1,
            );
            emptyBatchReports = List.of(reports);

            peer
              ..send(OfflineSyncMergeChunk(batchId: 2, changes: [downloaded]))
              ..send(_boundary(batchId: 2, finalForOnce: false));

            // Committed follows the awaited callback, including when the callback
            // was incorrectly skipped. This exposes a missing report directly.
            await peer.waitFor<OfflineSyncCommitted>(
              where: (event) => event.batchId == 2,
            );
            await peer.subscription.cancel();
          });

          test('then the empty batch does not report a merge.', () {
            expect(emptyBatchReports, isEmpty);
          });

          test('then it reports the committed space and HLC exactly once.', () {
            expect(reports, [(testCrdtUserId, downloaded.hlc)]);
          });

          test(
            'then the callback can already read the committed row and progress.',
            () {
              expect(callbackRows.map((row) => row?.name), ['first server row']);
              expect(callbackCheckpoints, [2]);
            },
          );
        },
      );
    },
  );

  group('Given an authoritative session awaiting the identity of its follower,', () {
    late _Peer peer;
    late List<OfflineSyncStreamEvent> eventsBefore;

    setUpAll(() async {
      final waiting = Completer<void>();
      peer = await OfflineSyncDiagnostics.run((event) {
        if (event['name'] == 'sync.stage' &&
            (event['data']! as Map)['phase'] == 'handshake.waitForPeerConnect' &&
            !waiting.isCompleted) {
          waiting.complete();
        }
      }, _Peer.start);
      await waiting.future.timeout(const Duration(seconds: 5));
      eventsBefore = List.of(peer.events);
    });

    group('when the follower sends only its identity,', () {
      late List<OfflineSyncStreamEvent> events;

      setUpAll(() async {
        peer.send(
          OfflineSyncConnect(
            localNodeId: const Uuid().v7obj(),
            syncTablesHash: peer.node.sync.currentSyncTablesHash,
            spaces: [],
          ),
        );
        await peer.waitFor<OfflineSyncReady>();
        events = List.of(peer.events);
      });

      test('then nothing was announced before it.', () {
        expect(eventsBefore, isEmpty);
      });

      test('then initialization is announced as ready.', () {
        expect(events, hasLength(3));
        expect(events.first, isA<OfflineSyncConnect>());
        expect(events[1], isA<OfflineSyncSinceRevision>());
        expect(events.last, isA<OfflineSyncReady>());
      });
    });
  });

  group('Given a session awaiting its peer identity,', () {
    late _Peer peer;

    setUpAll(() async {
      peer = await _Peer.start();
    });

    group('when a batch boundary arrives first,', () {
      late Object? error;

      setUpAll(() async {
        peer.send(_boundary(batchId: 1, finalForOnce: false));
        error = await peer.done.future;
      });

      test('then it rejects the invalid frame order.', () {
        expect(error, isA<OfflineSyncUnexpectedEventException>());
      });
    });
  });

  group(
    'Given a finite follower that knows its server grants but cannot capture yet,',
    () {
      late _Peer peer;
      late List<OfflineSyncStreamEvent> before;

      setUpAll(() async {
        final initialized = Completer<void>();
        peer = await OfflineSyncDiagnostics.run((event) {
          if (event['name'] == 'sync.stage' &&
              (event['data']! as Map)['phase'] == 'active' &&
              !initialized.isCompleted) {
            initialized.complete();
          }
        }, () => _Peer.start(once: true, mode: OfflineSyncPeerMode.follower));
        final connect = await peer.waitFor<OfflineSyncConnect>();
        peer
          ..send(connect)
          ..send(
            OfflineSyncSinceRevision(uuidSpaceId: testCrdtUserId, nodeCheckpoints: []),
          );
        await initialized.future.timeout(const Duration(seconds: 5));
        before = List.of(peer.events);
      });

      group('when server readiness allows it to prepare the upload,', () {
        late OfflineSyncEndOfBatch boundary;
        late List<OfflineSyncStreamEvent> after;

        setUpAll(() async {
          peer.send(OfflineSyncReady());
          boundary = await peer.waitFor<OfflineSyncEndOfBatch>();
          after = List.of(peer.events);
        });

        test(
          'then it announces its readiness immediately before that finite batch.',
          () {
            expect(before.whereType<OfflineSyncReady>(), isEmpty);
            expect(after.whereType<OfflineSyncReady>(), hasLength(1));
            expect(after[after.indexOf(boundary) - 1], isA<OfflineSyncReady>());
            expect(boundary.finalForOnce, isTrue);
          },
        );
      });
    },
  );

  group('Given a continuous follower that knows its server grants,', () {
    late _Peer peer;

    setUpAll(() async {
      peer = await _Peer.start(mode: OfflineSyncPeerMode.follower);
      final connect = await peer.waitFor<OfflineSyncConnect>();
      peer
        ..send(connect)
        ..send(
          OfflineSyncSinceRevision(uuidSpaceId: testCrdtUserId, nodeCheckpoints: []),
        );
    });

    group('when the server has not announced readiness,', () {
      late List<OfflineSyncStreamEvent> events;

      setUpAll(() async {
        await peer.waitFor<OfflineSyncReady>();
        events = List.of(peer.events);
      });

      test('then the follower still announces readiness independently.', () {
        expect(events.whereType<OfflineSyncReady>(), hasLength(1));
        expect(events.whereType<OfflineSyncEndOfBatch>(), isEmpty);
      });
    });
  });

  group('Given a finite session awaiting its peer identity,', () {
    late _Peer peer;

    setUpAll(() async {
      peer = await _Peer.start(once: true);
    });

    group('when the transport closes without a frame,', () {
      late Object? error;

      setUpAll(() async {
        unawaited(peer.input.close());
        error = await peer.done.future;
      });

      test('then it reports truncation.', () {
        expect(error, isA<OfflineSyncStreamClosedException>());
      });
    });
  });

  group('Given a follower whose finite upload is acknowledged,', () {
    late _Peer peer;

    setUpAll(() async {
      peer = await _Peer.open(once: true, mode: OfflineSyncPeerMode.follower);
      final upload = await peer.waitFor<OfflineSyncEndOfBatch>();
      peer.send(OfflineSyncCommitted(batchId: upload.batchId));
    });

    group('when it commits the final download and sends its acknowledgement,', () {
      late Object? error;
      late Unique? row;
      late OfflineSyncSinceRevision cursor;
      late List<OfflineSyncStreamEvent> events;
      late bool inputClosed;

      setUpAll(() async {
        final downloaded = _insert('final download');
        peer
          ..send(OfflineSyncMergeChunk(batchId: 1, changes: [downloaded]))
          ..send(_boundary(batchId: 1, finalForOnce: true));
        error = await peer.done.future.timeout(const Duration(seconds: 5));
        row = await Unique.db.findById(peer.node.raw, downloaded.uuidRowId);
        cursor = await peer.node.sync.createSyncSinceRevision(
          peer.node.raw,
          userId: testCrdtUserId,
          spaceId: testCrdtUserId,
        );
        events = List.of(peer.events);
        inputClosed = peer.input.isClosed;
      });

      test(
        'then it completes with both durable boundaries without another server frame.',
        () {
          expect(error, isNull);
          expect(row?.name, 'final download');
          expect(
            cursor.nodeCheckpoints
                .where((c) => c.uuidNodeId == peer.hello.localNodeId)
                .single
                .revision,
            1,
          );
          expect(events.whereType<OfflineSyncCommitted>().single.batchId, 1);
          expect(inputClosed, isFalse);
        },
      );
    });
  });

  group('Given a finite server preparing its space membership before capture,', () {
    late _HoldMembershipDatabase gate;
    late _Peer peer;

    setUpAll(() async {
      final raw = await createAdditionalTestSession();
      gate = _HoldMembershipDatabase(raw.db, syncTables: syncTables);
      final wrapped = OfflineSyncDatabaseSession(gate, syncTables: syncTables);
      final node = await syncNode(wrapped, syncTables);
      await node.offlineSync.db.mergeChanges([
        _insert('server row'),
      ], userId: testCrdtUserId);
      peer = (await _Peer.open(once: true, node: node))..acknowledgeOutbound = true;
      addTearDown(() {
        if (!gate.release.isCompleted) gate.release.complete();
      });
      await gate.entered.future.timeout(const Duration(seconds: 5));
    });

    group('when the upload commits while that preparation is held,', () {
      late Object? error;
      late List<OfflineSyncEndOfBatch> boundaries;
      late List<CrdtMergeChange> changes;

      setUpAll(() async {
        peer.send(_boundary(batchId: 1, finalForOnce: true));
        await peer.waitFor<OfflineSyncCommitted>();
        gate.release.complete();
        error = await peer.done.future.timeout(const Duration(seconds: 5));
        boundaries = peer.events.whereType<OfflineSyncEndOfBatch>().toList();
        changes = peer.events
            .whereType<OfflineSyncMergeChunk>()
            .expand((e) => e.changes)
            .toList();
      });

      test(
        'then its first capture satisfies the final boundary without another batch.',
        () {
          expect(error, isNull);
          expect(boundaries, hasLength(1));
          expect(boundaries.single.finalForOnce, isTrue);
          expect(
            (changes.single as CrdtMergeInsert).data,
            isA<Unique>().having((r) => r.name, 'name', 'server row'),
          );
        },
      );
    });
  });

  group('Given a finite server with a complete upload still being applied,', () {
    late _Peer peer;
    late _HoldMembershipDatabase gate;
    late Completer<void> mergeEntered;
    late Completer<void> releaseMerge;
    late Completer<void> captureDeferred;

    setUpAll(() async {
      mergeEntered = Completer<void>();
      releaseMerge = Completer<void>();
      captureDeferred = Completer<void>();
      final raw = await createAdditionalTestSession();
      gate = _HoldMembershipDatabase(raw.db, syncTables: syncTables);
      final wrapped = OfflineSyncDatabaseSession(gate, syncTables: syncTables);
      final node = await syncNode(wrapped, syncTables);
      await node.offlineSync.db.mergeChanges([
        _insert('existing server row'),
      ], userId: testCrdtUserId);
      peer = await OfflineSyncDiagnostics.run(
        (event) {
          if (event['name'] == 'sync.captureDeferredForUpload' &&
              !captureDeferred.isCompleted) {
            captureDeferred.complete();
          }
        },
        () => _Peer.open(
          once: true,
          node: node,
          onMergeSuccess: (_) async {
            if (mergeEntered.isCompleted) return;
            mergeEntered.complete();
            await releaseMerge.future;
          },
        ),
      );
      addTearDown(() {
        if (!gate.release.isCompleted) gate.release.complete();
        if (!releaseMerge.isCompleted) releaseMerge.complete();
      });
      peer.acknowledgeOutbound = true;
      await gate.entered.future.timeout(const Duration(seconds: 5));
      final upload = _insert('uploaded row');
      peer
        ..send(
          OfflineSyncSinceRevision(
            uuidSpaceId: testCrdtUserId,
            nodeCheckpoints: [],
          ),
        )
        ..send(OfflineSyncMergeChunk(batchId: 1, changes: [upload]))
        ..send(_boundary(batchId: 1, finalForOnce: true));
      await mergeEntered.future.timeout(const Duration(seconds: 5));
    });

    group('when capture preparation finishes before that upload is acknowledged,', () {
      late List<OfflineSyncEndOfBatch> beforeUploadCompletion;
      late List<OfflineSyncEndOfBatch> boundaries;
      late List<CrdtMergeChange> changes;
      late List<String> committedNames;
      late Object? error;

      setUpAll(() async {
        gate.release.complete();
        await captureDeferred.future.timeout(const Duration(seconds: 5));
        beforeUploadCompletion = peer.events
            .whereType<OfflineSyncEndOfBatch>()
            .toList();
        releaseMerge.complete();
        error = await peer.done.future.timeout(const Duration(seconds: 5));
        boundaries = peer.events.whereType<OfflineSyncEndOfBatch>().toList();
        changes = peer.events
            .whereType<OfflineSyncMergeChunk>()
            .expand((event) => event.changes)
            .toList();
        committedNames = (await Unique.db.find(
          peer.node.raw,
        )).map((row) => row.name).toList();
      });

      test('then one final download follows the completed upload.', () {
        expect(error, isNull);
        expect(beforeUploadCompletion, isEmpty);
        expect(boundaries, hasLength(1));
        expect(boundaries.single.finalForOnce, isTrue);
        expect(
          (changes.single as CrdtMergeInsert).data,
          isA<Unique>().having((row) => row.name, 'name', 'existing server row'),
        );
      });

      test('then both the upload and existing server row remain durable.', () {
        expect(
          committedNames,
          unorderedEquals(['existing server row', 'uploaded row']),
        );
        expect(peer.events.whereType<OfflineSyncCommitted>().single.batchId, 1);
      });
    });
  });

  group('Given a finite server with existing data and a partial upload,', () {
    late _HoldMembershipDatabase gate;
    late SyncNode node;
    late _Peer peer;

    setUpAll(() async {
      final raw = await createAdditionalTestSession();
      gate = _HoldMembershipDatabase(raw.db, syncTables: syncTables);
      final wrapped = OfflineSyncDatabaseSession(gate, syncTables: syncTables);
      node = await syncNode(wrapped, syncTables);
      await node.offlineSync.db.mergeChanges([
        _insert('download during upload'),
      ], userId: testCrdtUserId);
      peer = await _Peer.open(once: true, node: node);
      addTearDown(() {
        if (!gate.release.isCompleted) gate.release.complete();
      });
      await gate.entered.future.timeout(const Duration(seconds: 5));

      peer.send(
        OfflineSyncMergeChunk(batchId: 1, changes: [_insert('partial upload')]),
      );
    });

    group('when the upload has not sent its end marker,', () {
      late OfflineSyncEndOfBatch boundary;
      late List<CrdtMergeChange> changes;
      late List<Unique> rows;
      late List<OfflineSyncStreamEvent> events;

      setUpAll(() async {
        gate.release.complete();
        boundary = await peer.waitFor<OfflineSyncEndOfBatch>();
        changes = peer.events
            .whereType<OfflineSyncMergeChunk>()
            .expand((event) => event.changes)
            .toList();
        rows = await Unique.db.find(node.raw);
        events = List.of(peer.events);
      });

      test(
        'then the server can send existing changes without waiting for the upload.',
        () {
          expect(boundary.finalForOnce, isFalse);
          expect(
            (changes.single as CrdtMergeInsert).data,
            isA<Unique>().having((row) => row.name, 'name', 'download during upload'),
          );
          expect(rows.map((row) => row.name), ['download during upload']);
          expect(events.whereType<OfflineSyncCommitted>(), isEmpty);
        },
      );
    });
  });

  group('Given a connected peer with a multi-chunk batch,', () {
    late _Peer peer;

    setUpAll(() async {
      peer = await _Peer.open();
      final first = _insert('first');
      final second = _insert('second').copyWith(
        uuidNodeId: first.uuidNodeId,
        hlcDatetime: first.hlcDatetime.add(const Duration(seconds: 1)),
      );
      peer
        ..send(OfflineSyncMergeChunk(batchId: 1, changes: [first]))
        ..send(OfflineSyncMergeChunk(batchId: 1, changes: [second]));
    });

    group('when its numbered end marker arrives,', () {
      late List<Unique> rows;
      late OfflineSyncSinceRevision cursor;

      setUpAll(() async {
        peer.send(_boundary(batchId: 1, finalForOnce: false));
        await peer.waitFor<OfflineSyncCommitted>();
        rows = await Unique.db.find(peer.node.raw);
        cursor = await peer.node.sync.createSyncSinceRevision(
          peer.node.raw,
          userId: testCrdtUserId,
          spaceId: testCrdtUserId,
        );
      });

      test(
        'then its acknowledgement proves both rows and their cursor are durable.',
        () {
          expect(rows.map((r) => r.name), unorderedEquals(['first', 'second']));
          expect(
            cursor.nodeCheckpoints
                .where((c) => c.uuidNodeId == peer.hello.localNodeId)
                .single
                .revision,
            1,
          );
        },
      );
    });
  });

  group('Given a connected peer with no changes,', () {
    late _Peer peer;

    setUpAll(() async {
      peer = await _Peer.open();
    });

    group('when it sends an empty numbered batch,', () {
      late OfflineSyncCommitted ack;
      late List<Unique> rows;

      setUpAll(() async {
        peer.send(_boundary(batchId: 1, finalForOnce: false));
        ack = await peer.waitFor<OfflineSyncCommitted>();
        rows = await Unique.db.find(peer.node.raw);
      });

      test('then it receives an acknowledgement without creating domain rows.', () {
        expect(ack.batchId, 1);
        expect(rows, isEmpty);
      });
    });
  });

  group('Given an established peer expecting its first batch,', () {
    late _Peer peer;

    setUpAll(() async {
      peer = await _Peer.open();
    });

    group('when a different batch number is terminated,', () {
      late Object? error;
      late List<OfflineSyncStreamEvent> events;
      late List<OfflineSyncSpaceNode> nodes;

      setUpAll(() async {
        peer.send(_boundary(batchId: 2, finalForOnce: false));
        error = await peer.done.future;
        events = List.of(peer.events);
        nodes = await OfflineSyncSpaceNode.db.find(peer.node.raw);
      });

      test('then the session rejects it without advancing a cursor.', () {
        expect(error, isA<OfflineSyncUnexpectedEventException>());
        expect(events.whereType<OfflineSyncCommitted>(), isEmpty);
        expect(nodes.where((n) => n.lastReceivedHlc != null), isEmpty);
      });
    });
  });

  group('Given an established peer with no outbound batch,', () {
    late _Peer peer;

    setUpAll(() async {
      peer = await _Peer.open();
    });

    group('when it acknowledges a nonexistent batch,', () {
      late Object? error;

      setUpAll(() async {
        peer.send(OfflineSyncCommitted(batchId: 1));
        error = await peer.done.future;
      });

      test('then the session rejects the acknowledgement.', () {
        expect(error, isA<OfflineSyncUnexpectedEventException>());
      });
    });
  });

  group('Given a peer that already sent its identity,', () {
    late _Peer peer;

    setUpAll(() async {
      peer = await _Peer.open();
    });

    group('when it sends another Connect,', () {
      late Object? error;

      setUpAll(() async {
        peer.send(peer.hello);
        error = await peer.done.future;
      });

      test('then the session rejects reinitialization.', () {
        expect(error, isA<OfflineSyncUnexpectedEventException>());
      });
    });
  });

  group('Given an established peer holding a partial batch,', () {
    late _Peer peer;
    late CrdtMergeInsert change;

    setUpAll(() async {
      peer = await _Peer.open();
      change = _insert('partial');
      peer.send(OfflineSyncMergeChunk(batchId: 1, changes: [change]));
    });

    group('when transport EOF arrives without its end marker,', () {
      late Object? error;
      late Unique? row;
      late List<OfflineSyncStreamEvent> events;

      setUpAll(() async {
        unawaited(peer.input.close());
        error = await peer.done.future;
        row = await Unique.db.findById(peer.node.raw, change.uuidRowId);
        events = List.of(peer.events);
      });

      test('then the session fails and does not apply the partial row.', () {
        expect(error, isA<OfflineSyncStreamClosedException>());
        expect(row, isNull);
        expect(events.whereType<OfflineSyncCommitted>(), isEmpty);
      });
    });
  });

  group('Given a finite server session and an uploaded insertion,', () {
    late _Peer peer;
    late CrdtMergeInsert insertion;

    setUpAll(() async {
      peer = await _Peer.open(once: true);
      insertion = _insert('uploaded');
    });

    group('when the upload commits and the final download is acknowledged,', () {
      late Unique? committedRow;
      late bool completedBeforeAck;
      late Object? error;
      late List<OfflineSyncStreamEvent> events;

      setUpAll(() async {
        peer
          ..send(OfflineSyncMergeChunk(batchId: 1, changes: [insertion]))
          ..send(_boundary(batchId: 1, finalForOnce: true));
        await peer.waitFor<OfflineSyncCommitted>();
        final boundary = await peer.waitFor<OfflineSyncEndOfBatch>(
          where: (event) => event.finalForOnce,
        );
        committedRow = await Unique.db.findById(peer.node.raw, insertion.uuidRowId);
        completedBeforeAck = peer.done.isCompleted;
        peer.send(OfflineSyncCommitted(batchId: boundary.batchId));
        error = await peer.done.future;
        events = List.of(peer.events);
      });

      test('then the upload is durable before the final download boundary.', () {
        expect(committedRow?.name, 'uploaded');
        expect(
          events.indexWhere((e) => e is OfflineSyncCommitted),
          lessThan(
            events.indexWhere((e) => e is OfflineSyncEndOfBatch && e.finalForOnce),
          ),
        );
      });

      test('then success requires acknowledgement of the final download.', () {
        expect(completedBeforeAck, isFalse);
        expect(error, isNull);
        expect(
          events.whereType<OfflineSyncEndOfBatch>().where((e) => e.finalForOnce),
          hasLength(1),
        );
      });
    });
  });

  group('Given a finite session whose upload already committed,', () {
    late _Peer peer;
    late CrdtMergeInsert insertion;

    setUpAll(() async {
      peer = await _Peer.open(once: true);
      insertion = _insert('committed before disconnect');
      peer
        ..send(OfflineSyncMergeChunk(batchId: 1, changes: [insertion]))
        ..send(_boundary(batchId: 1, finalForOnce: true));
      await peer.waitFor<OfflineSyncCommitted>();
      await peer.waitFor<OfflineSyncEndOfBatch>(where: (e) => e.finalForOnce);
    });

    group('when the transport closes before the download acknowledgement,', () {
      late Object? error;
      late Unique? row;
      late OfflineSyncSinceRevision cursor;

      setUpAll(() async {
        unawaited(peer.input.close());
        error = await peer.done.future;
        row = await Unique.db.findById(peer.node.raw, insertion.uuidRowId);
        cursor = await peer.node.sync.createSyncSinceRevision(
          peer.node.raw,
          userId: testCrdtUserId,
          spaceId: testCrdtUserId,
        );
      });

      test('then the call fails while the committed upload remains resumable.', () {
        expect(error, isA<OfflineSyncStreamClosedException>());
        expect(
          row?.name,
          insertion.data is Unique ? (insertion.data as Unique).name : null,
        );
        expect(
          cursor.nodeCheckpoints
              .where((c) => c.uuidNodeId == peer.hello.localNodeId)
              .single
              .revision,
          1,
        );
      });
    });
  });

  group('Given a finite follower still awaiting its upload acknowledgement,', () {
    late _Peer peer;

    setUpAll(() async {
      peer = await _Peer.open(once: true, mode: OfflineSyncPeerMode.follower);
    });

    group('when the server sends Close,', () {
      late Object? error;

      setUpAll(() async {
        peer.send(OfflineSyncClose());
        error = await peer.done.future;
      });

      test('then the follower rejects premature success.', () {
        expect(error, isA<OfflineSyncUnexpectedEventException>());
      });
    });
  });

  group(
    'Given a follower that applied its final download without an upload acknowledgement,',
    () {
      late _Peer peer;
      late bool completedWithoutUploadAck;

      setUpAll(() async {
        peer = await _Peer.open(once: true, mode: OfflineSyncPeerMode.follower);
        await peer.waitFor<OfflineSyncEndOfBatch>();
        peer.send(_boundary(batchId: 1, finalForOnce: true));
        await peer.waitFor<OfflineSyncCommitted>();
        completedWithoutUploadAck = peer.done.isCompleted;
      });

      group('when the server requests closure,', () {
        late Object? error;

        setUpAll(() async {
          peer.send(OfflineSyncClose());
          error = await peer.done.future;
        });

        test(
          'then the follower rejects completion because upload durability is unproven.',
          () {
            expect(completedWithoutUploadAck, isFalse);
            expect(error, isA<OfflineSyncUnexpectedEventException>());
          },
        );
      });
    },
  );

  group('Given a sender awaiting commitment of its first outbound batch,', () {
    late _Peer peer;
    late CrdtMergeInsert second;
    late OfflineSyncEndOfBatch firstBatch;

    setUpAll(() async {
      peer = await _Peer.open();
      final first = _insert('outbound first');
      second = _insert('outbound second');
      await peer.node.offlineSync.db.mergeChanges([first], userId: testCrdtUserId);
      // This node deliberately uses a separate recorder context. An inbound
      // batch requests a capture without a wall-clock polling barrier.
      peer.send(_boundary(batchId: 1, finalForOnce: false));
      firstBatch = await peer.waitFor<OfflineSyncEndOfBatch>();
    });

    group('when another row commits and an inbound batch arrives,', () {
      late int batchesBeforeAck;
      late List<CrdtMergeChange> rows;

      setUpAll(() async {
        await peer.node.offlineSync.db.mergeChanges([second], userId: testCrdtUserId);

        // An outbound boundary does not acknowledge the independent inbound
        // direction. Finish inbound batch 1 before sending batch 2, while still
        // withholding acknowledgement of the first outbound batch.
        await peer.waitFor<OfflineSyncCommitted>(where: (e) => e.batchId == 1);
        peer.send(_boundary(batchId: 2, finalForOnce: false));
        await peer.waitFor<OfflineSyncCommitted>(where: (e) => e.batchId == 2);
        batchesBeforeAck = peer.events.whereType<OfflineSyncEndOfBatch>().length;
        peer.send(OfflineSyncCommitted(batchId: firstBatch.batchId));
        final next = await peer.waitFor<OfflineSyncEndOfBatch>(
          where: (e) => e.batchId > firstBatch.batchId,
        );
        rows = peer.events
            .whereType<OfflineSyncMergeChunk>()
            .where((e) => e.batchId == next.batchId)
            .expand((e) => e.changes)
            .toList();
      });

      test('then inbound acknowledgement proceeds before the next outbound batch.', () {
        expect(batchesBeforeAck, 1);
        expect(rows.map((c) => c.uuidRowId), [second.uuidRowId]);
      });
    });
  });

  group('Given a receiver that committed a newer author fact,', () {
    late _Peer peer;
    late CrdtMergeInsert newer;
    late CrdtMergeInsert older;
    late List<OfflineSyncMergeEvent> reports;

    setUpAll(() async {
      reports = [];
      peer = await _Peer.open(onMergeSuccess: reports.add);
      older = _insert('late older');
      newer = _insert('already committed').copyWith(
        uuidNodeId: older.uuidNodeId,
        hlcDatetime: older.hlcDatetime.add(const Duration(seconds: 1)),
      );
      peer
        ..send(OfflineSyncMergeChunk(batchId: 1, changes: [newer]))
        ..send(_boundary(batchId: 1, finalForOnce: false));
      await peer.waitFor<OfflineSyncCommitted>();
    });

    group('when an older fact arrives later from that author,', () {
      late List<String> names;

      setUpAll(() async {
        peer
          ..send(OfflineSyncMergeChunk(batchId: 2, changes: [older]))
          ..send(_boundary(batchId: 2, finalForOnce: false));
        await peer.waitFor<OfflineSyncCommitted>(where: (event) => event.batchId == 2);
        await peer.subscription.cancel();
        names = (await Unique.db.find(peer.node.raw)).map((row) => row.name).toList();
      });

      test('then both facts commit.', () {
        expect(names, unorderedEquals(['already committed', 'late older']));
      });

      test('then the reported committed clock stays monotonic.', () {
        expect(reports.map((event) => event.syncedHlc), [newer.hlc, newer.hlc]);
      });

      test('then each event reports the clock of its own batch.', () {
        expect(reports.map((event) => event.batchHlc), [newer.hlc, older.hlc]);
      });
    });
  });

  group(
    'Given a batch whose data committed before its acknowledgement could be sent,',
    () {
      late _Peer peer;
      late Completer<void> release;
      late CrdtMergeInsert inserted;
      late Future<void> cancelling;

      setUpAll(() async {
        final entered = Completer<void>();
        release = Completer<void>();
        peer = await _Peer.open(
          onMergeSuccess: (_) async {
            entered.complete();
            await release.future;
          },
        );
        inserted = _insert('committed with lost acknowledgement');
        peer
          ..send(OfflineSyncMergeChunk(batchId: 1, changes: [inserted]))
          ..send(_boundary(batchId: 1, finalForOnce: false));
        await entered.future.timeout(const Duration(seconds: 5));
        cancelling = peer.subscription.cancel();
        release.complete();
        await cancelling;
      });

      group('when the same replica reconnects and reads its durable receipt,', () {
        late OfflineSyncSinceRevision receipt;
        late List<CrdtMergeChange> returned;
        late String? name;

        setUpAll(() async {
          final reconnect = await _Peer.start(node: peer.node);
          reconnect.send(peer.hello);
          receipt = await reconnect.waitFor<OfflineSyncSinceRevision>();
          reconnect
            ..send(
              OfflineSyncSinceRevision(
                uuidSpaceId: testCrdtUserId,
                nodeCheckpoints: [],
              ),
            )
            ..send(OfflineSyncReady());
          final identity = await peer.node.sync.resolvePeer(
            peer.node.raw,
            testCrdtUserId,
            peer.hello.localNodeId,
          );
          returned = (await peer.node.sync.captureChanges(
            peer.node.raw,
            checkpointsBySpaceUuid: {testCrdtUserId: 0},
            peerId: identity.id,
          )).changes;
          name = (await Unique.db.findById(peer.node.raw, inserted.uuidRowId))?.name;
          await reconnect.subscription.cancel();
        });

        test(
          'then the receipt and data survive without an acknowledgement or echo cache.',
          () {
            expect(peer.events.whereType<OfflineSyncCommitted>(), isEmpty);
            expect(name, 'committed with lost acknowledgement');
            expect(receipt.nodeCheckpoints.single.uuidNodeId, peer.hello.localNodeId);
            expect(receipt.nodeCheckpoints.single.revision, 1);
            expect(returned, isEmpty);
          },
        );
      });
    },
  );

  group('Given a complete outbound batch with different clocks from two origins,', () {
    late _Peer peer;
    late UuidValue fast;
    late UuidValue slow;
    late List<CrdtMergeInsert> initial;
    late OfflineSyncEndOfBatch first;
    late Set<UuidValue> initialIds;

    setUpAll(() async {
      final node = await syncNode(await createAdditionalTestSession(), syncTables);
      fast = const Uuid().v7obj();
      slow = const Uuid().v7obj();
      initial = [
        _insert('fast ten').copyWith(uuidNodeId: fast, hlcCounter: 10),
        _insert('fast eight').copyWith(uuidNodeId: fast, hlcCounter: 8),
        _insert('slow five').copyWith(uuidNodeId: slow, hlcCounter: 5),
      ];
      await node.offlineSync.db.mergeChanges(initial, userId: testCrdtUserId);
      peer = await _Peer.open(node: node);
      first = await peer.waitFor<OfflineSyncEndOfBatch>();
      initialIds = peer.events
          .whereType<OfflineSyncMergeChunk>()
          .expand((event) => event.changes)
          .map((change) => change.uuidRowId)
          .toSet();
    });

    group('when it is acknowledged after both origins commit newer rows,', () {
      late List<CrdtMergeInsert> later;
      late List<UuidValue> received;

      setUpAll(() async {
        later = [
          _insert('fast eleven').copyWith(uuidNodeId: fast, hlcCounter: 11),
          _insert('slow six').copyWith(uuidNodeId: slow, hlcCounter: 6),
        ];
        await peer.node.offlineSync.db.mergeChanges(later, userId: testCrdtUserId);

        // The writer has an independent context. An inbound empty batch wakes
        // this sender without relying on a polling timer to arrange the race.
        peer.send(
          OfflineSyncEndOfBatch(batchId: 1, finalForOnce: false, checkpoints: const []),
        );
        await peer.waitFor<OfflineSyncCommitted>();
        peer.send(OfflineSyncCommitted(batchId: first.batchId));
        final next = await peer.waitFor<OfflineSyncEndOfBatch>(
          where: (event) => event.batchId > first.batchId,
        );
        received = peer.events
            .whereType<OfflineSyncMergeChunk>()
            .where((event) => event.batchId == next.batchId)
            .expand((event) => event.changes)
            .map((change) => change.uuidRowId)
            .toList();
      });

      test('then only the newer rows are sent without skipping the slower origin.', () {
        expect(initialIds, initial.map((change) => change.uuidRowId).toSet());
        expect(received, unorderedEquals(later.map((change) => change.uuidRowId)));
      });
    });
  });

  group('Given a continuous follower held in its callback for a committed batch,', () {
    late _Peer peer;
    late Completer<void> release;
    late StateError failure;

    setUpAll(() async {
      final entered = Completer<void>();
      release = Completer<void>();
      failure = StateError('callback failed after the peer closed');
      peer = await _Peer.open(
        mode: OfflineSyncPeerMode.follower,
        onMergeSuccess: (_) async {
          entered.complete();
          await release.future;
          throw failure;
        },
      );
      addTearDown(() {
        if (!release.isCompleted) release.complete();
      });
      peer
        ..send(
          OfflineSyncMergeChunk(
            batchId: 1,
            changes: [_insert('received before close')],
          ),
        )
        ..send(_boundary(batchId: 1, finalForOnce: false));
      await entered.future.timeout(const Duration(seconds: 5));
    });

    group('when the peer closes its stream before the callback throws,', () {
      late Object? error;

      setUpAll(() async {
        unawaited(peer.input.close());
        // Lets the session read the end of the stream while the callback waits.
        await pumpEventQueue();
        release.complete();
        error = await peer.done.future.timeout(const Duration(seconds: 5));
      });

      test('then the session ends with the callback error.', () {
        expect(error, same(failure));
      });
    });
  });

  group('Given a follower that committed a newer fact in a shared space,', () {
    late _Peer peer;
    late List<OfflineSyncMergeEvent> reports;
    late UuidValue shared;
    late OfflineSyncSpaceGrant personal;
    late CrdtMergeInsert newer;
    late CrdtMergeInsert older;

    void grantShared() {
      peer
        ..send(
          OfflineSyncSpaceSet(
            spaces: [
              personal,
              OfflineSyncSpaceGrant(
                uuidSpaceId: shared,
                role: OfflineSyncSpaceRole.readWrite,
              ),
            ],
          ),
        )
        ..send(OfflineSyncSinceRevision(uuidSpaceId: shared, nodeCheckpoints: []));
    }

    Future<void> download(int batchId, CrdtMergeInsert change) async {
      peer
        ..send(OfflineSyncMergeChunk(batchId: batchId, changes: [change]))
        ..send(
          OfflineSyncEndOfBatch(
            batchId: batchId,
            finalForOnce: false,
            checkpoints: [
              OfflineSyncSpaceCheckpoint(uuidSpaceId: shared, revision: batchId),
            ],
          ),
        );
      await peer.waitFor<OfflineSyncCommitted>(where: (e) => e.batchId == batchId);
    }

    setUpAll(() async {
      reports = [];
      peer = await _Peer.open(
        mode: OfflineSyncPeerMode.follower,
        onMergeSuccess: reports.add,
      );
      shared = const Uuid().v7obj();
      personal = OfflineSyncSpaceGrant(
        uuidSpaceId: testCrdtUserId,
        role: OfflineSyncSpaceRole.readWrite,
      );
      older = _insert('older shared fact').copyWith(uuidSpaceId: shared);
      newer = _insert('newer shared fact').copyWith(
        uuidSpaceId: shared,
        hlcDatetime: older.hlcDatetime.add(const Duration(seconds: 1)),
      );
      grantShared();
      await download(1, newer);
    });

    group('when the space is revoked and granted again before an older fact '
        'arrives,', () {
      setUpAll(() async {
        peer.send(OfflineSyncSpaceSet(spaces: [personal]));
        grantShared();
        await download(2, older);
      });

      test('then the reported committed clock stays at the newer fact.', () {
        expect(reports.map((event) => event.syncedHlc), [newer.hlc, newer.hlc]);
      });

      test('then each event reports the clock of its own batch.', () {
        expect(reports.map((event) => event.batchHlc), [newer.hlc, older.hlc]);
      });
    });
  });

  group('Given a sender whose batch awaits acknowledgement,', () {
    late _Peer peer;
    late CrdtMergeInsert local;
    late OfflineSyncEndOfBatch batch;
    late List<OfflineSyncMergeEvent> events;
    late Completer<void> reported;

    setUp(() async {
      final node = await syncNode(await createAdditionalTestSession(), syncTables);
      local = _insert('awaiting acknowledgement');
      await node.offlineSync.db.mergeChanges([local], userId: testCrdtUserId);
      events = [];
      reported = Completer<void>();
      peer = await _Peer.open(
        node: node,
        onMergeSuccess: (event) {
          events.add(event);
          if (!reported.isCompleted) reported.complete();
        },
      );
      batch = await peer.waitFor<OfflineSyncEndOfBatch>();
    });

    test(
      'when an inbound batch commits first, '
      'then no sent event is reported.',
      () async {
        peer.send(
          OfflineSyncEndOfBatch(batchId: 1, finalForOnce: false, checkpoints: const []),
        );
        await peer.waitFor<OfflineSyncCommitted>();

        expect(events, isEmpty);
      },
    );

    test(
      'when the peer acknowledges the batch, '
      'then one sent event reports its clock.',
      () async {
        peer.send(OfflineSyncCommitted(batchId: batch.batchId));
        await reported.future.timeout(const Duration(seconds: 5));

        expect(
          events.single,
          isA<OfflineSyncSentMerge>().having(
            (event) => event.batchHlc,
            'batchHlc',
            local.hlc,
          ),
        );
      },
    );
  });

  group('Given a session held in its callback for an older received fact, '
      'with its batch of a newer local fact awaiting acknowledgement,', () {
    late _Peer peer;
    late CrdtMergeInsert received;
    late CrdtMergeInsert local;
    late OfflineSyncEndOfBatch outbound;
    late List<OfflineSyncMergeEvent> events;
    late Completer<void> release;
    late Completer<void> acknowledged;
    late Completer<void> sent;

    setUpAll(() async {
      final node = await syncNode(await createAdditionalTestSession(), syncTables);
      received = _insert('older received fact');
      local = _insert('newer local fact').copyWith(
        hlcDatetime: received.hlcDatetime.add(const Duration(days: 1)),
      );
      await node.offlineSync.db.mergeChanges([local], userId: testCrdtUserId);
      events = [];
      release = Completer<void>();
      acknowledged = Completer<void>();
      sent = Completer<void>();
      final entered = Completer<void>();
      peer = await OfflineSyncDiagnostics.run(
        (event) {
          if (event['name'] == 'sync.batchCommitted' && !acknowledged.isCompleted) {
            acknowledged.complete();
          }
        },
        () => _Peer.open(
          node: node,
          onMergeSuccess: (event) async {
            events.add(event);
            switch (event) {
              case OfflineSyncReceivedMerge():
                entered.complete();
                await release.future;
              case OfflineSyncSentMerge():
                sent.complete();
            }
          },
        ),
      );
      addTearDown(() {
        if (!release.isCompleted) release.complete();
      });
      outbound = await peer.waitFor<OfflineSyncEndOfBatch>();
      peer
        ..send(OfflineSyncMergeChunk(batchId: 1, changes: [received]))
        ..send(_boundary(batchId: 1, finalForOnce: false));
      await entered.future.timeout(const Duration(seconds: 5));
    });

    group('when the peer acknowledges that batch before the callback returns,', () {
      late List<OfflineSyncMergeEvent> beforeRelease;

      setUpAll(() async {
        peer.send(OfflineSyncCommitted(batchId: outbound.batchId));
        await acknowledged.future.timeout(const Duration(seconds: 5));
        await pumpEventQueue();
        beforeRelease = List.of(events);
        release.complete();
        await sent.future.timeout(const Duration(seconds: 5));
      });

      test('then the sent event waits for the received callback to return.', () {
        expect(beforeRelease, [isA<OfflineSyncReceivedMerge>()]);
      });

      test('then the observer sees the committed clock grow.', () {
        expect(events.map((event) => event.syncedHlc), [received.hlc, local.hlc]);
      });
    });
  });
}

class _Peer {
  _Peer(this.node);

  final SyncNode node;
  final input = StreamController<OfflineSyncStreamEvent>();
  final events = <OfflineSyncStreamEvent>[];
  final done = Completer<Object?>();
  final changed = StreamController<void>.broadcast();
  late final StreamSubscription<OfflineSyncStreamEvent> subscription;
  late final OfflineSyncConnect hello;
  Object? error;
  bool acknowledgeOutbound = false;

  static Future<_Peer> open({
    bool once = false,
    OfflineSyncPeerMode mode = OfflineSyncPeerMode.authoritative,
    SyncNode? node,
    OfflineSyncOnMergeSuccess? onMergeSuccess,
  }) async {
    final peer = await start(
      once: once,
      mode: mode,
      node: node,
      onMergeSuccess: onMergeSuccess,
    );
    await peer.initialize();
    return peer;
  }

  static Future<_Peer> start({
    bool once = false,
    OfflineSyncPeerMode mode = OfflineSyncPeerMode.authoritative,
    SyncNode? node,
    OfflineSyncOnMergeSuccess? onMergeSuccess,
  }) async {
    node ??= await syncNode(await createAdditionalTestSession(), syncTables);
    final peer = _Peer(node);
    peer.subscription = node.sync
        .sync(
          node.raw,
          userId: testCrdtUserId,
          inbound: peer.input.stream,
          mode: mode,
          once: once,
          onMergeSuccess: onMergeSuccess,
        )
        .listen(
          (event) {
            peer.events.add(event);
            peer.changed.add(null);
            if (peer.acknowledgeOutbound && event is OfflineSyncEndOfBatch) {
              peer.send(OfflineSyncCommitted(batchId: event.batchId));
            }
          },
          onError: (Object error) => peer.error = error,
          onDone: () => peer.done.complete(peer.error),
        );
    addTearDown(peer.close);
    return peer;
  }

  Future<void> close() async {
    await subscription.cancel();
    if (!input.isClosed) unawaited(input.close());
    await changed.close();
  }

  Future<void> initialize() async {
    hello = OfflineSyncConnect(
      localNodeId: const Uuid().v7obj(),
      syncTablesHash: node.sync.currentSyncTablesHash,
      spaces: [
        OfflineSyncSpaceGrant(
          uuidSpaceId: testCrdtUserId,
          role: OfflineSyncSpaceRole.readWrite,
        ),
      ],
    );
    send(hello);
    send(OfflineSyncSinceRevision(uuidSpaceId: testCrdtUserId, nodeCheckpoints: []));
    send(OfflineSyncReady());
    await waitFor<OfflineSyncReady>();
  }

  void send(OfflineSyncStreamEvent event) => input.add(event);

  Future<T> waitFor<T extends OfflineSyncStreamEvent>({bool Function(T)? where}) async {
    while (true) {
      final matching = events.whereType<T>().where((e) => where?.call(e) ?? true);
      if (matching.isNotEmpty) return matching.first;
      await changed.stream.first.timeout(const Duration(seconds: 5));
    }
  }
}

CrdtMergeInsert _insert(String name) {
  final id = const Uuid().v7obj();
  return CrdtMergeInsert(
    uuidSpaceId: testCrdtUserId,
    tableName: Unique.t.tableName,
    uuidRowId: id,
    uuidNodeId: const Uuid().v7obj(),
    hlcDatetime: DateTime.utc(2026, 1, 1),
    hlcCounter: 0,
    data: Unique(id: id, name: name),
  );
}

/// Holds a real cursor query after the peer has announced a new shared space.
class _HoldCursorDatabase extends OfflineSyncDatabase {
  _HoldCursorDatabase(
    super.delegate, {
    required super.syncTables,
    required super.context,
  });

  bool holdNextCursor = false;
  final entered = Completer<void>();
  final release = Completer<void>();

  @override
  Future<List<T>> find<T extends database.TableRow>({
    database.Expression? where,
    int? limit,
    int? offset,
    database.Column? orderBy,
    List<database.Column>? orderByList,
    database.Transaction? transaction,
    database.Include? include,
    database.LockMode? lockMode,
    database.LockBehavior? lockBehavior,
  }) async {
    final rows = await super.find<T>(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy,
      orderByList: orderByList,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
    if (T == OfflineSyncPeerCheckpoint && holdNextCursor) {
      holdNextCursor = false;
      entered.complete();
      await release.future;
    }
    return rows;
  }
}

/// Holds the second real membership read: initialization has completed, but the
/// first outbound snapshot has not started. The query itself has finished.
class _HoldMembershipDatabase extends OfflineSyncDatabase {
  _HoldMembershipDatabase(super.delegate, {required super.syncTables});

  final entered = Completer<void>();
  final release = Completer<void>();
  int reads = 0;

  @override
  Future<List<T>> find<T extends database.TableRow>({
    database.Expression? where,
    int? limit,
    int? offset,
    database.Column? orderBy,
    List<database.Column>? orderByList,
    database.Transaction? transaction,
    database.Include? include,
    database.LockMode? lockMode,
    database.LockBehavior? lockBehavior,
  }) async {
    final rows = await super.find<T>(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy,
      orderByList: orderByList,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
    if (T == OfflineSyncSpaceMember && ++reads == 2) {
      entered.complete();
      await release.future;
    }
    return rows;
  }
}

OfflineSyncEndOfBatch _boundary({required int batchId, required bool finalForOnce}) =>
    OfflineSyncEndOfBatch(
      batchId: batchId,
      finalForOnce: finalForOnce,
      checkpoints: [
        OfflineSyncSpaceCheckpoint(uuidSpaceId: testCrdtUserId, revision: batchId),
      ],
    );
