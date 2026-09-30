import 'dart:io';

import 'package:dart_data_home/dart_data_home.dart';
import 'package:path/path.dart' as p;

/// Where [RetiredExecutable.retire] moves executables to.
///
/// Under the same Dart data home as the `dart install` root, so moving an
/// executable here is a rename on the same volume.
String get retiredExecutablesDirectory =>
    p.join(getDartDataHome('serverpod_cli'), 'retired');

/// A running executable moved out of the app bundle `dart install` replaces.
///
/// Windows refuses to delete an executable while it runs, which makes
/// `dart install` fail to remove the bundle of the CLI doing the upgrade. It
/// does allow renaming one, so the executable is moved out of the bundle
/// before installing, and deleted by [deleteRetiredExecutables] once it no
/// longer runs.
class RetiredExecutable {
  /// Where the executable was before it was retired.
  final String originalPath;

  /// Where the executable is now.
  final String retiredPath;

  const RetiredExecutable._(this.originalPath, this.retiredPath);

  /// Moves [executable] into [directory], or returns `null` if it could not
  /// be moved.
  static RetiredExecutable? retire(
    final String executable, {
    final String? directory,
  }) {
    final retiredDirectory = directory ?? retiredExecutablesDirectory;
    final retiredPath = p.join(
      retiredDirectory,
      '${p.basename(executable)}.$pid.old',
    );

    try {
      Directory(retiredDirectory).createSync(recursive: true);
      File(executable).renameSync(retiredPath);
    } on FileSystemException {
      return null;
    }

    return RetiredExecutable._(executable, retiredPath);
  }

  /// Moves the executable back where it was, unless the install got far
  /// enough to delete the directory it came from or to put another
  /// executable there. Returns whether it was moved back.
  bool restore() {
    if (!Directory(p.dirname(originalPath)).existsSync()) return false;
    if (File(originalPath).existsSync()) return false;

    try {
      File(retiredPath).renameSync(originalPath);
      return true;
    } on FileSystemException {
      return false;
    }
  }
}

/// Deletes the executables retired by earlier upgrades, leaving any that are
/// still running for a later call.
void deleteRetiredExecutables({final String? directory}) {
  final retiredDirectory = Directory(directory ?? retiredExecutablesDirectory);

  try {
    if (!retiredDirectory.existsSync()) return;
    for (final entity in retiredDirectory.listSync()) {
      try {
        entity.deleteSync(recursive: true);
      } on FileSystemException {
        // Still running. Deleted by a later call.
      }
    }
  } on FileSystemException {
    // Cleanup is best effort, and never fails the command being run.
  }
}
