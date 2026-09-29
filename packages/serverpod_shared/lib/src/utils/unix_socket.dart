import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'file_ex.dart';

/// Throws a [SocketException] if the current platform does not support Unix
/// domain sockets.
///
/// On Windows, AF_UNIX sockets require Dart 3.11+. On macOS and Linux they
/// are always available.
void requireUnixSocketSupport() {
  if (!hasUnixSocketSupport()) {
    throw SocketException(
      'Unix domain sockets require Dart 3.11+ on Windows '
      '(current: ${Platform.version.split(' ').first}).',
    );
  }
}

/// Returns `true` if the current platform supports Unix domain sockets.
///
/// On Windows, AF_UNIX sockets require Dart 3.11+. On macOS and Linux they
/// are always available.
bool hasUnixSocketSupport() {
  if (Platform.isWindows) {
    final parts = Platform.version.split(' ').first.split('.');
    final major = int.parse(parts[0]);
    final minor = parts.length > 1 ? int.parse(parts[1]) : 0;

    if (major < 3 || (major == 3 && minor < 11)) return false;
  }
  return true; // supported on other platforms if it compiles
}

/// Returns the shortest equivalent form of [path].
///
/// Normalizes the path (removing `.`, `..`, duplicate separators), then
/// returns the shorter of the absolute and the relative-to-cwd forms.
String shortestPath(String path) {
  final normalized = p.canonicalize(path);
  final relative = p.relative(normalized);
  return relative.length < normalized.length ? relative : normalized;
}

/// Like [shortestPath], but the relative form is computed from [from] instead
/// of [Directory.current].
///
/// Useful when the consumer of the path operates from a different working
/// directory than the producer. For example, generating PostgreSQL's
/// `unix_socket_directories` setting: PG `chdir`s to PGDATA before binding,
/// so `from` should be the PGDATA path - not the cwd of the spawning Dart
/// process.
String shortestPathRelativeTo(String path, {required String from}) {
  final normalized = p.canonicalize(path);
  final relative = p.relative(normalized, from: p.canonicalize(from));
  return relative.length < normalized.length ? relative : normalized;
}

/// Maximum number of bytes a Unix domain socket path may occupy on the
/// current platform.
///
/// `sockaddr_un.sun_path` is 104 on macOS/iOS/BSD and 108 on Linux. Windows
/// AF_UNIX matches the Linux size.
int maxUnixSocketPathBytes() {
  if (Platform.isMacOS || Platform.isIOS) return 104;
  return 108;
}

/// Whether [shortestPath] of [path] fits the platform's `sun_path` limit.
bool unixSocketPathFits(String path) =>
    _unixSocketPathBytes(path) <= maxUnixSocketPathBytes();

/// Throws a [SocketException] if [path] (after shortening) does not fit within
/// the platform's `sockaddr_un.sun_path`.
void requireUnixSocketPathFits(String path) {
  if (unixSocketPathFits(path)) return;
  throw SocketException(
    'Unix socket path is too long for this platform '
    '(${_unixSocketPathBytes(path)} bytes; max ${maxUnixSocketPathBytes()} '
    'on ${Platform.operatingSystem}). '
    'Path: ${shortestPath(path)}',
  );
}

/// A path to the Unix socket at [path] that fits the platform's `sun_path`.
///
/// Returns [shortestPath] of [path] when it fits. Otherwise returns [path]
/// reached through a link to its directory. The link lives in a directory
/// private to the current user, created once per isolate with a random name,
/// and each socket directory gets one link, reused by every later call.
///
/// Throws a [SocketException] when not even the path through the link fits.
String reachableUnixSocketPath(String path) {
  if (unixSocketPathFits(path)) return shortestPath(path);

  final socketDir = p.canonicalize(p.dirname(path));
  final link = _socketDirLinks.putIfAbsent(socketDir, () {
    final linkDir = _socketLinkDir ??= _createPrivateTempDir('sp');
    return Link(
      p.join(linkDir.path, '${_socketDirLinks.length}'),
    )..createSync(socketDir);
  });
  final linked = p.join(link.path, p.basename(path));
  requireUnixSocketPathFits(linked);
  return linked;
}

Directory? _socketLinkDir;

/// A new directory under the system temp directory that only the current
/// user can access.
///
/// `createTempSync` leaves the mode to the platform: 0700 on macOS, but 0777
/// minus the umask on Linux.
Directory _createPrivateTempDir(String prefix) {
  final dir = Directory.systemTemp.createTempSync(prefix);
  if (Platform.isWindows) return dir;
  final result = Process.runSync('chmod', ['700', dir.path]);
  if (result.exitCode != 0) {
    dir.deleteSync();
    throw FileSystemException(
      'Could not restrict access: ${result.stderr}',
      dir.path,
    );
  }
  return dir;
}

final _socketDirLinks = <String, Link>{};

/// The bytes [shortestPath] of [path] takes in `sun_path`, NUL included.
int _unixSocketPathBytes(String path) =>
    utf8.encode(shortestPath(path)).length + 1;

/// Binds a [ServerSocket] to a Unix domain socket at [path].
///
/// Removes any stale socket file before binding and uses [shortestPath] to
/// minimize the path length.
Future<ServerSocket> bindUnixSocket(String path) async {
  requireUnixSocketSupport();
  requireUnixSocketPathFits(path);

  // Clean up stale socket file if it exists.
  await File(path).deleteIfExists();

  return ServerSocket.bind(
    InternetAddress(shortestPath(path), type: InternetAddressType.unix),
    0,
  );
}

/// Connects to a Unix domain socket at [path].
///
/// Uses [shortestPath] to minimize the path length (Unix sockets are limited
/// to 104-108 bytes). If [timeout] is provided, the connect attempt is
/// abandoned with a [SocketException] after that duration.
Future<Socket> connectUnixSocket(String path, {Duration? timeout}) async {
  requireUnixSocketSupport();
  requireUnixSocketPathFits(path);

  return Socket.connect(
    InternetAddress(shortestPath(path), type: InternetAddressType.unix),
    0,
    timeout: timeout,
  );
}

/// Closes [socket] without crashing Windows.
///
/// Windows blue-screens when a process exits after fully closing a Unix
/// socket whose peer is still open (dart-lang/sdk#65205). So on Windows this
/// closes the write side, keeps reading, and destroys the socket only once
/// the peer has closed. Elsewhere the socket is destroyed at once.
///
/// Pass the [subscription] of a [socket] that is already listened to. Its
/// handlers are replaced. [waitForPeer] overrides the platform default.
void closeUnixSocket(
  Socket socket, {
  StreamSubscription<List<int>>? subscription,
  bool? waitForPeer,
}) {
  if (!(waitForPeer ?? Platform.isWindows)) {
    unawaited(subscription?.cancel());
    socket.destroy();
    return;
  }

  void discard(Object? _) {}
  if (subscription == null) {
    socket.listen(discard, onError: discard, onDone: socket.destroy);
  } else {
    subscription
      ..onData(discard)
      ..onError(discard)
      ..onDone(socket.destroy);
  }
  unawaited(socket.close().then<void>(discard, onError: discard));
}
