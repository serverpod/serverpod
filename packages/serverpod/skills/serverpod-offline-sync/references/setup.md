# Setting up offline sync

Reference for the [Serverpod Offline Sync](../SKILL.md) skill: adding the module, opening the local database, running sync, and refreshing the UI.

## Add the module

Add the `serverpod_offline_sync` module as in [serverpod-modules](../../serverpod-modules/SKILL.md): `serverpod_offline_sync_server` in the server package and `serverpod_offline_sync_client` in the client package. Its versions are its own, so pick one that supports the project's Serverpod version. The `offline_sync` nickname names `client.offlineSync`. Then enable the experimental option:

```yaml
modules:
  serverpod_offline_sync:
    nickname: offline_sync

experimental_features:
  databaseSync: true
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

On the client, open the database with `createSyncSession` instead of `createSession` (see [serverpod-database](../../serverpod-database/SKILL.md#client-side-database)), after sign-in:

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
- Both take `onMergeSuccess: (spaceUuid, syncedHlc, affectedTables) { ... }`, called after each space's merge. `affectedTables` names the domain tables whose rows or visibility may have changed.
- Grants, role changes and revokes apply on the next sync cycle, without restarting sync.

Retrying does not fix these failures:

- `OfflineSyncTablesHashMismatchException`: the app and the server have different sync tables. The app must be updated (see [schema-changes.md](schema-changes.md)).
- `OfflineSyncIntegrityViolationException`: the server rejected a change and recorded it in `offline_sync_integrity_violations`. An ownership collision (an id already used in another space) stops this device's sync until the row is fixed.

## Refresh the UI

`Note.db.watch(session, where: ..., orderByList: ...)` returns a stream of query results with the same filtering as `find`. It emits again after local writes, merges and visibility changes, and when the user gains or loses a space. It is supported on SQLite only, so use it on the client.
