import 'dart:js_interop';
import 'dart:math';

/// Names the browser database for [fileName]. The browser has no file system,
/// so the name identifies the database in the origin's storage.
Future<String> replicaDatabasePath(String fileName) async => fileName;

/// Browser databases can't be deleted here. Returns false, so a database that
/// fails to open stays as it is. Clearing the site data removes it.
Future<bool> deleteReplicaDatabase(String path) async => false;

const _suffixKey = 'serverpod_offline_sync_demo.userSuffix';

/// A suffix that keeps this browser's default users apart from other
/// visitors', since a hosted demo server is shared. It is kept in local
/// storage, so a reload reopens the same users and their databases.
String defaultUserSuffix() {
  final stored = _localStorage.getItem(_suffixKey);
  if (stored != null && stored.isNotEmpty) return stored;

  const alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';
  final random = Random.secure();
  final suffix = List.generate(
    4,
    (_) => alphabet[random.nextInt(alphabet.length)],
  ).join();
  _localStorage.setItem(_suffixKey, suffix);
  return suffix;
}

@JS('localStorage')
external _Storage get _localStorage;

extension type _Storage(JSObject _) implements JSObject {
  external String? getItem(String key);
  external void setItem(String key, String value);
}
