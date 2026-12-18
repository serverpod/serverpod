import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;

import 'prepare_cloud.dart'
    show
        Subprocesses,
        copyDirectory,
        exportWorkspace,
        generateServer,
        prepareOutput,
        repositoryRoot,
        resolveWorkspace,
        writeUploadRules;

const _demoApp = 'examples/offline_sync/offline_sync_demo';

/// Produces a self-contained Serverpod Cloud workspace for the offline sync
/// demo: the demo server with its passwordless demo endpoints, a SQLite
/// database in the instance's temporary storage, and the demo app's web build,
/// served at the project's web domain.
///
/// The database starts empty on every deploy and restart, so the deployment
/// suits a throwaway demo and needs no Cloud database.
Future<void> main(List<String> args) async {
  final parser = ArgParser()
    ..addOption('output', defaultsTo: '.offline-sync-demo/cloud')
    ..addOption(
      'project',
      help:
          'The Cloud project to link the export to with scloud.yaml. Its '
          'API URL is the default --server-url.',
    )
    ..addOption(
      'server-url',
      help: 'The API URL the web app connects to.',
    )
    ..addFlag(
      'web',
      defaultsTo: true,
      help: 'Build the demo app for the web and serve it from the server.',
    )
    ..addFlag('help', abbr: 'h', negatable: false);
  final options = parser.parse(args);
  if (options['help'] as bool) {
    stdout.writeln(parser.usage);
    return;
  }
  if (options.rest.isNotEmpty) throw ArgumentError('Unexpected arguments.');
  final project = options['project'] as String?;
  final serverUrl =
      options['server-url'] as String? ??
      (project == null ? null : 'https://$project.api.serverpod.space/');
  final web = options['web'] as bool;
  if (web && serverUrl == null) {
    throw ArgumentError(
      'The web app needs the API URL: pass --project or --server-url.',
    );
  }

  final root = repositoryRoot();
  await prepareOutput(
    Directory(p.absolute(options['output'] as String)),
    (output, processes) => prepare(
      root,
      output,
      processes,
      project: project,
      serverUrl: web ? serverUrl : null,
    ),
  );
}

Future<void> prepare(
  String root,
  Directory output,
  Subprocesses processes, {
  String? project,
  String? serverUrl,
}) async {
  await exportWorkspace(
    root,
    output,
    name: 'offline_sync_demo_deployment',
    server: 'server',
    copyServer: (source, destination, spec) async {
      for (final directory in ['lib', 'migrations']) {
        await copyDirectory(
          Directory(p.join(source.path, directory)),
          Directory(p.join(destination.path, directory)),
        );
      }
      // Local runs of the export keep the SQLite development database.
      await Directory(p.join(destination.path, 'config')).create();
      await File(
        p.join(source.path, 'config/development.yaml'),
      ).copy(p.join(destination.path, 'config/development.yaml'));
    },
  );
  final server = Directory(p.join(output.path, 'server'));
  final main = File(p.join(server.path, 'bin/main.dart'));
  await main.parent.create();
  await main.writeAsString(_main);
  if (project != null) {
    await File(
      p.join(server.path, 'scloud.yaml'),
    ).writeAsString('project:\n  projectId: "$project"\n');
  }
  await writeUploadRules(output);
  await resolveWorkspace(root, output, processes);
  await generateServer(output, server, processes);
  if (serverUrl != null) {
    await buildWebApp(
      p.join(root, _demoApp),
      Directory(p.join(server.path, 'web/app')),
      serverUrl,
      processes,
    );
  }
  processes.checkInterrupt();

  stdout
    ..writeln('Prepared ${server.path} with a SQLite database.')
    ..writeln(
      serverUrl == null
          ? 'The web app was not built.'
          : 'The web app connects to $serverUrl.',
    )
    ..writeln('Next:')
    ..writeln('  cd ${server.path}');
  final id = project ?? '<project>';
  stdout
    ..writeln('  scloud project create $id --plan starter --no-enable-db')
    ..writeln(project == null ? '  scloud deploy $id' : '  scloud deploy');
}

/// Builds the demo app for the web into [output], with the SQLite WASM module
/// and worker its client-side databases load.
Future<void> buildWebApp(
  String app,
  Directory output,
  String serverUrl,
  Subprocesses processes,
) async {
  await processes.command('flutter', ['pub', 'get'], app);
  await processes.command('flutter', [
    'build',
    'web',
    '--release',
    '--base-href',
    '/',
    '--dart-define=SERVERPOD_URL=$serverUrl',
    '--output',
    output.path,
  ], app);
  await processes.command('bash', [
    p.join(app, 'tool/setup_web_assets.sh'),
    output.path,
  ], app);
}

extension on Subprocesses {
  Future<void> command(
    String executable,
    List<String> arguments,
    String directory,
  ) async {
    final result = await run(
      executable,
      arguments,
      directory,
      shell: Platform.isWindows,
    );
    if (result.exitCode != 0) {
      throw ProcessException(
        executable,
        arguments,
        'Deployment preparation failed in $directory.',
        result.exitCode,
      );
    }
  }
}

const _main = '''
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_offline_sync_test_server/server.dart';

/// Starts the demo server. Serverpod Cloud configures the server through
/// environment variables and leaves the config files out of its build, and no
/// variable selects a SQLite database, so the database is set here: a file in
/// the instance's temporary storage that starts empty on every deploy and
/// restart. Migrations are therefore applied at every startup.
Future<void> main(List<String> args) async {
  await run(
    [...args, if (!args.contains('--apply-migrations')) '--apply-migrations'],
    configOverride: (config) => config.database != null
        ? config
        : config.copyWith(database: SqliteDatabaseConfig(filePath: 'demo.db')),
  );
}
''';
