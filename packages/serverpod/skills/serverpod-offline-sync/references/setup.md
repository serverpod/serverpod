# Setting up offline sync

Reference for the [Serverpod Offline Sync](../SKILL.md) skill.

## Add the module

Add the `serverpod_offline_sync` module as in [serverpod-modules](../../serverpod-modules/SKILL.md): `serverpod_offline_sync_server` in the server package and `serverpod_offline_sync_client` in the client package. The client package adds `client.offlineSync` whatever the nickname, for example:

```yaml
modules:
  serverpod_offline_sync:
    nickname: offline_sync
```

Declare synced models with `database: sync`, then generate and create a migration as usual (see [serverpod-migrations](../../serverpod-migrations/SKILL.md)). Sync tables appear in both the server and client migrations.

```yaml
class: Note
table: note
database: sync
fields:
  title: String
```

Generation adds a `UuidValue` id (`defaultPersist=random_v7`) and a `spaceId` ownership field when they are not declared, and wires the engine into the generated server. The server needs no other code.

## Open the local database

On the client, open the database with `createSyncSession` instead of `createSession` (see [serverpod-database](../../serverpod-database/SKILL.md#client-side-database)), after sign-in. It returns an `OfflineSyncDatabaseSession`, which is a `DatabaseSession` but not a `ClientDatabaseSession`, so use `OfflineSyncDatabaseSession` for fields and parameters:

```dart
final session = await client.createSyncSession(
  databasePath,
  isDebugMode: kDebugMode,
  // Selects the user's personal space for writes.
  persistentUserId: client.auth.authInfo!.authUserId,
);
```

Everything else is ordinary generated CRUD against that `session`: `Note.db.insertRow(session, note)`, `Note.db.find(session)`.

## Run sync

The client must be signed in, or sync fails as unauthorized.

```dart
// Push local changes and merge remote ones once, e.g. on pull-to-refresh.
await client.offlineSync.syncOnce(session);

// Stream changes both ways until cancelled.
final subscription = client.offlineSync.syncContinuously(session);

// On dispose: cancel sync before closing the database.
await subscription.cancel();
await session.close();
```

- `syncOnce` throws when the exchange fails.
- `syncContinuously` does not reconnect. `subscription.done` completes when the server closes the stream and completes with the error when sync fails. Handle that error, and start a new subscription after a delay, when connectivity returns or when the app resumes.
- Both take `onMergeSuccess: (event) { ... }`, called for each space a committed batch changed. An `OfflineSyncReceivedMerge` reports changes received from the server, and its `affectedTables` names the domain tables whose rows or visibility may have changed. An `OfflineSyncSentMerge` reports local changes the server acknowledged.
- On the server, `pod.configureOfflineSync(onMergeSuccess: (session, event) async { ... })`, called before `pod.start()`, receives the events of every sync session on the pod. There, an `OfflineSyncReceivedMerge` reports a client's upload, for example to notify the other members of `event.spaceUuid`. The sync waits for the callback, so queue long work.
- Merge events are notifications, not durable delivery: an interrupted session can skip one, and a retried batch can report one again.
- Grants, role changes and revokes apply on the next sync cycle, without restarting sync.

Retrying does not fix these failures:

- `OfflineSyncTablesHashMismatchException`: the app and the server have different sync tables. The app must be updated (see [schema-changes.md](schema-changes.md)).
- An integrity violation, such as an ownership collision (an id already used in another space), stops this device's sync until the row is fixed. The side that finds it records it in its `offline_sync_integrity_violations` table. When the device finds it, sync throws `OfflineSyncIntegrityViolationException`. When the server finds it in an upload, it closes the stream, and the app gets the same `ConnectionClosedException` as for a dropped connection.

## Refresh the UI

`Note.db.watch(session, where: ..., orderByList: ...)` returns a stream of query results with the same filtering as `find`. It emits again after local writes, merges and visibility changes, and when the user gains or loses a space. It is supported on SQLite only, so use it on the client.
