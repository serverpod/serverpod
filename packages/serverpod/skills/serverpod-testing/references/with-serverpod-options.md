# `withServerpod` options

Reference for the [Serverpod Testing](../SKILL.md) skill. The generated test tools file documents the same options in its doc comments.

| Option | Default | Description |
| ------ | ------- | ----------- |
| `applyMigrations` | `true` | Apply pending migrations on start |
| `beforeServerpodStart` | `null` | Called with the Serverpod instance before it starts, for configuration it only accepts before startup |
| `configOverride` | - | Override loaded server config for tests |
| `databaseInterceptor` | `null` | Replace the default database for each session |
| `enableSessionLogging` | `false` | Enable session logging |
| `ephemeralDatabase` | `true` | Own empty database per group, created on start and dropped after. `false` uses the configured database and leaves it in place |
| `experimentalFeatures` | `null` | Experimental features to enable for the tests |
| `rollbackDatabase` | `afterEach` | When to rollback (afterEach, afterAll, disabled) |
| `runMode` | `ServerpodRunMode.test` | Run mode (test, development, etc.) |
| `runtimeParametersBuilder` | `null` | Override global runtime parameters for the tests |
| `serverDirectory` | `Directory.current` | Directory that `config/` and `migrations/` are resolved against |
| `serverpodLoggingMode` | `normal` | Logging mode |
| `serverpodStartTimeout` | `120s` | Timeout for Serverpod startup |
| `testGroupTagsOverride` | `['integration']` | Tags for the test group |
| `testServerOutputMode` | `normal` | Control stdout/stderr from the test server |

Pass `serverDirectory` when the test isolate's working directory is not the server package root (for example when running tests from a workspace parent directory), so config and migrations are still found.

## DB connection limits

Each `withServerpod` group starts its own Serverpod instance, with its own connection pool, in its `setUpAll`. With many test files running at once, DB connections can exceed the database's limit. Fix: raise the DB limit, or run fewer files at once with `dart test --concurrency=<n>`.
