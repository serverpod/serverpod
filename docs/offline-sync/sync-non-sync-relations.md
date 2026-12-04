# Sync and non-sync foreign key boundaries

Initialization validates the full generated schema against the configured sync tables. Reference-data provisioning remains a proposal.

## Summary

Foreign keys that cross the sync boundary are unsafe by default. A synced row is
owned, collected, merged, hidden, and repaired through CRDT metadata. A
non-synced row has none of that state. Letting arbitrary database relations
cross that boundary lets the database mutate or constrain synced rows without
the CRDT layer recording the corresponding facts.

Each synced table has an ownership link to `offline_sync_spaces`. A non-synced
application table can also reference a space and choose how its local rows
handle space deletion.
References from synced rows to server-authoritative reference data would
require a future protocol phase to provision the data before merge.

Serverpod generates this ownership link on synced tables:

```yaml
fields:
  id: UuidValue?, defaultPersist=random_v7
  ### Owner space of this row. Maintained by the CRDT sync layer.
  spaceId: int?, relation(parent=offline_sync_spaces, onDelete=Cascade)
```

On a synced table, `spaceId == null` means the row is
orphaned from CRDT ownership: it is never synced, never collected for outbound
sync, and not removed by deleting a space. `spaceId != null` means the row is
owned by that space, participates in CRDT, and is physically purged when the
space is deleted.

All other foreign keys between synced and non-synced tables must fail
`initialize()`. Until the reference-data sync phase exists, `initialize()` must
also reject server-authoritative reference-table relations even when they use
`onDelete=Restrict`.

## Table classes

- **Synced table:** any application table passed to the CRDT `syncTables`
  configuration.
- **Non-synced table:** any other application table known to the Serverpod
  serialization manager.
- **Protocol-provisioned reference table:** a non-synced table whose rows are
  authored by the server, sent through a reference-data phase in the sync
  protocol, applied before CRDT merge, and not removed while synced rows
  reference them.
- **Package metadata table:** CRDT infrastructure tables owned by this package,
  especially `offline_sync_spaces`, `crdt_nodes`, `crdt_data_rows`,
  `crdt_data_fields`, `crdt_data_tombstone`, and `crdt_data_attempted_value`.

`offline_sync_spaces` is package metadata. Its integer primary key identifies a
space within one database. Its UUID identifies that space across replicas.

## Allowed relations

### Synced -> synced

Allowed under the normal FK invariant rules:

- the child and parent are both in `syncTables`;
- supported FK shapes are single-column child references to single-column
  parent references;
- local writes assert same-space visibility;
- merge-time FK projection repairs hidden, missing, or foreign-space targets.

### Non-synced -> non-synced

Ignored by CRDT. These relations are normal application/database relations.

### Space ownership on synced tables

Every synced table requires this ownership relation.

- The child column is `spaceId`.
- Its type is nullable `int`.
- The parent table is `public.offline_sync_spaces`.
- The parent column is `id`.
- `onDelete` is `Cascade`.
- `onUpdate` is `NoAction` or unspecified.

Deleting the space purges its synced rows and their CRDT metadata.

### Space references on non-synced tables

Each foreign key to `public.offline_sync_spaces.id` uses one integer column.
The app chooses its name and delete action. `onUpdate` is `NoAction` or
unspecified. For example, a transfer can reference two spaces through
`fromSpaceId` and `toSpaceId`. Its rows stay local.

| Delete action | Effect when the local space is deleted |
| --- | --- |
| `Cascade` | Deletes referencing rows, such as downloaded files in a per-space cache. |
| `SetNull` | Clears the nullable referencing column and keeps the row, such as a device preference. |
| `Restrict` | Blocks deletion while a reference exists. The app must first remove or reassign it. |
| `NoAction` (also the SQL default) | Requires references to be valid at the end of the statement, or at commit if the constraint is deferred. |

### Future: synced -> protocol-provisioned reference table

