import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:serverpod_cli/src/commands/upgrade/retired_executable.dart';

/// Retires the running executable into the directory given as the only
/// argument, then deletes the app bundle it ran from, as `dart install` does
/// when it replaces an installed package.
///
/// Must run from `<bundle>/bin/`.
void main(List<String> args) {
  retireExecutable(Platform.resolvedExecutable, directory: args.single);

  Directory(
    p.dirname(p.dirname(Platform.resolvedExecutable)),
  ).deleteSync(recursive: true);
}
