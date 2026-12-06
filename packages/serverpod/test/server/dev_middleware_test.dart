import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';
import 'package:serverpod/src/generated/protocol.dart' as internal;
import 'package:serverpod/src/server/dev_auto_refresh_script.dart';
import 'package:test/test.dart';

import 'test_helpers/empty_endpoints.dart';

class _DummyRoute extends Route {
  @override
  FutureOr<Result> handleCall(Session session, Request request) {
    return Response.ok();
  }
}

class _HtmlRoute extends Route {
  @override
  FutureOr<Result> handleCall(Session session, Request request) {
    return Response.ok(
      body: Body.fromString(
        '<html><body></body></html>',
        mimeType: MimeType.html,
      ),
    );
  }
}

class _ThrowingRoute extends Route {
  bool throwOnCall = true;

  @override
  FutureOr<Result> handleCall(Session session, Request request) {
    if (throwOnCall) {
      throw StateError('render failure details');
    }
    return Response.ok(
      body: Body.fromString(
        '<html><body>recovered</body></html>',
        mimeType: MimeType.html,
      ),
    );
  }
}

class _HtmlErrorRoute extends Route {
  @override
  FutureOr<Result> handleCall(Session session, Request request) {
    return Response.internalServerError(
      body: Body.fromString(
        '<html><body>broken</body></html>',
        mimeType: MimeType.html,
      ),
    );
  }
}

class _PlainTextErrorRoute extends Route {
  @override
  FutureOr<Result> handleCall(Session session, Request request) {
    return Response.internalServerError(
      body: Body.fromString('plain error'),
    );
  }
}

void main() {
  final portZeroConfig = ServerConfig(
    port: 0,
    publicScheme: 'http',
    publicHost: 'localhost',
    publicPort: 0,
  );

  group('Given a WebServer started in dev mode', () {
    late Serverpod pod;
    late int port;
    late _ThrowingRoute throwingRoute;

    setUp(() async {
      pod = Serverpod(
        [],
        internal.Protocol(),
        EmptyEndpoints(),
        config: ServerpodConfig(
          apiServer: portZeroConfig,
          webServer: portZeroConfig,
        ),
      );

      throwingRoute = _ThrowingRoute();
      pod.webServer.addRoute(_DummyRoute(), '/dummy');
      pod.webServer.addRoute(_HtmlRoute(), '/page');
      pod.webServer.addRoute(throwingRoute, '/throwing');
      pod.webServer.addRoute(_HtmlErrorRoute(), '/html-error');
      pod.webServer.addRoute(_PlainTextErrorRoute(), '/plain-error');
      pod.webServer.setDevModeForTesting(true);

      await pod.start();
      port = pod.webServer.port!;
    });

    tearDown(() async {
      await pod.shutdown(exitProcess: false);
    });

    test(
      'when GET /__dev/version is called, '
      'then it returns the static change count as text',
      () async {
        final response = await http.get(
          Uri.parse('http://localhost:$port/__dev/version'),
        );

        expect(response.statusCode, 200);
        expect(response.body, '0');
      },
    );

    test(
      'when an HTML route is requested, '
      'then the auto-refresh script is injected',
      () async {
        final response = await http.get(
          Uri.parse('http://localhost:$port/page'),
        );

        expect(response.statusCode, 200);
        expect(response.body, contains('/__dev/version'));
      },
    );

    test(
      'when an HTML error response is returned, '
      'then the auto-refresh script is injected',
      () async {
        final response = await http.get(
          Uri.parse('http://localhost:$port/html-error'),
        );

        expect(response.statusCode, 500);
        expect(response.body, contains('broken'));
        expect(response.body, contains('/__dev/version'));
      },
    );

    test(
      'when a render exception is corrected, '
      'then the error page can refresh and the route recovers',
      () async {
        final errorResponse = await http.get(
          Uri.parse('http://localhost:$port/throwing'),
        );

        expect(errorResponse.statusCode, 500);
        expect(errorResponse.headers['content-type'], contains('text/html'));
        expect(errorResponse.body, contains('Internal Server Error'));
        expect(errorResponse.body, contains('/__dev/version'));
        expect(errorResponse.body, isNot(contains('render failure details')));

        throwingRoute.throwOnCall = false;
        final recoveredResponse = await http.get(
          Uri.parse('http://localhost:$port/throwing'),
        );

        expect(recoveredResponse.statusCode, 200);
        expect(recoveredResponse.body, contains('recovered'));
        expect(recoveredResponse.body, contains('/__dev/version'));
      },
    );

    test(
      'when a non-HTML error response is returned, '
      'then it is not modified',
      () async {
        final response = await http.get(
          Uri.parse('http://localhost:$port/plain-error'),
        );

        expect(response.statusCode, 500);
        expect(response.headers['content-type'], contains('text/plain'));
        expect(response.body, 'plain error');
      },
    );

    test(
      'when the dev auto-refresh script is inspected, '
      'then it contains a polling fetch to /__dev/version',
      () {
        expect(devAutoRefreshScript, contains('/__dev/version'));
        expect(devAutoRefreshScript, contains('location.reload()'));
      },
    );
  });

  group('Given a WebServer started without dev mode', () {
    late Serverpod pod;
    late int port;

    setUp(() async {
      pod = Serverpod(
        [],
        internal.Protocol(),
        EmptyEndpoints(),
        config: ServerpodConfig(
          apiServer: portZeroConfig,
          webServer: portZeroConfig,
        ),
      );

      pod.webServer.addRoute(_DummyRoute(), '/dummy');
      pod.webServer.addRoute(_HtmlRoute(), '/page');
      pod.webServer.addRoute(_ThrowingRoute(), '/throwing');
      pod.webServer.addRoute(_HtmlErrorRoute(), '/html-error');
      pod.webServer.addRoute(_PlainTextErrorRoute(), '/plain-error');
      pod.webServer.setDevModeForTesting(false);

      await pod.start();
      port = pod.webServer.port!;
    });

    tearDown(() async {
      await pod.shutdown(exitProcess: false);
    });

    test(
      'when GET /__dev/version is called, '
      'then it returns 404',
      () async {
        final response = await http.get(
          Uri.parse('http://localhost:$port/__dev/version'),
        );

        expect(response.statusCode, isNot(200));
      },
    );

    test(
      'when an HTML route is requested, '
      'then the auto-refresh script is not injected',
      () async {
        final response = await http.get(
          Uri.parse('http://localhost:$port/page'),
        );

        expect(response.statusCode, 200);
        expect(response.body, isNot(contains('/__dev/version')));
      },
    );

    test(
      'when an HTML error response is returned, '
      'then the auto-refresh script is not injected',
      () async {
        final response = await http.get(
          Uri.parse('http://localhost:$port/html-error'),
        );

        expect(response.statusCode, 500);
        expect(response.body, isNot(contains('/__dev/version')));
      },
    );

    test(
      'when a render exception occurs, '
      'then the plain 500 response is unchanged',
      () async {
        final response = await http.get(
          Uri.parse('http://localhost:$port/throwing'),
        );

        expect(response.statusCode, 500);
        expect(response.headers['content-type'], contains('text/plain'));
        expect(response.body, 'Internal Server Error');
        expect(response.body, isNot(contains('render failure details')));
      },
    );
  });
}