Allowed when every referenced row is server-authoritative reference data, such
as a global category table used to group synced rows, and when the sync
protocol provisions that table before applying CRDT changes. The relation must
be strictly constraining: it may prevent reference-table deletion, but it must
never cause the database to mutate synced rows behind the CRDT recorder.

This exception must not be implemented as a schema-only relaxation. The same
implementation issue that permits this relation must also add the reference-data
sync phase described below.

The allowed shape is:

- child table is a synced domain table;
- parent table is a non-synced application table;
- parent table is declared in sync configuration as protocol-provisioned
  reference data;
- the FK is single-column child reference to single-column parent reference;
- `onDelete` is exactly `Restrict`;
- `onUpdate` is `Restrict`, `NoAction`, or unspecified database default;
- the referenced parent key is treated as immutable by application policy;
- referenced parent rows are applied before any local insert, local update, or
  incoming merge can use them.

`NoAction` is intentionally not accepted for `onDelete`: the delete must fail
immediately rather than being deferrable to transaction end. `Cascade`,
`SetNull`, and `SetDefault` are forbidden because they can physically delete or
mutate synced rows without CRDT tombstones or field HLCs.

This exception does not make the reference table offline-first. Creating,
renaming, deleting, or otherwise syncing reference rows is outside CRDT. The
server authors reference data, and clients cache the latest server snapshot or
delta before CRDT merge.

This exception also does not expand the global unique-index exception. A unique
index involving a FK to a protocol-provisioned reference table is
application-level uniqueness and must include `spaceId` unless another explicit
policy is added.

## Reference-data sync phase

The sync protocol must treat server-authoritative reference data as an ordered
precondition for CRDT merge:

1. The sync handshake includes the client's reference-data versions or hashes.
2. The server sends missing reference-data snapshots or deltas before CRDT
   changes that may reference them.
3. The client applies those reference rows to local non-synced tables.
4. Only after the reference-data phase succeeds does the client apply incoming
   CRDT operations.
5. If an incoming CRDT row references missing reference data after that phase,
   the sync fails as a protocol violation. FK projection must not repair it.

Reference data has server-authoritative replacement/delta semantics, not CRDT
semantics. Clients do not author reference rows, and conflicts are not resolved
through HLCs, unique conflict projection, or FK projection.

## Forbidden relations

### Non-synced -> synced

Always forbidden.

A non-synced child has no CRDT row, no space ownership, and no merge history.
If it references a synced parent, then a CRDT soft delete can hide the parent
while the database FK still sees the physical parent row. Delete actions and
visibility checks become incoherent, and the current recorder can also reach
paths that assume the child table has CRDT schema metadata.

### Synced -> other non-synced application table

Forbidden, except for:

- the special `spaceId -> offline_sync_spaces.id` relation;
- the protocol-provisioned reference-table relation above.

The apparent safe use case is an app user/auth table, because that table is
server-authoritative and must exist before offline data can be synced. That can
fit the protocol-provisioned reference-table rule only when user rows are
provisioned by the sync reference-data phase and never deleted while synced rows
reference them. If account deletion must erase synced data, it should not rely
on a direct app-user FK cascade. A direct unrestricted FK from synced rows to a
non-synced table is unsafe:

- merge inserts and updates cannot project or repair missing non-synced
  parents;
- database FK failures become raw merge failures, not deterministic CRDT
  projection;
- deleting the non-synced parent with `CASCADE`, `SET NULL`, or `SET DEFAULT`
  can change synced child rows without CRDT tombstones or field HLCs;
- `NoAction` is not strict enough for this boundary because it can be
  deferrable.

The app-user relation should be modeled outside synced domain rows. Account
deletion should revoke the user and purge the user's `OfflineSyncSpace`, not rely on
arbitrary application FKs into synced data.

### Synced -> package metadata table other than `offline_sync_spaces`

Forbidden. Domain rows must not reference CRDT metadata internals such as nodes,
schema rows, field rows, tombstones, or ownership violations.

