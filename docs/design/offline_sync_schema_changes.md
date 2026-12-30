# Schema changes with offline sync

Status: implemented in #6193, for #6186 and #6187.

## Problem

Offline sync used to work only when the app and the server had exactly the same synced schema. After any change to a synced table, even a new nullable field, every installed app stopped syncing until its user updated.

No release order avoided this:

- **Server first:** all installed apps stopped when the server was deployed. They stayed stopped during the store review and until each user updated.
- **App first:** the new app couldn't sync with the old server either. This includes the copy that the store reviews.

An app that is waiting still works offline, but its users don't see each other's changes. Endpoints don't have this problem, because adding a nullable field is safe for older apps there.

## What changes

1. The server is deployed first, and keeps syncing with older apps when every change since their version only adds something. This includes apps already published with 4.2.0.
2. Any other change still requires the update. `create-migration` says so before the release.

| Change to a synced model | Older apps |
| --- | --- |
| New field that is nullable or has a default | Keep syncing |
| New table, with only `Cascade` or `SetNull` relations to existing tables, or none | Keep syncing |
| New table with another kind of relation to an existing table, including the default `NoAction` | Stop, because they would show different rows |
| New nullable field with its own unique index, or with a `SetNull` relation | Keep syncing |
| New field with another kind of relation or a default parent, or in a unique index with an existing field | Stop, because they would show different rows |
| New required field without a default | Stop, because their rows have no value for it |
| Field, table, relation, or unique index removed or changed | Stop |

`findBreakingSyncChanges` in `serverpod_database` holds this rule. The server and `create-migration` both use it.

## How an older app keeps syncing

### The server recognizes the older schema

`create-migration` already stores the complete table definitions with each migration. When an app connects with an older hash, the server reads them from the newest to the oldest, until one has that hash or a change isn't additive. It accepts the app only if every step since then is additive. An unknown hash is refused, as before.

The server is always the newer side. A newer app still can't sync with an older server.

### The server translates for the older app

- **Sending:** the server leaves out the changes to tables and columns that the app doesn't have. The app ignores the new fields of an inserted row. No row it sends can refer to something it left out, because adding a relation to an existing field isn't additive, and neither is removing a relation or a table.
- **Receiving:** the server knows which columns the app has, so it leaves the others untouched. Without this, an app that restores a deleted row would erase the new columns, because a restore sends the whole row and a missing column is read as `null`.

The app's schema is data that the server looks up, so another old version adds no code. In the merge, it's one condition, where a restored row is written column by column. The code that resolves relations and unique values doesn't change.

Apps compare the hash they receive with their own. The server therefore waits for the app's `Connect` event, and answers with the app's own hash. This adds about one round trip when a sync session opens.

### The app catches up after its update

The app's sync position is already past the values that the server left out, and sending those rows again isn't enough. The app ignores them, because they have the same timestamp as the rows it already has. Two things fix it:

- **The server remembers the schema of each app.** After an update, it sends the values of the new tables and columns, and only stops once the app confirms them. Otherwise, after a lost connection, the app could get a delete for a row it never received, ignore it, and keep the row when it arrives.
- **The app marks a new column as never written in all its existing rows.** Any value from the server then wins. The app also tells the server about these columns when it sends a row restored before the update.

The mark stays when the app saves a whole row and leaves the new field as it was. Otherwise, a user who edits a row after the update, but before the first sync, would erase the new value for everyone.

The mark also fixes #6187, where the restore happens in an app that was waiting for its update.

The marks take one `crdt_data_fields` record for each existing row and new column, in apps only. A field that someone writes reuses its record.

