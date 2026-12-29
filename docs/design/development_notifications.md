# Local development desktop notifications

When an agent runs `serverpod start`, the developer may never see its terminal.
The CLI can deliver existing `session.alert(...)` messages as desktop
notifications, including email registration, password-reset, and OTP-login codes.
Normal terminal alerts and authentication behavior remain unchanged.

## Opt-in

Configure the CLI in the server package's `pubspec.yaml`:

```yaml
serverpod:
  enable_development_notifications: true
```

An absent setting or `false` disables notifications. An invalid value logs a
warning and disables notifications without interrupting the server restart. The
server pubspec template enables them for new server and fullstack projects;
existing projects and upgrades keep their configuration. Restart the server after changing the setting: the
runner reads it each time it launches a child.

All implementation lives in `serverpod_cli`. Neither `serverpod`,
`serverpod_shared`, nor an auth module has notification-specific code. Existing
servers need only support the normal `session.alert` log metadata. There is no
new event protocol, capability, server environment variable, or code endpoint.

## Delivery boundary

The owning runner listens to its child server's existing live VM log stream.
A log event with `metadata: {alert: true}` is displayed using the project name
as its title and the alert's existing text as its body. The TUI's `<copyable>`
markup is removed for display. Ordinary logs do not trigger notifications.

Delivery requires the explicit project opt-in and a `development` launch mode.
The CLI disables it in CI and SSH sessions. Attach clients, log history, replay,
and Flutter VM events are not connected to the notification handler. A disposed
handler drops pending work and ignores late events from its former child.

The CLI does not inspect the HTTP peer, Host, Origin, forwarding headers,
configured public host, or server-side run-mode overrides. A remote request may
cause an alert on the developer's desktop; it does not receive the notification
or its contents. Notification delivery is a local presentation choice, not an
authentication shortcut or a mechanism for authorizing requests. Production email
delivery and verification remain the responsibility of the unchanged auth code.

## Platforms and lifecycle

| Host | Command | Notes |
| --- | --- | --- |
| macOS | `/usr/bin/osascript` | Plain `display notification`; text passed as arguments. |
| Windows | Windows PowerShell / WinRT toast | Uses the installed PowerShell sender identity; JSON input, XML text nodes. |
| WSL | Windows PowerShell through interop | Finds Windows drive mounts even when Windows is missing from PATH. |
| Linux desktop | `notify-send` | Requires the utility and a desktop notification service. |

Platform commands share a `DesktopNotificationCommand` base, with separate macOS,
Windows, and Linux implementations. Each implementation owns its eligibility
rules; the resolver tries them in that order and returns the first supported
command. WSL reuses the Windows implementation, which takes precedence over a
Linux display when Windows PowerShell is available.
`DesktopNotifier` owns process execution, deadlines, and disposal for every
platform.

No shell interprets alert text. After copy markup is removed, long bodies are
truncated to a preview of at most 1024 UTF-16 code units including an ellipsis,
without splitting a surrogate pair. Alerts containing control characters other
than tabs and newlines are rejected. Helper output is drained without
logging codes. Helpers have an eight-second deadline and are terminated on child
teardown. While one runs, only the newest pending alert is retained.

OS policy may hide banners or disable notifications. Failure never changes auth
responses. Codes may remain in OS history or previews. Windows requests one-minute
expiry; other platforms apply their own retention policy. Notifications never
extend code validity or remove existing log copies.

Initial manual probes confirmed macOS, native Windows, and WSL delivery. The
Windows sender label remains Windows PowerShell. A real Ubuntu desktop remains
to be verified. No permission prompt appeared on the tested Mac; fresh-account
behavior was not established. Copy actions are not implemented: an unregistered
PowerShell listener did not receive Notification Center activation in the probes.

CLI tests cover alert delivery, launch exclusions, queue and restart behavior,
configuration defaults rendered from the templates, and native helper commands.
Subprocess tests exercise data transport, errors, deadlines, and disposal. The
existing server alert format and auth callbacks are unchanged by this feature.
