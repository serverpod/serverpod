---
name: serverpod-offline-sync-metadata
description: How serverpod_offline_sync records and merges sync-table data (models with database `sync`) — CRDT metadata tables, hybrid logical clocks, per-column last-writer-wins, causal-length tombstones, and the foreign-key and unique-index projection that runs after every write and merge. Use to predict a merge outcome, explain surprising synced data (rows that reappear or vanish, `__conflict__`/`__hidden__` suffixes, a reference that reads null), handle schema changes of sync tables, or when a modeling decision depends on merge semantics. For modeling patterns and CRUD guidance, use serverpod-offline-sync.
---

# Offline Sync Metadata and Merge Semantics

The sync engine replicates **facts** and derives the **visible database** from them on every replica. Knowing which is which explains every merge outcome.

- **Facts** are authored by users: a row insertion, a column write, a delete or restore. Each one is stamped with a hybrid logical clock (HLC) and the node that wrote it. Only facts are synced, always with the values the user wrote.
- **Projection** is computed from facts and the schema: which rows are visible, which foreign keys are repaired, which unique values are renamed. Every replica computes the same projection from the same facts, whatever their order, batching or repetition. Projection never creates facts and never advances a clock.

The value read from a domain row can therefore differ from the value written. The written value is kept, and the row returns to it when the cause goes away.

## Identity and ownership

- A row is identified by `(table, id)`, unique across **all** spaces.
- Each row is owned by exactly one space. The `spaceId` column holds this database's local integer for the space (`offline_sync_spaces.id`), which differs between databases. It is stamped on insert, immutable afterwards, never synced as data, and returned as `null` unless the caller passed it.
- When an id arrives from a space other than its owner's, it is an ownership collision. The merge fails, the violation is stored in `offline_sync_integrity_violations`, and the sender does not advance until the conflict is resolved.
- Foreign keys resolve only within a space. A reference to another space's row behaves like a reference to a missing row.

## Clocks

An HLC is `(datetime, counter, node)`, ordered in that order, so the node id breaks ties. Each database has one clock node per local user (`crdt_nodes`). Before writing, a clock observes the latest HLC already committed to the space, so a new write sorts after everything the writer has seen. Writes made on disconnected devices are ordered by their device-time HLCs: "last writer" means the latest timestamp, not the last device to sync.

## Metadata tables

| Table (model) | One row per | Holds |
| --- | --- | --- |
| `offline_sync_spaces` (`OfflineSyncSpace`) | space known locally | `uuidSpaceId`, last HLC, local revision |
| `offline_sync_space_members` (`OfflineSyncSpaceMember`) | user in a shared space | `role` (`readOnly`/`readWrite`). The server copy is authoritative; the client copy is read-only. Personal spaces (UUID = user id) have no row. |
| `crdt_nodes` (`CrdtNode`) | clock | node UUID; local clocks also hold `localUserUuid` and `lastHlc` |
| `offline_sync_space_nodes` | author in a space | highest HLC seen from that author |
| `crdt_schema_tables`, `crdt_schema_columns` | synced table, column | name, column type, Dart type, nullability |
| `crdt_data_rows` (`CrdtDataRow`) | domain row | insertion HLC and node, space, table, `uuidRowId`, materialized `visibility` |
| `crdt_data_fields` (`CrdtDataField`) | column written after insert | HLC and node of the column's latest write. Without a row, the column inherits the insertion HLC. |
| `crdt_data_tombstone` (`CrdtDataDeleted`) | row after its first delete or restore | `clFlag` (causal length: odd = present, even = deleted), `reason` |
| `crdt_data_attempted_value` (`CrdtDataAttemptedValue`) | column whose visible value differs from the authored one | authored `value`, diagnostic `projectionReason` |
| `offline_sync_peers`, `offline_sync_peer_checkpoints` | peer, space × peer | delivery receipts |
| `offline_sync_integrity_violations` | rejected change | ownership collisions, unauthorized writes, missing rows |

Metadata never copies row data, except attempted values while a projection is active. An insert costs one `crdt_data_rows` row. The first write of a column after insert adds one `crdt_data_fields` row, which later writes reuse. The first delete adds one tombstone row, which later deletes and restores update.