### Non-synced -> package metadata table

The only supported target is `public.offline_sync_spaces.id`. Each foreign
key uses one integer column, with the delete actions described above.

## Space purge semantics

Deleting a space is a terminal GDPR/account-erasure operation, not a CRDT
operation.

A safe purge workflow is:

1. Revoke the account or space so no new sync session can start.
2. Mark the space UUID as deleted, or otherwise make auth reject future
   `getOrCreate(uuidSpaceId)` attempts for that UUID.
3. Clear local references that block deletion. For a deferred `NoAction`
   reference, the app can do this later in the same purge transaction.
4. Delete the space row. The database clears local `SetNull` references and
   cascades deletion to:
   - synced domain rows owned by the deleted space and local rows with a
     `Cascade` reference to that space;
   - `crdt_nodes` for that space;
   - `crdt_data_rows` for that space;
   - row fields, tombstones, and FK projection rows through their existing
     metadata cascades.
5. Delete or anonymize diagnostics that intentionally outlive metadata
   cascades, such as durable ownership violation rows. Those rows store
   denormalized table names and space UUIDs only; they do not reference
   purged metadata through foreign keys.

If an old offline client later reconnects with data for a purged space, sync
must fail with a terminal "space deleted/reset required" response. The server
must not recreate the space and must not accept the old CRDT chain, or erased
data can be resurrected.

Synced rows with `spaceId == null` are not affected by space purge. They are
application-owned orphan/admin rows and remain outside CRDT.

## Initialize validation

`initialize()` must inspect all generated table definitions and classify every
foreign key by child and parent table class.

Validation rules:

- `synced -> synced`: allowed only when the existing FK invariant support can
  handle the FK shape.
- `non-synced -> non-synced`: ignored.
- Synced tables require the cascading `spaceId` ownership relation. Non-synced
  tables may use the local space reference and delete actions described above.
- `synced -> protocol-provisioned reference table`: allowed only when the
  reference-data sync phase is implemented, the parent table is declared as
  protocol-provisioned reference data, and the relation matches the exact
  allowed shape above. Without that protocol support, reject it even when the
  FK uses `onDelete=Restrict`.
- every other `synced <-> non-synced` or `domain <-> package metadata` FK:
  fail initialization with an error naming the offending constraint.

The error message should explain the allowed alternatives:

- make both tables synced;
- make both tables non-synced;
- remove the relation;
- use the future reference-data sync phase with `onDelete=Restrict` for
  immutable server-authoritative reference data;
- for account deletion, use the package-owned space purge relation instead of
  an application FK.

## Tests

The implementation issue should add schema/initialize tests for:

- accepting `spaceId: int?, relation(parent=offline_sync_spaces,
  onDelete=Cascade)` on every synced table;
- rejecting `sync -> non-sync` restricted reference-table FKs with
  `onDelete=Restrict` while the reference-data sync phase is absent;
- accepting `sync -> non-sync` protocol-provisioned reference-table FKs with
  `onDelete=Restrict` after the reference-data sync phase is implemented;
- applying reference-data deltas before CRDT merge when incoming rows reference
  those rows;
- failing sync as a protocol violation when incoming CRDT rows reference
  missing reference data after the reference-data phase;
- rejecting `non-sync -> sync`;
- rejecting `sync -> non-sync` application FKs with `NoAction`, `SetNull`,
  `SetDefault`, and `Cascade`;
- rejecting global unique indexes over protocol-provisioned reference FK
  columns unless the index includes `spaceId`;
- rejecting synced domain relations to package metadata tables other than
  `offline_sync_spaces`;
- accepting multiple named local space references and requiring a nullable
  referencing column for `SetNull`;
- purging local `Cascade` rows only with their owning space and keeping them off
  other replicas;
- preserving orphan rows with `spaceId == null` across space purge;
- deleting a space removes owned domain rows and CRDT metadata for that space;
- stale clients for a purged space cannot recreate the space or sync old data.
