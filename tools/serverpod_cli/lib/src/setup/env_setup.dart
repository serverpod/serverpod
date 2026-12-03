import 'dart:io';

import 'package:cli_tools/cli_tools.dart';
import 'package:path/path.dart' as p;
import 'package:serverpod_cli/src/commands/upgrade/cli_installation.dart';
import 'package:serverpod_cli/src/setup/flutter_install.dart';
import 'package:serverpod_cli/src/util/sdk_resolver.dart';
import 'package:serverpod_cli/src/util/serverpod_cli_logger.dart';

/// The comment `serverpod setup` leaves above its line in a shell startup
/// file.
const envFileMarker = '# Added by `serverpod setup`.';

/// The shells `serverpod setup` knows how to write an env file for.
enum ShellFamily {
  /// zsh and bash: a POSIX `env.sh`, sourced from the rc and profile files.
  posix,

  /// fish: an `env.fish`, sourced from a file in `~/.config/fish/conf.d/`,
  /// which fish reads on every start without any edit to `config.fish`.
  fish,
}

/// The family of the login [shell], or `null` for one setup cannot edit.
ShellFamily? shellFamilyFor(String? shell) =>
    switch (shell == null ? null : p.basename(shell)) {
      'zsh' || 'bash' => ShellFamily.posix,
      'fish' => ShellFamily.fish,
      _ => null,
    };

/// The env file and startup lines that put Serverpod's tools on PATH, as
/// `serverpod setup` writes them.
///
/// For a shell setup does not know, [family] is `null`: the POSIX env file is
/// still written for the user to source by hand, and [startupFiles] is empty.
class EnvSetup {
  final String home;

  /// The directories to put first on PATH, in order.
  final List<String> entries;
  final ShellFamily? family;
  final File envFile;
  final List<File> startupFiles;

  EnvSetup({
    required this.home,
    required this.entries,
    required this.family,
    required this.envFile,
    required this.startupFiles,
  });

  /// What the machine needs, decided from what is installed under
  /// [serverpodDirectory], where `dart install` keeps the CLI, and the login
  /// [shell].
  factory EnvSetup.resolve({
    required String home,
    required String serverpodDirectory,
    required String? shell,
  }) {
    final installation = CliInstallation.resolve();
    final family = shellFamilyFor(shell);
    return EnvSetup(
      home: home,
      entries: pathEntriesToAdd(
        installation: installation,
        managedExecutableExists: File(
          installation.managedExecutable,
        ).existsSync(),
        serverpodDirectory: serverpodDirectory,
      ),
      family: family,
      envFile: File(
        p.join(serverpodDirectory, envFileNameFor(family ?? ShellFamily.posix)),
      ),
      startupFiles: startupFilesFor(shell: shell, home: home),
    );
  }

  /// Whether [startupFiles] cover the login shell, so a new terminal gets the
  /// PATH without the user doing anything.
  bool get shellKnown => family != null;

  ShellFamily get _effectiveFamily => family ?? ShellFamily.posix;

  String get sourceLine =>
      sourceLineFor(envFile, home: home, family: _effectiveFamily);

  /// Whether the files already hold what [apply] would write, so a rerun
  /// leaves them alone.
  bool get isUpToDate =>
      envFile.existsSync() &&
      envFile.readAsStringSync() ==
          envFileContent(entries, family: _effectiveFamily) &&
      startupFiles.every(
        (f) => startupFileSources(f, envFile, home: home, family: family!),
      );

  void apply() {
    writeEnvFile(envFile, entries, family: _effectiveFamily);
    for (final startupFile in startupFiles) {
      ensureSourced(startupFile, envFile, home: home, family: family!);
    }
  }

  /// The process environment with the PATH a shell has after sourcing the
  /// env file, for checks that should see what a new terminal will.
  Map<String, String> get environment => {
    ...Platform.environment,
    'PATH': pathWith(entries, Platform.environment['PATH'] ?? ''),
  };
}

/// Asks on the terminal whether to go ahead. Exits when there is none, since
/// `--yes` is how scripts approve.
Future<bool> confirmChanges() async {
  if (!stdin.hasTerminal) {
    log.error('No terminal to ask on. Re-run with --yes to approve.');
    throw ExitException.error();
  }
  // The logger writes from another isolate; let it finish before the
  // prompt goes straight to stdout.
  await log.flush();
  stdout.write('Apply these changes? [y/N] ');
  final answer = stdin.readLineSync()?.trim().toLowerCase();
  return answer == 'y' || answer == 'yes';
}

/// The directories `serverpod setup` puts first on PATH, in order.
///
/// Only Serverpod-managed locations qualify: the Flutter SDK the installer
/// put under [serverpodDirectory], and the `dart install` bin directory once
/// a managed CLI exists. A Flutter the user manages is theirs to put on PATH.
///
/// Decided from what is on disk, not from the current PATH: a rerun from a
/// shell that has not sourced the env file must produce the same entries.
List<String> pathEntriesToAdd({
  required CliInstallation installation,
  required bool managedExecutableExists,
  required String serverpodDirectory,
}) {
  final flutterRoot = managedFlutterRootIn(serverpodDirectory);
  return [
    if (isFlutterSdk(flutterRoot)) p.join(flutterRoot, 'bin'),
    if (managedExecutableExists) installation.managedBinDirectory,
  ];
}

