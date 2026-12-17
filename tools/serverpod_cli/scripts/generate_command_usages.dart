import 'dart:io';

import 'package:cli_tools/cli_tools.dart';
import 'package:config/command.dart';
import 'package:config/config.dart';
import 'package:path/path.dart' as path;
import 'package:pub_semver/pub_semver.dart';
import 'package:serverpod_cli/src/commands/analyze_pubspecs.dart';
import 'package:serverpod_cli/src/commands/clean.dart';
import 'package:serverpod_cli/src/commands/cloud.dart';
import 'package:serverpod_cli/src/commands/create.dart';
import 'package:serverpod_cli/src/commands/create_migration.dart';
import 'package:serverpod_cli/src/commands/create_repair_migration.dart';
import 'package:serverpod_cli/src/commands/database.dart';
import 'package:serverpod_cli/src/commands/doctor.dart';
import 'package:serverpod_cli/src/commands/generate.dart';
import 'package:serverpod_cli/src/commands/generate_pubspecs.dart';
import 'package:serverpod_cli/src/commands/language_server.dart';
import 'package:serverpod_cli/src/commands/mcp.dart';
import 'package:serverpod_cli/src/commands/migrate.dart';
import 'package:serverpod_cli/src/commands/quickstart.dart';
import 'package:serverpod_cli/src/commands/run.dart';
import 'package:serverpod_cli/src/commands/runner.dart';
import 'package:serverpod_cli/src/commands/serverpod_command_runner.dart';
import 'package:serverpod_cli/src/commands/start.dart';
import 'package:serverpod_cli/src/commands/upgrade.dart';
import 'package:serverpod_cli/src/commands/version.dart';
import 'package:serverpod_cli/src/generated/version.dart';
import 'package:serverpod_cli/src/mcp/runner_surface.dart';

/// Generates the framework CLI command reference for the docs site.
///
/// Pass the target docs directory (the `cli` reference folder in
/// `serverpod_docs`) as the only argument. The script writes the auto-generated
/// usage blocks to `_generated/` and the per-command pages to `commands/`,
/// leaving the hand-maintained `_<command>.md` intros untouched.
void main(List<String> args) {
  if (args.length != 1) {
    throw StateError(
      'Expected the path to the docs directory as the only '
      'argument.',
    );
  }
  final docsPath = args.first;

  final generatedPath = path.join(docsPath, '_generated');
  final commandsPath = path.join(docsPath, 'commands');

  Directory(generatedPath).createSync(recursive: true);
  Directory(commandsPath).createSync(recursive: true);

  // Keep this command list in sync with `buildCommandRunner` in
  // `bin/serverpod_cli.dart`. Hidden commands are filtered out below.
  final version = Version.parse(templateVersion);
  final cli =
      ServerpodCommandRunner.createCommandRunner(
        CompoundAnalytics([]),
        true,
        version,
        preCommandHooks: false,
      )..addCommands([
        AnalyzePubspecsCommand(),
        CleanCommand(),
        CloudCommand(),
        CreateCommand(),
        DatabaseCommand(),
        DoctorCommand(),
        QuickstartCommand(),
        GenerateCommand(),
        GeneratePubspecsCommand(),
        LanguageServerCommand(),
        McpCommand(),
        CreateMigrationCommand(),
        CreateRepairMigrationCommand(),
        MigrateCommand(),
        RunCommand(),
        RunnerCommand(),
        StartCommand(),
        UpgradeCommand(),
        VersionCommand(version),
      ]);

  final generator = _CommandDocumentationGenerator(cli);

  final globalOptionsDoc = generator.generateGlobalOptionsPage();
  File(
    path.join(generatedPath, 'global_options.md'),
  ).writeAsStringSync(globalOptionsDoc.toString());

  final commandsDocs = generator.generateMarkdown();

  // The MCP page also documents the tools `serverpod start` exposes through
  // the bridge. They come from the runner surface rather than from the
  // command's usage output, so they are appended to the generated page.
  commandsDocs.update(
    'mcp-server.md',
    (content) => '$content\n${_generateMcpToolReference()}\n',
  );

  for (final MapEntry(key: fileName, value: content) in commandsDocs.entries) {
    final commandName = fileName.split('.').first;
    _generateDocPage(
      generatedPath,
      commandsPath,
      commandName,
      commandName,
      fileName,
      content,
    );
  }

  final currentCommands = commandsDocs.keys
      .map((file) => file.split('.').first)
      .toSet();
  _deleteRemovedCommandsFolders(currentCommands, commandsPath);
  _deleteRemovedCommandsFiles(currentCommands, generatedPath);

  // Building the framework command runner leaves a non-daemon entry on the
  // event loop (unlike the Cloud CLI), so the VM never exits on its own once
  // main returns. All docs are written synchronously above, so terminate
  // explicitly instead of hanging until the CI step times out.
  exit(0);
}

