# Diagnostic and mechanism probes

These tools complement the [scale and round harness](SCALE.md). Their results
answer narrower questions than a capacity run. Build every compared client and
server from the workspace's `pubspec.lock` and retain source identities with each
comparison.
Credentials come from `BENCHMARK_SECRET` and must stay out of shared artifacts.

| Tool | Measurement and limits |
| --- | --- |
| `tool/network_probe.dart API_URL OUTPUT_JSON` | Sixteen fresh HTTP control and WebSocket connections in alternating order. The HTTP request is a database-free benchmark control, not an HTTP sync protocol. Setup and ping observations are not `syncOnce` timings. Partial failures are retained. |
| `tool/transport_probe.dart API_URL OUTPUT_JSON` | Fresh WebSocket setup and four pings on each connection, with cleanup. DNS, TLS and runtime caches are not cleared. |
| `tool/profile_rounds.dart EVIDENCE_DIRECTORY LABEL` | Joins sampled rounds to explicit authored row/writer, request and batch identities on one server clock. Requires complete collector sequences and rejects negative or inconsistent partitions without clamping. The receipt names the client and server event artifacts. |
| `tool/profile_retained_batch.dart OUTPUT_DIRECTORY LABEL ROWS PAYLOAD_BYTES` | Starts the retained-batch probe on the same Dart SDK with a loopback VM service, collects post-GC live heap at seeded, held-ACK, acknowledged and closed barriers, then stops its owned process. Held payload savings are separate from peak capture memory, RSS and capacity. |

Local addresses, VM-service tokens, source paths, deployment identities and
configuration can occur in raw diagnostic files. Remove them before publishing
an evidence set while preserving sample values and consistent instance aliases.
