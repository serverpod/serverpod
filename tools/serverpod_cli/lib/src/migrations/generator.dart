import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:serverpod_cli/analyzer.dart';
import 'package:serverpod_cli/src/analyzer/models/validation/restrictions/sync.dart';
import 'package:serverpod_cli/src/config/config.dart';
import 'package:serverpod_cli/src/config_info/config_info.dart';
import 'package:serverpod_cli/src/database/create_definition.dart';
import 'package:serverpod_cli/src/database/sql_generator.dart';
import 'package:serverpod_cli/src/migrations/client_side/client_migration_artifact_store.dart';
import 'package:serverpod_cli/src/migrations/context.dart';
import 'package:serverpod_cli/src/util/serverpod_cli_logger.dart';
import 'package:serverpod_database/serverpod_database.dart';
// This is a temporary internal import since the normalize functions are not
// meant to be exported from the database package. It will be removed once the
// [MigrationGenerator] gets moved to the database package.
// ignore: implementation_imports
import 'package:serverpod_database/src/definition/definition_normalizer.dart';
import 'package:serverpod_shared/serverpod_shared.dart';

class MigrationGenerator {
  MigrationGenerator({
    required this.directory,
    required this.projectName,
    this.serverCode = true,
  });

  final Directory directory;
  final String projectName;
  final bool serverCode;

  static String createVersionName(String? tag) {
    var now = DateTime.now().toUtc();
    var fmt = DateFormat('yyyyMMddHHmmssSSS');
    var versionName = fmt.format(now);
    if (tag != null && tag.isNotEmpty) {
      if (!RegExp(r'^[a-zA-Z0-9_-\s.]+$').hasMatch(tag)) {
        throw FormatException(
          'Invalid migration tag: "$tag". Only characters that are supported '
          'in file names are allowed.',
        );
      }
      versionName += '-$tag';
    }
    return versionName;
  }

  late final _artifactStore = serverCode
      ? FileSystemMigrationArtifactStore(projectDirectory: directory)
      : ClientMigrationArtifactStore(clientPackageRoot: directory);

  /// Creates a new migration version.
  /// If [tag] is specified, the migration will be tagged with the given name.
  /// If [force] is true, the migration will be created even if there are
  /// warnings.
  /// If [empty] is true, the migration will be created even if there are no
  /// database changes.
  /// If [write] is false, the migration will not be written to disk.
  ///
  /// A [precomputedVersion] can be provided to skip the version name creation.
  ///
  /// Returns the migration version, or null if no migration was created.
  ///
  /// Throws [MigrationVersionLoadException] if the a migration version
  /// could not be loaded.
  /// Throws [GenerateMigrationDatabaseDefinitionException] if the database
  /// definition could not be created from project models.
  /// Throws [MigrationVersionAlreadyExistsException] if the migration version
  /// already exists.
  /// Throws [MigrationUnsupportedByDialectException] if the models declare
  /// something the target dialect cannot express. Unlike the other failures
  /// this one is not recoverable with [force].
  Future<MigrationVersionArtifacts?> createMigration({
    String? tag,
    String? precomputedVersion,
    bool empty = false,
    required bool force,
    required GeneratorConfig config,
    MigrationGenerationContext? context,
    bool write = true,
  }) async {
    var versions = await _artifactStore.listVersions();
    var latestVersion = versions.lastOrNull;

    var databaseDefinitionLatest = await _getSourceDatabaseDefinition(
      projectName,
      latestVersion,
    );

    var modelDefinitions =
        (context ?? await MigrationGenerationContext.load(config))
            .modelDefinitions;

    var databaseDefinitionProject = createDatabaseDefinitionFromModels(
      modelDefinitions,
      config.name,
      config.modulesAll,
      serverCode: serverCode,
    );

    var databaseDefinitions = await _loadModuleDatabaseDefinitions(
      config.modulesDependent,
      directory,
    );

    var versionName = precomputedVersion ?? createVersionName(tag);
    var nextMigrationVersion = DatabaseMigrationVersionModel(
      module: projectName,
      version: versionName,
    );

    var databaseDefinitionNext = _mergeDatabaseDefinitions(
      databaseDefinitionProject,
      databaseDefinitions,
      nextMigrationVersion,
    );

    var migration = generateDatabaseMigration(
      databaseSource: databaseDefinitionLatest,
      databaseTarget: databaseDefinitionNext,
    );

    var warnings = migration.warnings;
    _logWarnings(warnings);

    final dialect = serverCode
        ? config.databaseDialect
        : DatabaseDialect.sqlite;

    var sqlGenerator = SqlGenerator.forDialect(dialect);

    // Filter the elements here to keep the definition files complete. Only
    // the migration and definition SQL will be filtered by the dialect.
    var databaseDefinitionNextForDialect = databaseDefinitionNext.forDialect(
      dialect,
      logWarnings: log.warning,
    );
    var definitionSql = sqlGenerator.generateDatabaseDefinitionSql(
      databaseDefinitionNextForDialect,
      installedModules: databaseDefinitionNext.installedModules,
    );

    if (warnings.isNotEmpty && !force) {
      throw const MigrationAbortedException();
    }

    if (migration.isEmpty && !empty) {
      return null;
    }

    var artifacts = MigrationVersionArtifacts(
      version: versionName,
      definitionSql: definitionSql,
      migrationSql: sqlGenerator.generateDatabaseMigrationSql(
        migration,
        databaseDefinitionNextForDialect,
        installedModules: databaseDefinitionNext.installedModules,
        removedModules: _removedModulesDiff(
          databaseDefinitionLatest.installedModules,
          databaseDefinitionNext.installedModules,
        ),
      ),
      definition: databaseDefinitionNext,
      projectDefinition: databaseDefinitionProject,
      migration: migration,
    );

    if (write) {
      await persistMigration(artifacts);
    }

    return artifacts;
  }