void _generateDocPage(
  String generatedPath,
  String docBasePath,
  String docDirName,
  String docLabel,
  String docFileName,
  String docContent,
) {
  File(path.join(generatedPath, docFileName)).writeAsStringSync(docContent);

  final docPath = path.join(docBasePath, docDirName);
  Directory(docPath).createSync(recursive: true);

  final relativeGeneratedPath = path.relative(generatedPath, from: docPath);

  File(path.join(docPath, '${docFileName}x')).writeAsStringSync(
    buildCommandMdxFileContent(docFileName, relativeGeneratedPath),
  );

  // Create an empty bespoke intro file if it does not exist. These are filled
  // in manually and preserved across regenerations.
  final bespokeFile = File(path.join(docPath, '_$docFileName'));
  if (!bespokeFile.existsSync()) {
    bespokeFile.writeAsStringSync('');
  }

  File(
    path.join(docPath, '_category_.json'),
  ).writeAsStringSync('{"label": "$docLabel"}');
}

/// Renders the MCP tool surface that `serverpod start` exposes through the
/// bridge, so the reference stays in step with [runnerStaticTools] instead of
/// being maintained by hand.
String _generateMcpToolReference() {
  final markdown = StringBuffer();

  markdown.writeln('## Tools\n');
  markdown.writeln(
    'The bridge exposes the following tools. Each one acts on the running '
    '`serverpod start` session, so they report an error when no session is '
    'running. The exception is `${tailRunnerLogsTool.name}`, which the bridge '
    "answers from the runner's log file whether or not a session is "
    'running.\n',
  );

  final tools = [...runnerStaticTools, tailRunnerLogsTool]
    ..sort((a, b) => a.name.compareTo(b.name));

  for (final tool in tools) {
    markdown.writeln('### `${tool.name}`\n');
    markdown.writeln('${_toMarkdownText(tool.description ?? '')}\n');

    final properties = tool.inputSchema.properties;
    if (properties == null || properties.isEmpty) {
      markdown.writeln('Takes no parameters.\n');
      continue;
    }

    final required = tool.inputSchema.required ?? const <String>[];
    markdown.writeln('| Parameter | Type | Required | Description |');
    markdown.writeln('| --- | --- | --- | --- |');

    final names = properties.keys.toList()..sort();
    for (final name in names) {
      final schema = properties[name]!;
      final type = schema.type?.typeName ?? '';
      final isRequired = required.contains(name) ? 'Yes' : 'No';
      final description = _toMarkdownText(schema.description ?? '');
      markdown.writeln('| `$name` | `$type` | $isRequired | $description |');
    }
    markdown.writeln();
  }

  final resources = [...runnerStaticResources]
    ..sort((a, b) => a.uri.compareTo(b.uri));
  if (resources.isNotEmpty) {
    markdown.writeln('## Resources\n');
    markdown.writeln('| Resource | Description |');
    markdown.writeln('| --- | --- |');
    for (final resource in resources) {
      final description = _toMarkdownText(resource.description ?? '');
      markdown.writeln('| `${resource.uri}` | $description |');
    }
  }

  return markdown.toString().trimRight();
}

/// Flattens a tool or parameter description into a single line that is safe to
/// place inside a markdown table. Em dashes are replaced because the docs style
/// guide does not allow them.
String _toMarkdownText(String description) {
  return description
      .replaceAll('\u2014', ',')
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .join(' ')
      .replaceAll(' ,', ',')
      .replaceAll('|', r'\|');
}

String buildCommandMdxFileContent(
  String fileName,
  String relativeGeneratedPath,
) {
  final commandName = fileName.split('.').first;
  final importName = _toImportIdentifier(commandName);
  final generatedImportPath = path.join(relativeGeneratedPath, fileName);

  // The title is forced empty so the heading from the maintained intro is used.
  return '''
---
title: ""
---
import MaintainedCommandIntro from './_$fileName';
import $importName from '$generatedImportPath';

<MaintainedCommandIntro/>

<$importName/>
''';
}

