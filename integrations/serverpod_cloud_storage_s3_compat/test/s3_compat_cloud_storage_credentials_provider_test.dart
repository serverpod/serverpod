import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_cloud_storage_s3_compat/serverpod_cloud_storage_s3_compat.dart';
import 'package:test/test.dart';

void main() {
  final endpoints = CustomEndpointConfig(
    baseUri: Uri.https('s3.us-east-1.amazonaws.com', '/'),
  );
  final temporaryCredentials = S3Credentials(
    accessKeyId: 'ASIAEXAMPLE',
    secretAccessKey: 'secret',
    sessionToken: 'the-token',
    expiration: DateTime.now().add(const Duration(hours: 1)),
  );

  S3CompatCloudStorage createStorage({
    required S3Credentials credentials,
    required S3UploadStrategy uploadStrategy,
  }) {
    final provider = StaticCredentialsProvider(credentials);
    return S3CompatCloudStorage.withCredentialsProvider(
      storageId: 'test-storage',
      credentialsProvider: _NonStaticProvider(provider),
      bucket: 'test-bucket',
      region: 'us-east-1',
      public: false,
      endpoints: endpoints,
      uploadStrategy: uploadStrategy,
      client: S3Client.withCredentialsProvider(
        credentialsProvider: provider,
        bucket: 'test-bucket',
        region: 'us-east-1',
        endpoints: endpoints,
        httpClient: _OkClient(),
      ),
    );
  }

  group('Given a storage with temporary credentials', () {
    late _RecordingV2Strategy strategy;
    late S3CompatCloudStorage storage;

    setUp(() {
      strategy = _RecordingV2Strategy();
      storage = createStorage(
        credentials: temporaryCredentials,
        uploadStrategy: strategy,
      );
    });

    test(
      'when storing a file, '
      'then the strategy is called with the credentials',
      () async {
        await storage.storeFile(
          session: _RecordingSession(),
          path: 'file.txt',
          byteData: ByteData(1),
        );

        expect(strategy.uploadCredentials, same(temporaryCredentials));
      },
    );

    test(
      'when creating an upload description, '
      'then the strategy is called with the credentials',
      () async {
        await storage.createUploadDescription(
          session: _RecordingSession(),
          path: 'file.txt',
        );

        expect(strategy.descriptionCredentials, same(temporaryCredentials));
      },
    );

    test(
      'when creating a temporary download URL, '
      'then the URL includes the session token',
      () async {
        final url = await storage.temporaryDownloadUrl(
          session: _RecordingSession(),
          path: 'file.txt',
        );

        expect(url.queryParameters['X-Amz-Security-Token'], 'the-token');
      },
    );

    test(
      'when reading accessKey, '
      'then it throws a StateError',
      () {
        expect(() => storage.accessKey, throwsStateError);
      },
    );
  });

  test(
    'Given a storage with temporary credentials and an upload strategy that '
    'is not an S3UploadStrategyV2, '
    'when storing a file, '
    'then it throws a CloudStorageException',
    () async {
      final storage = createStorage(
        credentials: temporaryCredentials,
        uploadStrategy: _V1Strategy(),
      );

      await expectLater(
        storage.storeFile(
          session: _RecordingSession(),
          path: 'file.txt',
          byteData: ByteData(1),
        ),
        throwsA(
          isA<CloudStorageException>().having(
            (e) => e.message,
            'message',
            contains('S3UploadStrategyV2'),
          ),
        ),
      );
    },
  );

  test(
    'Given a storage with credentials without a session token and an upload '
    'strategy that is not an S3UploadStrategyV2, '
    'when storing a file, '
    'then the strategy is called with the keys',
    () async {
      final strategy = _V1Strategy();
      final storage = createStorage(
        credentials: const S3Credentials(
          accessKeyId: 'key',
          secretAccessKey: 'secret',
        ),
        uploadStrategy: strategy,
      );

      await storage.storeFile(
        session: _RecordingSession(),
        path: 'file.txt',
        byteData: ByteData(1),
      );

      expect(strategy.uploadAccessKey, 'key');
    },
  );

  test(
    'Given a storage created with fixed keys, '
    'when reading accessKey and secretKey, '
    'then the keys are returned',
    () {
      final storage = S3CompatCloudStorage(
        storageId: 'test-storage',
        accessKey: 'key',
        secretKey: 'secret',
        bucket: 'test-bucket',
        region: 'us-east-1',
        public: false,
        endpoints: endpoints,
        uploadStrategy: MultipartPostUploadStrategy(),
      );

      expect(storage.accessKey, 'key');
      expect(storage.secretKey, 'secret');
    },
  );

  test(
    'Given a storage with credentials that expire in 5 minutes, '
    'when creating a temporary download URL valid for 1 hour, '
    'then a warning is logged',
    () async {
      final storage = createStorage(
        credentials: S3Credentials(
          accessKeyId: 'ASIAEXAMPLE',
          secretAccessKey: 'secret',
          sessionToken: 'the-token',
          expiration: DateTime.now().add(const Duration(minutes: 5)),
        ),
        uploadStrategy: _RecordingV2Strategy(),
      );
      final session = _RecordingSession();

      await storage.temporaryDownloadUrl(
        session: session,
        path: 'file.txt',
        options: const TemporaryDownloadUrlOptions(
          expirationDuration: Duration(hours: 1),
        ),
      );

      expect(session.warnings.single, contains('credentials that signed it'));
    },
  );
}