  /// Finds what stops apps with the previous schema from syncing after
  /// [migration], which must not be written yet.
  ///
  /// Returns null when the synced schema doesn't change, or didn't exist.
  Future<List<String>?> findBreakingChangesInSync(
    MigrationVersionArtifacts migration,
    List<SerializableModelDefinition> modelDefinitions,
  ) async {
    var latest = await _getSourceDatabaseDefinition(
      projectName,
      (await _artifactStore.listVersions()).lastOrNull,
    );
    var otherTables = {
      for (var model in modelDefinitions)
        if (model is ModelClassDefinition && !model.isSyncTable)
          ?model.tableName,
    };
    var newer = findSyncTableDefinitions(
      migration.definition.tables,
      notSynced: otherTables,
    );
    // The previous definition doesn't tell which tables were synced. A table
    // that lost the shape of one with this migration was.
    var older = findSyncTableDefinitions(
      latest.tables,
      notSynced: {
        for (var table in findSyncTableDefinitions(migration.definition.tables))
          if (otherTables.contains(table.name)) table.name,
      },
    );
    if (older.isEmpty) return null;

    var breaking = findBreakingSyncChanges(older: older, newer: newer);
    // An addition breaks in the other direction, so nothing in both directions
    // means that the synced schema is the same.
    if (breaking.isEmpty &&
        findBreakingSyncChanges(older: newer, newer: older).isEmpty) {
      return null;
    }
    return breaking;
  }

  /// Writes [artifacts] to disk and updates the version registry.
  Future<void> persistMigration(MigrationVersionArtifacts artifacts) async {
    var versions = await _artifactStore.listVersions();
    await _artifactStore.writeVersion(artifacts);
    versions.add(artifacts.version);
    await _artifactStore.writeVersionRegistry(versions);
  }

  Future<Iterable<DatabaseDefinition>> _loadModuleDatabaseDefinitions(
    List<ModuleConfig> modules,
    Directory projectFolder,
  ) async {
    var versions = await _loadMigrationVersionsFromModules(
      modules,
      directory: projectFolder,
    );
    return versions.map((e) => e.projectDefinition);
  }

