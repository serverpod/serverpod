import 'package:cli_tools/cli_tools.dart';
import 'package:config/command.dart';
import 'package:config/config.dart';
import 'package:serverpod_cli/src/commands/create/tui/runner.dart';
import 'package:serverpod_cli/src/commands/serverpod_command.dart';
import 'package:serverpod_cli/src/commands/serverpod_command_runner.dart';
import 'package:serverpod_cli/src/create/create.dart';
import 'package:serverpod_cli/src/create/ide.dart';
import 'package:serverpod_cli/src/create/template_context.dart';
import 'package:serverpod_cli/src/downloads/resource_manager.dart';
import 'package:serverpod_cli/src/util/serverpod_cli_logger.dart';

enum CreateOption<V> implements OptionDefinition<V> {
  force(
    FlagOption(
      argName: 'force',
      argAbbrev: 'f',
      defaultsTo: false,
      negatable: false,
      helpText:
          'Create the project even if there are issues that prevent it from '
          'running out of the box.',
    ),
  ),
  template(
    EnumOption(
      enumParser: EnumParser(ServerpodTemplateType.values),
      argName: 'template',
      argAbbrev: 't',
      defaultsTo: ServerpodTemplateType.fullstack,
      helpText: 'Template to use when creating a new project',
      allowedValues: ServerpodTemplateType.values,
      allowedHelp: {
        'fullstack':
            'Fullstack project including a server and a companion Flutter app',
        'server': 'Server project with standard features including database',
        'module': 'Serverpod Module project',
      },
      group: _templateGroup,
    ),
  ),
  database(
    FlagOption(
      argName: 'database',
      helpText: 'Include a database in the project.',
    ),
  ),
  redis(
    FlagOption(
      argName: 'redis',
      helpText: 'Include Redis caching in the project.',
    ),
  ),
  auth(
    FlagOption(
      argName: 'auth',
      helpText: 'Include authentication in the project. Requires a database.',
    ),
  ),
  webapp(
    FlagOption(
      argName: 'webapp',
      helpText: 'Configure the server to host a Flutter web app.',
    ),
  ),
  website(
    FlagOption(
      argName: 'website',
      helpText: 'Configure the server to host a website.',
    ),
  ),
  ide(
    MultiOption<CreateIdeOption>(
      multiParser: MultiParser(EnumParser(CreateIdeOption.values)),
      argName: 'ide',
      defaultsTo: _defaultIdeOptions,
      helpText:
          'Configure agent skills and MCP servers for one or more IDEs. '
          'Use "none" to disable all IDE configuration.',
      allowedValues: CreateIdeOption.values,
      allowedHelp: {
        'none': 'Do not configure agent skills or MCP servers',
        'antigravity': 'Configure agent skills and MCP for Antigravity',
        'codex': 'Configure agent skills and MCP for Codex',
        'claude': 'Configure agent skills and MCP for Claude',
        'cursor': 'Configure agent skills and MCP for Cursor',
        'opencode': 'Configure agent skills and MCP for OpenCode',
        'vscode': 'Configure agent skills and MCP for VS Code',
      },
      customValidator: _validateIdeOptions,
    ),
  ),
  name(
    StringOption(
      argName: 'name',
      argAbbrev: 'n',
      argPos: 0,
      helpText:
          'The name of the project to create.\n'
          'Can also be specified as the first argument.',
      mandatory: true,
    ),
  ),
  org(
    StringOption(
      argName: 'org',
      helpText:
          'The organization identifier in reverse-domain notation for the '
          'Flutter app, e.g. com.example. Passed to `flutter create --org`. '
          'Defaults to space.serverpod.',
      customValidator: _validateOrg,
    ),
  );

  static const _templateGroup = MutuallyExclusive(
    'Project Template',
    mode: MutuallyExclusiveMode.allowDefaults,
  );

  static const _defaultIdeOptions = [
    CreateIdeOption.claude,
    CreateIdeOption.cursor,
    CreateIdeOption.vscode,
  ];

  const CreateOption(this.option);

  @override
  final ConfigOptionBase<V> option;
}

