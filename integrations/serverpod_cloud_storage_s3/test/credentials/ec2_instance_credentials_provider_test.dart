import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_cloud_storage_s3/serverpod_cloud_storage_s3.dart';
import 'package:test/test.dart';

void main() {
  late List<http.Request> requests;
  late Map<String, http.Response Function(http.Request)> routes;

  Ec2InstanceCredentialsProvider createProvider({String? roleName}) {
    return Ec2InstanceCredentialsProvider(
      roleName: roleName,
      httpClient: MockClient((request) async {
        requests.add(request);
        final route = routes['${request.method} ${request.url.path}'];
        return route?.call(request) ?? http.Response('', 404);
      }),
    );
  }

  final expiration = DateTime.now().toUtc().add(const Duration(hours: 6));
  final credentialsBody = jsonEncode({
    'Code': 'Success',
    'Type': 'AWS-HMAC',
    'AccessKeyId': 'ASIAEXAMPLE',
    'SecretAccessKey': 'secret',
    'Token': 'session-token',
    'Expiration': expiration.toIso8601String(),
  });

  setUp(() {
    requests = [];
    routes = {
      'PUT /latest/api/token': (_) => http.Response('imds-token', 200),
      'GET /latest/meta-data/iam/security-credentials/': (_) =>
          http.Response('my-role', 200),
      'GET /latest/meta-data/iam/security-credentials/my-role': (_) =>
          http.Response(credentialsBody, 200),
    };
  });

  group('Given an EC2 instance with an IAM role', () {
    test(
      'when resolving credentials, '
      'then the role credentials are returned',
      () async {
        final credentials = await createProvider().resolve();

        expect(credentials.accessKeyId, 'ASIAEXAMPLE');
        expect(credentials.secretAccessKey, 'secret');
        expect(credentials.sessionToken, 'session-token');
        expect(
          credentials.expiration!.millisecondsSinceEpoch,
          expiration.millisecondsSinceEpoch,
        );
      },
    );

    test(
      'when resolving credentials, '
      'then an IMDSv2 token is requested and sent with each lookup',
      () async {
        await createProvider().resolve();

        expect(
          requests.first.headers['X-aws-ec2-metadata-token-ttl-seconds'],
          isNotNull,
        );
        for (final request in requests.skip(1)) {
          expect(request.headers['X-aws-ec2-metadata-token'], 'imds-token');
        }
      },
    );

    test(
      'when resolving credentials with a role name, '
      'then the role is not looked up',
      () async {
        await createProvider(roleName: 'my-role').resolve();

        expect(
          requests.map((r) => r.url.path),
          isNot(contains('/latest/meta-data/iam/security-credentials/')),
        );
      },
    );

    test(
      'when resolving credentials twice, '
      'then the metadata service is called once',
      () async {
        final provider = createProvider();

        await provider.resolve();
        final count = requests.length;
        await provider.resolve();

        expect(requests, hasLength(count));
      },
    );
  });

  test(
    'Given an EC2 instance without an IAM role, '
    'when resolving credentials, '
    'then a CloudStorageException is thrown',
    () async {
      routes.remove('GET /latest/meta-data/iam/security-credentials/');

      await expectLater(
        createProvider().resolve(),
        throwsA(
          isA<CloudStorageException>().having(
            (e) => e.message,
            'message',
            contains('EC2 instance metadata service'),
          ),
        ),
      );
    },
  );

  test(
    'Given a credentials response with an error code, '
    'when resolving credentials, '
    'then a CloudStorageException is thrown',
    () async {
      routes['GET /latest/meta-data/iam/security-credentials/my-role'] = (_) =>
          http.Response(
            jsonEncode({'Code': 'AssumeRoleUnauthorizedAccess'}),
            200,
          );

      await expectLater(
        createProvider().resolve(),
        throwsA(
          isA<CloudStorageException>().having(
            (e) => e.message,
            'message',
            contains('AssumeRoleUnauthorizedAccess'),
          ),
        ),
      );
    },
  );

  test(
    'Given a metadata service that does not respond, '
    'when resolving credentials, '
    'then a CloudStorageException is thrown after the timeout',
    () async {
      final provider = Ec2InstanceCredentialsProvider(
        timeout: const Duration(milliseconds: 50),
        httpClient: MockClient((_) => Completer<http.Response>().future),
      );

      await expectLater(
        provider.resolve(),
        throwsA(isA<CloudStorageException>()),
      );
    },
  );
}
