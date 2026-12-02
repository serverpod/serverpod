# Modeling synced data

Reference for the [Serverpod Offline Sync](../SKILL.md) skill: the rules generation enforces, what to sync, and patterns that make merges keep what users meant.

## Rules generation enforces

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
- **Shared spaces are created on the server**, so a client cannot create one offline. When sharing is central (projects, family lists), create the space together with the shareable entity through an endpoint. Otherwise data starts in the personal space and is copied into a shared space when shared. See [spaces.md](spaces.md#creating-a-shared-space).
- **Reference data** (categories, countries) cannot be a non-sync table that synced rows relate to. Use an enum, or keep the rows as sync data in each space.

## Patterns

Each pattern prevents an edit from being lost or mixed when devices change the same data concurrently. They are defaults, not rules: where that cannot happen, such as data only one device edits, or where the app accepts it, a simpler model is fine. Names in the examples are illustrations.

### Collections that several devices edit are child rows

A `List`, `Map`, `Set` or nested model field is one column. Two devices adding an item offline each write the whole collection, and one addition is lost.

```yaml
# One column: concurrent additions overwrite each other
class: Recipe
table: recipe
database: sync
fields:
  title: String
  ingredients: List<String>
```

```yaml
# Child rows: concurrent additions both survive
class: Ingredient
table: ingredient
database: sync
fields:
  recipeId: UuidValue, relation(parent=recipe, onDelete=Cascade, deferred)
  name: String
  quantity: String?
  position: double
```

Now concurrent additions are separate rows, and editing one ingredient's quantity never touches another. A `List`, `Map` or nested-model field suits a value that is replaced as a whole (see [Values that change together](#values-that-change-together)) or that only one device edits.

### Ordering with fractional positions

An integer index must be renumbered on every move. That writes every sibling, and concurrent moves interleave into duplicates and gaps. Store a fractional `double` position, under any name, and write only the moved row:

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

Resolve such ids with a second query (`Item.db.find(session, where: (t) => t.id.inSet(ids))`) and tolerate dangling ones: the target can be deleted, or its space revoked. Nothing cascades across spaces. To show other members' names offline, keep a synced member-profile table inside the shared space (see [spaces.md](spaces.md#membership-on-a-client)).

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

Columns merge independently, so a pair edited on two devices can mix: the amount from one device, the currency from the other. Store values that are only meaningful together as one field of a serializable class (for example `price: Money`). Split data that is edited independently into separate columns or rows. A long text field is one value: two concurrent edits of a note body keep only one version. When collaborative editing of long text matters, store blocks as child rows ordered by a fractional position.

### Choosing `onDelete`

| Relationship | `onDelete` | Parent deleted on one device while a child is added or edited on another |
| --- | --- | --- |
| Child owned by its parent (task in project) | `Cascade` | The delete wins and the new child is hidden too. It returns if the parent is restored. |
| Child must keep its parent alive | `Restrict`, `NoAction`, or none (Serverpod's default is `NoAction`) | The delete is undone: the parent reappears with the child, which must go before the parent can be deleted again. |
| Optional association (assignee, category) | `SetNull`, nullable FK | The child stays and its reference reads `null`. It points back if the parent is restored. |
| Fallback parent | `SetDefault` | Uses the column default only while that row exists in the same space. Rarely the right choice. |

Local deletes behave like a normal database, and their effects sync as user actions: `Restrict`/`NoAction` reject the delete while visible children exist, `Cascade` deletes visible children, and `SetNull` writes `null` into them.

### Leave tombstones and tenancy to the engine

Do not add `isDeleted` or `deletedAt` columns for deletion: `deleteRow` already tombstones and hides the row (see [hidden-rows.md](hidden-rows.md)). Do not add your own tenant column either; the owning space is `spaceId`.
