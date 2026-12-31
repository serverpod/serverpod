import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Resolves the path of the replica database [fileName], one file per user and
/// replica in the app support directory.
Future<String> replicaDatabasePath(String fileName) async {
  final dir = await getApplicationSupportDirectory();
  final dbDir = Directory(p.join(dir.path, 'serverpod_offline_sync_demo'));
  await dbDir.create(recursive: true);
  return p.join(dbDir.path, fileName);
}

/// Deletes the replica database at [path] and its WAL files. Returns whether
/// this platform can delete databases.
Future<bool> deleteReplicaDatabase(String path) async {
  for (final suffix in const ['', '-wal', '-shm']) {
    final file = File('$path$suffix');
    if (file.existsSync()) await file.delete();
  }
  return true;
}

/// A suffix that keeps this device's default users apart from other devices'.
/// A desktop app usually talks to a local server, so it uses the plain names.
String defaultUserSuffix() => '';
