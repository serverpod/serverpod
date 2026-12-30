import 'package:path/path.dart' as p;

/// Provides utility functions for working with paths.
class PathUtil {
  /// Tests if a file is in a whitelisted path. File paths should all be
  /// relative. Complete directories can be whitelisted by adding a trailing
  /// slash. The path and whitelisted paths are case sensitive and should be
  /// in unix/posix format.
  ///
  /// A path inside a whitelisted directory is rejected if the part after the
  /// directory contains a `..` segment or a backslash, since it could then
  /// resolve to a file outside of that directory.
  static bool isFileWhitelisted(String path, Set<String> whitelistedFiles) {
    return whitelistedFiles.any(
      (e) =>
          e == path ||
          (e.endsWith('/') &&
              path.startsWith(e) &&
              _staysInside(path.substring(e.length))),
    );
  }

  static bool _staysInside(String subPath) {
    return !subPath.contains(r'\') && !p.posix.split(subPath).contains('..');
  }

  /// Converts a relative path in unix/posix format to a platform specific
  /// relative path.
  static String relativePathToPlatformPath(String relativeUnixPath) {
    return p.context.joinAll(p.posix.split(relativeUnixPath));
  }
}
