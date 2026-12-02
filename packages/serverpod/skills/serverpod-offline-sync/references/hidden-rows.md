# Deleted and hidden rows

Reference for the [Serverpod Offline Sync](../SKILL.md) skill: reading deleted rows, building a trash, and restoring rows.

`deleteRow`, `delete` and `deleteWhere` keep the row in its table and record a tombstone. A row is also hidden when it is deleted with its parent, or when a merge hides it. Hidden rows are left out of `find`, `findFirstRow`, `findById`, `count`, `watch` and `include` lists, and are never removed from the table.

## Reading hidden rows

Add `t.includeHiddenRows` (exported by both offline sync packages) to a `where` clause, at the root or in an include list:

```dart
final tasks = await Task.db.find(
  session,
  where: (t) => t.projectId.equals(projectId) & t.includeHiddenRows,
);

final project = await Project.db.findById(
  session,
  projectId,
  include: Project.include(
    tasks: Task.includeList(where: (t) => t.includeHiddenRows),
  ),
);

// findById never returns a hidden row.
final task = await Task.db.findFirstRow(
  session,
  where: (t) => t.id.equals(taskId) & t.includeHiddenRows,
);
```

- The result mixes visible and hidden rows. To tell them apart, run the query again without `includeHiddenRows` and compare ids, or read each row's visibility as shown below.
- `includeHiddenRows` also drops the space filter. The query returns rows from every space stored in that database: on a client, spaces the user has lost access to; on the server, every user's rows. Scope it by a parent read without `includeHiddenRows`, as in the include example. Never send an unscoped result to a client.
- A hidden row reads released unique values, such as `Groceries__hidden__<rowId>` for a `String`, so it never blocks its value.

## Why a row is hidden

The engine records each row's visibility in `CrdtDataRow`, which both offline sync packages export. Read it to list only what users deleted, for example in a trash:

```dart
final deleted = await CrdtDataRow.db.find(
  session,
  where: (t) =>
      t.tbl.name.equals(Task.t.tableName) &
      t.space.uuidSpaceId.equals(spaceUuid) &
      t.visibility.equals(CrdtDataRowVisibility.userDelete),
);
final trash = await Task.db.find(
  session,
  where: (t) => t.id.inSet(deleted.map((row) => row.uuidRowId).toSet()) & t.includeHiddenRows,
);
```

| `visibility` | The row is hidden because |
| --- | --- |
| `userDelete` | a user deleted it, on this device or another |
| `userCascadeDelete` | a user deleted its parent, and `Cascade` deleted it too |
| `foreignKeyCascade` | a merge hid it: its parent was deleted on another device, or a required parent is missing |

`userInsert`, `userReinsert` and `foreignKeyRestrictRestore` are visible. Metadata queries have no space filter, so scope them by space as above.

## Restoring

Restore a row by inserting it again with the same id, for example `Task.db.insertRow(session, deletedTask)`. It becomes visible on every device. A row in a shared space is restored inside `transactionForUser(..., spaceId:)`, like any other write.

- Insert the row as read, with its released unique values. An unchanged value restores the row's original claim.
- A restore writes the whole row again: edits made on other devices that this device has not received yet lose to it.
- Restoring a parent brings back the children a merge hid (`foreignKeyCascade`), but not the children deleted with it (`userCascadeDelete`). Insert those again too.
- `insert(..., ignoreConflicts: true)` and `upsertRow` also restore a row this device holds as deleted, so code that ensures a row exists can bring back a row a user deleted.