/// The name of the env file for [family], under `~/.serverpod`.
String envFileNameFor(ShellFamily family) => switch (family) {
  ShellFamily.posix => 'env.sh',
  ShellFamily.fish => 'env.fish',
};

/// The startup files to source the env file from for the login [shell], or
/// an empty list for shells setup does not know how to edit.
///
/// Interactive shells read the rc file. Login shells, such as SSH sessions
/// and `bash -lc`, read a profile instead, and Ubuntu's stock `.bashrc`
/// returns early when not interactive, so the profile gets its own line.
/// bash reads only the first of `.bash_profile`, `.bash_login`, and
/// `.profile` that exists. fish reads every file in `conf.d`, so it gets a
/// file of its own.
List<File> startupFilesFor({
  required String? shell,
  required String home,
}) {
  File inHome(String name) => File(p.join(home, name));

  switch (shell == null ? null : p.basename(shell)) {
    case 'zsh':
      return [inHome('.zshrc'), inHome('.zprofile')];
    case 'bash':
      final profiles = ['.bash_profile', '.bash_login', '.profile'].map(inHome);
      return [
        inHome('.bashrc'),
        profiles.firstWhere(
          (f) => f.existsSync(),
          orElse: () => inHome('.profile'),
        ),
      ];
    case 'fish':
      return [
        File(p.join(home, '.config', 'fish', 'conf.d', 'serverpod.fish')),
      ];
    default:
      return const [];
  }
}

/// Writes [envFile] so that sourcing it puts [entries] first on PATH, each
/// once no matter how many times it is sourced.
void writeEnvFile(
  File envFile,
  List<String> entries, {
  ShellFamily family = ShellFamily.posix,
}) {
  envFile
    ..createSync(recursive: true)
    ..writeAsStringSync(envFileContent(entries, family: family));
}

/// What [writeEnvFile] writes for [entries], in the syntax of [family].
///
/// An entry already on PATH is left where it is rather than moved to the
/// front. That keeps sourcing idempotent, and it keeps the user's own PATH
/// order: a managed directory never silently overrides a newer SDK or a
/// version-manager shim the user placed ahead of it. [pathWith] applies the
/// same rule in Dart.
String envFileContent(
  List<String> entries, {
  ShellFamily family = ShellFamily.posix,
}) {
  final buffer = StringBuffer()
    ..writeln('# Serverpod environment, written by `serverpod setup`.')
    ..writeln('# Safe to source more than once.');
  switch (family) {
    case ShellFamily.posix:
      for (final entry in entries) {
        final quoted = _posixQuote(entry);
        buffer
          ..writeln('case ":\${PATH}:" in')
          ..writeln('  *:$quoted:*) ;;')
          ..writeln('  *) export PATH=$quoted:"\${PATH}" ;;')
          ..writeln('esac');
      }
    case ShellFamily.fish:
      for (final entry in entries) {
        final quoted = _fishQuote(entry);
        buffer.writeln(
          'contains -- $quoted \$PATH; or set -gx PATH $quoted \$PATH',
        );
      }
  }
  return buffer.toString();
}

/// The PATH a shell has after sourcing the env file for [entries] on top of
/// [currentPath]: the same rule as [envFileContent], so a check run against
/// it sees the executables a new shell will select.
String pathWith(List<String> entries, String currentPath) {
  var path = currentPath;
  for (final entry in entries) {
    final present = path.split(':').contains(entry);
    if (!present) path = path.isEmpty ? entry : '$entry:$path';
  }
  return path;
}

/// The line that sources [envFile] from a startup file of [family], relative
/// to `$HOME` when it is under [home] so the file survives a moved home
/// directory.
String sourceLineFor(
  File envFile, {
  required String home,
  ShellFamily family = ShellFamily.posix,
}) {
  final path = p.isWithin(home, envFile.path)
      ? '\$HOME/${p.relative(envFile.path, from: home)}'
      : envFile.path;
  return switch (family) {
    ShellFamily.posix => '. "$path"',
    ShellFamily.fish => 'source "$path"',
  };
}

/// Whether [startupFile] already sources [envFile].
bool startupFileSources(
  File startupFile,
  File envFile, {
  required String home,
  ShellFamily family = ShellFamily.posix,
}) =>
    startupFile.existsSync() &&
    startupFile.readAsStringSync().contains(
      sourceLineFor(envFile, home: home, family: family),
    );

/// Appends the line that sources [envFile] to [startupFile], unless it is
/// already there. Returns whether the file changed.
bool ensureSourced(
  File startupFile,
  File envFile, {
  required String home,
  ShellFamily family = ShellFamily.posix,
}) {
  if (startupFileSources(startupFile, envFile, home: home, family: family)) {
    return false;
  }
  final line = sourceLineFor(envFile, home: home, family: family);

  startupFile
    ..createSync(recursive: true)
    ..writeAsStringSync('\n$envFileMarker\n$line\n', mode: FileMode.append);
  return true;
}

String _posixQuote(String value) =>
    '"${value.replaceAllMapped(RegExp(r'[\\"$`]'), (m) => '\\${m[0]}')}"';

/// fish treats only `\`, `"`, and `$` specially inside double quotes.
String _fishQuote(String value) =>
    '"${value.replaceAllMapped(RegExp(r'[\\"$]'), (m) => '\\${m[0]}')}"';
