# Changing a synced schema

Reference for the [Serverpod Offline Sync](../SKILL.md) skill: what a schema change costs once the app is released, and the migration steps some changes need.

## Every change needs an app update

Peers refuse to sync unless their synced tables are identical. The handshake compares a hash of every sync table definition and fails with `OfflineSyncTablesHashMismatchException`. Any change to a sync table — adding or removing a column or table, a type, nullability, an index or a relation — means every client must update the app before it can sync again. Local changes wait until then. Design sync tables up front, batch schema changes, and gate sync on a minimum app version.

## Migration steps

On startup the engine reconciles its schema metadata (`crdt_schema_tables`, `crdt_schema_columns`) with the generated schema. When a change is unsafe, it throws `OfflineSyncSchemaReconciliationException`, names the table and column, and changes nothing. Fix it by editing the SQL of the migration that makes the change (see [serverpod-migrations](../../serverpod-migrations/SKILL.md)):

- **Rename.** A migration drops one column and adds another. When the dropped column has field metadata, the engine can't tell a rename from a drop. Update its `crdt_schema_columns.name` (or `crdt_schema_tables.name` for a table) to rename it, or delete its schema row for a real drop.
- **Type change of a column with projected values.** In the same migration transaction, convert the domain column, then the matching `crdt_data_attempted_value.value` envelopes, and, last, the column's type identity in `crdt_schema_columns`. The exception names the expected values.

Adding a column, or dropping one with no rename, needs no extra step. The metadata tables are described in [metadata.md](metadata.md).
