# Native watch events with an Offline Sync cache

This implementation uses the released `serverpod_database` and `sqlite_async`
packages. It installs no SQL triggers or notification tables. Native SQLite
notifications remain the only source of watch wakeups.

## What is filtered

A watch listens to its domain dependencies, the CRDT row table, the
schema registry, and the current user's space membership. Domain and schema
events always rerun the query. Membership notifications read the current set of
accessible space IDs and compare them with the membership snapshot used by the
last successful typed query. Each query reads those IDs first and binds that same
set into its root and included-row visibility predicates. It cannot accidentally
observe a later grant that a subsequent revoke would hide from the membership
stream. Notifications during a query remain dirty. Unchanged IDs (including a
role-only change while idle) do not rerun it. This also works for membership writes
through the underlying database.

CRDT row notifications are filtered using semantic effects recorded by Offline
Sync. Visibility is materialized in `CrdtDataRow.visibility`, so watches do not
listen to tombstones: the query never reads them, and every visibility change,
including indirect foreign-key projections, writes the row table. Both direct
visibility updates and projections record their domain owners.

The cache stores a set of affected tables per active transaction and monotonic
committed versions per table. It does not expire entries after a debounce timer.
Completed transaction records are discarded; the bounded table-version map
remains for the context's lifetime.

## Commit and query ordering

`NativeWatchEffects.transaction` registers the transaction before its callback,
seals its effects before returning control to the driver's COMMIT, and publishes
committed versions before removing the sealed record. A native event arriving
before the transaction Future completes therefore still sees the pending set.
Failed transactions discard their sets. Explicit cancellation can leave a
conservative version advance because the public transaction interface does not
report cancellation; it does not publish a watch event or expose rolled-back rows.

Internal transactional writes record their affected tables after the awaited SQL
succeeds, before the owning callback returns and its effects are sealed. Calls
that Offline Sync passes through without tracking go through
`WatchAwareDatabase`, which forwards them to the delegate. It marks direct
metadata writes before calling the delegate because those calls may autocommit
and notify before their Futures complete. A standalone call registers
a sealed, uncertain operation before invoking the delegate and publishes its
uncertainty version when the call finishes. Errors also advance uncertainty:
SQLite conflict modes such as `OR FAIL` may retain earlier row changes. This can
cause an extra rerun, but does not permanently disable filtering.

Each query captures versions before reading and acknowledges that exact snapshot
only after the typed query and included-list loading succeed. Changes during a
query, throttle window, or subscription pause remain eligible. The cache never
waits for an application transaction to finish from inside a watch query.

Owned savepoint helpers checkpoint effects and restore them on rollback. Native
savepoints created directly by application code can leave extra affected tables
in the cache. This is safe: conservative reruns are permitted.

## Coverage boundary and fallback

Ordinary inserts, updates, deletes, merges, and projection rebuilds run inside
Offline Sync's observed transaction boundaries. The shared transaction runner
marks a transaction uncertain unless its caller records every write, so
arbitrary application transaction callbacks are uncertain: they can also use the
raw delegate.
Their uncertainty survives until commit and is acknowledged like a table version.

Typed writes to non-synchronized tables need no effect bookkeeping: their native
notifications already reach dependent watches. Direct writes to `CrdtDataRow`
are the exception because their notifications pass through the metadata filter;
these writes mark their effects uncertain. Direct tombstone writes need nothing:
no watch reads or listens to them.

Raw SQL uses a case-insensitive substring check for the `CrdtDataRow` table name.
Only statements containing it mark their effects uncertain, so ordinary
raw reads and domain writes preserve filtering. Quoted or schema-qualified names
still match. References in reads, comments, and string literals conservatively
match too; this check does not parse SQL or identify which rows changed.

A borrowed transaction's actual commit cannot be observed with the existing ORM
API. Once a tracked mutation, raw SQL naming the CRDT row table, or a direct
typed `CrdtDataRow` write uses a borrowed transaction, metadata filtering is disabled
for the shared context's lifetime. Calls with no transaction use the bounded
standalone-operation lifecycle described above.
It cannot be re-enabled after a timeout: the borrowed transaction might still
be open. Native events continue working normally.

Writes that bypass Offline Sync entirely cannot be detected in memory. If CRDT
metadata can be changed by another isolate, an independent database owner, code
using the underlying database directly, or indirectly through custom triggers or
views whose SQL callers do not name the metadata tables, configure the shared
`OfflineSyncDatabaseContext` with `filterMetadataChanges: false`. Domain-table
and membership events are observed regardless. This is an explicit ownership
contract, not a claim of automatic provenance detection from SQLite table names.

Wrappers over the same delegate or engine context share effects. If two already
active contexts are brought together, both become conservative rather than
losing the versions acknowledged by existing subscriptions.

## Merge results

`mergeChanges` returns an immutable set of domain tables potentially affected by
the committed merge, including indirect projection changes. It does not infer
this set from incoming operation names. Metadata-only and replayed merges return
an empty set. Conservative extra tables are allowed.

`OfflineSyncReceivedMerge.affectedTables`, passed to `onMergeSuccess`, reports
that same set for inbound merges. Events for sent changes carry no tables.
Membership adoption is a separate operation and is not represented as an inbound
row merge.

## Costs and deliberate limitations

Each active watch uses native lightweight notification queries plus the typed
query when eligible. Membership events and eligible typed queries read accessible
space IDs. Binding these IDs adds one read per typed query and SQL proportional
to the number of accessible spaces, without acquiring a write transaction.
Domain writes retain native table-level behavior, so same-value writes and some rolled-back
savepoint notifications can cause extra queries. Domain and metadata events
can also cause separate reruns when throttling is disabled.

`OfflineSyncDatabase` keeps this bookkeeping out of its methods: transactions
and savepoints use the shared context's helpers, and pass-through calls go
through `WatchAwareDatabase`. The tradeoff for avoiding an ORM or driver
extension is reduced filtering precision for unobserved transaction lifetimes
and an explicit configuration for writers that bypass the wrapper.
