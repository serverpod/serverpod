# Local development authentication notifications

When an agent runs the server, the user may never see its terminal. The local
runner can also deliver email verification codes as desktop notifications, while
keeping the existing terminal alerts and normal code verification.

## Opt-in and compatibility

The opt-in belongs to the CLI, under `serverpod` in the server package's
`pubspec.yaml`:

```yaml
serverpod:
  enable_development_notifications: true
```

Omitting the setting (or setting it to false) preserves existing behavior. New
project templates explicitly enable it, including projects without a Flutter
app. The runner reads it when launching each server child; restart the server
after changing it.

The CLI consumes existing `session.alert(...)` messages, including the official
email callback's registration, password-reset, and OTP-login alerts. The email
configuration and callback need no notification-specific code. Custom callbacks
using `session.alert` receive the same behavior; ordinary `session.log` entries
do not. The desktop title uses the project name, and the body preserves the alert
wording with the TUI's `<copyable segment>` markup removed.

There is no widget in the Flutter application, authentication bypass, fixed code,
public code endpoint, new native dependency, or companion application.

## Activation boundary

All of these must hold before the runner displays a desktop notification:

- The CLI project configuration opts in and the runner selects `development`.
- The actual Serverpod instance runs in `development`. A configuration override
  cannot enable notifications in a production instance.
- The configured API public host is a literal loopback address or `localhost`.
- The session has a request whose actual socket peer is loopback. Forwarding
  headers are never used as proof of a local client.
- The request URL and a single Host header identify the same loopback host and
  listener port. Wildcard bind addresses and localhost-looking domains fail.
- Any Origin is a single HTTP(S) loopback origin without credentials, a path,
  query, or fragment. An absent Origin supports native clients; `null` does not.
- No `Forwarded`, `X-Forwarded-*`, or `X-Real-IP` header is present.
- The process has a valid ephemeral capability supplied by its local runner.

The runner creates a fresh capability for each child process and only consumes
live alerts with that capability. It clears inherited capabilities when disabled,
outside development mode, in CI, and in SSH sessions. Staging and production
continue ordinary email delivery; test mode continues logging.

Loopback does not prove how traffic reached the machine. A transparent tunnel
that rewrites all context to look local cannot reliably be detected by Host or
Origin checks. These guards prevent accidental remote use; they are not a
security boundary against other processes already running as the developer.
Remote development, containers or WSL networking that presents a non-loopback
peer, and non-local device testing keep the normal email/log workflow.

## Transport and delivery

`Session.alert` keeps its existing `ext.serverpod.log` event and `alert: true`
metadata. A small, generic session helper adds a runner capability to the metadata
only after validating the actual server mode and request context. The CLI cannot
perform those checks from message text: socket peer, Host, and Origin are only
available in the server session. No additional auth-specific event or code payload
is emitted.

The owning runner consumes this metadata directly from the child's live VM event
stream and strips the capability before recording or forwarding the log entry.
The existing terminal alert, history, and attach behavior remain available, but
attach clients, snapshots, replay, and Flutter events cannot deliver notifications.
Older servers without the eligibility metadata continue to log normally without
notifications. Metadata is not written to the session log database.

Platform commands use existing OS facilities:

| Host | Command | Notes |
| --- | --- | --- |
| macOS | `/usr/bin/osascript` | Plain `display notification`; text passed as arguments. |
| Windows | Windows PowerShell / WinRT toast | Uses the installed PowerShell sender identity; JSON input, XML text nodes. |
| WSL | Windows PowerShell through interop | Finds Windows drive mounts even when Windows is missing from PATH. |
| Linux desktop | `notify-send` | Requires the utility and a desktop notification service. |

No shell interprets user data. Helper output is drained without logging codes.
Subprocesses have an eight-second deadline and are terminated on child teardown.
Alert bodies are limited to 1024 characters and reject control characters other
than tabs and newlines. While a helper runs, only the newest pending notification
is retained. OS policy can hide banners or disable notifications; failures never change auth responses.
Codes may remain in OS history or previews. Windows requests one-minute expiry;
other platforms apply their own retention policy. Code validity still comes from
the auth provider and is never extended by a notification.

The initial manual probes confirmed Notification Center delivery on macOS,
Windows-native Dart, and Linux Dart through WSL. The production helper was also
verified through a real guarded email callback and VM event, including a Windows
localhost HTTP request into the WSL server. Windows history retained the exact
payloads, including Unicode text sent by native Windows Dart. A real Ubuntu
desktop remains to be verified. No permission prompt appeared on the tested Mac; this does not
establish first-use behavior for a fresh account. Copy actions are not implemented.
The Windows sender label remains Windows PowerShell. Tests of an unregistered PowerShell click listener did not receive
Notification Center activation; adding reliable click-to-copy would require a
separate activation and lifecycle design.
