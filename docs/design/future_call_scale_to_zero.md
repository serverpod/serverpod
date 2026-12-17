# Design: Future Calls with Scale-to-Zero on Serverpod Cloud

## Background

Today a future call only runs if a server process is up and polling the database. With scale-to-zero, nothing is up when the call is due, so the call waits until the next unrelated request wakes the project.

How future calls work in Serverpod now (`FutureCallManager`, `FutureCallScanner`):

- **Scheduling** writes a row to `serverpod_future_call` (name, time, serialized argument, optional identifier, optional recurring `scheduling`, optional retry policy).
- **Scanning**: every server in the `monolith` role runs a scanner that queries for rows with `time <= now` every `scanInterval` (default 5 s). This query alone keeps the database awake.
- **Claiming**: before running a call, a server inserts a row in `serverpod_future_call_claim` inside a repeatable-read transaction, so only one server runs it. While the call runs, the claim gets a heartbeat write every minute; a claim older than three heartbeats counts as stale.
- **After the run**: the entry is deleted, a recurring call (cron or interval) inserts a new row for its next time, and a failed call with a retry policy has its `time` moved forward.
- **Cancelling** deletes rows by identifier.
- The `maintenance` role already runs due calls once and exits (`runScheduledFutureCalls()`: one scan, then drain), which is close to what an external trigger needs.

We will add a Cloud scheduler service that keeps each project's next future call time and triggers the project when it is due, so future calls run on projects with scale-to-zero enabled. The same request runs the due calls, so servers on Cloud stop polling and the database can sleep between calls.

The server writes every call to its own database and sends the project's earliest due time to the scheduler. The scheduler triggers the server, which runs the due calls; on Cloud the scanner stays off unless the scheduler is unreachable.

## Goals and non-goals

### Goals

- A future call on a scale-to-zero project runs within a bounded delay of its scheduled time, without user code changes.
- A project with future calls but no traffic lets its database sleep between calls.
- No change in behaviour for self-hosted Serverpod: the scanner stays on unless the Cloud environment flag is set.
- The database stays the source of truth. The scheduler can be wrong or unreachable and no call is lost, only delayed.

### Non-goals

- Preventing a scale-down while a call runs. Autopilot can start shutting down any pod at any time; we rely on graceful termination instead and document that a future call on Cloud must finish within 100 s.
- Preventing a 0→1 scale-up race (two pods starting for the same call). The claim mechanism already makes the call run once.
- Exactly-once delivery from the scheduler. Delivery is at-least-once; the claim de-duplicates.
- Changing the public future call API.

## Design

The scheduler keeps one next due time per project and, at that time, calls the project's trigger endpoint without waiting for the pod. That request wakes a pod and asks it to run every due call. After the run, the pod reports the project's next due time back to the scheduler, which re-arms from it. On Cloud the scanner is off, so the database is touched only when a call is scheduled or run, and can sleep in between.

### Server side (Serverpod)

- **Cloud flag.** The environment variables that configure the scheduler (its URL and secret) also turn the scanner off: Serverpod Cloud injects them, and when they are present the server registers with the scheduler, exposes the trigger endpoint and does not start the scanner. Without them nothing changes, so self-hosted servers keep the scanner.
- **Next due time.** Registration, resync and the report after a run all send the same value, from one query over `serverpod_future_call`: the earliest `time` of an entry without a live claim, or, for an entry with a live claim, the moment that claim would go stale. The second part makes sure a call left behind by a pod that died mid-run gets another trigger once its claim can be taken over.
- **Registration.** Every write that creates or moves a pending entry (`scheduleFutureCall`, the next occurrence of a recurring call, a retry that moves `time` forward) is followed by a `POST` with the next due time. It runs after the write commits, in the background with retries, and never fails the user's `schedule` call.
- **Startup resync.** On startup each server sends the next due time. This repairs registrations lost while the scheduler was down, and a trigger the platform dropped while the pod was starting: the resync reports a time already past, and the scheduler triggers again at once.
- **Cancelling** is not sent. A trigger for a cancelled call finds nothing to run.

### Trigger endpoint

- Each server exposes an authenticated endpoint that runs due calls once: scan for `time <= now`, claim, run, drain. This is what `runScheduledFutureCalls()` already does for the `maintenance` role.
- The endpoint answers as soon as it has checked the request and started the run; it does not hold the request while the calls run.
- The request carries no call name, argument or id, only a trigger id from the scheduler. The server reads everything from the database, so a trigger can only start calls that are already due.
- **Report.** After the run, the server sends the scheduler the next due time, with the id of the latest trigger it received. A trigger that arrives while a run is in progress is coalesced into it, and its id is the one reported.
- Every call is still written to `serverpod_future_call` and claimed through `serverpod_future_call_claim`. Duplicate triggers, or a trigger racing the fallback scanner, are de-duplicated by the claim.

