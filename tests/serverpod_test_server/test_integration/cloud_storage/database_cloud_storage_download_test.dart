import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:serverpod/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_test_server/test_util/test_serverpod.dart';
import 'package:test/test.dart';

void main() {
  group('Given a running server with the default database cloud storage', () {
    const storageId = 'public';
    late Serverpod server;
    late Session session;

    /// [url], pointed at the bound test server port.
    Uri localUri(Uri url) => url.replace(
      scheme: 'http',
      host: 'localhost',
      port: server.server.port,
    );

    Future<void> storeFile(String path, {String? contentType}) =>
        session.storage.storeFile(
          storageId: storageId,
          path: path,
          byteData: ByteData.sublistView(Uint8List.fromList([1, 2, 3])),
          options: StoreFileOptions(
            metadata: FileMetadata(contentType: contentType),
          ),
        );

    Future<http.Response> downloadPublicFile(String path) async {
      final url = await session.storage.publicDownloadUrl(
        storageId: storageId,
        path: path,
      );
      return http.get(localUri(url));
    }

    setUp(() async {
      server = IntegrationTestServer.create();
      await server.startWithDatabase();
      session = await server.createSession(enableLogging: false);
    });

    tearDown(() async {
      await CloudStorageEntry.db.deleteWhere(
        session,
        where: (t) => Constant.bool(true),
      );
      await CloudStorageDirectDownloadEntry.db.deleteWhere(
        session,
        where: (t) => Constant.bool(true),
      );
      await session.close();
      await server.shutdown(exitProcess: false);
    });

    test(
      'when a file stored without a content type is downloaded, '
      'then the response has the content type of its extension',
      () async {
        const path = 'download/untyped.json';
        await storeFile(path);

        final response = await downloadPublicFile(path);

        expect(response.statusCode, HttpStatus.ok);
        expect(
          response.headers['content-type'],
          'application/json; charset=utf-8',
        );
      },
    );

    test(
      'when a file stored with a content type without parameters is downloaded, '
      'then the response has that content type with the default charset',
      () async {
        const path = 'download/plain.csv';
        await storeFile(path, contentType: 'text/csv');

        final response = await downloadPublicFile(path);

        expect(response.statusCode, HttpStatus.ok);
        expect(response.headers['content-type'], 'text/csv; charset=utf-8');
      },
    );

    test(
      'when a file stored with a UTF-8 charset in its content type is downloaded, '
      'then the response has that content type and charset',
      () async {
        const path = 'download/utf8.csv';
        await storeFile(path, contentType: 'text/csv; charset=utf-8');

        final response = await downloadPublicFile(path);

        expect(response.statusCode, HttpStatus.ok);
        expect(response.headers['content-type'], 'text/csv; charset=utf-8');
      },
    );

    test(
      'when a file stored with a charset in its content type is downloaded, '
      'then the response has that content type and charset',
      () async {
        const path = 'download/latin1.csv';
        await storeFile(path, contentType: 'text/csv; charset=iso-8859-1');

        final response = await downloadPublicFile(path);

        expect(response.statusCode, HttpStatus.ok);
        expect(
          response.headers['content-type'],
          'text/csv; charset=iso-8859-1',
        );
      },
    );

    test(
      'when a file stored with a charset Dart has no encoding for is downloaded, '
      'then the response has the content type without a charset',
      () async {
        const path = 'download/windows-1252.csv';
        await storeFile(path, contentType: 'text/csv; charset=windows-1252');

        final response = await downloadPublicFile(path);

        expect(response.statusCode, HttpStatus.ok);
        expect(response.headers['content-type'], 'text/csv');
      },
    );

    test(
      'when a file stored with a parameter other than charset in its content type is downloaded, '
      'then the response keeps the parameter',
      () async {
        const path = 'download/with-header.csv';
        await storeFile(path, contentType: 'text/csv; header=present');

        final response = await downloadPublicFile(path);

        expect(response.statusCode, HttpStatus.ok);
        final contentType = ContentTypeHeader.parse(
          response.headers['content-type']!,
        );
        expect(contentType.parameter('header'), 'present');
      },
    );

    test(
      'when a file is downloaded through a temporary URL with a content type override that has a charset, '
      'then the response has the override content type and charset',
      () async {
        const path = 'download/override.csv';
        await storeFile(path);
        final url = await session.storage.temporaryDownloadUrl(
          storageId: storageId,
          path: path,
          options: const TemporaryDownloadUrlOptions(
            contentType: 'text/csv; charset=iso-8859-1',
          ),
        );

        final response = await http.get(localUri(url));

        expect(response.statusCode, HttpStatus.ok);
        expect(
          response.headers['content-type'],
          'text/csv; charset=iso-8859-1',
        );
      },
    );
  });
}
