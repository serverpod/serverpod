# Offline sync metadata

Reference for the [Serverpod Offline Sync](../SKILL.md) skill: where the engine stores sync state and how to inspect it. What the state means for merges is in [merge-semantics.md](merge-semantics.md), and the migration steps that edit it are in [schema-changes.md](schema-changes.md). Apart from those steps, read metadata but never write it, and never write sync tables with raw SQL.

## Tables

| Table (model) | One row per | Holds |
| --- | --- | --- |
| `offline_sync_spaces` (`OfflineSyncSpace`) | space known locally | `uuidSpaceId`, last HLC, local revision |
| `offline_sync_space_members` (`OfflineSyncSpaceMember`) | user in a shared space | `role` (`readOnly`/`readWrite`). Authoritative on the server, a read-only copy on the client. Personal spaces (UUID = user id) have no row. |
| `crdt_nodes` (`CrdtNode`) | clock | node UUID; local clocks also hold `localUserUuid` and `lastHlc` |
| `offline_sync_space_nodes` | author in a space | highest HLC seen from that author |
| `crdt_schema_tables`, `crdt_schema_columns` | synced table, column | name, column type, Dart type, nullability |
| `crdt_data_rows` (`CrdtDataRow`) | domain row | insertion HLC and node, space, table, `uuidRowId`, `visibility` |
| `crdt_data_fields` (`CrdtDataField`) | column written after insert | HLC and node of the column's latest write. Without a row, the column has the insertion HLC. |
| `crdt_data_tombstone` (`CrdtDataDeleted`) | row with a recorded generation (none means generation 1) | `clFlag`, the row's generation (odd present, even deleted), and `reason` |
| `crdt_data_attempted_value` (`CrdtDataAttemptedValue`) | column whose domain value is projected | the authored `value` and its [projection reason](merge-semantics.md#projection-reasons) |
| `offline_sync_peers`, `offline_sync_peer_checkpoints` | peer, space and peer | delivery receipts |
| `offline_sync_integrity_violations` | rejected change | ownership collisions, unauthorized writes, missing rows |

The domain row's `spaceId` holds this database's integer for the owning space (`offline_sync_spaces.id`). It differs between databases and is never synced.

Metadata copies no row data except authored values while they are projected. An insert adds one `crdt_data_rows` row. The first write of a column after insert adds one `crdt_data_fields` row, which later writes update. A delete adds the tombstone row when missing, and later deletes and restores update it.

`crdt_data_rows.visibility` is serialized by index:

| Index | Value | Visible | Set by |
| --- | --- | --- | --- |
| 0 | `userInsert` | yes | an insert |
| 1 | `userReinsert` | yes | a restore |
| 2 | `foreignKeyRestrictRestore` | yes | projection: a deleted parent kept by a `Restrict`/`NoAction` child |
| 3 | `userDelete` | no | a delete |
| 4 | `userCascadeDelete` | no | a local cascade |
| 5 | `foreignKeyCascade` | no | projection: a merge hid its parent, or a required parent is missing |

## Inspecting a row

The models are exported by the offline sync packages:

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