  /// Creates a repair migration that will bring the database up to date with
  /// the targeted migration version.
  ///
  /// If [targetMigrationVersion] is not specified, the latest migration version
  /// will be used.
  ///
  /// Returns the repair migration file, or `null` when no schema drift is
  /// detected between the live database and the target version (callers can
  /// override with [force]).
  ///
  /// Throws [MigrationAbortedException] when warnings are present and [force]
  /// is false. Other typed exceptions surface specific failure modes; see the
  /// `MigrationRepair*Exception` types.
  Future<File?> repairMigration({
    String? tag,
    required bool force,
    required String runMode,
    required DatabaseDialect dialect,
    String? targetMigrationVersion,
    required String insightsAddress,
  }) async {
    var migrationVersion =
        targetMigrationVersion ??
        (await _artifactStore.listVersions()).lastOrNull;

    await _validateRepairMigrationVersion(migrationVersion);

    DatabaseDefinition dstDatabase = await _getSourceDatabaseDefinition(
      projectName,
      migrationVersion,
    );

    // Stored artifacts use the full merged definition (same as create-migration
    // before SQL is generated). The live database only contains objects that
    // exist for this dialect, so we must compare against the dialect-filtered
    // target-otherwise unsupported indexes (etc.) appear as spurious drift.
    var dstDatabaseForDialect = dstDatabase.forDialect(
      dialect,
      logWarnings: log.warning,
    );

    var configInfo = ConfigInfo(
      runMode,
      serverDir: path.normalize(path.absolute(directory.path)),
    );
    var client = configInfo.createServiceClientFor(insightsAddress);
    DatabaseDefinition liveDatabase;
    try {
      liveDatabase = normalizeDefinitionToV2(
        await client.insights.getLiveDatabaseDefinition(),
      );
    } catch (e) {
      throw MigrationLiveDatabaseDefinitionException(
        exception: e.toString(),
        address: insightsAddress,
      );
    } finally {
      client.close();
    }

    var migration = generateDatabaseMigration(
      databaseSource: liveDatabase,
      databaseTarget: dstDatabaseForDialect,
      sourceIsLiveDatabase: true,
    );

    var warnings = migration.warnings;
    _logWarnings(warnings);

    if (warnings.isNotEmpty && !force) {
      throw const MigrationAbortedException();
    }

    bool versionsMismatch = _moduleVersionMismatch(liveDatabase, dstDatabase);

    if (migration.isEmpty && !versionsMismatch && !force) {
      return null;
    }

    var repairMigrationName = createVersionName(tag);

    var installedModules = [
      ...dstDatabase.installedModules,
      DatabaseMigrationVersionModel(
        module: MigrationConstants.repairMigrationModuleName,
        version: repairMigrationName,
      ),
    ];

    List<DatabaseMigrationVersionModel> removedModules = _removedModulesDiff(
      liveDatabase.installedModules,
      installedModules,
    );

    return await _writeRepairMigration(
      repairMigrationName,
      migration,
      dstDatabaseForDialect,
      installedModules,
      removedModules,
      dialect,
    );
  }

  Future<void> _validateRepairMigrationVersion(String? migrationVersion) async {
    var versions = await _artifactStore.listVersions();

    if (migrationVersion == null || !versions.contains(migrationVersion)) {
      throw MigrationRepairTargetNotFoundException(
        targetName: migrationVersion,
        versionsFound: versions,
      );
    }
  }

  List<DatabaseMigrationVersionModel> _removedModulesDiff(
    List<DatabaseMigrationVersionModel> preInstalledModules,
    List<DatabaseMigrationVersionModel> postInstalledModules,
  ) {
    var removedModules = preInstalledModules
        .where(
          (module) => !postInstalledModules.any(
            (installedModule) => installedModule.module == module.module,
          ),
        )
        .toList();
    return removedModules;
  }

  Future<DatabaseDefinition> _getSourceDatabaseDefinition(
    String moduleName,
    String? migrationVersionName,
  ) async {
    if (migrationVersionName == null) {
      return DatabaseDefinition(
        moduleName: moduleName,
        tables: [],
        installedModules: [],
        migrationApiVersion: DatabaseConstants.migrationApiVersion,
      );
    }

    try {
      var artifacts = await _artifactStore.readVersionDefinition(
        migrationVersionName,
      );
      if (artifacts == null) {
        throw MigrationVersionLoadException(
          versionName: migrationVersionName,
          moduleName: projectName,
          exception: 'Migration version not found.',
        );
      }
      return artifacts.definition;
    } catch (e) {
      if (e is MigrationVersionLoadException) rethrow;
      throw MigrationVersionLoadException(
        versionName: migrationVersionName,
        moduleName: moduleName,
        exception: e.toString(),
      );
    }
  }