## Merge rules

### Insert

An insert records the row's insertion HLC. Its columns inherit that HLC, with no field rows. When an insert arrives for an id that already exists in the same space (both devices created it, as with a UUIDv5 id), each column keeps the newer of the remote insertion HLC and its local HLC. The newer creation therefore wins every column that was not edited after it, and an older remote insert changes nothing.

### Column writes: last writer wins per column

Every column an update lists gets a fresh HLC from the local clock, **whether or not its value changed**. A merge keeps, for each `(row, column)`, the value with the greatest HLC. Values are opaque: a `String`, `List`, `Map` or serialized object is replaced whole. `id` and `spaceId` are never fields.

### Existence: causal length

`clFlag` is a generation counter. An insert is generation 1, a local delete moves to the next even number, and a local insert of a deleted row (restore) moves to the next odd number. A merge keeps the **higher generation**; HLCs do not matter for existence.

- Delete and a concurrent edit: the edit is merged into the hidden row, which stays deleted. It shows if the row is restored.
- Two concurrent deletes reach the same generation: deleted.
- The side that went through more insert/delete transitions wins. A restore beats the delete it saw (3 > 2), and a delete made after more transitions elsewhere beats that restore (4 > 3).
- A fresh insert from a device that never had the row is generation 1, so it cannot revive a deleted row, even with a newer HLC.
- A restore re-authors the whole row at a new insertion HLC, so its unique claims get a new age. This holds even through an upsert with `updateColumns`.

### Visibility

`crdt_data_rows.visibility` (serialized by index) materializes the outcome:

| Index | Value | Visible | Meaning |
| --- | --- | --- | --- |
| 0 | `userInsert` | yes | inserted |
| 1 | `userReinsert` | yes | restored by a user |
| 2 | `foreignKeyRestrictRestore` | yes | deleted, but kept alive by a `NoAction`/`Restrict` child |
| 3 | `userDelete` | no | deleted by a user |
| 4 | `userCascadeDelete` | no | deleted by a local cascade |
| 5 | `foreignKeyCascade` | no | hidden by a cascade from a merged parent delete |

Queries filter hidden rows, including inside `include` lists. Adding `t.includeHiddenRows` to a `where` clause disables the filter.

## Projection

After every local write and every merge, the engine recomputes the affected rows in this order:

1. Apply the facts.
2. Compute foreign-key projection to a fixed point over visible and hidden rows. This yields each row's effective visibility and a safe value for each foreign key.
3. Release hidden rows from unique indexes with the same release values as conflict losers, but with a `__hidden__` marker for text (`<value>__hidden__<rowId>`). Deleted rows never block a value.
4. Resolve unique conflicts among visible rows of a space. The **oldest claim** keeps the value, where a claim's age is the HLC of the unique column's write, or the insertion HLC. Every other claimant gets a release value.
5. Write the final domain values atomically. Where a value differs from the authored one, store the authored value in `crdt_data_attempted_value`, and delete it when they match again.

### Foreign keys

When a parent deletion meets a child added or edited on another device:

| `onDelete` | Outcome |
| --- | --- |
| `Cascade` | The child is hidden (`foreignKeyCascade`). If anything in the cascade closure blocks, the whole delete is withdrawn instead. |
| `NoAction` (and `Restrict`) | The delete loses while a visible child references the parent. The parent becomes visible (`foreignKeyRestrictRestore`). |
| `SetNull` | The child stays visible and its FK reads `null`. The authored id is kept (`foreignKeySetNull`), and it is restored with the parent. |
| `SetDefault` | The FK reads the column default if that row is visible in the same space. Otherwise the delete is blocked, as with `NoAction`. |

Mixed chains apply atomically. If deleting A cascades to B, and B has a visible `NoAction` child C, the delete of A is withdrawn, and A, B and C all stay visible. A required FK whose parent is missing and cannot be repaired hides its row while keeping the authored value (`foreignKeyMissingParent`). Hidden children never block a parent deletion.

Local deletes follow SQL semantics and are recorded as facts. `NoAction`/`Restrict` reject the delete while visible children exist. `Cascade` tombstones the visible descendants (`userCascadeDelete`). `SetNull`/`SetDefault` write the child FK columns as ordinary column updates with new HLCs. Only repairs that a merge forces are projections.

