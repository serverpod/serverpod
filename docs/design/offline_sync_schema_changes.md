# Schema changes with offline sync

Status: proposal for #6186. Nothing here is implemented.

## Problem

Offline sync only works when the app and the server have exactly the same synced schema. After any change to a synced table, even a new nullable field, every installed app stops syncing until its user updates.

No release order avoids this:

- **Server first:** all installed apps stop when the server is deployed. They stay stopped during the store review and until each user updates.
- **App first:** the new app can't sync with the old server either. This includes the copy that the store reviews.

An app that is waiting still works offline, but its users don't see each other's changes. Endpoints don't have this problem, because adding a nullable field is safe for older apps there.

## Proposal

1. The server is deployed first, and keeps syncing with older apps when every change since their version only adds something.
2. Any other change still requires the update. `create-migration` says so before the release.
3. The framework handles the changes it can, instead of the docs asking for custom SQL.

| Change to a synced model | Today | Proposed |
| --- | --- | --- |
| New field that is nullable or has a default | Older apps stop | Older apps keep syncing |
| New table, with only `Cascade` or `SetNull` relations to existing tables, or none | Older apps stop | Older apps keep syncing |
| New table with another kind of relation to an existing table, including the default `NoAction` | Older apps stop | Same as today, because older apps would show different rows |
| New nullable field with its own unique index, or with a `SetNull` relation | Older apps stop | Older apps keep syncing |
| New nullable field with another kind of relation, or in a unique index with an existing field | Older apps stop | Same as today, because older apps would show different rows |
| Required field made nullable | Older apps stop, and the updated app can fail to open its database | Older apps stop, and the updated app opens (#6189) |
| Unique index removed | Older apps stop, and replacement values stay | Older apps stop, and the original values come back (#6188) |
| `onDelete` changed | Older apps stop | Same as today |
| Field renamed with `column=` | The updated app can fail to open its database | Older apps stop, and the data is kept (#6141) |
| Field or table removed, type changed, nullable field made required, unique index added to an existing field | Data loss, or the updated app can fail to open its database | Same as today, with a clear message from `create-migration` |

## How an older app keeps syncing

### The server recognizes the older schema

`create-migration` stores the synced schema and its hash with each migration, and records whether the change only adds something. When an app connects with an older hash, the server looks it up in its own migrations. It accepts the app only if every migration since then is additive. An unknown hash is refused, as today.

The server is always the newer side. A newer app still can't sync with an older server.

### The server translates for the older app

- **Sending:** the server leaves out the tables and columns that the app doesn't have. No row it sends can refer to something it left out, because adding a relation to an existing field isn't additive, and neither is removing a relation or a table.
- **Receiving:** the server knows which columns the app has, so it leaves the others untouched. Without this, an app that restores a deleted row erases the new columns, because a restore sends the whole row and a missing column is read as `null`.

The app's schema is data that the server looks up, so another old version adds no code. In the merge, it's one condition, where a restored row is written column by column. The code that resolves relations and unique values doesn't change.

This needs no change in the older app, so apps already published on 4.2.0 could keep syncing too. They also compare the hash they receive, so the server has to wait for the app's `Connect` event and answer with the app's own hash.

### The app catches up after its update

The app's sync position is already past the values that the server left out, and sending those rows again isn't enough. The app ignores them, because they have the same timestamp as the rows it already has. Two things fix it:

- The server remembers the schema each app last synced with. After an update, it sends the values of the new tables and columns, and only stops once the app confirms them. Otherwise, after a lost connection, the app can get a delete for a row it never received, ignore it, and keep the row when it arrives.
- When a migration adds a column, the app marks it as never written in all existing rows. Any value from the server then wins. The app also tells the server about these columns when it sends a row restored before the update.

The mark has to stay when the app saves a whole row and leaves the new field empty. Otherwise, a user who edits a row after the update, but before the first sync, erases the new value for everyone.

The mark also fixes a data loss bug that exists today (#6187), where the restore happens in an app that was waiting for its update.

### What an older app can show

An older app that keeps syncing shows the same rows as everyone else, without the new values. A change that would break this isn't additive, even if nothing is lost.

`SetNull` is the only relation that a new field can have, because it fixes a missing parent by writing only the new field. The others change rows that the older app already shows:

- **`Cascade`:** hides the row that has the new field.
- **`NoAction` and `Restrict`:** bring the deleted parent back.
- **`SetDefault`:** does one of the two when the default row is gone too.

A new table can also use `Cascade` for its relations to existing tables, because the rows it hides are its own. The other actions can bring back a parent that the older app deleted. The check has to follow relations between new tables too, since a `Cascade` can lead to a `NoAction`.

## What `create-migration` should say

For each migration that changes a synced table, one of these:

- Older apps keep syncing.
- Older apps stop syncing until they update. If a relation is the reason, name it and the actions that would avoid this. `NoAction` is the default, so this will be common.
- The change can delete data, or stop the app from opening its database. This needs `--force`.

Today it says nothing when a change to a synced table stops sync, when a unique index is removed, or when a unique field becomes nullable.

## Simulation

I ran the offline sync simulation tests with two schema versions, in a scratch copy with a rough version of the proposal. One server on the current schema syncs with one app on the current schema and two apps on older ones. Each run picks the older schemas at random, by removing tables and fields that the proposal calls additive. One app updates in the middle of the run, with changes still on their way, and the other at the end.

Besides the usual checks, each run compares the older apps with the server before they update. They must have the same rows, values, and clocks, apart from what they don't know.

| Runs | Passed |
| --- | --- |
| Proposal, with one and two spaces, and both delivery modes | 40 of 40 |
| The same, three times as long | 8 of 8 |
| Same schema everywhere | 7 of 7 |
| Without leaving unknown columns untouched on a restore | 1 of 7 |
| Without keeping the mark when a whole row is saved | 5 of 7 |
| Without the mark | 0 of 6 |
| Without sending the new values after the update | 0 of 6 |
| Aimed at new tables with `Cascade` relations to existing ones | 6 of 6 |
| Aimed at new tables with `NoAction` relations to existing ones | 1 of 6 |

Three problems in the first version of this proposal came up in this work, and the simulation reproduces all of them: new tables with `NoAction` relations, the lost delete, and the value erased by an edit before the first sync.

The older apps run the current engine with an older schema, not the published 4.2.0 packages. The simulation also leaves out PostgreSQL, the real connection and handshake, and migrating a server that already has data. It should become part of the test suite before the implementation starts.

## Trial with the published packages

I tried the translation and the catch-up with a rough version in a scratch project. The older app was built with the published 4.2.0 packages, without changes. The migration added a nullable field, a nullable unique field, a `SetNull` relation, and a new table. Each run made random inserts, edits, deletes, and restores on an older app and an updated app. The older app updated near the end.

| 16 runs, 141 rows | All databases matched | Rows with a wrong value in the new nullable field |
| --- | --- | --- |
| Translation and catch-up | 16 | 0 |
| Only skipping the schema check | 6 | 3 |

While the older app was waiting, it showed the same data as the server in all 577 rows, apart from the new fields.

In a separate trial with a simulated older app, constraints on a new field gave these results. All 20 runs matched after the update.

| New field with | Rows the waiting app showed differently |
| --- | --- |
| Its own unique index | 0 of 64 |
| `SetNull` relation | 0 of 71 |
| `Cascade` relation | 9 of 68 |
| `NoAction` relation | 23 of 102 parent rows |
| A unique index shared with an existing field | 1 of 68 |

The trials used local SQLite databases and passed the changes between them directly. They didn't cover PostgreSQL, the real connection and handshake, shared spaces, or fields with a default. The simulation covers fields with a default.

## Limits

- The framework can't know what a field means. If a new field replaces an old one, as in `task.remark ?? task.notes`, an older app keeps writing the old field, and updated apps can show the new one instead.
- Older apps still need the update after a change that isn't additive. Apps should catch `OfflineSyncTablesHashMismatchException` from their first release.

## Alternatives

- **Only time the releases.** Hold the store releases, and deploy the server when they are approved. This works today and avoids the review wait, but each app still stops until its user updates.
- **Accept any schema difference.** Simple, but it loses data, as the trial shows.
- **Keep unknown values on the older app.** The app would store what it doesn't understand and apply it after the update. The catch-up gets simpler, but apps already published on 4.2.0 can't do it.
- **Compare only the tables and fields in use (#6134).** This is complementary. It allows differences in unrelated tables, but not in a table that both sides sync.

## Open question

How should this work while old and new server processes share a database during a deploy? That already goes wrong today (#6191).

## Suggested order

1. Fix the bugs that affect schema changes today: #6187, #6188, #6189, #6190, and #6191.
2. Report the effect on older apps in `create-migration`, without false warnings (#6192).
3. Add two schema versions to the simulation tests.
4. Keep older apps syncing after additive changes (#6186).
5. Support `column=` renames (#6141). New rows of a synced table also lose the value of a field that uses `column=` today, so that needs a fix first.