### Scheduler side

- Stores one next due time per project, and nothing about individual calls.
- A registration only moves that time earlier. Only a report moves it later, and only a report that carries the id of the project's latest trigger; an older report is ignored. This keeps a late registration or a delayed report from replacing an earlier time with a later one.
- A registration or report with a time that has already passed fires a trigger at once.
- Any incoming request wakes the pod, so the trigger is also the wake-up. The scheduler sends one trigger at the due `time` and does not wait for the pod: it waits only for the request to be handed off, with a short timeout. A timeout or a failed hand-off is retried with backoff until the trigger is handed off.
- **Lease.** When it sends a trigger, the scheduler re-arms the project at once to a provisional time, the trigger time plus a lease long enough for a cold start and a typical run. The report replaces it. If the trigger or the report is lost, or the pod dies mid-run, the lease fires and the scheduler triggers again. A run that outlasts the lease gets a redundant trigger, which the running pod coalesces.
- Load is bounded at one pending wake-up per project, however many calls the project schedules.

### Scanner fallback

The server turns its scanner back on when the scheduler is repeatedly unreachable:

- registrations keep failing after their retries, or the scheduler keeps answering with errors or rate-limit responses;
- a time this server registered is past due by more than a grace period (for example twice the expected cold start) and no trigger has arrived.

The scanner stops again after a successful resync with the scheduler. While it runs, the database cannot sleep, which is the accepted cost of the outage.

### Timing

For each due time the scheduler sends one trigger, at the due time itself. On a project scaled to zero, the call runs late by the cold start of the pod and the database. Because the scheduler does not wait for the pod, its request timeout does not depend on cold starts, and a slow cold start does not hold any of the scheduler's capacity.

Two things follow from not holding the request:

- **The platform must deliver a trigger whose sender has left.** If the wake path drops a request whose client disconnected before the pod was up, the pod still starts, and its startup resync makes the scheduler trigger again. That costs one extra round trip, not a missed call.
- **No request is in flight while the calls run.** If the platform scales a pod down by the requests in flight, it may stop the pod mid-run. Graceful termination lets running calls finish within the 100 s limit; calls it cuts off, or due calls not yet started, are picked up by the lease.

### Other database traffic

Two things still wake the database while a pod is up: the claim heartbeat (once a minute while a call runs), which is fine, and the health check manager, which inserts metrics every minute on `monolith` servers. Whether Cloud keeps health metrics on decides how often the database can actually sleep.

## Security

Both directions are authenticated with a per-project secret that Cloud injects into the server's environment, and both are rate limited. A per-project secret means a leaked key affects one project, and lets the scheduler tell which project is calling.

| Direction | Authentication | Rate limit | Worst case if abused |
| --- | --- | --- | --- |
| Server → scheduler (register, resync, report) | Bearer service secret; the scheduler maps it to one project and only accepts requests for that project | Per project, e.g. a token bucket; each project holds one pending wake-up, so storage needs no cap; over the limit returns 429 and the server falls back to its scanner | Extra wake-ups (cold starts) for that project; a forged report can delay that project's calls until the next registration or lease, but needs the project's secret and the latest trigger id |
| Scheduler → server (trigger) | HMAC signature over endpoint name, body and a timestamp, with a replay window of about 60 s | Per server, small; a trigger while one is running is coalesced | Extra scans; only calls that are already due can run, and each runs once because of the claim |

- The trigger endpoint is publicly reachable, so the signature is its only protection. The server checks the rate limit and then the signature before touching the database, so a flood of forged requests cannot wake the database.
- Secrets rotate without downtime: the scheduler accepts the current and the previous secret during a rotation window.
- The scheduler never sees call arguments or names, only due times.

## Scheduler backend: native future calls

The scheduler is a normal Serverpod application that stores each project's next due time as a native future call, so Cloud dogfoods its own future calls. Firing delay adds directly to every call's lateness, because the trigger at the due time is what runs the call.

- **Firing delay**: up to one scan interval in the scheduler, plus queueing behind its concurrency limit. Both are set for the scheduler below.
- **Database**: the scheduler's own database is always on, is written on every registration, and is on the time-critical path: a trigger cannot fire while it is down.
- **Load**: every Cloud project's registrations land on one service and one database, so both need sizing and scaling.
- **Moving a time**: each project has one future call, rescheduled by identifier.
- **Considered and not chosen**: Cloud Tasks (or similar), which fires on its own with no database of ours, at the cost of a new paid dependency.

### What the scheduler needs from Serverpod

Each scheduler future call sends one trigger and re-arms the project's lease. It does not wait for the pod, so it lasts about as long as the hand-off, not a cold start or a run. That keeps the scheduler within what future calls already do well.

