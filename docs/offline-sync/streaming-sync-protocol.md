# Streaming sync protocol

Finite and continuous synchronization use the same bidirectional streaming endpoint. Client and server must use the same protocol; this experimental package does not negotiate an older wire format. A client can be on an older version of the synchronized schema, as described in [Older versions of the application](#older-versions-of-the-application).

Databases written by earlier versions can't be upgraded in place. The generated migration drops the field and tombstone metadata and leaves existing rows at revision 0, which is never sent. Start from empty client and server databases.

## Initialization and permissions

Each peer sends `Connect` with its replica epoch, schema hash and space grants, followed by per-space `SinceRevision` receipts. The follower sends its own first, and the authoritative peer answers once it knows the follower's schema. A receipt identifies the sender epoch and the highest completely applied revision from that sender. The durable local node UUID is the replica epoch; recreating a database creates a new epoch. A sender ignores receipts for other epochs and rejects a receipt beyond its own committed revision. The server supplies authoritative grants. A follower's cached grants never authorize access on the server.

Restoring a backup or replacing replica state must assign a fresh replica epoch. Create a new local clock node while preserving the UUIDs of previously authored facts; do not rewrite historical author identities. Reusing an epoch after rolling back committed state invalidates both receipts and immediate-source provenance. The future-cursor guard runs when a space is captured for sending; it is not a restore detector for read-only spaces or for a restored revision that has already caught up numerically.

Immediate peer identities are interned once per connection as `(authenticated user UUID, replica epoch)`. Receipts also belong to a space. Payload author IDs describe CRDT ordering and never establish immediate-peer knowledge or delivery completeness.

The authoritative peer sends `Ready` right after its grants and initial cursors. Continuous followers advertise readiness after initialization. A finite follower prepares its upload before sending `Ready`, allowing readiness and the upload to arrive together. Incoming batches require peer readiness and the expected batch identifier.

The server checks write permission after merge admission, inside the transaction, and locks the membership row until the merge commits. Trusted replication into a follower can update a locally read-only space.

## Older versions of the application

An application can keep syncing with a server on a newer version when every change since its version is additive: nothing the application already has depends on what was added. `findBreakingSyncChanges` in `serverpod_database` holds the rule, and `create-migration` reports it. [Schema changes with offline sync](../design/offline_sync_schema_changes.md) explains it.

When a follower announces a hash other than the current one, the server reads the definitions stored with its migrations, from the newest to the oldest, until one has that hash or a change isn't additive. It answers an accepted follower with the follower's own hash, because a follower compares the hash it receives with its own. It answers a refused one with the current hash and then fails, so both sides report the mismatch. The follower never accepts another hash.

For the rest of the session, the server translates at its boundary:

- A capture leaves out every fact about the tables and columns that the follower doesn't have. No fact that it sends refers to one it left out. An insertion still carries the complete row, and the follower ignores the fields it doesn't know.
- A merge doesn't touch the columns that the follower doesn't have when it inserts an existing row again, as a restore does.

**Catching up:** A receipt can't tell that something was left out below it. The server stores the hash that each follower first announced, and per space, the hash through which it last completed a catch-up. When a follower announces another hash than the stored one, each capture for the space also carries every fact about the tables and columns that the stored version lacks, whatever the receipt says. This includes values without a field record, unless they equal the one that adding the column gave the follower's rows. The server stores the new hash when the follower acknowledges such a batch. Until then every batch repeats these facts, because a later batch can hold the deletion of a row that only they contain.

A follower from before the server stored hashes had the server's version when it last synchronized, so it has every fact since. It only lacks the values that the server's own migrations generated, such as for the default `now`. The server sends those once.

If the server no longer has the definition of the stored hash, it sends every row and every value that a migration could have added. The follower ignores what it already has.

**Unwritten columns:** A column without a field record takes the clock of its row. In an application that updates, that clock can be newer than a value that others wrote to the new column. When reconciliation adds a column to a table, it therefore records clock zero for it in every existing row, with revision 0, which is never sent. Any fact about the column wins over that record. Restoring a row or saving a whole one keeps the record of each column whose value doesn't change. The server doesn't need these records, because it already has every accepted fact. An insertion names in `unwrittenColumns` the columns whose record is older than the row. A receiver that has the row leaves their values alone. One that doesn't takes the values, and lets a fact about these columns in the same batch win. It keeps no record of its own, so the values count as written with the row from then on.

## Independent transfer and durable acknowledgement

A space has a monotonically increasing, replica-local revision. Effective authored fact changes in an atomic space transaction share its next revision, allocated while holding the space lock. Insertions, field values and tombstones each carry their own revision and immediate source peer. A mixed row can therefore contain both locally authored and received facts. Projection does not turn projected values into authored facts, and a no-op replay does not allocate another revision or change provenance.

A sender captures the committed space bound, pending fact metadata and authored values in one repeatable-read snapshot. It selects facts after the receiver's receipt and omits facts durably sourced from that immediate peer. A complete capture covers every effective fact through its bound, including late relayed changes with older author HLCs. HLC maxima remain causal and reporting metadata; they are not delivery checkpoints.

The sender emits numbered `MergeChunk` frames and an `EndOfBatch` carrying the same batch identifier and captured revision for each space whose facts were sent. Each direction permits one outstanding batch. A control reader continues receiving while the serial merger applies a complete incoming batch.

The receiver merges each space's data and sender-epoch receipt in the same transaction. It emits `Committed` only after every accepted space in that batch has committed, naming in `skippedSpaces` any space of the batch it no longer accepts, such as a grant revoked while the batch was in flight. The sender advances the corresponding session cursors, and reports sent changes, only on the matching acknowledgement and only for the spaces it does not name. A lost acknowledgement is safe: reconnect advertises the already committed receipt. Cancellation before commit rolls back both facts and receipt. No database transaction spans a peer acknowledgement or idle stream wait.

When a complete capture contains no facts for a space, the sender may advance only that space's in-session scan cursor. Every skipped fact was either below the acknowledged cursor or durably sourced from that peer. Continuous sync sends no empty batch for this scan, including when another space has data. Reconnect conservatively recaptures from the durable receipt. Finite sync still sends its completion boundary, which can have an empty receipt list. There is no encoded-fact echo cache. A duplicate received from a different peer can be returned once; its unchanged revision and the next durable receipt prevent a repeating cycle.

## Finite completion

A finite follower sends one upload with `finalForOnce: true`. After the server commits that upload, the server captures and sends its final download boundary. An already complete upload being applied can defer a redundant server capture; partial uploads and continuous sessions still permit both directions to progress.

The follower finishes once its upload has been acknowledged and it has applied the final download. It sends the download acknowledgement before closing its output. The server finishes when it receives that acknowledgement. There is no additional final-confirmation frame. Concurrent writes beyond those captured boundaries belong to a later synchronization.

## Continuous wakeup and cleanup

Local tracked commits notify subscribed streams after the transaction succeeds. Notifications coalesce capture work and carry no checkpoint authority. A shared periodic scan compares durable space revisions and membership across subscribed streams. Every tracked write changes the revision, including received facts older than the greatest HLC. Recovery records a locally announced revision only after successful notification, still wakes for an unknown initial baseline, and joins scans borrowing a closing stream's session. Revisions never authorize checkpoint advancement. A [commit-hint transport](commit-hints.md), Serverpod's message central by default, wakes streams across processes sooner when Redis is enabled; periodic recovery remains enabled for lost notifications and membership changes.

Cancellation signals the active merge's native rollback and waits for SQL and callbacks to settle before releasing the session. An executing SQL statement is not forcibly interrupted, and cancellation cannot undo a transaction already committing.

## Memory limits

After capture, acknowledgement bookkeeping retains only each space's captured revision and maximum callback clock, allowing consumed frames to release row payloads. The captured revision advances delivery progress only after the matching acknowledgement. Callback clocks report committed facts and do not control delivery.

The implementation buffers complete outbound snapshots and incoming batches. One outstanding batch limits protocol concurrency, not bytes or peak backlog memory. Any future storage bound must preserve complete snapshot enumeration and durable checkpoint correctness.