  bool _moduleVersionMismatch(
    DatabaseDefinition liveDatabase,
    DatabaseDefinition targetDatabase,
  ) {
    var installedModules = liveDatabase.installedModules.where(
      (module) => module.module != MigrationConstants.repairMigrationModuleName,
    );

    var targetModules = targetDatabase.installedModules.where(
      (module) => module.module != MigrationConstants.repairMigrationModuleName,
    );

    if (installedModules.length != targetModules.length) {
      return true;
    }

    for (var module in installedModules) {
      if (targetModules.any(
        (version) =>
            version.module == module.module &&
            version.version != module.version,
      )) {
        return true;
      }
    }

    return false;
  }

  Future<List<MigrationVersionDefinition>> _loadMigrationVersionsFromModules(
    List<ModuleConfig> modules, {
    required Directory directory,
  }) async {
    var selectedModules = modules.where(
      (module) => module.migrationVersions.isNotEmpty,
    );

    var moduleMigrationArtifacts = <MigrationVersionDefinition>[];

    for (var module in selectedModules) {
      var versionName = module.migrationVersions.last;
      var uri = Uri(
        scheme: 'file', // assuming the module is local
        pathSegments: module.serverPackageDirectoryPathParts,
      );
      var moduleArtifactStore = FileSystemMigrationArtifactStore(
        projectDirectory: Directory.fromUri(uri),
      );

      var artifacts = await moduleArtifactStore.readVersionDefinition(
        versionName,
      );
      if (artifacts == null) {
        throw MigrationVersionLoadException(
          versionName: versionName,
          moduleName: module.name,
          exception: 'Migration version not found.',
        );
      }

      moduleMigrationArtifacts.add(artifacts);
    }

    return moduleMigrationArtifacts;
  }

  DatabaseDefinition _mergeDatabaseDefinitions(
    DatabaseDefinition databaseDefinitionProject,
    Iterable<DatabaseDefinition> databaseDefinitions,
    DatabaseMigrationVersionModel nextProjectMigrationVersion,
  ) {
    var tables = [
      ...databaseDefinitionProject.tables,
      ...databaseDefinitions.fold(
        <TableDefinition>[],
        (aggregate, item) => [...aggregate, ...item.tables],
      ),
    ];

    var installedModules = [
      nextProjectMigrationVersion,
      ...databaseDefinitionProject.installedModules.where(
        (module) => module.module != nextProjectMigrationVersion.module,
      ),
    ];

    return DatabaseDefinition(
      schemaVersion: currentSchemaVersion,
      moduleName: databaseDefinitionProject.moduleName,
      tables: tables,
      installedModules: installedModules,
      migrationApiVersion: databaseDefinitionProject.migrationApiVersion,
    );
  }

  void _logWarnings(List<DatabaseMigrationWarning> warnings) {
    if (warnings.isNotEmpty) {
      final databaseLabel = serverCode ? 'server' : 'client';
      final message = StringBuffer();
      message.writeln('\nMigration warnings ($databaseLabel database):');
      for (var warning in warnings) {
        message.writeln('  • ${warning.message}');
      }
      log.warning(message.toString());
    }
  }

  Future<File> _writeRepairMigration(
    String repairMigrationName,
    DatabaseMigration migration,
    DatabaseDefinition databaseDefinition,
    List<DatabaseMigrationVersionModel> installedModules,
    List<DatabaseMigrationVersionModel> removedModules,
    DatabaseDialect dialect,
  ) async {
    var sqlGenerator = SqlGenerator.forDialect(dialect);

    var repairMigrationSql = sqlGenerator.generateDatabaseMigrationSql(
      migration,
      databaseDefinition,
      installedModules: installedModules,
      removedModules: removedModules,
    );

    await _artifactStore.writeRepairMigration(
      RepairMigration(
        version: repairMigrationName,
        migrationSql: repairMigrationSql,
      ),
    );

    return File(
      path.join(
        MigrationConstants.repairMigrationDirectory(directory).path,
        '$repairMigrationName.sql',
      ),
    );
  }
}
