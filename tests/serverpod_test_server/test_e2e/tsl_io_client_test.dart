@TestOn('vm')
library;

import 'dart:io';

import 'package:serverpod_service_client/serverpod_service_client.dart';
import 'package:test/test.dart';

import '../test_integration/ssl/ssl_cert.dart';

void main() {
  group('Given a local https server', () {
    late HttpServer server;

    setUp(() async {
      server = await HttpServer.bindSecure(
        'localhost',
        0,
        SecurityContext(withTrustedRoots: false)
          ..useCertificateChainBytes(Certificate.certChainBytes)
          ..usePrivateKeyBytes(Certificate.certKeyBytes, password: 'dartdart'),
      );
      server.listen(
        (request) => request.response.close(),
        // Handshakes rejected by the client surface as errors on the server.
        onError: (_) {},
      );
    });

    tearDown(() => server.close(force: true));

    test(
      'when calling it with a client that trusts its certificate '
      'then the request completes successfully.',
      () async {
        var client = Client(
          'https://localhost:${server.port}/',
          securityContext: SecurityContext(withTrustedRoots: false)
            ..setTrustedCertificatesBytes(Certificate.certChainBytes),
        );
        addTearDown(client.close);

        await expectLater(
          client.callServerEndpoint<void>('', '', {}),
          completes,
        );
      },
    );

    test(
      'when calling it with a client that does not trust its certificate '
      'then the request is rejected with a handshake exception.',
      () async {
        var client = Client('https://localhost:${server.port}/');
        addTearDown(client.close);

        await expectLater(
          client.callServerEndpoint<void>('', '', {}),
          throwsA(isA<HandshakeException>()),
        );
      },
    );
  });
}