#### Configuration only (supported today)

- **A raised concurrency limit.** With the default of 1, triggers due together go out one after another. Since each call lasts only the hand-off, a limit in the tens sends thousands of triggers a second.
- **Scan interval of about 1 s.** The scheduler's database is always on, so frequent scans cost nothing extra and cut the firing delay from up to 5 s to up to 1 s.
- **A retry policy on the trigger future call** with backoff, for a hand-off that timed out or failed. A trigger that was handed off and then lost is covered by the lease instead.

#### Serverpod changes: none required

Holding the trigger for a cold start and a run would have needed three changes, which short trigger calls make unnecessary:

- **Configurable claim heartbeat.** The heartbeat interval is fixed at 1 minute (`FutureCallConfig` does not expose it), so a call lost with a crashed pod is retried after about 3 minutes. A trigger call is now only in flight for the hand-off, so a scheduler crash rarely catches one. Worth adding later if the load test shows otherwise.
- **Rescans skip calls already dispatched.** A scan returns every due entry, including those still queued or running, because an entry is deleted only after its run, and today's only guard is skipping the scan while the concurrency limit is reached. Duplicates fail at the claim, so nothing runs twice. With short calls, few entries are in flight when the next scan runs, so the wasted claim attempts stay small.
- **Graceful shutdown covering a whole trigger.** Draining a scheduler pod now waits only for hand-offs in progress.

#### Deployment

- At least two scheduler replicas. Claims make it safe for several replicas to scan the same database.
- A highly available Postgres for the scheduler, since it is on the time-critical path. A failover pause delays every trigger due during it.
- Alerts on lateness, measured as trigger time minus due time, and on the scheduler's backlog of due entries.

### Load test

Run the scheduler under generated load, scaled to Cloud's expected peak:

1. **Lateness**: p50, p99 and max between the due time and the wake-up or trigger arriving, at 1k, 10k and 100k projects.
2. **Registration throughput**: sustained and burst requests per second before latency or errors rise (a burst = many projects scheduling at the same moment, e.g. on the hour).
3. **Thundering herd**: many wake-ups due at the same second (cron at `0 * * * *`).
4. **Recovery**: how fast missed wake-ups fire after the scheduler is down for 5 minutes.
5. **Cost**: monthly cost at the measured peak, including the scheduler's always-on database.

## Failure modes

In every case below the call is delayed, never lost, because the database row stays until the call has run.

| Situation | What happens | Effect on the call |
| --- | --- | --- |
| Scheduler down when a call is scheduled | Registration retries in the background; after repeated failures the server turns its scanner back on | Runs on time if a pod is up; otherwise at the next wake-up or startup resync |
| Scheduler down at wake or trigger time | Nothing wakes the project | Runs when the project next starts (user traffic, or the scheduler's catch-up after recovery) |
| Project scaled to zero at the due time | The trigger wakes a pod; if the platform drops the trigger while the pod starts, the startup resync reports a past time and the scheduler triggers again | Late by the cold start |
| Trigger or report lost | The lease fires and the scheduler triggers again | Late by up to the lease |
| Pod scaled down while a call runs | Graceful termination gives the call time to finish; past that, the claim goes stale after 3 missed heartbeats, and the lease and the next due time bring a trigger once it can be reclaimed | Docs: calls on Cloud must finish within 100 s and be idempotent |
| Two pods start for one call | Both scan or get triggered; the claim lets one run it | None |
| Call cancelled after registration | Wake-up or trigger finds no row | One wasted cold start |
| Retry or recurring occurrence | Server writes the new time, then registers it | None, if registration succeeds; otherwise as "scheduler down" |
| Project redeployed, restored or moved | Startup resync re-registers the next due time | None |
| Project deleted | Scheduler must drop its wake-ups, or the wake fails harmlessly | None |
| Clock skew between scheduler and server | Server decides what is due by its own clock (`time <= now`) | A trigger that arrives early finds nothing due; the server's report re-arms it |

On recovery, the scheduler fires every wake-up it missed during the outage at once, coalesced per project.

## Rollout

One plan, switched on per project by the Cloud environment flag. A server version without support for the flag keeps its scanner, so old and new versions can run side by side.

1. Serverpod: registration hooks (schedule, recurring, retry), startup resync, trigger endpoint, report after a run, scanner off when the Cloud flag is set, and the scanner fallback.
2. Scheduler service: a Serverpod app on native future calls, configured and deployed as in "What the scheduler needs from Serverpod".
3. Load-test the scheduler at Cloud's expected peak.
4. Inject the flag for scale-to-zero projects that run a supporting server version; document the 100 s limit and idempotency for Cloud future calls.
5. Turn on database sleep for those projects.
