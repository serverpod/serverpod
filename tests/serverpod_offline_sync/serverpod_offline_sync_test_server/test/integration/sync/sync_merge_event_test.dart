import 'dart:async';

import 'package:serverpod/serverpod.dart';
// The session log writers are not exported; the failure tests read the logs.
// ignore: implementation_imports
import 'package:serverpod/src/server/log_manager/session_log.dart';
import 'package:serverpod_offline_sync/diagnostics.dart';
import 'package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart';
import 'package:serverpod_offline_sync_test_client/serverpod_offline_sync_test_client.dart'
    as client;
import 'package:serverpod_offline_sync_test_server/src/generated/protocol.dart'
    as server;
import 'package:serverpod_shared/log.dart' as shared;
import 'package:test/test.dart';

import '../test_tools/client_session.dart';
import '../test_tools/serverpod_test_tools.dart';
import '../test_tools/sync_streams.dart';

/// One event the configured server callback received, with the person names
/// its session could read while the callback ran.
typedef _Report = ({OfflineSyncMergeEvent event, List<String> names});

/// Covers the events the callback configured with `pod.configureOfflineSync`
/// and the client callbacks receive through the module endpoint, real clients,
/// and real merges.
///
/// Each [withServerpod] group owns its own [Serverpod] and configures its own
/// callback in `beforeServerpodStart`, so a callback shared by every pod
/// would report one group's sessions to the other group.
/// A test replaces what the callback does through a variable it calls.
void main() {
  initTestClientSession(withPersistentUser: true);

  final reports = <_Report>[];
  final sharedSpaceReports = <OfflineSyncMergeEvent>[];

  Future<void> record(Session session, OfflineSyncMergeEvent event) async {
    final people = await server.Person.db.find(session);
    reports.add((event: event, names: [for (final person in people) person.name]));
  }

  OfflineSyncServerOnMergeSuccess configured = record;
  withServerpod(
    '[Offline sync merge events]',
    rollbackDatabase: RollbackDatabase.disabled,
    // As in the generated Serverpod, so callbacks read the projected rows.
    databaseInterceptor: offlineSyncDatabaseInterceptor,
    beforeServerpodStart: (pod) {
      pod
        ..configureOfflineSync(
          onMergeSuccess: (session, event) => configured(session, event),
        )
        ..authenticationHandler = (session, token) async => AuthenticationInfo(
          token.split(' ').last,
          <Scope>{},
          authId: const Uuid().v4(),
        );
    },
    (sessionBuilder, _) {
      late Session rawServerSession;
      setUpAll(() {
        // Built before initializing, so the interceptor leaves its database
        // raw for the test to wrap.
        rawServerSession = sessionBuilder.build();
        rawServerSession.serverpod.initializeOfflineSync(
          syncTables: server.syncTables,
        );
      });

      late client.Client testClient;
      late OfflineSyncDatabaseSession clientSession;
      late OfflineSyncDatabaseSession serverSession;

      setUp(() async {
        reports.clear();
        testClient = client.Client(
          'http://localhost:${rawServerSession.server.port}',
        )..authKeyProvider = _TestClientAuthKeyProvider(testCrdtUserId.toString());

        clientSession = OfflineSyncDatabaseSession.wraps(
          testSession,
          syncTables: client.syncTables,
          persistentUserId: testCrdtUserId,
        );
        await clientSession.db.initialize();

        serverSession = OfflineSyncDatabaseSession.wraps(
          rawServerSession,
          syncTables: server.syncTables,
        );
        await serverSession.db.initialize();
      });

      tearDown(() async {
        await serverSession.clearUserTables();
      });

      group('Given a person written on the client only,', () {
        setUp(() async {
          await client.Person.db.insertRow(
            clientSession,
            client.Person(name: 'client-person'),
          );
        });

        group('when the client synchronizes once,', () {
          setUp(() async {
            await testClient.offlineSync.syncOnce(clientSession);
          });

          test('then the server reports one event.', () {
            expect(reports, hasLength(1));
          });

          test('then the event names the syncing user and the personal space.', () {
            final event = reports.single.event;

            expect(event.syncingUserId, testCrdtUserId);
            expect(event.spaceUuid, testCrdtUserId);
          });

          test("then the event names the client's replica as the peer.", () async {
            expect(
              reports.single.event.peerNodeId,
              await clientSession.db.currentNodeId(),
            );
          });

          test('then the event reports received changes only.', () {
            expect(reports.single.event, isA<OfflineSyncReceivedMerge>());
          });

          test('then the synced HLC covers the received changes.', () {
            final event = reports.single.event;

            expect(event.syncedHlc >= event.batchHlc, isTrue);
          });

          test('then the event reports the person table as affected.', () {
            expect(
              reports.single.event,
              isA<OfflineSyncReceivedMerge>().having(
                (event) => event.affectedTables,
                'affectedTables',
                {server.Person.t.tableName},
              ),
            );
          });

          test('then the callback can read the merged person.', () {
            expect(reports.single.names, ['client-person']);
          });
        });

        group(
          'when the callback is configured again on the running pod and the client synchronizes once,',
          () {
            late Object? configureError;
            late List<OfflineSyncMergeEvent> replacement;

            setUp(() async {
              replacement = [];
              try {
                rawServerSession.serverpod.configureOfflineSync(
                  onMergeSuccess: (_, event) => replacement.add(event),
                );
                configureError = null;
              } on Object catch (error) {
                configureError = error;
              }
              await testClient.offlineSync.syncOnce(clientSession);
            });

            test('then configuring fails with a StateError.', () {
              expect(
                configureError,
                isA<StateError>().having(
                  (error) => error.message,
                  'message',
                  'Call configureOfflineSync before pod.start().',
                ),
              );
            });

            test('then the first callback receives the event.', () {
              expect(reports, hasLength(1));
            });

            test('then the replacement callback receives nothing.', () {
              expect(replacement, isEmpty);
            });
          },
        );
      });

      group('Given a person written on the server only,', () {
        setUp(() async {
          await serverSession.db.transactionForUser(
            testCrdtUserId,
            (tx) => server.Person.db.insertRow(
              serverSession,
              server.Person(name: 'server-person'),
              transaction: tx,
            ),
          );
        });

        group('when the client synchronizes once,', () {
          setUp(() async {
            await testClient.offlineSync.syncOnce(clientSession);
            // The server reports sent changes once the client's acknowledgement
            // arrives, which can be after the client finishes.
            await _waitFor(() => reports.isNotEmpty);
          });

          test('then the server reports one event.', () {
            expect(reports, hasLength(1));
          });

          test('then the event reports sent changes only.', () {
            expect(reports.single.event, isA<OfflineSyncSentMerge>());
          });
        });
      });

      group('Given a person written on each side of the personal space,', () {
        setUp(() async {
          await client.Person.db.insertRow(
            clientSession,
            client.Person(name: 'client-person'),
          );
          await serverSession.db.transactionForUser(
            testCrdtUserId,
            (tx) => server.Person.db.insertRow(
              serverSession,
              server.Person(name: 'server-person'),
              transaction: tx,
            ),
          );
        });

        group('when the client synchronizes once without a callback,', () {
          setUp(() async {
            await testClient.offlineSync.syncOnce(clientSession);
            await _waitFor(
              () => reports.any((report) => report.event is OfflineSyncSentMerge),
            );
          });

          test('then the server reports one event for the received person.', () {
            expect(
              reports.where((report) => report.event is OfflineSyncReceivedMerge),
              hasLength(1),
            );
          });

          test('then the server reports one event for the sent person.', () {
            expect(
              reports.where((report) => report.event is OfflineSyncSentMerge),
              hasLength(1),
            );
          });
        });

        group('when the client synchronizes once with a callback,', () {
          late List<OfflineSyncMergeEvent> clientEvents;

          setUp(() async {
            clientEvents = [];
            await testClient.offlineSync.syncOnce(
              clientSession,
              onMergeSuccess: clientEvents.add,
            );
          });

          test('then the client reports one event for the received person.', () {
            expect(
              clientEvents.whereType<OfflineSyncReceivedMerge>(),
              hasLength(1),
            );
          });

          test('then the client reports one event for the sent person.', () {
            expect(
              clientEvents.whereType<OfflineSyncSentMerge>(),
              hasLength(1),
            );
          });

          test(
            "then the client's events name the server's replica as the peer.",
            () async {
              final serverNodeId = await serverSession.db.currentNodeId(
                userId: testCrdtUserId,
              );

              expect(clientEvents.map((event) => event.peerNodeId).toSet(), {
                serverNodeId,
              });
            },
          );
        });
      });

      group('Given nothing written on either side,', () {
        test(
          'when the client synchronizes once, '
          'then the server reports no event.',
          () async {
            await testClient.offlineSync.syncOnce(clientSession);

            expect(reports, isEmpty);
          },
        );
      });

      group(
        'Given a person written on the server only and a client callback that throws,',
        () {
          late Object? syncError;

          setUp(() async {
            await serverSession.db.transactionForUser(
              testCrdtUserId,
              (tx) => server.Person.db.insertRow(
                serverSession,
                server.Person(name: 'server-person'),
                transaction: tx,
              ),
            );
          });

          group('when the client synchronizes once,', () {
            setUp(() async {
              syncError = null;
              try {
                await testClient.offlineSync.syncOnce(
                  clientSession,
                  onMergeSuccess: (_) => throw StateError('client callback failed'),
                );
              } on Object catch (error) {
                syncError = error;
              }
            });

            test('then the sync fails with the callback error.', () {
              expect(syncError, isA<StateError>());
            });

            test('then the downloaded person stays committed on the client.', () async {
              final people = await client.Person.db.find(clientSession);

              expect(people.map((person) => person.name), ['server-person']);
            });
          });
        },
      );

      group('Given a person written in the personal space and another in a shared '
          'space, and a client callback that throws,', () {
        late UuidValue sharedSpaceId;
        late StateError failure;
        late List<OfflineSyncMergeEvent> clientEvents;

        setUp(() async {
          sharedSpaceId = await rawServerSession.offlineSync.spaces.create(
            grants: {testCrdtUserId: OfflineSyncSpaceRole.readWrite},
          );
          // Adopts the shared space on the client.
          await testClient.offlineSync.syncOnce(clientSession);
          await client.Person.db.insertRow(
            clientSession,
            client.Person(name: 'personal-person'),
          );
          await clientSession.db.transactionForUser(
            testCrdtUserId,
            (tx) => client.Person.db.insertRow(
              clientSession,
              client.Person(name: 'shared-person'),
              transaction: tx,
            ),
            spaceId: sharedSpaceId,
          );
          failure = StateError('client callback failed');
          clientEvents = [];
        });

        group('when the client synchronizes once,', () {
          late Object? syncError;

          setUp(() async {
            syncError = null;
            try {
              await testClient.offlineSync.syncOnce(
                clientSession,
                onMergeSuccess: (event) async {
                  clientEvents.add(event);
                  await Future<void>.delayed(Duration.zero);
                  throw failure;
                },
              );
            } on Object catch (error) {
              syncError = error;
            }
          });

          test('then the sync fails with the error of the first event.', () {
            expect(syncError, same(failure));
          });

          test('then the callback receives no event after it fails.', () {
            expect(clientEvents, [isA<OfflineSyncSentMerge>()]);
          });

          test('then both people stay committed on the server.', () async {
            final people = await server.Person.db.find(serverSession);

            expect(
              people.map((person) => person.name),
              unorderedEquals(['personal-person', 'shared-person']),
            );
          });
        });
      });

      group(
        'Given a stale client with a personal write and a write in a space the server grants as readOnly,',
        () {
          late UuidValue sharedSpaceId;
          late List<CrdtMergeChange> changes;
          late OfflineSyncEngine clientSync;

          setUp(() async {
            sharedSpaceId = await rawServerSession.offlineSync.spaces.create(
              grants: {testCrdtUserId: OfflineSyncSpaceRole.readOnly},
            );
            await _upsertSpaceMembership(
              clientSession,
              userUuid: testCrdtUserId,
              spaceUuid: sharedSpaceId,
            );
            await clientSession.db.transactionForUser(
              testCrdtUserId,
              (tx) => client.Person.db.insertRow(
                clientSession,
                client.Person(name: 'personal-write'),
                transaction: tx,
              ),
            );
            await clientSession.db.transactionForUser(
              testCrdtUserId,
              (tx) => client.Person.db.insertRow(
                clientSession,
                client.Person(name: 'rejected-shared-write'),
                transaction: tx,
              ),
              spaceId: sharedSpaceId,
            );

            clientSync = OfflineSyncEngine(
              syncTables: client.syncTables,
              serializationManager: clientSession.db.serializationManager,
            );
            final pending = await clientSync
                .collectPendingChanges(
                  clientSession,
                  checkpointsBySpaceUuid: {testCrdtUserId: 0, sharedSpaceId: 0},
                )
                .toList();
            // Personal changes first, so the server merges the authorized space
            // before it rejects the other one.
            changes = [
              ...pending.where((change) => change.uuidSpaceId == testCrdtUserId),
              ...pending.where((change) => change.uuidSpaceId == sharedSpaceId),
            ];
          });

          group('when the batch reaches the server in a sync session,', () {
            late Object? sessionError;

            setUp(() async {
              reports.clear();
              sessionError = (await syncOnceOverStreams(
                serverSync: rawServerSession.offlineSync,
                follower: (inbound) => clientSync.sync(
                  clientSession,
                  userId: testCrdtUserId,
                  inbound: inbound,
                  once: true,
                  mode: OfflineSyncPeerMode.follower,
                ),
                userUuid: testCrdtUserId,
                splice: changes,
                timeout: const Duration(seconds: 5),
              )).serverError;
            });

            test('then the sync session fails with an integrity violation.', () {
              expect(sessionError, isA<OfflineSyncIntegrityViolationException>());
            });

            test('then the server reports only the committed personal space.', () {
              expect(reports.map((report) => report.event.spaceUuid), [testCrdtUserId]);
            });
          });
        },
      );

      group(
        'Given a person written on the client and a configured callback that throws,',
        () {
          late List<OfflineSyncMergeEvent> failed;
          late _SessionLogCapture logs;

          setUp(() async {
            await client.Person.db.insertRow(
              clientSession,
              client.Person(name: 'client-person'),
            );
            failed = [];
            logs = _SessionLogCapture();
            sessionLogWriter.add(logs);
            addTearDown(() => sessionLogWriter.remove(logs));
            configured = (_, event) {
              failed.add(event);
              throw StateError('configured callback failed');
            };
            addTearDown(() => configured = record);
          });

          group('when the client synchronizes once,', () {
            late Object? syncError;

            setUp(() async {
              syncError = await testClient.offlineSync
                  .syncOnce(clientSession)
                  .then<Object?>((_) => null, onError: (Object error) => error);
              // A streaming session writes its logs when it closes.
              await _waitFor(() => logs.errors.isNotEmpty);
            });

            test('then the sync completes without an error.', () {
              expect(syncError, isNull);
            });

            test('then the endpoint session logs the failure as an error.', () {
              expect(logs.errors.map((entry) => (entry.message, entry.error)), [
                (
                  'The onMergeSuccess callback failed for ${failed.single}. The '
                      'changes stay committed and the sync session continues.',
                  'Bad state: configured callback failed',
                ),
              ]);
            });

            test('then the person stays committed on the server.', () async {
              final people = await server.Person.db.find(serverSession);

              expect(people.map((person) => person.name), ['client-person']);
            });
          });
        },
      );

      group(
        'Given a person synchronized to the server and a cascade child the server then added to it,',
        () {
          late client.Person person;
          late List<({OfflineSyncMergeEvent event, List<String> children})>
          childReports;

          setUp(() async {
            person = await client.Person.db.insertRow(
              clientSession,
              client.Person(name: 'parent'),
            );
            await testClient.offlineSync.syncOnce(clientSession);
            await serverSession.db.transactionForUser(
              testCrdtUserId,
              (tx) => server.RequiredCascadeChild.db.insertRow(
                serverSession,
                server.RequiredCascadeChild(name: 'server-child', parentId: person.id!),
                transaction: tx,
              ),
            );
            childReports = [];
            configured = (session, event) async {
              final children = await server.RequiredCascadeChild.db.find(session);
              childReports.add((
                event: event,
                children: [for (final child in children) child.name],
              ));
            };
            addTearDown(() => configured = record);
          });

          group('when the client deletes the person and synchronizes once,', () {
            setUp(() async {
              await client.Person.db.deleteRow(clientSession, person);
              await testClient.offlineSync.syncOnce(clientSession);
            });

            test(
              'then the received event lists the cascade child table as affected.',
              () {
                final received = childReports
                    .map((report) => report.event)
                    .whereType<OfflineSyncReceivedMerge>()
                    .single;

                expect(
                  received.affectedTables,
                  contains(server.RequiredCascadeChild.t.tableName),
                );
              },
            );

            test('then the callback no longer sees the cascade child.', () {
              final report = childReports.singleWhere(
                (report) => report.event is OfflineSyncReceivedMerge,
              );

              expect(report.children, isEmpty);
            });
          });
        },
      );

      group('Given a continuous client upload to a shared space held in transit,', () {
        late UuidValue sharedSpaceId;
        late List<OfflineSyncMergeEvent> clientEvents;
        late StreamController<OfflineSyncStreamEvent> toServer;
        late List<OfflineSyncStreamEvent> held;
        late Completer<void> revoked;
        late Completer<void> acknowledged;
        late bool holding;

        setUp(() async {
          sharedSpaceId = await rawServerSession.offlineSync.spaces.create(
            grants: {testCrdtUserId: OfflineSyncSpaceRole.readWrite},
          );
          clientEvents = [];
          held = [];
          holding = true;
          revoked = Completer<void>();
          acknowledged = Completer<void>();
          final adopted = Completer<void>();
          final captured = Completer<void>();
          toServer = StreamController<OfflineSyncStreamEvent>();
          final toClient = StreamController<OfflineSyncStreamEvent>();

          final serverSubscription = rawServerSession.offlineSync
              .sync(
                userId: testCrdtUserId,
                inbound: toServer.stream,
                mode: OfflineSyncPeerMode.authoritative,
              )
              .listen((event) {
                toClient.add(event);
                if (event is OfflineSyncSpaceSet &&
                    event.spaces.every((grant) => grant.uuidSpaceId != sharedSpaceId) &&
                    !revoked.isCompleted) {
                  revoked.complete();
                }
              });
          // Only the client runs in this zone, so the acknowledgement it reports
          // is the one for its held upload.
          final clientSubscription = OfflineSyncDiagnostics.run(
            (event) {
              if (event['name'] == 'sync.batchCommitted' && !acknowledged.isCompleted) {
                acknowledged.complete();
              }
            },
            () => clientSession.offlineSyncDb
                .sync(
                  inbound: toClient.stream,
                  mode: OfflineSyncPeerMode.follower,
                  onMergeSuccess: clientEvents.add,
                )
                .listen((event) {
                  if (holding &&
                      (event is OfflineSyncMergeChunk ||
                          event is OfflineSyncEndOfBatch)) {
                    held.add(event);
                    if (event is OfflineSyncEndOfBatch && !captured.isCompleted) {
                      captured.complete();
                    }
                  } else {
                    toServer.add(event);
                  }
                  if (event is OfflineSyncSinceRevision &&
                      event.uuidSpaceId == sharedSpaceId &&
                      !adopted.isCompleted) {
                    adopted.complete();
                  }
                }),
          );
          addTearDown(() async {
            await clientSubscription.cancel();
            await serverSubscription.cancel();
            unawaited(toClient.close());
            unawaited(toServer.close());
          });

          await adopted.future.timeout(const Duration(seconds: 10));
          await clientSession.db.transactionForUser(
            testCrdtUserId,
            (tx) => client.Person.db.insertRow(
              clientSession,
              client.Person(name: 'revoked-upload'),
              transaction: tx,
            ),
            spaceId: sharedSpaceId,
          );
          await captured.future.timeout(const Duration(seconds: 10));
        });

        group('when the server revokes the grant before the upload arrives,', () {
          setUp(() async {
            await rawServerSession.offlineSync.spaces.revoke(
              space: sharedSpaceId,
              user: testCrdtUserId,
            );
            await revoked.future.timeout(const Duration(seconds: 10));
            holding = false;
            held.forEach(toServer.add);
            await acknowledged.future.timeout(const Duration(seconds: 10));
            // Lets the client deliver an event for the acknowledgement it handled.
            await pumpEventQueue();
          });

          test('then the server stores no person.', () async {
            expect(await server.Person.db.find(serverSession), isEmpty);
          });

          test('then the server reports no event.', () {
            expect(reports, isEmpty);
          });

          test('then the client reports no sent event.', () {
            expect(clientEvents.whereType<OfflineSyncSentMerge>(), isEmpty);
          });
        });
      });

      group('Given the callback of another Serverpod instance,', () {
        setUp(() async {
          sharedSpaceReports.clear();
          await client.Person.db.insertRow(
            clientSession,
            client.Person(name: 'client-person'),
          );
        });

        group('when the client synchronizes once with this instance,', () {
          setUp(() async {
            await testClient.offlineSync.syncOnce(clientSession);
          });

          test("then this instance's callback receives the event.", () {
            expect(reports, hasLength(1));
          });

          test("then the other instance's callback receives nothing.", () {
            expect(sharedSpaceReports, isEmpty);
          });
        });
      });
    },
  );

  withServerpod(
    '[Offline sync merge events for two users sharing one readWrite space]',
    rollbackDatabase: RollbackDatabase.disabled,
    // Configured before initializing, unlike the batch pod below, so
    // initializing must keep the callback.
    beforeServerpodStart: (pod) {
      pod
        ..configureOfflineSync(
          onMergeSuccess: (_, event) => sharedSpaceReports.add(event),
        )
        ..initializeOfflineSync(syncTables: server.syncTables)
        ..authenticationHandler = (session, token) async => AuthenticationInfo(
          token.split(' ').last,
          <Scope>{},
          authId: const Uuid().v4(),
        );
    },
    (sessionBuilder, _) {
      late Session rawServerSession;
      setUpAll(() => rawServerSession = sessionBuilder.build());
      final secondUserId = const Uuid().v7obj();

      late client.Client firstClient;
      late client.Client secondClient;
      late OfflineSyncDatabaseSession firstClientSession;
      late OfflineSyncDatabaseSession secondClientSession;
      late OfflineSyncDatabaseSession serverSession;

      setUp(() async {
        final serverUrl = 'http://localhost:${rawServerSession.server.port}';
        firstClient = client.Client(serverUrl)
          ..authKeyProvider = _TestClientAuthKeyProvider(testCrdtUserId.toString());
        secondClient = client.Client(serverUrl)
          ..authKeyProvider = _TestClientAuthKeyProvider(secondUserId.toString());

        firstClientSession = OfflineSyncDatabaseSession.wraps(
          testSession,
          syncTables: client.syncTables,
          persistentUserId: testCrdtUserId,
        );
        await firstClientSession.db.initialize();

        secondClientSession = OfflineSyncDatabaseSession.wraps(
          await createAdditionalTestSession(),
          syncTables: client.syncTables,
          persistentUserId: secondUserId,
        );
        await secondClientSession.db.initialize();

        serverSession = OfflineSyncDatabaseSession.wraps(
          rawServerSession,
          syncTables: server.syncTables,
        );
        await serverSession.db.initialize();
      });

      tearDown(() async {
        await serverSession.clearUserTables();
      });

      group('Given two users sharing a readWrite space,', () {
        late UuidValue sharedSpaceId;

        setUp(() async {
          sharedSpaceId = await rawServerSession.offlineSync.spaces.create(
            grants: {
              testCrdtUserId: OfflineSyncSpaceRole.readWrite,
              secondUserId: OfflineSyncSpaceRole.readWrite,
            },
          );
          await firstClient.offlineSync.syncOnce(firstClientSession);
          await secondClient.offlineSync.syncOnce(secondClientSession);
          sharedSpaceReports.clear();
        });

        group(
          'when each user writes a shared person and both clients synchronize,',
          () {
            setUp(() async {
              await firstClientSession.db.transactionForUser(
                testCrdtUserId,
                (tx) => client.Person.db.insertRow(
                  firstClientSession,
                  client.Person(name: 'first-user-person'),
                  transaction: tx,
                ),
                spaceId: sharedSpaceId,
              );
              await secondClientSession.db.transactionForUser(
                secondUserId,
                (tx) => client.Person.db.insertRow(
                  secondClientSession,
                  client.Person(name: 'second-user-person'),
                  transaction: tx,
                ),
                spaceId: sharedSpaceId,
              );
              await firstClient.offlineSync.syncOnce(firstClientSession);
              await secondClient.offlineSync.syncOnce(secondClientSession);
              // The server reports sent changes once the client's acknowledgement
              // arrives, which can be after the client finishes.
              await _waitFor(
                () => sharedSpaceReports.any((event) => event is OfflineSyncSentMerge),
              );
            });

            test('then each upload is reported for the shared space.', () {
              final received = sharedSpaceReports.whereType<OfflineSyncReceivedMerge>();

              expect(received.map((event) => event.spaceUuid), [
                sharedSpaceId,
                sharedSpaceId,
              ]);
            });

            test('then each upload is reported under its own syncing user.', () {
              final received = sharedSpaceReports.whereType<OfflineSyncReceivedMerge>();

              expect(received.map((event) => event.syncingUserId), [
                testCrdtUserId,
                secondUserId,
              ]);
            });

            test('then each upload is reported under its own replica.', () async {
              final received = sharedSpaceReports.whereType<OfflineSyncReceivedMerge>();

              expect(received.map((event) => event.peerNodeId), [
                await firstClientSession.db.currentNodeId(),
                await secondClientSession.db.currentNodeId(),
              ]);
            });

            test(
              "then sending the first user's person to the second user is reported under the second user.",
              () {
                final sent = sharedSpaceReports.whereType<OfflineSyncSentMerge>();

                expect(
                  sent.map((event) => (event.syncingUserId, event.spaceUuid)),
                  [(secondUserId, sharedSpaceId)],
                );
              },
            );
          },
        );

        group(
          'when the first user writes a personal and a shared person and synchronizes,',
          () {
            setUp(() async {
              await client.Person.db.insertRow(
                firstClientSession,
                client.Person(name: 'first-user-personal-person'),
              );
              await firstClientSession.db.transactionForUser(
                testCrdtUserId,
                (tx) => client.Person.db.insertRow(
                  firstClientSession,
                  client.Person(name: 'first-user-shared-person'),
                  transaction: tx,
                ),
                spaceId: sharedSpaceId,
              );
              await firstClient.offlineSync.syncOnce(firstClientSession);
            });

            test('then one event is reported for each space.', () {
              expect(
                sharedSpaceReports.map((event) => event.spaceUuid),
                unorderedEquals([testCrdtUserId, sharedSpaceId]),
              );
            });
          },
        );
      });
    },
  );

  OfflineSyncOnMergeSuccess? onEvent;
  withServerpod(
    '[Offline sync merge events for a batch of two spaces]',
    rollbackDatabase: RollbackDatabase.disabled,
    beforeServerpodStart: (pod) {
      pod
        ..initializeOfflineSync(syncTables: server.syncTables)
        ..configureOfflineSync(onMergeSuccess: (_, event) => onEvent?.call(event));
    },
    (sessionBuilder, _) {
      late Session rawServerSession;
      setUpAll(() => rawServerSession = sessionBuilder.build());

      group('Given a server session with a batch for two spaces awaiting '
          'acknowledgement and a callback held until released,', () {
        late StreamController<OfflineSyncStreamEvent> input;
        late StreamIterator<OfflineSyncStreamEvent> frames;
        late List<OfflineSyncMergeEvent> events;
        late Completer<void> release;
        late OfflineSyncEndOfBatch boundary;
        late UuidValue first;
        late UuidValue second;
        late Hlc secondSentHlc;

        Future<T> next<T extends OfflineSyncStreamEvent>() async {
          while (await frames.moveNext().timeout(const Duration(seconds: 5))) {
            if (frames.current case final T frame) return frame;
          }
          throw StateError('The session ended before sending a $T.');
        }

        setUp(() async {
          final userId = const Uuid().v7obj();
          final sharedSpaceId = await rawServerSession.offlineSync.spaces.create(
            grants: {userId: OfflineSyncSpaceRole.readWrite},
          );
          final serverSession = OfflineSyncDatabaseSession.wraps(
            rawServerSession,
            syncTables: server.syncTables,
          );
          await serverSession.db.initialize();
          for (final spaceId in [userId, sharedSpaceId]) {
            await serverSession.db.transactionForUser(
              userId,
              (tx) => server.Unique.db.insertRow(
                serverSession,
                server.Unique(name: 'local-$spaceId'),
                transaction: tx,
              ),
              spaceId: spaceId,
            );
          }
          events = [];
          release = Completer<void>();
          onEvent = (event) async {
            events.add(event);
            await release.future;
          };
          addTearDown(() => onEvent = null);
          input = StreamController<OfflineSyncStreamEvent>();
          frames = StreamIterator(
            rawServerSession.offlineSync.sync(
              userId: userId,
              inbound: input.stream,
              mode: OfflineSyncPeerMode.authoritative,
            ),
          );
          addTearDown(() async {
            if (!release.isCompleted) release.complete();
            unawaited(input.close());
            await frames.cancel();
          });
          final hello = await next<OfflineSyncConnect>();
          input
            ..add(
              OfflineSyncConnect(
                localNodeId: const Uuid().v7obj(),
                syncTablesHash: hello.syncTablesHash,
                spaces: [],
              ),
            )
            ..add(OfflineSyncSinceRevision(uuidSpaceId: userId, nodeCheckpoints: []))
            ..add(
              OfflineSyncSinceRevision(uuidSpaceId: sharedSpaceId, nodeCheckpoints: []),
            )
            ..add(OfflineSyncReady());
          final outgoing = (await next<OfflineSyncMergeChunk>()).changes;
          boundary = await next<OfflineSyncEndOfBatch>();
          final spaces = outgoing.map((change) => change.uuidSpaceId).toSet();
          first = spaces.first;
          second = spaces.last;
          secondSentHlc = outgoing
              .where((change) => change.uuidSpaceId == second)
              .map((change) => change.hlc)
              .reduce((a, b) => a.maxBetween(b));
        });

        group('when a newer fact for the second space starts merging before the '
            'acknowledgement and commits while the first event is held,', () {
          late CrdtMergeInsert incoming;

          setUp(() async {
            incoming = _uniqueInsert(
              second,
              'incoming',
              secondSentHlc.datetime.add(const Duration(seconds: 1)),
            );
            // Added together, so the acknowledgement is read while the batch
            // still merges.
            input
              ..add(OfflineSyncMergeChunk(batchId: 1, changes: [incoming]))
              ..add(
                OfflineSyncEndOfBatch(
                  batchId: 1,
                  finalForOnce: false,
                  checkpoints: [
                    OfflineSyncSpaceCheckpoint(uuidSpaceId: second, revision: 1),
                  ],
                ),
              )
              ..add(OfflineSyncCommitted(batchId: boundary.batchId));
            await _waitFor(() => events.isNotEmpty);
            await _waitFor(
              () async =>
                  await server.Unique.db.findById(
                    rawServerSession,
                    incoming.uuidRowId,
                  ) !=
                  null,
            );
            // Lets the merge queue its event after the commit.
            await pumpEventQueue();
            release.complete();
            await _waitFor(() => events.length == 3);
          });

          test('then both sent events come before the received one.', () {
            expect(events.map(_directionAndSpace), [
              ('sent', first),
              ('sent', second),
              ('received', second),
            ]);
          });

          test("then the second space's committed clock grows.", () {
            expect(
              events
                  .where((event) => event.spaceUuid == second)
                  .map((event) => event.syncedHlc),
              [secondSentHlc, incoming.hlc],
            );
          });
        });

        group(
          'when the peer skips the second space, sends an older fact for it and acknowledges the retried batch,',
          () {
            late CrdtMergeInsert older;
            late List<CrdtMergeChange> retried;
            late OfflineSyncEndOfBatch retryBoundary;

            setUp(() async {
              release.complete();
              input.add(
                OfflineSyncCommitted(
                  batchId: boundary.batchId,
                  skippedSpaces: [second],
                ),
              );
              older = _uniqueInsert(
                second,
                'older',
                secondSentHlc.datetime.subtract(const Duration(seconds: 1)),
              );
              input
                ..add(OfflineSyncMergeChunk(batchId: 1, changes: [older]))
                ..add(
                  OfflineSyncEndOfBatch(
                    batchId: 1,
                    finalForOnce: false,
                    checkpoints: [
                      OfflineSyncSpaceCheckpoint(uuidSpaceId: second, revision: 1),
                    ],
                  ),
                );
              retried = (await next<OfflineSyncMergeChunk>()).changes;
              retryBoundary = await next<OfflineSyncEndOfBatch>();
              // The retry can be sent before the older fact commits; acknowledging
              // it only then keeps the order of the two events fixed.
              await _waitFor(
                () => events.any((event) => event is OfflineSyncReceivedMerge),
              );
              input.add(OfflineSyncCommitted(batchId: retryBoundary.batchId));
              await _waitFor(() => events.length == 3);
            });

            test('then the retried batch carries only the second space.', () {
              expect(retried.map((change) => change.uuidSpaceId).toSet(), {second});
              expect(
                retryBoundary.checkpoints.map((checkpoint) => checkpoint.uuidSpaceId),
                [
                  second,
                ],
              );
            });

            test('then the second space is reported as sent only after its retry.', () {
              expect(events.map(_directionAndSpace), [
                ('sent', first),
                ('received', second),
                ('sent', second),
              ]);
            });

            test(
              "then the skipped batch leaves the second space's committed clock alone.",
              () {
                expect(
                  events
                      .where((event) => event.spaceUuid == second)
                      .map((event) => event.syncedHlc),
                  [older.hlc, secondSentHlc],
                );
              },
            );
          },
        );
      });
    },
  );
}