### Unique indexes

| Released column | Loser's visible value |
| --- | --- |
| nullable, any type (checked first) | `null` |
| `String` | `<value>__conflict__<rowId>` |
| `UuidValue` without a relation | deterministic version-8 UUID |

Unique conflicts change values, never rows: every claimant stays visible, nothing is merged or hidden, and children stay attached. In a composite index only releasable columns change; `spaceId` and other discriminators are kept. When the winner is deleted or changes its value, the oldest remaining claimant gets the value back, because its claim was kept. Writing a new value to a loser authors a new claim.

Values in the release namespace are reserved. Unique text ending in `__conflict__<uuid>`, `__hidden__<uuid>` or `__park__<uuid>`, and version-8 UUIDs in non-nullable unique UUID columns without a relation, throw `OfflineSyncReservedValueException`. The exception is a full-row save that echoes the row's own displayed value, which keeps its original claim.

## Scenarios

Devices A and B edit offline, then both sync.

| Concurrent changes | Result |
| --- | --- |
| A writes `title`, B writes `done`, each with `columns:` | Both kept |
| A saves the full row after changing `title`; B writes `done` | A re-wrote `done` with its old value, and the newer HLC wins it. B's edit may be lost. |
| A and B write `title` | Newer HLC wins |
| A deletes a task; B edits it | Deleted. B's edit shows if the task is restored. |
| A deletes a project (tasks `Cascade`); B adds a task | Project and the new task hidden |
| A deletes a project (tasks `NoAction`); B adds a task | Project visible again, with B's task |
| A and B each create a list named "Groceries" (`unique(per=spaceId)`) | Two lists. The newer claim reads `Groceries__conflict__<id>`. |
| A and B create a tag with the same UUIDv5 id | One tag; the newer creation's values win per column |
| A deletes a UUIDv5 tag; B, which never had it, creates it | Deleted (1 < 2) |
| A deletes a UUIDv5 tag; B had it, deleted it and inserted it again | Visible (3 > 2) |
| A and B each append to a `List<String>` field | One list wins; the other append is lost |
| A and B add child rows | Both kept |

## Inspecting metadata

Read metadata only to debug. Never write it, and never write sync tables with raw SQL. The models are exported by the offline sync packages:

```dart
final rows = await CrdtDataRow.db.find(
  session,
  where: (t) => t.tbl.name.equals('task') & t.uuidRowId.equals(taskId),
  include: CrdtDataRow.include(
    deleted: CrdtDataDeleted.include(),
    fields: CrdtDataField.includeList(
      include: CrdtDataField.include(
        column: CrdtSchemaColumn.include(),
        attemptedValue: CrdtDataAttemptedValue.include(),
      ),
    ),
  ),
);
```

Each `CrdtDataRow` shows the insertion HLC and `visibility`. `deleted` holds the generation (`clFlag`) and reason. `fields` lists each written column with its HLC and, when projected, the authored value and `projectionReason` (`foreignKeySetNull`, `foreignKeySetDefault`, `foreignKeyMissingParent`, `uniqueConflict` or `hiddenUniqueRelease`).

## Schema evolution

- Peers sync only when their synced schemas match. The handshake compares a hash of every sync table definition and fails with `OfflineSyncTablesHashMismatchException` otherwise, so clients must upgrade before they sync again after any sync-table change.
- On startup the engine reconciles `crdt_schema_tables` and `crdt_schema_columns` with the generated schema. It fails with `OfflineSyncSchemaReconciliationException` and changes nothing when a change is unsafe:
  - **Rename.** A migration sees a dropped column and an added one. If the dropped column has field metadata, the change is ambiguous. In the same migration, update `crdt_schema_columns.name` (or `crdt_schema_tables.name` for a table) to rename, or delete the old schema row for a real drop.
  - **Type change of a column with attempted values.** In one migration transaction, convert the domain column, convert the matching `crdt_data_attempted_value.value` envelopes, and, as the last step, update the column's type identity in `crdt_schema_columns`. The exception names the expected values.
- Adding or dropping a column outright needs no extra step.
