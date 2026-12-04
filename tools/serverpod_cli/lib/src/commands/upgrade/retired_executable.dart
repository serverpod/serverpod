import 'dart:io';

import 'package:dart_data_home/dart_data_home.dart';
import 'package:path/path.dart' as p;

/// Where [retireExecutable] moves executables to.
///
/// Under the same Dart data home as the `dart install` root, so moving an
/// executable here is a rename on the same volume.
String get retiredExecutablesDirectory =>
    p.join(getDartDataHome('serverpod_cli'), 'retired');

/// Moves the running [executable] into [directory], puts a copy back in its
/// place, and returns where the running one went.
///
/// Windows refuses to delete an executable while it runs, which makes
/// `dart install` fail to remove the app bundle of the CLI doing the upgrade.
/// It does allow renaming one. No process runs the copy, so `dart install` can
/// delete the bundle, and an upgrade that stops halfway leaves a working CLI.
/// [deleteRetiredExecutables] deletes the moved one once it no longer runs.
///
/// Throws a [FileSystemException] if [executable] cannot be moved or copied.
/// A failed copy moves it back first.
String retireExecutable(String executable, {String? directory}) {
  final retiredDirectory = directory ?? retiredExecutablesDirectory;
  Directory(retiredDirectory).createSync(recursive: true);

  // Windows reuses PIDs, and a rename cannot replace an executable that an
  // earlier upgrade retired and that still runs.
  String retiredPath;
  var attempt = 0;
  do {
    retiredPath = p.join(
      retiredDirectory,
      '${p.basename(executable)}.$pid.${attempt++}.old',
    );
  } while (File(retiredPath).existsSync());

  File(executable).renameSync(retiredPath);
  try {
    File(retiredPath).copySync(executable);
  } catch (_) {
    try {
      File(retiredPath).renameSync(executable);
    } catch (_) {
      // The copy error is the one worth reporting.
    }
    rethrow;
  }

  return retiredPath;
}

/// Deletes the executables retired by earlier upgrades, leaving any that are
/// still running for a later call.
void deleteRetiredExecutables({String? directory}) {
  final retiredDirectory = Directory(directory ?? retiredExecutablesDirectory);

  try {
    for (final entity in retiredDirectory.listSync()) {
      try {
        entity.deleteSync();
      } on FileSystemException {
        // Still running. Deleted by a later call.
      }
    }
  } on FileSystemException {
    // No directory, or cleanup failed. Neither fails the command being run.
  }
}
