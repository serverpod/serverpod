import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';
import 'package:serverpod_cli/src/generated/version.dart';
import 'package:serverpod_cli/src/setup/flutter_install.dart';
import 'package:test/test.dart';

const _body = 'not really a Flutter SDK';

/// An archive whose content is [_body], served by [_serving].
final _archive = (
  url: Uri.parse('https://example.com/flutter.tar.xz'),
  sha256: sha256.convert(utf8.encode(_body)).toString(),
);

/// A client that answers every request with [status] and [_body].
http.Client _serving({int status = 200}) =>
    MockClient((request) async => http.Response(_body, status));

File _target() {
  final directory = Directory.systemTemp.createTempSync('serverpod_flutter');
  addTearDown(() => directory.deleteSync(recursive: true));
  return File(p.join(directory.path, 'flutter.tar.xz'));
}

void main() {
  test(
    'Given the pinned Flutter version, when checked against the SDK '
    'constraint the templates require, then it satisfies it',
    () {
      expect(
        VersionConstraint.parse(
          requiredFlutterSdk,
        ).allows(Version.parse(pinnedFlutterVersion)),
        isTrue,
        reason: 'Bump requiredFlutterSdk and pinnedFlutterVersion together.',
      );
    },
  );

  test(
    'Given Linux on x64, when picking the archive, '
    'then it is the stable tar.xz for the pinned version',
    () {
      final archive = pinnedFlutterArchiveFor(Abi.linuxX64);

      expect(
        archive?.url.path,
        endsWith('/linux/flutter_linux_$pinnedFlutterVersion-stable.tar.xz'),
      );
    },
  );

  test(
    'Given macOS on Apple silicon, when picking the archive, '
    'then it is the stable zip for the pinned version',
    () {
      final archive = pinnedFlutterArchiveFor(Abi.macosArm64);

      expect(
        archive?.url.path,
        endsWith(
          '/macos/flutter_macos_arm64_$pinnedFlutterVersion-stable.zip',
        ),
      );
    },
  );

  test(
    'Given macOS on Intel, when picking the archive, '
    'then it is the stable zip for the pinned version.',
    () {
      final archive = pinnedFlutterArchiveFor(Abi.macosX64);

      expect(
        archive?.url.path,
        endsWith('/macos/flutter_macos_$pinnedFlutterVersion-stable.zip'),
      );
    },
  );

  test(
    'Given Windows, when picking the archive, then there is none.',
    () {
      expect(pinnedFlutterArchiveFor(Abi.windowsX64), isNull);
    },
  );

  test(
    'Given an archive whose content matches its hash, when downloading, '
    'then the target holds that content',
    () async {
      final target = _target();

      await downloadFlutterArchive(_archive, target, client: _serving());

      expect(target.readAsStringSync(), _body);
    },
  );

  test(
    'Given a server that answers 404, when downloading, '
    'then it fails naming the status and leaves no file',
    () async {
      final target = _target();

      await expectLater(
        downloadFlutterArchive(_archive, target, client: _serving(status: 404)),
        throwsA(
          isA<FlutterInstallException>().having(
            (e) => e.message,
            'message',
            contains('404'),
          ),
        ),
      );
      expect(target.existsSync(), isFalse);
    },
  );

  test(
    'Given a connection that drops, when downloading, '
    'then it fails as an install error naming the URL and leaves no file',
    () async {
      final target = _target();
      final client = MockClient(
        (request) async => throw http.ClientException('reset', request.url),
      );

      await expectLater(
        downloadFlutterArchive(_archive, target, client: client),
        throwsA(
          isA<FlutterInstallException>().having(
            (e) => e.message,
            'message',
            contains(_archive.url.toString()),
          ),
        ),
      );
      expect(target.existsSync(), isFalse);
    },
  );

  test(
    'Given an archive whose content does not match its hash, '
    'when downloading, then it fails and the file is removed',
    () async {
      final target = _target();
      final tampered = (url: _archive.url, sha256: 'a' * 64);

      await expectLater(
        downloadFlutterArchive(tampered, target, client: _serving()),
        throwsA(
          isA<FlutterInstallException>().having(
            (e) => e.message,
            'message',
            contains('checksum'),
          ),
        ),
      );
      expect(target.existsSync(), isFalse);
    },
  );
}
