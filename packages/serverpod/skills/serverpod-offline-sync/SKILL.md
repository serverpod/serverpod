---
name: serverpod-offline-sync
description: Offline-first models with database `sync` (serverpod_offline_sync module) — setup, modeling, reading and writing, deleted rows, and sharing through spaces. Use when working with synced models or shared spaces, or when synced data looks wrong after a sync.
---

# Serverpod Offline Sync

Models with `database: sync` get a table on the server (PostgreSQL) and on every client (SQLite). The app reads and writes its local database with the normal ORM; the `serverpod_offline_sync` module replicates the changes. Replicas never coordinate: each accepts writes offline and merges later, so the schema decides whether a merge keeps what users meant.

- **Each column merges on its own, last writer wins.** Concurrent writes to different columns of a row both survive. On the same column, the latest timestamp wins and the other write is lost. A value is never merged internally: a `String`, `List`, `Map` or nested object is replaced whole.
- **Deletes are tombstones.** Rows stay in the table and are hidden. Insert, delete and re-insert advance a generation that only grows.
- **Merges repair constraints instead of rejecting them.** Local writes are checked like in any database. After a merge, foreign keys and unique indexes are made to hold again: a delete may be undone, a child hidden, a reference read as null, a duplicate unique value renamed.
- **Spaces own rows.** Each row belongs to one space, the user's personal space or a shared one, and every member of a space syncs all of its rows.

The modeling rule that follows: **make concurrent edits land on different rows or different columns, and make "the same thing created twice" land on the same row.**

## References

Read the reference for the task at hand:

| Task | Reference |
| --- | --- |
| Add the module, open the local database, run sync, refresh the UI | [setup.md](references/setup.md) |
| Design or change synced models | [modeling.md](references/modeling.md) |
| Show deleted rows, build a trash, restore rows | [hidden-rows.md](references/hidden-rows.md) |
| Write to shared spaces, create spaces, manage members, write server code for synced data | [spaces.md](references/spaces.md) |
| Change a synced schema after release | [schema-changes.md](references/schema-changes.md) |
| Predict a merge, or explain synced data that looks wrong | [merge-semantics.md](references/merge-semantics.md), then [metadata.md](references/metadata.md) |

## Rules for every read and write

### Update only the columns that changed

Every column written by an update gets a new timestamp, even when its value did not change. A full-row `updateRow` therefore claims every column, and can overwrite another device's concurrent edit of a column this user never touched. Always narrow the write:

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

The same applies to batch `update` and to `updateWhere`, which writes every listed column on every matched row. In forms, track which fields were edited and pass only those.

### Everything else

- **Deleted rows stay hidden.** `deleteRow`, `delete` and `deleteWhere` record a tombstone, and queries, includes and watches leave the row out. Never add `isDeleted` columns. To read or restore deleted rows, see [hidden-rows.md](references/hidden-rows.md).
- **Writes to a shared space run in that space**, inside `session.db.transactionForUser(userId, fn, spaceId: spaceUuid)`. Otherwise inserts land in the personal space, and updates or deletes of shared rows find no rows. See [spaces.md](references/spaces.md).
- **Server code runs inside `transactionForUser`.** Outside it, writes throw and reads return every user's rows.
- **Unique values can read as a replacement** after a merge, such as `Groceries__conflict__<rowId>`. Show it so the user can pick another value (see [modeling.md](references/modeling.md#uniqueness-flags-conflicts-it-never-merges-rows)).
- **`spaceId` reads as `null`.** Never set it. Keep a shared space's UUID in the data when the app needs it.
- **Never write sync tables with raw SQL**, and never write the engine's metadata tables.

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
- [ ] Endpoints that manage spaces authorize the caller first.
- [ ] No raw SQL writes, `isDeleted` columns or `serverOnly` fields on sync tables.
