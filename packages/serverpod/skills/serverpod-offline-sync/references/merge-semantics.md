# How offline sync merges

Reference for the [Serverpod Offline Sync](../SKILL.md) skill. Use it to predict a merge outcome or explain synced data that looks wrong. Where this state is stored is in [metadata.md](metadata.md).

## Facts and projection

The engine replicates **facts** and derives the **visible database** from them on every replica.

- **Facts** are what users author: a row insertion, a column write, a delete or a restore. Each is stamped with a hybrid logical clock (HLC) and the node that wrote it. Only facts are synced, always with the values the user wrote.
- **Projection** is computed from the facts and the schema: which rows are visible, which foreign keys are repaired, which unique values are renamed. Every replica computes the same projection from the same facts, whatever their order, batching or repetition. Projection never creates facts and never advances a clock.

So a value read from a domain row can differ from the value written. The written value is kept, and the row returns to it when the cause goes away.

## Identity and ownership

- A row is identified by `(table, id)`, unique across **all** spaces, and is owned by exactly one space.
- An id arriving from a space other than its owner's is an ownership collision. The merge fails, the violation is recorded, and the sender does not advance until it is resolved.
- Foreign keys resolve only within a space. A reference to another space's row behaves like a reference to a missing row.

## Clocks

An HLC is `(datetime, counter, node)`, compared in that order, so the node id breaks ties. Before writing, a clock observes the latest HLC already committed to the space, so a new write sorts after everything its writer has seen. Writes made on disconnected devices are ordered by their device-time HLCs: "last writer" means the latest timestamp, not the last device to sync.

## Merge rules

- **Insert.** The row's columns take its insertion HLC. When an insert arrives for an id that already exists in the same space (both devices created it, as with a UUIDv5 id), each column keeps the newer of the two writes. The newer creation therefore wins every column not edited after it, and an older one changes nothing.
- **Column writes.** Every column an update lists gets a fresh HLC, **whether or not its value changed**. For each `(row, column)`, the value with the greatest HLC wins. Values are opaque: a `String`, `List`, `Map` or serialized object is replaced whole.
- **Existence.** Each row has a generation: 1 on insert, the next even number on a local delete, the next odd number on a local restore (inserting the deleted row again). Odd is present, even is deleted, and a merge keeps the **higher generation**, whatever the HLCs. The side that went through more insert/delete transitions wins: a restore beats the delete it saw (3 > 2), and a delete made after more transitions elsewhere beats that restore (4 > 3).
  - An edit never restores a row. An edit merged into a deleted row is kept in the hidden row.
  - A fresh insert from a device that never had the row is generation 1, so it cannot revive a deleted row.
  - A restore writes the whole row again at a new insertion HLC, even through an upsert with `updateColumns`. Its unique claims get a new age, and edits it had not received lose to it.

## Projection

After every local write and every merge, the engine recomputes the affected rows in this order:

1. Apply the facts.
2. Compute foreign-key projection to a fixed point over visible and hidden rows. This yields each row's visibility and a safe value for each foreign key.
3. Release hidden rows from unique indexes, so deleted rows never block a value.
4. Resolve unique conflicts among the visible rows of each space. The **oldest claim** keeps the value; a claim's age is the HLC of the unique column's write, or the insertion HLC. Every other claimant gets a release value.
5. Write the final domain values atomically, keeping each authored value that differs from its domain value.

### Foreign keys

When a parent deletion meets a child added or edited on another device:

| `onDelete` | Outcome |
| --- | --- |
| `Restrict`, `NoAction`, or none (Serverpod's default is `NoAction`) | The delete loses while a visible child references the parent: the parent becomes visible again. |
| `Cascade` | The child is hidden too. If anything in the cascade closure blocks, the whole delete is withdrawn instead. |
| `SetNull` | The child stays visible and its FK reads `null`. The authored id is kept, and the child links back if the parent is restored. |
| `SetDefault` | The FK reads the column default if that row is visible in the same space. Otherwise the delete is blocked, as with `Restrict`. |

Mixed chains apply atomically. If deleting A cascades to B, and B has a visible `Restrict` child C, the delete of A is withdrawn, and A, B and C all stay visible. Hidden children never block a deletion. A required FK whose parent is missing and cannot be repaired hides its own row.

Local deletes follow SQL semantics and are recorded as facts: `Restrict`/`NoAction` reject the delete while visible children exist, `Cascade` deletes the visible descendants, and `SetNull`/`SetDefault` write the child FK columns as ordinary column updates. Only repairs that a merge forces are projection.

### Unique indexes

| Released column | Visible value of a loser, or of a hidden row |
| --- | --- |
| nullable, any type (checked first) | `null` |
| `String` | `<value>__conflict__<rowId>`; `<value>__hidden__<rowId>` for a hidden row |
| `UuidValue` without a relation | deterministic version-8 UUID |

Unique conflicts change values, never rows: every claimant stays visible, nothing is merged or hidden, and children stay attached. In a composite index only releasable columns change. When the winner is deleted or changes its value, the oldest remaining claimant gets the value back, because its claim was kept. Writing a new value to a loser authors a new claim.

### Projection reasons

Each projected value records the stage that chose it:

| Reason | The domain value is |
| --- | --- |
| `foreignKeySetNull` | `null`, because the parent is hidden or missing and the FK is `SetNull` |
| `foreignKeySetDefault` | the column default, because the parent is hidden or missing and the FK is `SetDefault` |
| `foreignKeyMissingParent` | unchanged, but the row is hidden: the parent is missing and no action can repair it |
| `uniqueConflict` | a release value, because an older claim holds the authored one |
| `hiddenUniqueRelease` | a release value, because the row is hidden |

## Examples

Devices A and B change the same data offline, then both sync.

| Concurrent changes | Result |
| --- | --- |
| A writes `title`, B writes `done`, each with `columns:` | Both kept. |
| A saves the full row after changing `title`; B writes `done` | A also re-wrote `done` with its old value, and the newer HLC wins it, so B's edit can be lost. |
| A and B write `title` | The newer HLC wins. |
| A deletes a task; B edits it | Deleted. B's value is kept in the hidden row; a later restore keeps it only if the restoring device had received it. |
| A deletes a project; B adds a task to it (`Restrict`, `NoAction` or no `onDelete`) | The project is visible again, with B's task. |
| A deletes a project; B adds a task to it (`Cascade`) | The project and B's task are hidden. |
| A deletes a project; B adds a task to it (`SetNull`) | The project is deleted; B's task is visible with a `null` project. |
| A and B each create a list named "Groceries" (`unique(per=spaceId)`) | Two lists; the newer claim reads `Groceries__conflict__<rowId>`. |
| A and B create a tag with the same UUIDv5 id | One tag; the newer creation's values win per column. |
| A deletes a UUIDv5 tag; B, which never had it, creates it | Deleted (1 < 2). |
| A deletes a UUIDv5 tag; B had it, deleted it and inserted it again | Visible (3 > 2). |
| A and B each append to a `List<String>` field | One list wins; the other append is lost. |
| A and B add child rows | Both kept. |
