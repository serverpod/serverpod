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

The scheduler keeps one next due time per project and, at that time, calls the project's trigger endpoint. That request wakes a pod and asks it to run every due call. On Cloud the scanner is off, so the database is touched only when a call is scheduled or run, and can sleep in between.

### Server side (Serverpod)

- **Cloud flag.** The environment variables that configure the scheduler (its URL and secret) also turn the scanner off: Serverpod Cloud injects them, and when they are present the server registers with the scheduler, exposes the trigger endpoint and does not start the scanner. Without them nothing changes, so self-hosted servers keep the scanner.
- **Registration.** Every write that creates or moves a pending entry (`scheduleFutureCall`, the next occurrence of a recurring call, a retry that moves `time` forward) is followed by a `POST` with the earliest pending `time` in `serverpod_future_call` (one `min(time)` query). It runs after the write commits, in the background with retries, and never fails the user's `schedule` call.
- **Startup resync.** On startup each server sends the earliest pending `time`. This repairs registrations lost while the scheduler was down.
- **Cancelling** is not sent. A trigger for a cancelled call finds nothing to run.

### Trigger endpoint

- Each server exposes an authenticated endpoint that runs due calls once: scan for `time <= now`, claim, run, drain. This is what `runScheduledFutureCalls()` already does for the `maintenance` role.
- The request carries no call name, argument or id. The server reads everything from the database, so a trigger can only start calls that are already due.
- The response returns the next pending `time`, or none, so the scheduler re-arms without a separate registration.
- Every call is still written to `serverpod_future_call` and claimed through `serverpod_future_call_claim`. Duplicate triggers, or a trigger racing the fallback scanner, are de-duplicated by the claim.

### Scheduler side

- Stores one next due time per project, and nothing about individual calls. A registration only moves that time earlier; it moves later only when a trigger response reports the next pending time. This keeps a late registration from another pod from replacing an earlier time with a later one.
- Any incoming request wakes the pod, so the trigger is also the wake-up. The scheduler sends one trigger at the due `time`; on a project scaled to zero, the request waits for a pod to start and then runs the call.
- Load is bounded at one pending wake-up per project, however many calls the project schedules.

### Scanner fallback

The server turns its scanner back on when the scheduler is repeatedly unreachable:

- registrations keep failing after their retries, or the scheduler keeps answering with errors or rate-limit responses;
- a time this server registered is past due by more than a grace period (for example twice the expected cold start) and no trigger has arrived.

The scanner stops again after a successful resync with the scheduler. While it runs, the database cannot sleep, which is the accepted cost of the outage.

### Timing

For each due time the scheduler sends one trigger, at the due time itself. On a project scaled to zero, the call runs late by the cold start of the pod and the database. What this needs:

- **The trigger outlasts a cold start.** The scheduler's request timeout must be longer than the slowest cold start, or the scheduler retries the trigger until a pod answers.

### Other database traffic

Two things still wake the database while a pod is up: the claim heartbeat (once a minute while a call runs), which is fine, and the health check manager, which inserts metrics every minute on `monolith` servers. Whether Cloud keeps health metrics on decides how often the database can actually sleep.

## Security

Both directions are authenticated with a per-project secret that Cloud injects into the server's environment, and both are rate limited. A per-project secret means a leaked key affects one project, and lets the scheduler tell which project is calling.

| Direction | Authentication | Rate limit | Worst case if abused |
| --- | --- | --- | --- |
| Server → scheduler (register, resync) | Bearer service secret; the scheduler maps it to one project and only accepts registrations for that project | Per project, e.g. a token bucket; each project holds one pending wake-up, so storage needs no cap; over the limit returns 429 and the server falls back to its scanner | Extra wake-ups (cold starts) for that project |
| Scheduler → server (trigger) | HMAC signature over endpoint name, body and a timestamp, with a replay window of about 60 s | Per server, small; a trigger while one is running is coalesced | Extra scans; only calls that are already due can run, and each runs once because of the claim |

- The trigger endpoint is publicly reachable, so the signature is its only protection. The server checks the rate limit and then the signature before touching the database, so a flood of forged requests cannot wake the database.
- Secrets rotate without downtime: the scheduler accepts the current and the previous secret during a rotation window.
- The scheduler never sees call arguments or names, only due times.

## Scheduler backend: native future calls

The scheduler is a normal Serverpod application that stores each project's next due time as a native future call, so Cloud dogfoods its own future calls. Firing delay adds directly to every call's lateness, because the trigger at the due time is what runs the call.

- **Firing delay**: up to one scan interval (5 s by default) in the scheduler, plus queueing behind its concurrency limit (default 1, which must be raised).
- **Database**: the scheduler's own database is always on and is written on every registration.
- **Load**: every Cloud project's registrations land on one service and one database, so both need sizing and scaling.
- **Moving a time**: each project has one future call, rescheduled by identifier.
- **Considered and not chosen**: Cloud Tasks (or similar), which fires on its own with no database of ours, at the cost of a new paid dependency.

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
| Project scaled to zero at the due time | The trigger waits for a pod to start | Late by the cold start |
| Pod scaled down while a call runs | Graceful termination gives the call time to finish; past that, the claim goes stale after 3 missed heartbeats and the call runs again | Docs: calls on Cloud must finish within 100 s and be idempotent |
| Two pods start for one call | Both scan or get triggered; the claim lets one run it | None |
| Call cancelled after registration | Wake-up or trigger finds no row | One wasted cold start |
| Retry or recurring occurrence | Server writes the new time, then registers it | None, if registration succeeds; otherwise as "scheduler down" |
| Project redeployed, restored or moved | Startup resync re-registers the earliest pending time | None |
| Project deleted | Scheduler must drop its wake-ups, or the wake fails harmlessly | None |
| Clock skew between scheduler and server | Server decides what is due by its own clock (`time <= now`) | A trigger that arrives early finds nothing due; the server's next-time reply re-arms it |

On recovery, the scheduler fires every wake-up it missed during the outage at once, coalesced per project.

## Rollout

One plan, switched on per project by the Cloud environment flag. A server version without support for the flag keeps its scanner, so old and new versions can run side by side.

1. Serverpod: registration hooks (schedule, recurring, retry), startup resync, trigger endpoint, scanner off when the Cloud flag is set, and the scanner fallback.
2. Scheduler service: a Serverpod app on native future calls.
3. Load-test the scheduler at Cloud's expected peak.
4. Inject the flag for scale-to-zero projects that run a supporting server version; document the 100 s limit and idempotency for Cloud future calls.
5. Turn on database sleep for those projects.
