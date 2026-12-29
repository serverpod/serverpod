import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:serverpod_cli/src/util/sdk_resolver.dart' show isFlutterSdk;

/// Where the installer puts the Flutter SDK it manages, under
/// [serverpodDirectory].
String managedFlutterRootIn(String serverpodDirectory) =>
    p.join(serverpodDirectory, 'flutter');

/// The Flutter release `serverpod setup` installs when none is found.
///
/// Bump the version and the hashes in [pinnedFlutterArchiveFor] together:
/// each hash is the sha256 of that platform's stable archive.
const pinnedFlutterVersion = '3.47.7';

const _flutterReleases =
    'https://storage.googleapis.com/flutter_infra_release/releases/stable';

/// A Flutter release archive and the sha256 it must have.
typedef FlutterArchive = ({Uri url, String sha256});

/// The pinned archive for [abi], or `null` on a platform the installer does
/// not support.
FlutterArchive? pinnedFlutterArchiveFor(Abi abi) => switch (abi) {
  Abi.linuxX64 => (
    url: Uri.parse(
      '$_flutterReleases/linux/flutter_linux_$pinnedFlutterVersion-stable.tar.xz',
    ),
    sha256: 'af7455f540df951184c7953fbe3cf884766e7541dacf8571f9f582db03dd6230',
  ),
  Abi.macosArm64 => (
    url: Uri.parse(
      '$_flutterReleases/macos/flutter_macos_arm64_$pinnedFlutterVersion-stable.zip',
    ),
    sha256: 'dd9da574c3168460550117eb0e8dd0313ae934fabf64a82a6d557fff5fd1422e',
  ),
  Abi.macosX64 => (
    url: Uri.parse(
      '$_flutterReleases/macos/flutter_macos_$pinnedFlutterVersion-stable.zip',
    ),
    sha256: '17d39b000a5d0681e3f7b61a105a36f6f31dd41ab9073f625fd466f38035f901',
  ),
  _ => null,
};

/// A Flutter install step that failed, with a message for the user.
class FlutterInstallException implements Exception {
  final String message;

  const FlutterInstallException(this.message);

  @override
  String toString() => message;
}

/// Downloads [archive] to [target] and verifies its sha256.
///
/// Throws [FlutterInstallException] when the request fails, the connection
/// drops, or the hash does not match, leaving no file behind. [client] stands
/// in for a real one in tests.
Future<void> downloadFlutterArchive(
  FlutterArchive archive,
  File target, {
  http.Client? client,
}) async {
  final owned = client == null;
  final http.Client c = client ?? http.Client();
  try {
    // A GET through `send` follows redirects, so a file download has no
    // happy status other than 200.
    final response = await c.send(http.Request('GET', archive.url));
    if (response.statusCode != 200) {
      throw FlutterInstallException(
        'Downloading ${archive.url} failed with HTTP ${response.statusCode}.',
      );
    }
    target.parent.createSync(recursive: true);
    await response.stream.pipe(target.openWrite());
  } on http.ClientException catch (e) {
    throw _downloadFailed(archive, target, e);
  } on IOException catch (e) {
    throw _downloadFailed(archive, target, e);
  } finally {
    if (owned) c.close();
  }

  final digest = await sha256.bind(target.openRead()).first;
  if (digest.toString() != archive.sha256) {
    target.deleteSync();
    throw FlutterInstallException(
      'The Flutter archive from ${archive.url} did not match its checksum. '
      'Try again, and report it if it keeps happening.',
    );
  }
}

/// The error for a download that broke off, after removing what [target]
/// holds of it.
FlutterInstallException _downloadFailed(
  FlutterArchive archive,
  File target,
  Object error,
) {
  if (target.existsSync()) target.deleteSync();
  return FlutterInstallException(
    'Downloading ${archive.url} failed: $error\n'
    'Check your connection and run `serverpod setup` again.',
  );
}

/// Unpacks [archive] into [serverpodDirectory], replacing any Flutter already
/// there, and returns the SDK root.
///
/// Goes through the system `tar` or `unzip` because the SDK holds symbolic
/// links and executable bits that pure-Dart extraction does not keep. The
/// archive is unpacked beside the target first, so a failure leaves an
/// existing Flutter untouched and the final step is a rename.
Future<String> extractFlutterArchive(
  File archive,
  String serverpodDirectory,
) async {
  final root = managedFlutterRootIn(serverpodDirectory);
  final parent = Directory(serverpodDirectory)..createSync(recursive: true);
  final stage = parent.createTempSync('.flutter-');
  try {
    final (executable, arguments) = archive.path.endsWith('.zip')
        ? ('unzip', ['-q', archive.path, '-d', stage.path])
        : ('tar', ['-xJf', archive.path, '-C', stage.path]);
    final result = await Process.run(executable, arguments);
    if (result.exitCode != 0) {
      throw FlutterInstallException(
        'Unpacking ${archive.path} with $executable failed:\n${result.stderr}',
      );
    }
    final unpacked = Directory(p.join(stage.path, 'flutter'));
    if (!isFlutterSdk(unpacked.path)) {
      throw const FlutterInstallException(
        'The Flutter archive did not unpack to a Flutter SDK.',
      );
    }

    final existing = Directory(root);
    if (existing.existsSync()) existing.deleteSync(recursive: true);
    unpacked.renameSync(root);
  } finally {
    if (stage.existsSync()) stage.deleteSync(recursive: true);
  }
  return root;
}
