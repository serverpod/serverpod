import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:serverpod_cli/src/commands/upgrade/retired_executable.dart';

/// Retires the running executable into the directory given as the only
/// argument, then deletes the app bundle it ran from, as `dart install` does
/// when it replaces an installed package.
///
/// Must run from `<bundle>/bin/`. Exits with 1 if the executable could not be
/// retired, and with 2 if the bundle could not be deleted.
void main(final List<String> args) {
  final retired = RetiredExecutable.retire(
    Platform.resolvedExecutable,
    directory: args.single,
  );
  if (retired == null) exit(1);

  final bundle = Directory(p.dirname(p.dirname(Platform.resolvedExecutable)));
  try {
    bundle.deleteSync(recursive: true);
  } on FileSystemException catch (e) {
    stderr.writeln(e);
    exit(2);
  }

  exit(0);
}