[Streaming sync protocol](../offline-sync/streaming-sync-protocol.md#older-versions-of-the-application) has the details.

### What an older app can show

An older app that keeps syncing shows the same rows as everyone else, without the new values. A change that would break this isn't additive, even if nothing is lost.

`SetNull` is the only relation that a new field can have, because it fixes a missing parent by writing only the new field. The others change rows that the older app already shows:

- **`Cascade`:** hides the row that has the new field.
- **`NoAction` and `Restrict`:** bring the deleted parent back.
- **`SetDefault`:** does one of the two when the default row is gone too.

A new table can also use `Cascade` for its relations to existing tables, because the rows it hides are its own. The other actions can bring back a parent that the older app deleted. The check follows relations between new tables too, since a `Cascade` can lead to a `NoAction`.

## What `create-migration` says

When a migration changes what installed apps sync, the command says one of these:

```text
Installed apps keep syncing with the new version.
```

```text
Installed apps stop syncing with the new version until they update:
  - The relation of "comment.taskId" to "task" uses onDelete=NoAction. Older apps can only keep syncing with onDelete=Cascade or onDelete=SetNull.
```

`NoAction` is the default, so a new table often needs another action.

## Simulation

The offline sync simulation tests now include a server with three apps (`dst_older_apps_test.dart`). One app is on the current schema, and two are on older ones. Each run draws the older schemas at random, by removing tables and fields that the rule calls additive. In half of the runs, two new fields have a default like `random`, so every database generates its own values and the apps have to take those of the server. One app updates in the middle of the run, with changes still on their way, and the other at the end.

Besides the usual checks, each run compares the older apps with the server before they update. They must have the same rows, values, and clocks, apart from what they don't know.

| Runs | Passed |
| --- | --- |
| 40 rounds, with both delivery modes, and an empty or a populated start | 28 of 28 |
| 120 rounds, with both delivery modes | 12 of 12 |
| Without marking new columns | 0 of 6 |
| Without sending the new values after the update | 0 of 6 |
| Without leaving unknown columns untouched on a restore | 3 of 6 |
| Without keeping the mark when a whole row is saved | 3 of 6 |
| Accepting new tables with `NoAction` relations to existing ones | 4 of 6 |

The older apps in the simulation run the current engine with an older schema, so I also took a project on the published 4.2.0 packages through an update:

1. A 4.2.0 server and three 4.2.0 apps synced over HTTP, with PostgreSQL on the server.
2. A server from this branch replaced the first one, on the same database. Its migrations added a nullable field, a field with a default, a field with the default `now`, and a table with a `Cascade` relation. One app updated before it connected again.
3. The other two kept syncing edits, deletes, and restores, while a new install of the updated app wrote to the new fields and table.
4. The older apps updated. One of them edited a whole row before its first sync.

In the end, all four apps had the same data, with the server's values in the new fields.

## Limits

- The framework can't know what a field means. If a new field replaces an old one, as in `task.remark ?? task.notes`, an older app keeps writing the old field, and updated apps can show the new one instead.
- Older apps still need the update after a change that isn't additive. Apps should catch `OfflineSyncTablesHashMismatchException` from their first release.
- The app's update has to use a package version with this change too, because the app places the marks.
- Removing the default of a required field stops the apps from before that field. `create-migration` doesn't report this, because apps that have the field aren't affected.
- The server needs the definitions of earlier versions in its `migrations` directory. An app from before the oldest one has to update.
- If a table was removed and later added again as it was, the hash can't tell apps from before and after apart. The server then refuses both when they aren't on the current version.
- The hash doesn't cover everything. A new enum value, for example, still isn't detected.
- The rule refuses some changes that would be safe. A new nullable field in a unique index with an existing field is refused even if only the new field could ever lose a conflict. So is any older app if a table that looks like a synced one was removed since.

## Alternatives

- **Only time the releases.** Hold the store releases, and deploy the server when they are approved. This avoids the review wait, but each app still stops until its user updates.
- **Accept any schema difference.** Simple, but it loses data. In a trial with the 4.2.0 packages, only 6 of 16 runs ended with matching databases.
- **Keep unknown values on the older app.** The app would store what it doesn't understand and apply it after the update. The catch-up gets simpler, but apps already published on 4.2.0 can't do it.
- **Compare only the tables and fields in use (#6134).** This is complementary. It allows differences in unrelated tables, but not in a table that both sides sync.

## Related problems

These still affect schema changes, and are separate from this one:

- Removing a unique index leaves replacement values behind (#6188).
- Making a unique field nullable can stop the updated app from opening its database (#6189).
- Renaming the class of a synced model isn't detected when nothing else changes (#6190).
- An older server process can damage the sync metadata while both versions share a database during a deploy (#6191).
- `create-migration` warns about duplicates for a unique index on a new nullable field (#6192).
- Migrations that rename or drop a column don't update the sync metadata (#6141).