/// The direction and space of [event], for comparing the order of events.
(String, UuidValue) _directionAndSpace(OfflineSyncMergeEvent event) => (
  event is OfflineSyncSentMerge ? 'sent' : 'received',
  event.spaceUuid,
);

/// An insertion of a `Unique` row in [spaceId], authored by another replica.
CrdtMergeInsert _uniqueInsert(UuidValue spaceId, String name, DateTime hlcDatetime) {
  final rowId = const Uuid().v7obj();
  return CrdtMergeInsert(
    uuidSpaceId: spaceId,
    tableName: server.Unique.t.tableName,
    uuidRowId: rowId,
    uuidNodeId: const Uuid().v7obj(),
    hlcDatetime: hlcDatetime,
    hlcCounter: 0,
    data: server.Unique(id: rowId, name: name),
  );
}

Future<void> _waitFor(FutureOr<bool> Function() condition) async {
  final elapsed = Stopwatch()..start();
  while (!await condition()) {
    if (elapsed.elapsed > const Duration(seconds: 10)) {
      throw StateError('The expected condition did not hold within 10 seconds.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

/// Upserts a readWrite `offline_sync_space_members` row for stale client state.
Future<void> _upsertSpaceMembership(
  DatabaseSession session, {
  required UuidValue userUuid,
  required UuidValue spaceUuid,
}) async {
  final space = await OfflineSyncSpaceManager(session).getOrCreate(spaceUuid);
  await OfflineSyncSpaceMember.db.upsertRow(
    session,
    OfflineSyncSpaceMember(
      spaceId: space.id!,
      userUuid: userUuid,
      role: OfflineSyncSpaceRole.readWrite,
    ),
    conflictColumns: (t) => [t.spaceId, t.userUuid],
    updateColumns: (t) => [t.role],
  );
}

/// Keeps the error entries every session logs while it is attached.
class _SessionLogCapture extends SessionLogWriter {
  final errors = <SessionLogEntry>[];

  @override
  Future<void> open(SessionOpen event) async {}

  @override
  Future<void> record(SessionEntry entry) async {
    if (entry is SessionLogEntry && entry.level == shared.LogLevel.error) {
      errors.add(entry);
    }
  }

  @override
  Future<void> close(SessionClose event) async {}
}

class _TestClientAuthKeyProvider implements ClientAuthKeyProvider {
  _TestClientAuthKeyProvider(this.userKey);

  final String userKey;

  @override
  Future<String?> get authHeaderValue async => 'Bearer $userKey';
}