/// Turns a command name into a valid PascalCase JS import identifier, e.g.
/// `create-migration` -> `CreateMigration`.
String _toImportIdentifier(String commandName) {
  return commandName
      .split('-')
      .map(
        (part) =>
            part.isEmpty ? part : part[0].toUpperCase() + part.substring(1),
      )
      .join();
}

void _deleteRemovedCommandsFiles(
  Set<String> currentCommands,
  String generatedCommandsPath,
) {
  for (final entity in Directory(generatedCommandsPath).listSync()) {
    if (entity is File &&
        entity.path.endsWith('.md') &&
        !entity.path.endsWith('global_options.md')) {
      final fileName = path.basename(entity.path);
      if (!currentCommands.contains(fileName.split('.').first)) {
        entity.deleteSync();
      }
    }
  }
}

void _deleteRemovedCommandsFolders(
  Set<String> currentCommands,
  String commandsPath,
) {
  for (final entity in Directory(commandsPath).listSync()) {
    if (entity is Directory) {
      final folderName = path.basename(entity.path);
      if (!currentCommands.contains(folderName)) {
        entity.deleteSync(recursive: true);
      }
    }
  }
}

class _CommandDocumentationGenerator {
  final ServerpodCommandRunner commandRunner;

  _CommandDocumentationGenerator(this.commandRunner);

  Map<String, String> generateMarkdown() {
    final commands = commandRunner.subcommands;

    final files = <String, String>{};

    for (final command in commands) {
      if (_excludeCommand(command)) continue;

      final markdown = _generateCommandPage(command);

      files['${command.name}.md'] = markdown.toString();
    }

    return files;
  }

  StringBuffer generateGlobalOptionsPage() {
    final StringBuffer markdown = StringBuffer();
    markdown.writeln('## Usage\n');

    if (commandRunner.allOptions().isNotEmpty) {
      markdown.writeln('```console');
      markdown.writeln(commandRunner.usage);
      markdown.writeln('```\n');
    }

    return markdown;
  }

  StringBuffer _generateCommandPage(Command<OptionDefinition, void> command) {
    final StringBuffer markdown = StringBuffer();

    // `options` is this command's own options. Persistent options (for example
    // `completion --shell`) live in `persistentOptions` and are still part of
    // the usage. Help is no longer an option, so a branch command is recognized
    // by its subcommands: its usage is the subcommand index.
    final hasOptions =
        command.options.isNotEmpty || command.persistentOptions.isNotEmpty;
    final subcommands = command.subcommands
        .where((subcommand) => !_excludeCommand(subcommand))
        .toList();

    // Commands that forward raw arguments (e.g. `cloud`) expose no options or
    // subcommands, so there is nothing to document beyond the maintained intro.
    // Every other command keeps a usage block. Help is no longer an option, so
    // that block is what still documents a command such as `version`.
    // The page is a lone newline rather than empty, because the docs build
    // rewrites an empty Markdown file to a newline and leaves it modified.
    if (!hasOptions &&
        subcommands.isEmpty &&
        command.ignoreUnexpectedPositionalArgs) {
      return markdown..writeln();
    }

    markdown.writeln('## Usage\n');

    markdown.writeln('```console');
    markdown.writeln(_stripGlobalOptions(command.usage));
    markdown.writeln('```\n');

    if (subcommands.isNotEmpty) {
      final numberOfSubcommands = subcommands.length;
      markdown.writeln('### Sub commands\n');
      for (final (i, subcommand) in subcommands.indexed) {
        markdown.writeln('#### `${subcommand.name}`\n');
        markdown.writeln('```console');
        markdown.writeln(_stripGlobalOptions(subcommand.usage));
        markdown.writeln('```');
        if (i < numberOfSubcommands - 1) {
          markdown.writeln();
        }
      }
    }
    return markdown;
  }

  /// Removes the shared "Global options:" block from a command's usage. Those
  /// options are documented on the dedicated global options page, so command
  /// pages keep only their own options plus the pointer line.
  String _stripGlobalOptions(String usage) {
    final index = usage.indexOf('\nGlobal options:');
    if (index == -1) return usage.trimRight();
    return usage.substring(0, index).trimRight();
  }

  bool _excludeCommand(Command<OptionDefinition, void> command) {
    return command.usageDefinition.hidden || command.name == 'help';
  }
}
