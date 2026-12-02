/// Internal metadata on session alerts for the local development runner.
library;

/// Per-process capability supplied by the runner, never project configuration.
const developmentNotificationTokenEnv =
    'SERVERPOD_DEVELOPMENT_NOTIFICATION_TOKEN';

/// Alert metadata set only after the server validates development request context.
/// The runner removes it before retaining or forwarding the log entry.
const developmentNotificationTokenMetadata = 'developmentNotificationToken';

/// Whether [token] has the runner's capability format.
bool isValidDevelopmentNotificationToken(String token) =>
    token.length == 64 && RegExp(r'^[a-f0-9]{64}$').hasMatch(token);
