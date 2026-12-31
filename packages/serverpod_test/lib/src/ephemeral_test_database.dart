import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_database/embedded.dart';
import 'package:serverpod_shared/serverpod_shared.dart' show PasswordManager;
import 'package:serverpod_test/src/test_database_manager.dart';

/// An ephemeral database for a test group or suite.
///
/// Backends differ: PostgreSQL is created empty on the project postmaster;
/// SQLite records a per-group file path (the file appears when the server
/// migrates, or starts as a copy of a migrated template). Callers apply
/// schema and decide whether to [drop].
abstract interface class EphemeralTestDatabase {
  /// Identifier for this instance (PostgreSQL database name, or the token
  /// embedded in the SQLite file name).
  String get name;

  /// Tears down this database: `DROP DATABASE` for PostgreSQL, or deleting the
  /// SQLite file and its WAL/SHM/journal sidecars.
  Future<void> drop();

  /// Provisions an ephemeral database for the project's configured backend.
  ///
  /// - PostgreSQL: creates an empty database on the (embedded) postmaster.
  /// - SQLite: returns a handle for the per-group file path used later by
  ///   [drop]. Nothing is created here unless [migratedWith] is given, in
  ///   which case the file starts as a copy of a template migrated once per
  ///   isolate.
  /// - No database / unsupported config: `null`.
  ///
  /// The embedded postmaster, when used, is left running for other suites in
  /// the same process.
  ///
  /// [serverDirectory] is the server package root used to load
  /// config/passwords and to resolve relative paths. [configOverride] matches
  /// [Serverpod]'s override hook and is applied before reading the database
  /// config (still without any per-test name swap).
  ///
  /// [migratedWith] is the project's serialization manager. When given, a
  /// SQLite file starts as a copy of a file migrated once per isolate, so the
  /// server's start finds the latest migration applied and only verifies it.
  static Future<EphemeralTestDatabase?> create({
    required String runMode,
    required String databaseName,
    required Directory serverDirectory,
    ServerpodConfig Function(ServerpodConfig)? configOverride,
    DatabaseSerializationManager? migratedWith,
  }) async {
    final database = resolveProjectDatabaseConfig(
      runMode: runMode,
      serverDirectory: serverDirectory.path,
      configOverride: configOverride,
    );
    return switch (database) {
      PostgresDatabaseConfig() => _PostgresEphemeralTestDatabase.create(
        database: database,
        databaseName: databaseName,
        serverDirectory: serverDirectory,
      ),
      SqliteDatabaseConfig() => _SqliteEphemeralTestDatabase.create(
        database: database,
        databaseName: databaseName,
        serverDirectory: serverDirectory,
        runMode: runMode,
        migratedWith: migratedWith,
      ),
      _ => null,
    };
  }

  /// Loads the project's database config the way [Serverpod] would (run mode,
  /// passwords, and an optional [configOverride]) but without any per-test
  /// name swap, so the shared postmaster is launched against the project
  /// database.
  static DatabaseConfig? resolveProjectDatabaseConfig({
    required String runMode,
    String? serverDirectory,
    ServerpodConfig Function(ServerpodConfig)? configOverride,
  }) {
    final passwords = PasswordManager(runMode: runMode).loadPasswords(
      serverDir: serverDirectory,
    );
    var config = ServerpodConfig.load(
      runMode,
      null,
      passwords,
      serverDir: serverDirectory,
    );
    config = configOverride?.call(config) ?? config;
    return config.database;
  }

  /// Per-group SQLite file path derived from [original] by inserting
  /// [databaseName] (e.g. `db/test.db` → `db/sp_test_<token>.db`).
  /// Relative paths stay relative so the SQLite adapter can anchor them
  /// against the server directory.
  ///
  /// Throws a [StateError] for `:memory:` because Serverpod requires a
  /// file-backed SQLite database.
  static String sqliteFilePath(String original, String databaseName) {
    if (original == ':memory:') {
      throw StateError(
        "Serverpod does not support SQLite ':memory:' databases. "
        'Configure a file-backed SQLite database instead.',
      );
    }
    return p.join(
      p.dirname(original),
      '$databaseName${p.extension(original)}',
    );
  }
}

final class _PostgresEphemeralTestDatabase implements EphemeralTestDatabase {
  _PostgresEphemeralTestDatabase({
    required this.name,
    required TestDatabaseManager manager,
  }) : _manager = manager;

  @override
  final String name;

  final TestDatabaseManager _manager;

  /// Embedded postmasters launched while provisioning, keyed by data directory.
  /// Cached for the process lifetime so every consumer shares one instance -
  /// otherwise the first caller that stopped it would strand the rest. Never
  /// stopped here; reclaimed when the test process exits.
  static final Map<String, ResolvedEmbeddedPostgres> _sharedEmbeddedPostgres =
      {};

