# Changing a synced schema

Reference for the [Serverpod Offline Sync](../SKILL.md) skill.

## Every change needs an app update

The sync handshake compares a hash of every sync table definition and fails with `OfflineSyncTablesHashMismatchException` unless both sides match. Any change to a sync table — adding or removing a column or table, a type, nullability, a unique index or a relation — means every client must update the app before it can sync again. Local changes wait until then. Design sync tables up front, batch schema changes, and gate sync on a minimum app version.

## Migration steps

The engine reconciles its schema metadata (`crdt_schema_tables`, `crdt_schema_columns`) with the generated schema when the database is first used, in `createSyncSession` on the client and at the first database call on the server. When a change is unsafe, it throws `OfflineSyncSchemaReconciliationException`, names the table and column, and changes nothing. Fix it by editing the SQL of the migration that makes the change (see [serverpod-migrations](../../serverpod-migrations/SKILL.md)):

- **Rename.** A migration drops one column and adds another. When the dropped column has field metadata, the engine can't tell a rename from a drop. Update its `crdt_schema_columns.name` (or `crdt_schema_tables.name` for a table) to rename it.
- **Drop.** Delete the dropped column's `crdt_schema_columns` row (or the table's `crdt_schema_tables` row) in the same migration, even when it adds no column. A database reconciles all the migrations it applies at once, so on a device that skips app versions, a column that another release adds to the table makes the drop look like a rename, and `createSyncSession` fails there.
- **Type change of a column with projected values.** In the same migration transaction, convert the domain column, then the matching `crdt_data_attempted_value.value` envelopes, and, last, the column's type identity in `crdt_schema_columns`. The exception names the expected values.

Adding a column or a table needs no extra step. The metadata tables are described in [metadata.md](metadata.md).
