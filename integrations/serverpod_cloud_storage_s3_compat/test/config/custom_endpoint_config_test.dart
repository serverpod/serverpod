import 'package:serverpod_cloud_storage_s3_compat/src/config/custom_endpoint_config.dart';
import 'package:test/test.dart';

void main() {
  group('Given a CustomEndpointConfig with HTTP base URI', () {
    late CustomEndpointConfig config;

    setUp(() {
      config = CustomEndpointConfig(
        baseUri: Uri.http('localhost:4566', '/'),
        serviceName: 'LocalStack',
      );
    });

    test(
      'when building bucket URI '
      'then it appends bucket to the base path',
      () {
        final uri = config.buildBucketUri('my-bucket', 'us-east-1');

        expect(uri.scheme, 'http');
        expect(uri.host, 'localhost');
        expect(uri.port, 4566);
        expect(uri.path, '/my-bucket');
      },
    );

    test(
      'when building bucket URI with different regions '
      'then it ignores the region parameter',
      () {
        final uri1 = config.buildBucketUri('my-bucket', 'us-east-1');
        final uri2 = config.buildBucketUri('my-bucket', 'eu-west-1');

        expect(uri1, uri2);
      },
    );

    test(
      'when building public URI '
      'then it builds path-style URL with bucket and file path',
      () {
        final uri = config.buildPublicUri(
          'my-bucket',
          'us-east-1',
          'path/to/file.txt',
        );

        expect(
          uri.toString(),
          'http://localhost:4566/my-bucket/path/to/file.txt',
        );
      },
    );

    test(
      'when building public URI for a path with a literal percent escape '
      'then the percent sign is encoded',
      () {
        final uri = config.buildPublicUri(
          'my-bucket',
          'us-east-1',
          'uploads/revenue%20report.pdf',
        );

        expect(uri.path, '/my-bucket/uploads/revenue%2520report.pdf');
      },
    );

    test(
      'when getting service name '
      'then it returns the configured name',
      () {
        expect(config.serviceName, 'LocalStack');
      },
    );

    test(
      'when building public URI with override host '
      'then the override host takes precedence',
      () {
        final overrideHost = Uri.https('cdn.example.com', '/assets');

        final uri = config.buildPublicUri(
          'my-bucket',
          'us-east-1',
          'file.txt',
          publicHost: overrideHost,
        );

        expect(uri.scheme, 'https');
        expect(uri.host, 'cdn.example.com');
        expect(uri.path, '/assets/my-bucket/file.txt');
      },
    );
  });

  group('Given a CustomEndpointConfig with HTTPS base URI and path prefix', () {
    late CustomEndpointConfig config;

    setUp(() {
      config = CustomEndpointConfig(
        baseUri: Uri.https('s3.example.com', '/v1/storage'),
        serviceName: 'Custom S3',
      );
    });

    test(
      'when building bucket URI '
      'then it correctly joins the base path with bucket',
      () {
        final uri = config.buildBucketUri('my-bucket', 'us-east-1');

        expect(uri.scheme, 'https');
        expect(uri.path, '/v1/storage/my-bucket');
      },
    );

    test(
      'when building public URI '
      'then it correctly joins all path components',
      () {
        final uri = config.buildPublicUri('my-bucket', 'us-east-1', 'file.txt');

        expect(uri.path, '/v1/storage/my-bucket/file.txt');
      },
    );
  });

  test(
    'Given a CustomEndpointConfig with default service name '
    'when getting service name '
    'then it returns the default',
    () {
      final config = CustomEndpointConfig(
        baseUri: Uri.http('localhost:4566', '/'),
      );

      expect(config.serviceName, 'S3-compatible storage');
    },
  );
}