enum CreateIdeOption {
  none,
  antigravity,
  codex,
  claude,
  cursor,
  opencode,
  vscode,
}

void _validateIdeOptions(List<CreateIdeOption> options) {
  if (options.contains(CreateIdeOption.none) && options.length > 1) {
    throw const FormatException(
      '"none" cannot be combined with other IDE options.',
    );
  }
}

final _orgPattern = RegExp(
  r'^[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z][a-zA-Z0-9_]*)*$',
);

void _validateOrg(String org) {
  if (!_orgPattern.hasMatch(org)) {
    throw const FormatException(
      'The organization must be dot-separated segments of letters, numbers, '
      'and underscores, each starting with a letter, e.g. com.example.',
    );
  }
}

extension on CreateIdeOption {
  TemplateIde? get templateIde => switch (this) {
    CreateIdeOption.none => null,
    CreateIdeOption.antigravity => TemplateIde.antigravity,
    CreateIdeOption.codex => TemplateIde.codex,
    CreateIdeOption.claude => TemplateIde.claude,
    CreateIdeOption.cursor => TemplateIde.cursor,
    CreateIdeOption.opencode => TemplateIde.openCode,
    CreateIdeOption.vscode => TemplateIde.vscode,
  };
}

class CreateCommand extends ServerpodCommand<CreateOption> {
  final restrictedNames = [
    ...ServerpodTemplateType.values.map((t) => t.name),
    'create',
    'migration',
    'repair',
    'repair-migration',
  ];

  static const String commandName = 'create';

  @override
  final name = commandName;

  @override
  final description =
      'Creates a new Serverpod project, specify project name (must be '
      'lowercase with no special characters).';

  CreateCommand() : super(options: CreateOption.values);

  @override
  Future<void> run(CommandContext<CreateOption, void> context) async {
    var template = context.config.value(CreateOption.template);
    var force = context.config.value(CreateOption.force);
    var name = context.config.value(CreateOption.name);
    var org = context.config.optionalValue(CreateOption.org);

    // Get interactive flag from global configuration
    final interactive = context.globalConfiguration.optionalValue(
      GlobalOption.interactive,
    );

    if (restrictedNames.contains(name) && !force) {
      log.error(
        'Are you sure you want to create a project named "$name"?\n'
        'Use the --${CreateOption.force.option.argName} flag to force creation.',
      );
      throw ExitException.error();
    }

    final database =
        context.config.optionalValue(CreateOption.database) ?? true;
    final auth = context.config.optionalValue(CreateOption.auth);

    if (auth == true && !database) {
      log.error(
        'Authentication requires a database. Enable --database or remove '
        '--auth.',
      );
      throw ExitException.error();
    }

    // Make sure all necessary downloads are installed
    if (!resourceManager.isTemplatesInstalled) {
      try {
        await resourceManager.installTemplates();
      } catch (e) {
        log.error('Failed to download templates.');
        throw ExitException.error();
      }

      if (!resourceManager.isTemplatesInstalled) {
        log.error(
          'Could not download the required resources for Serverpod. '
          'Make sure that you are connected to the internet and that '
          'you are using the latest version of Serverpod.',
        );
        throw ExitException.error();
      }
    }

    final templateContext = TemplateContext(
      template: template,
      auth: (auth ?? true) && database,
      redis: context.config.optionalValue(CreateOption.redis) ?? true,
      postgres: database,
      website:
          context.config.optionalValue(CreateOption.website) ??
          template == ServerpodTemplateType.server,
      webapp:
          context.config.optionalValue(CreateOption.webapp) ??
          template != ServerpodTemplateType.server,
      ides: context.config
          .value(CreateOption.ide)
          .map((option) => option.templateIde)
          .nonNulls
          .toList(),
    );

    final useTui = shouldUseCreateTui(interactive);

    if (useTui) {
      await performCreateWithTui(
        name,
        force,
        template: template,
        interactive: true,
        org: org,
      );
      return;
    }

    final result = await performCreate(
      name,
      force,
      interactive: interactive,
      context: templateContext,
      analyticsMethod: 'create',
      org: org,
    );

    if (result is! CreateSuccess) {
      throw ExitException.error();
    }
  }
}
