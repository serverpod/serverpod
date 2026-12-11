---
name: serverpod-offline-sync
description: Offline-first models with database `sync` (`serverpod_offline_sync` module) — setup, modeling data, reading and writing synced rows. Use when designing, changing or writing synced models.
---

# Serverpod Offline Sync

Models with `database: sync` get a table on the server (PostgreSQL) and on every client (SQLite). The app reads and writes its local database with the normal ORM; the `serverpod_offline_sync` module replicates the changes. Replicas never coordinate: each accepts writes offline and merges later, so the schema decides whether a merge keeps what users meant.

- **Each column merges on its own, last writer wins.** Concurrent writes to different columns of a row both survive. On the same column, the latest timestamp wins and the other write is lost. A value is never merged internally: a `String`, `List`, `Map` or nested object is replaced whole.
- **Deletes are tombstones.** Rows stay in the table, hidden from queries, includes and watches. Insert, delete and re-insert advance a generation that only grows.
- **Merges repair constraints instead of rejecting them.** Local writes are checked like in any database. After a merge, foreign keys and unique indexes are made to hold again. When a parent is deleted on one device and its child written on another, the relation's `onDelete` decides the repair: `Restrict` or `NoAction` undoes the delete, `Cascade` hides the child, `SetNull` reads the reference as null (see [modeling.md](references/modeling.md#choosing-ondelete)). A duplicate unique value is renamed.
- **Spaces own rows.** Each row belongs to one space, the user's personal space or a shared one, and every member of a space syncs all of its rows. Relations never cross spaces: a foreign key points to a row in the same space.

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

- **Writes to a shared space run in that space**, inside `session.db.transactionForUser(userId, fn, spaceId: spaceUuid)`. Otherwise inserts land in the personal space, and updates or deletes of shared rows find no rows. See [spaces.md](references/spaces.md).
- **Server code runs inside `transactionForUser`.** Outside it, writes throw and reads return every user's rows.
- **Never write sync tables with raw SQL**, and never write the engine's metadata tables, except in the migration steps in [schema-changes.md](references/schema-changes.md).