/// Wraps a provider so the storage treats it as non-static.
class _NonStaticProvider implements S3CredentialsProvider {
  final S3CredentialsProvider _inner;

  _NonStaticProvider(this._inner);

  @override
  Future<S3Credentials> resolve() => _inner.resolve();
}

class _OkClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(
      const Stream.empty(),
      200,
      headers: {'content-length': '0'},
    );
  }
}

class _RecordingSession implements Session {
  final warnings = <String>[];

  @override
  void log(
    String message, {
    LogLevel? level,
    dynamic exception,
    StackTrace? stackTrace,
    Map<String, Object?>? metadata,
  }) {
    if (level == LogLevel.warning) warnings.add(message);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not implemented.');
}

class _RecordingV2Strategy extends S3UploadStrategyV2 {
  S3Credentials? uploadCredentials;
  S3Credentials? descriptionCredentials;

  @override
  String get uploadType => 'binary';

  @override
  bool get supportsPreventOverwrite => true;

  @override
  Future<void> uploadDataWithCredentials({
    required S3Credentials credentials,
    required String bucket,
    required String region,
    required ByteData data,
    required String path,
    required bool public,
    required S3EndpointConfig endpoints,
    FileMetadata metadata = const FileMetadata(),
    bool preventOverwrite = false,
  }) async {
    uploadCredentials = credentials;
  }

  @override
  Future<UploadDescription> createUploadDescriptionWithCredentials({
    required S3Credentials credentials,
    required String bucket,
    required String region,
    required String path,
    required Duration expiration,
    required int maxFileSize,
    required bool public,
    required S3EndpointConfig endpoints,
    FileMetadata metadata = const FileMetadata(),
    int? contentLength,
    bool preventOverwrite = false,
  }) async {
    descriptionCredentials = credentials;
    return BinaryUploadDescription(url: Uri.parse('https://example.com'));
  }
}

class _V1Strategy implements S3UploadStrategy {
  String? uploadAccessKey;

  @override
  String get uploadType => 'binary';

  @override
  bool get supportsPreventOverwrite => true;

  @override
  Future<void> uploadData({
    required String accessKey,
    required String secretKey,
    required String bucket,
    required String region,
    required ByteData data,
    required String path,
    required bool public,
    required S3EndpointConfig endpoints,
    FileMetadata metadata = const FileMetadata(),
    bool preventOverwrite = false,
  }) async {
    uploadAccessKey = accessKey;
  }

  @override
  Future<UploadDescription> createUploadDescription({
    required String accessKey,
    required String secretKey,
    required String bucket,
    required String region,
    required String path,
    required Duration expiration,
    required int maxFileSize,
    required bool public,
    required S3EndpointConfig endpoints,
    FileMetadata metadata = const FileMetadata(),
    int? contentLength,
    bool preventOverwrite = false,
  }) async {
    return BinaryUploadDescription(url: Uri.parse('https://example.com'));
  }
}
