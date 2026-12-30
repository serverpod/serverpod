import 'package:serverpod/serverpod.dart';
import 'package:serverpod_cloud_storage_s3/serverpod_cloud_storage_s3.dart';
import 'package:test/test.dart';

class _FakeServerpod implements Serverpod {
  @override
  void loadCustomPasswords(
    List<({String envName, String alias})> envPasswords,
  ) {}

  @override
  String? getPassword(String key) => 'test-$key';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSession implements Session {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const preventOverwriteOptions = UploadOptions(
    contentLength: 4,
    maxFileSize: 4,
    preventOverwrite: true,
  );

  group('Given an S3CloudStorage without an upload strategy', () {
    late S3CloudStorage storage;

    setUp(() {
      storage = S3CloudStorage(
        serverpod: _FakeServerpod(),
        storageId: 'private',
        public: false,
        region: 'us-east-1',
        bucket: 'my-bucket',
      );
    });

    tearDown(() => storage.close());

    test(
      'when creating an upload description '
      'then it describes a multipart upload',
      () async {
        final description = await storage.createUploadDescription(
          session: _FakeSession(),
          path: 'file.bin',
        );

        expect(description, isA<MultipartUploadDescription>());
      },
    );

    test(
      'when creating an upload description with preventOverwrite '
      'then it throws an unsupported operation exception',
      () async {
        await expectLater(
          storage.createUploadDescription(
            session: _FakeSession(),
            path: 'file.bin',
            options: preventOverwriteOptions,
          ),
          throwsA(isA<CloudStorageUnsupportedOperationException>()),
        );
      },
    );
  });

  group('Given an S3CloudStorage with a PresignedPutUploadStrategy', () {
    late S3CloudStorage storage;

    setUp(() {
      storage = S3CloudStorage(
        serverpod: _FakeServerpod(),
        storageId: 'private',
        public: false,
        region: 'us-east-1',
        bucket: 'my-bucket',
        uploadStrategy: PresignedPutUploadStrategy(),
      );
    });

    tearDown(() => storage.close());

    test(
      'when creating an upload description with preventOverwrite '
      'then it describes a PUT upload with a signed If-None-Match header',
      () async {
        final description = await storage.createUploadDescription(
          session: _FakeSession(),
          path: 'file.bin',
          options: preventOverwriteOptions,
        );

        expect(
          description,
          isA<BinaryUploadDescription>()
              .having((d) => d.method, 'method', 'PUT')
              .having(
                (d) => d.headers,
                'headers',
                containsPair('If-None-Match', '*'),
              )
              .having(
                (d) => d.url.queryParameters['X-Amz-SignedHeaders']?.split(';'),
                'signed headers',
                contains('if-none-match'),
              ),
        );
      },
    );
  });
}