  static Future<_PostgresEphemeralTestDatabase> create({
    required PostgresDatabaseConfig database,
    required String databaseName,
    required Directory serverDirectory,
  }) async {
    final connectivity = await _resolveConnectivity(
      database.withResolvedLocalPath(serverDirectory.path),
    );
    final manager = TestDatabaseManager(connectivity);
    await manager.createEmptyDatabase(databaseName);
    return _PostgresEphemeralTestDatabase(
      name: databaseName,
      manager: manager,
    );
  }

  @override
  Future<void> drop() => _manager.dropDatabase(name);

  /// Starts or attaches the embedded postmaster for [database] when it has a
  /// `dataPath`, caching by data directory. Returns the resolved coordinates,
  /// or [database] itself for an externally-managed server.
  static Future<PostgresDatabaseConfig> _resolveConnectivity(
    PostgresDatabaseConfig database,
  ) async {
    if (database.dataPath == null) return database;

    final key = database.dataPath!;
    final existing = _sharedEmbeddedPostgres[key];
    if (existing != null) return existing.connectivity;

    final resolved = await startOrAttachEmbeddedPostgres(database);
    if (resolved != null) {
      _sharedEmbeddedPostgres[key] = resolved;
      return resolved.connectivity;
    }
    return database;
  }
}

final class _SqliteEphemeralTestDatabase implements EphemeralTestDatabase {
  _SqliteEphemeralTestDatabase({
    required this.name,
    required String filePath,
  }) : _filePath = filePath;

  @override
  final String name;

  /// Absolute path to the per-group SQLite file (sidecars share this prefix).
  final String _filePath;

  /// Returns a drop-handle for the per-group file. The file itself is created
  /// later when the server migrates.
  ///
  /// When [migratedWith] is given, the file is created here instead, as a
  /// copy of the isolate's migrated template.
  static Future<_SqliteEphemeralTestDatabase> create({
    required SqliteDatabaseConfig database,
    required String databaseName,
    required Directory serverDirectory,
    required String runMode,
    DatabaseSerializationManager? migratedWith,
  }) async {
    final path = EphemeralTestDatabase.sqliteFilePath(
      database.filePath,
      databaseName,
    );
    final absolute = p.isAbsolute(path)
        ? path
        : p.join(serverDirectory.path, path);
    if (migratedWith != null) {
      final template = await _template(
        serverDirectory: serverDirectory,
        runMode: runMode,
        serializationManager: migratedWith,
      );
      await File(absolute).writeAsBytes(template);
    }
    return _SqliteEphemeralTestDatabase(
      name: databaseName,
      filePath: absolute,
    );
  }

  /// Migrated templates, keyed by server package root and run mode. Each is
  /// held as bytes for the isolate's lifetime, so no template file outlives
  /// the test run. A migration that throws fails every start that copies it.
  static final Map<String, Future<Uint8List>> _templates = {};

  static Future<Uint8List> _template({
    required Directory serverDirectory,
    required String runMode,
    required DatabaseSerializationManager serializationManager,
  }) => _templates['${p.canonicalize(serverDirectory.path)}\n$runMode'] ??=
      _migratedTemplate(
        serverDirectory: serverDirectory,
        runMode: runMode,
        serializationManager: serializationManager,
      );

  /// Migrates a new file with [applyMigrationsAndVerify], as the server's
  /// start does with `--apply-migrations`, in a temporary directory that is
  /// deleted once the file is read. Closing the last connection checkpoints
  /// the WAL into the file.
  static Future<Uint8List> _migratedTemplate({
    required Directory serverDirectory,
    required String runMode,
    required DatabaseSerializationManager serializationManager,
  }) async {
    final folder = await Directory.systemTemp.createTemp('sp_test_template_');
    try {
      final file = p.join(folder.path, 'template.db');
      final session = await ClientDatabaseSession.open(
        file,
        serializationManager,
        runMigrations: false,
      );
      try {
        await applyMigrationsAndVerify(
          session: session,
          projectDirectory: serverDirectory,
          runMode: runMode,
          applyRepairMigration: false,
          applyMigrations: true,
        );
      } finally {
        await session.close();
      }
      return await File(file).readAsBytes();
    } finally {
      await folder.delete(recursive: true);
    }
  }

  @override
  Future<void> drop() async {
    for (final suffix in const ['', '-wal', '-shm', '-journal']) {
      final file = File('$_filePath$suffix');
      if (file.existsSync()) file.deleteSync();
    }
  }
}
