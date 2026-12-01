---
name: serverpod-offline-sync
description: Offline-first models with database `sync` (serverpod_offline_sync module) — setup, modeling data so merges keep what users meant, and reading and writing synced rows. Use when designing, changing, reading or writing synced models, or when synced data looks wrong after a sync.
---

# Serverpod Offline Sync

Models with `database: sync` get a table on the server (PostgreSQL) and on every client (SQLite). The app reads and writes its local database with the normal ORM; the `serverpod_offline_sync` module replicates the changes. Replicas never coordinate: each accepts writes offline and merges later, so the schema decides whether a merge keeps what users meant.

What a merge does (details in [references/merge-semantics.md](references/merge-semantics.md)):

- **Each column merges on its own, last writer wins.** Concurrent writes to different columns of a row both survive. On the same column, the latest timestamp wins and the other write is lost. A value is never merged internally: a `String`, `List`, `Map` or nested object is replaced whole.
- **Deletes are tombstones.** Rows stay in the table and are hidden. Insert, delete and re-insert advance a generation that only grows.
- **Merges repair constraints instead of rejecting them.** Local writes are checked like in any database. After a merge, foreign keys and unique indexes are made to hold again: a delete may be undone, a child hidden, a reference read as null, a duplicate unique value renamed.

The modeling rule that follows: **make concurrent edits land on different rows or different columns, and make "the same thing created twice" land on the same row.**

## Setup

Add the `serverpod_offline_sync` module as in [serverpod-modules](../serverpod-modules/SKILL.md): `serverpod_offline_sync_server` in the server package and `serverpod_offline_sync_client` in the client package. Its versions are its own, so pick one that supports the project's Serverpod version. The `offline_sync` nickname names `client.offlineSync`. Then enable the experimental option:

```yaml
modules:
  serverpod_offline_sync:
    nickname: offline_sync

experimental_features:
  databaseSync: true
```

Declare synced models with `database: sync`, then generate and create a migration as usual (see [serverpod-migrations](../serverpod-migrations/SKILL.md)). Sync tables appear in both the server and client migrations.

```yaml
class: Note
table: note
database: sync
fields:
  title: String
```

