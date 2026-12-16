# Commit hints between server processes

Continuous streams on the process that commits a write already wake immediately. A stream on another process discovers that write through durable recovery polling unless a commit-hint transport reaches it. Hints remove that polling wait; they do not replace database serialization, membership checks, complete captures or committed acknowledgements.

## Default: Serverpod's message central

`initializeOfflineSync` installs `MessageCentralSyncCommitHints` unless `commitHints` says otherwise. It posts each commit's space revisions on one message central channel with Serverpod's default scope, so the same code runs with and without Redis:

- **With Redis enabled**, every server process subscribed to the channel receives the hint. Configure Redis as for any Serverpod cluster; nothing else is needed.
- **Without Redis**, the message central delivers within the process only, so other processes keep finding commits through recovery polling.

Each transport tags its messages with a random origin and drops its own, which Redis also sends back to the publisher. Same-process streams therefore never wake twice: their wakes stay in-process and immediate, with or without Redis. Delivery is best-effort; a publication Redis does not accept is dropped and logged once until publishing succeeds again.

## Turning hints off

Pass `OfflineSyncCommitHints.none` to install no transport, for example when Redis serves other purposes but hints are unwanted:

```dart
pod.initializeOfflineSync(
  syncTables: syncTables,
  commitHints: OfflineSyncCommitHints.none,
);
```

## PostgreSQL alternative

For deployments with several server processes and no Redis, `PostgresSyncCommitHints` uses PostgreSQL `LISTEN`/`NOTIFY` instead. Passing it replaces the default; only one transport runs at a time. Configure it once when initializing the server, using its resolved database configuration:

```dart
final pod = Serverpod(
  args,
  Protocol(),
  Endpoints(),
  databaseInterceptor: offlineSyncDatabaseInterceptor,
);

pod.initializeOfflineSync(
  syncTables: syncTables,
  commitHints: PostgresSyncCommitHints.fromConfig(
    pod.config.database! as PostgresDatabaseConfig,
  ),
);

await pod.start();
```

The hint connection requires session state. Use a direct PostgreSQL endpoint or a session pool. If ordinary queries use a transaction pool, pass its corresponding direct endpoint through `host:` while preserving the other database settings. The library does not infer provider-specific hostnames. For embedded PostgreSQL, resolve/start the database before constructing the transport from its connectivity settings.

Each configured server owns one additional database connection outside its application pool. Publishing uses asynchronous `pg_notify` calls after the original transaction commits. Ordinary same-process notifications still run immediately. The transport carries only space UUIDs and committed integer revisions, coalesces queued revisions by space, caps its pending map at 1024 spaces and sends at most 64 revisions per notification. It does not retain row payloads.

One transport belongs to one Serverpod instance. The instance cancels its subscription and closes the transport on shutdown or replacement. The adapter reconnects independently of request sessions, starting at 250 ms and backing off to 30 seconds. `isConnected`, `connectionChanges` and `droppedRevisions` expose connection and outgoing queue observations; they are not acknowledgements of remote delivery.

## Correctness and failure behavior

A notification is a hint to read current durable state. It cannot grant membership or advance a checkpoint. The normal sender rereads permissions and performs the same complete snapshot capture as before. Database transaction locks still serialize same-space work across processes.

Only the owned transaction wrapper publishes after successful commit. A rollback publishes nothing. Publication failure cannot change a successful database commit into a failed application operation. Caller-owned transactions and writes outside the wrapper remain discoverable through polling.

Notifications can be lost, duplicated or reordered. There is deliberately a gap between committing the write and publishing the hint; a process can die in that gap. Recovery polling remains enabled and compares durable revisions and membership, including after listener reconnection. There is no dependency on successful notification delivery for eventual convergence. Malformed notifications are ignored.

`OfflineSyncCommitHints` also allows an application-supplied transport. Its synchronous `publish` implementation must enqueue best-effort work without awaiting network delivery. Its `changes` stream supplies committed revision hints. It must release its resources when `close` is called.