Generation adds a `UuidValue` id (`defaultPersist=random_v7`) and a `spaceId` ownership field when they are not declared, and wires the engine into the generated server. On the client, open the database with `createSyncSession` instead of `createSession` (see [serverpod-database](../serverpod-database/SKILL.md#client-side-database)), after sign-in, and drive replication:

```dart
final session = await client.createSyncSession(
  databasePath,
  isDebugMode: kDebugMode,
  // Selects the user's personal space for writes. The client must be signed in to sync.
  persistentUserId: client.auth.authInfo!.authUserId,
);

await client.offlineSync.syncOnce(session); // e.g. pull-to-refresh
final subscription = client.offlineSync.syncContinuously(session); // near real time

// On dispose: cancel sync before closing the database.
await subscription.cancel();
await session.close();
```

Everything else is ordinary generated CRUD against that `session`: `Note.db.insertRow(session, note)`, `Note.db.find(session)`.

## Rules `serverpod generate` enforces

| Rule | Why |
| --- | --- |
| The id is a `UuidValue` | Rows are created on many devices and must never collide. |
| `spaceId: int?` relates to `offline_sync_spaces` with `onDelete=Cascade`. Never set or rename it | It is the owning space, managed by the engine and local to each database. |
| Relations connect sync tables only; no relation between a sync and a non-sync table | Non-synced rows have no merge history. |
| Non-nullable foreign keys are `deferred` | Merges apply rows out of order; the check must wait for commit. |
| `onDelete=Restrict` is supported and emitted as `NO ACTION` | `RESTRICT` fires immediately, even on a deferred constraint; `NO ACTION` gives the same guarantee at commit. |
| Unique indexes include `spaceId` and at least one `String`, nullable, or relation-free `UuidValue` column — write `unique(per=spaceId)` | Uniqueness is per space, and the engine needs a column it can rename on conflict. |
| The only unique index without `spaceId` is one made solely of nullable relations, so one-to-one relations must be optional | A required foreign key has no value to fall back to on conflict. |
| No persisted `scope=serverOnly` fields | Both ends share one schema, and every member's device holds every column. |

At startup the engine also rejects unique indexes over JSON-typed columns (`List`, `Map`, nested model classes) and composite foreign keys.

## Decide what syncs

- **Sync data that users author and own:** notes, tasks, lists, documents, preferences, team workspaces.
- **Keep data that needs one authority in normal tables behind endpoints:** handles unique across all users, balances, stock reservations, anything one user must not overwrite for another, secrets. Merges cannot enforce these, so those features need connectivity.
- **A space is the unit of sharing and of write access.** Every member syncs every row of a space, with `readOnly` or `readWrite` access to all of them. There are no per-row or per-column permissions; put data with different audiences in different spaces.
- **Rows never change space.** `spaceId` is immutable, and an id is unique across all spaces. Moving an item means inserting a copy with a new id in the target space and deleting the original.
- **Shared spaces are created on the server**, so a client cannot create one offline. When sharing is central (projects, family lists), create the space together with the shareable entity through an endpoint. Otherwise data starts in the personal space and is copied into a shared space when shared.
- **Reference data** (categories, countries) cannot be a non-sync table that synced rows relate to. Use an enum, or keep the rows as sync data in each space.

## Modeling patterns

### Collections are child rows, not `List`/`Map` fields

A `List`, `Map`, `Set` or nested model field is one column. Two devices adding an item offline each write the whole collection, and one addition is lost.

```yaml
# Don't
class: Recipe
table: recipe
database: sync
fields:
  title: String
  ingredients: List<String>
```

```yaml
# Do
class: Ingredient
table: ingredient
database: sync
fields:
  recipeId: UuidValue, relation(parent=recipe, onDelete=Cascade, deferred)
  name: String
  quantity: String?
  position: double
```

Now concurrent additions are separate rows, and editing one ingredient's quantity never touches another. Keep collection-typed fields only for values that are always replaced as a whole (see [Values that change together](#values-that-change-together)).

### Ordering uses `double` positions

An integer index must be renumbered on every move. That writes every sibling, and concurrent moves interleave into duplicates and gaps. Store a fractional position and write only the moved row:

```dart
/// A position between two neighbours; null means the edge of the list.
double positionBetween(double? previous, double? next) => switch ((previous, next)) {
  (null, null) => 0,
  (final p?, null) => p + 1,
  (null, final n?) => n - 1,
  (final p?, final n?) => (p + n) / 2,
};

await Task.db.updateRow(
  session,
  task.copyWith(position: positionBetween(previous?.position, next?.position)),
  columns: (t) => [t.position],
);

final tasks = await Task.db.find(
  session,
  where: (t) => t.projectId.equals(projectId),
  orderByList: (t) => [t.position, t.id], // id breaks ties
);
```

- Concurrent inserts at the same spot can get equal positions, so always sort by `id` after `position`.
- Halving the same gap runs out of `double` precision after about 50 inserts. When the gap gets tiny, renumber that list once; it is a multi-row write, so keep it rare.
- Never put a position in a unique index.

### Data-derived identity uses UUIDv5 ids

When two devices can independently create what should be one row — a tag by name, a join row, a per-day entry, a per-user settings row — derive the id from the data. Both creations then become one row instead of a duplicate or a unique conflict.

```dart
// package:uuid is re-exported by Serverpod.
UuidValue tagId(UuidValue spaceUuid, String name) =>
    const Uuid().v5obj(spaceUuid.uuid, 'tag:${name.trim().toLowerCase()}');

UuidValue taskTagId(UuidValue taskId, UuidValue tagId) =>
    const Uuid().v5obj(taskId.uuid, 'tag:${tagId.uuid}');
```

- **Namespace with something owned by the same space**: the space UUID, or the id of a row in that space. Ids are unique across all spaces. If two spaces derive the same id, the second one to sync fails with an ownership-collision integrity violation, and that client stops syncing until it is fixed.
- **"Ensure it exists"** with `Tag.db.insert(session, [tag], ignoreConflicts: true)`: a visible row is left untouched. To also overwrite chosen columns, use `upsertRow(session, tag, conflictColumns: (t) => [t.id], updateColumns: (t) => [t.color])`. Both revive the row if it was deleted locally.
- **Join rows** whose two foreign keys are required cannot have a valid unique index. A UUIDv5 id built from both parents is how to deduplicate them.
- **Deletion wins over unaware creation.** A device that never received the row creates it at the first generation, which loses to a delete made elsewhere. A device that has the tombstone revives the row by inserting it again.

### Uniqueness flags conflicts; it never merges rows

Use a unique index only when a duplicate is a conflict a person should resolve, such as two lists named "Groceries" in one space. When duplicates should simply merge, use a UUIDv5 id instead.

```yaml
fields:
  name: String, unique(per=spaceId)
```

When merged rows claim the same value, all of them stay visible. The oldest claim keeps the value, and each later claim reads a deterministic replacement:

- nullable column of any type: `null`
- `String`: `Groceries__conflict__<rowId>`
- `UuidValue` without a relation: a generated version-8 UUID

Prefer non-nullable `String` unique columns: a renamed value can be shown to the user, while a released `null` (also for `String?`) cannot be told apart from "no value". Detect `RegExp(r'__conflict__[0-9a-fA-F-]{36}$')`, ask the user for another value, and write only that column. Until then, leave the column out of writes. Writing a value ending in `__conflict__<uuid>`, `__hidden__<uuid>` or `__park__<uuid>` explicitly throws `OfflineSyncReservedValueException`, and so does a version-8 UUID in a non-nullable unique UUID column. A full-row save that echoes the row's own displayed value is tolerated and keeps the original claim.

### References across spaces, and to users, are bare UUIDs

Foreign keys only connect rows in the same space: a local write that references another space's row fails, and a merged one is repaired as a missing parent. For links between spaces, and to auth users (which are not synced), store the id without `relation`:

```yaml
class: Favorite # in the user's personal space
table: favorite
database: sync
fields:
  itemId: UuidValue # an Item in a shared space; no relation
  addedBy: UuidValue # auth user id; no relation
```

Resolve such ids with a second query (`Item.db.find(session, where: (t) => t.id.inSet(ids))`) and tolerate dangling ones: the target can be deleted, or its space revoked. Nothing cascades across spaces. To show other members' names offline, keep a synced member-profile table inside the shared space.

### Exclusive choices are one pointer on the owner

An `isDefault: bool` on each address lets two devices each mark a different address, and both stay `true`. A single nullable reference on the owner row is one column, so last writer wins and there is at most one default:

```yaml
# On the owner (e.g. Customer)
defaultAddressId: UuidValue?, relation(parent=address, onDelete=SetNull)
```

The same applies to "current", "selected", "primary" and "assignee".

### Counters and totals

A `likes: int` updated by read-modify-write loses concurrent increments. Store one row per contributor with a UUIDv5 id (`v5obj(postId.uuid, userId.uuid)`) and count the rows, or one row per event. Compute totals that children can change, such as an order total or item count, when reading instead of storing them.

### Values that change together

Columns merge independently, so a pair edited on two devices can mix: the amount from one device, the currency from the other. Store values that are only meaningful together as one field of a serializable class (for example `price: Money`). Split data that is edited independently into separate columns or rows. A long text field is one value: two concurrent edits of a note body keep only one version. When collaborative editing of long text matters, store blocks as child rows with a `position`.

### Choosing `onDelete`

| Relationship | `onDelete` | Parent deleted on one device while a child is added or edited on another |
| --- | --- | --- |
| Child owned by its parent (task in project) | `Cascade` | The delete wins and the new child is hidden too. It returns if the parent is restored. |
| Child must keep its parent alive | `Restrict`, `NoAction`, or none (Serverpod's default is `NoAction`) | The delete is undone: the parent reappears with the child, which must go before the parent can be deleted again. |
| Optional association (assignee, category) | `SetNull`, nullable FK | The child stays and its reference reads `null`. It points back if the parent is restored. |
| Fallback parent | `SetDefault` | Uses the column default only while that row exists in the same space. Rarely the right choice. |

Local deletes behave like a normal database, and their effects sync as user actions: `Restrict`/`NoAction` reject the delete while visible children exist, `Cascade` deletes visible children, and `SetNull` writes `null` into them.

### Leave tombstones and tenancy to the engine

Do not add `isDeleted` or `deletedAt` columns for deletion: `deleteRow` already tombstones and hides the row (see [Deletes, trash and restore](#deletes-trash-and-restore)). Do not add your own tenant column either; the owning space is `spaceId`.

## Writing data

### Update only the columns that changed

Every column written by an update gets a new timestamp, even when its value did not change. A full-row `updateRow` therefore claims every column, and can overwrite another device's concurrent edit of a column this user never touched. It also stores a metadata row per column. Always narrow the write:

```dart
await Task.db.updateRow(session, task.copyWith(title: title), columns: (t) => [t.title]);

await Task.db.updateById(session, taskId, columnValues: (t) => [t.title(title)]);

await Task.db.upsertRow(
  session,
  task,
  conflictColumns: (t) => [t.id],
  updateColumns: (t) => [t.title],
);
```

The same applies to batch `update` and to `updateWhere`, which writes every listed column on every matched row. In forms, track which fields were edited and pass only those. Upserting a deleted row restores the whole row, whatever `updateColumns` says.

### Deletes, trash and restore

`deleteRow`, `delete` and `deleteWhere` keep the row and record a tombstone. Normal queries hide it, including inside `include` lists. To read deleted and otherwise hidden rows, add `t.includeHiddenRows` (exported by both offline sync packages) to the `where` clause:

```dart
final everything = await Task.db.find(
  session,
  where: (t) => t.projectId.equals(projectId) & t.includeHiddenRows,
);
final visible = await Task.db.find(session, where: (t) => t.projectId.equals(projectId));
// Hidden rows = everything minus visible, compared by id.
```

Restore a row by inserting it again with the same id, for example `Task.db.insertRow(session, deletedTask)`. It becomes visible on every device. Keep the unique columns of the row as read: hidden rows show released values (`…__hidden__<rowId>`), and an unchanged value restores the original claim. Restoring a parent does not restore the children a local cascade deleted with it; insert those again too.

### Spaces: where a write lands

- With `persistentUserId`, plain ORM calls write to the user's personal space, and reads return rows from every space the user belongs to.
- Writes to a shared space must run in that space. Otherwise inserts land in the personal space, and updates or deletes of shared rows find no rows:

  ```dart
  await session.db.transactionForUser(
    userId,
    (tx) => Task.db.updateRow(session, task, columns: (t) => [t.done], transaction: tx),
    spaceId: projectSpaceUuid,
  );
  ```

- Reads return `spaceId` as `null`, and it is a local integer anyway. Keep each shared space's UUID in the data, for example a `spaceUuid: UuidValue` field on the root row (`Project`), and find a child's space through its root.
- `readOnly` members get `OfflineSyncSpaceRoleException` before any local write; the server rejects their writes anyway. The client keeps a read-only copy of its memberships in `OfflineSyncSpaceMember` for UI checks.
- To write to several spaces in one local commit, use `session.db.transactionForSpaces(userId, {spaceA, spaceB}, (spaces) async { await spaces.runForSpace(spaceA, (tx) async { ... }); })`. Await each `runForSpace`. The spaces still replicate independently.

### Server code

Most reads and writes of synced data happen on the client. Server endpoints handle space management, server-generated data and online-only features.

- **Wrap every server read and write of sync tables** in `session.db.transactionForUser(userId, (tx) async { ... }, spaceId: ...)` with `userId = session.authenticated!.authUserId`, and pass `transaction: tx` to each call. Without it, writes throw, and reads are admin reads across **all** users' spaces.
- **Manage sharing** with `session.offlineSync.spaces`: `create(grants: {userId: OfflineSyncSpaceRole.readWrite})`, `createFor(userId)`, `grant(space:, user:, role:)`, `revoke(space:, user:)`, `members(space)`. The service does no authorization, so check the caller in your endpoint first. Clients pick up changes on their next sync cycle.
- **Never write sync tables with raw SQL.** The engine does not see the change: rows with a `null` `spaceId` are never synced, and edits are not replicated. Raw reads also return hidden rows and released values.

## Changing a synced schema

Peers refuse to sync unless their synced tables are identical. The handshake compares a hash of every sync table definition and fails with `OfflineSyncTablesHashMismatchException`. Any change to a sync table — adding or removing a column or table, a type, nullability, an index or a relation — means every client must update the app before it can sync again. Local changes wait until then. Design sync tables up front, batch schema changes, and gate sync on a minimum app version. Renames and type changes of columns with sync history need migration steps; see [references/metadata.md](references/metadata.md#schema-evolution).

## Checklist

- [ ] Collections are child tables; no `List`/`Map`/nested-model field is edited concurrently.
- [ ] Ordered lists use `position: double` and sort by `[position, id]`.
- [ ] Rows that two devices may create independently use UUIDv5 ids namespaced by the space or a parent row.
- [ ] Unique indexes are `unique(per=spaceId)` on non-nullable `String` columns, and the UI handles `__conflict__` values.
- [ ] Cross-space and user references are bare `UuidValue` fields, resolved and null-checked in code.
- [ ] Exclusive choices are one pointer on the owner; counters are rows.
- [ ] Every required foreign key is `deferred`, and every `onDelete` is chosen for its concurrent behavior.
- [ ] Every update passes `columns:`, `columnValues:` or `updateColumns:` with only the changed columns.
- [ ] Shared-space writes run in `transactionForUser(..., spaceId:)`; server code always runs in `transactionForUser`.
- [ ] No raw SQL writes, `isDeleted` columns or `serverOnly` fields on sync tables.
