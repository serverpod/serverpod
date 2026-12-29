import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import 'package:serverpod/serverpod.dart';

import 'package:serverpod_test_client/serverpod_test_client.dart';
import 'package:serverpod_test_server/src/generated/endpoints.dart' as e;
import 'package:serverpod_test_server/src/generated/future_calls.dart';
import 'package:serverpod_test_server/src/generated/protocol.dart' as p;
import 'package:serverpod_test_server/test_util/test_serverpod.dart';

import 'test_exception_handler.dart';

class ExceptionRoute extends WidgetRoute {
  @override
  Future<TemplateWidget> build(Session session, Request request) async {
    throw UnimplementedError('ExceptionRoute not implemented');
  }
}

void main() {
  const timeout = Duration(seconds: 3);

  group('Given a serverpod server with a diagnostic event handler, '
      'when starting serverpod with its web server port already in use', () {
    var exceptionHandler = TestExceptionHandler();
    late Serverpod pod;
    late DiagnosticEventRecord<ExceptionEvent> record;

    // Fixed port distinct from other suites' (8080 is held by the
    // startup/shutdown subprocess) so it is the web server that collides,
    // deterministically, even when run concurrently.
    const sharedPort = 8077;

    setUpAll(() async {
      exceptionHandler = TestExceptionHandler();

      final config = ServerpodConfig(
        apiServer: ServerConfig(
          port: sharedPort,
          publicHost: 'localhost',
          publicPort: sharedPort,
          publicScheme: 'http',
        ),
        webServer: ServerConfig(
          port: sharedPort,
          publicHost: 'localhost',
          publicPort: 8081,
          publicScheme: 'http',
        ),
      );
      // Built directly rather than via IntegrationTestServer.create so the
      // configured ports are kept: this suite binds the api and web servers to
      // the same port on purpose, to force a bind collision. It has no
      // database, so it needs none of the per-suite harness.
      pod = Serverpod(
        ['-m', 'production'],
        p.Protocol(),
        e.Endpoints(),
        config: config,
        experimentalFeatures: ExperimentalFeatures(
          diagnosticEventHandlers: [exceptionHandler],
        ),
      );
      pod.webServer.addRoute(ExceptionRoute(), '/exception');
      final result = pod
          .start(runInGuardedZone: false)
          .timeout(const Duration(seconds: 5));
      await expectLater(result, throwsA(isA<ExitException>()));
      record = await exceptionHandler.events.first.timeout(timeout);
    });

    tearDownAll(() async {
      await pod.shutdown(exitProcess: false);
      exceptionHandler.eventsStreamController.close();
    });

    test(
      'then the diagnostic event handler gets called with a SocketException',
      () async {
        expect(record.event.exception, isA<SocketException>());
      },
    );

    test('then the diagnostic event exception names the port', () async {
      expect((record.event.exception as SocketException).port, sharedPort);
    });

    test('then the diagnostic event space is framework', () async {
      expect(record.space, equals(OriginSpace.framework));
    });

    test(
      'then the diagnostic event context is a DiagnosticEventContext',
      () async {
        expect(record.context.runtimeType, DiagnosticEventContext);
      },
    );

    test(
      'then the diagnostic event context has the expected content',
      () async {
        expect(
          record.context.toJson(),
          allOf([
            containsPair('serverId', 'default'),
            containsPair('serverName', 'Server default'),
            containsPair('serverRunMode', 'production'),
          ]),
        );
      },
    );
  });

  group(
    'Given a serverpod server with future calls and a diagnostic event handler',
    () {
      late Client client;
      var exceptionHandler = TestExceptionHandler();
      late Serverpod pod;

      setUp(() async {
        exceptionHandler = TestExceptionHandler();
        pod = IntegrationTestServer.create(
          experimentalFeatures: ExperimentalFeatures(
            diagnosticEventHandlers: [exceptionHandler],
          ),
        );
        await pod.startWithDatabase();
        client = Client(pod.apiUrl);
      });

      tearDown(() async {
        await pod.shutdown(exitProcess: false);
        exceptionHandler.eventsStreamController.close();
      });

      test(
        'when a client calls an endpoint method that schedules a future call that throws '
        'then the diagnostic event handler gets called',
        () async {
          await client.testFutureCalls.makeFutureCallThatThrows(
            SimpleData(num: 42),
          );

          final record = await exceptionHandler.events.first.timeout(
            const Duration(seconds: 6),
          );
          expect(record.event.exception, isA<Exception>());
          expect(record.space, equals(OriginSpace.application));
          expect(record.context, isA<FutureCallOpContext>());
          expect(
            record.context.toJson(),
            allOf([
              containsPair('retryAttempt', 0),
              containsPair('willRetry', false),
            ]),
          );
        },
      );

      test(
        'when a future call with a retry policy of one retry fails on every run '
        'then the context of each event has the retry attempt and whether a retry is scheduled.',
        () async {
          await pod.futureCalls
              .callWithDelay(Duration.zero)
              .withRetryPolicy(
                const FixedDelayRetryPolicy(
                  maxAttempts: 1,
                  delay: Duration.zero,
                ),
              )
              .testRetryCall
              .fail('temporary');

          final records = await exceptionHandler.events
              .take(2)
              .toList()
              .timeout(const Duration(seconds: 20));
          final contexts = records.map(
            (record) => record.context as FutureCallOpContext,
          );
          expect(
            contexts.map(
              (context) => (context.retryAttempt, context.willRetry),
            ),
            [(0, true), (1, false)],
          );
        },
      );

      test(
        'when an event is submitted with the session of a running future call '
        'then the context has the retry attempt and no retry decision.',
        () async {
          final session = FutureCallSession(
            server: pod.server,
            futureCallName: 'running-call',
            retryAttempt: 2,
            enableLogging: false,
          );
          addTearDown(session.close);

          pod.experimental.submitDiagnosticEvent(
            ExceptionEvent(Exception('Handled.'), StackTrace.current),
            session: session,
          );

          final record = await exceptionHandler.events.first.timeout(timeout);
          final context = record.context as FutureCallOpContext;
          expect(context.retryAttempt, 2);
          expect(context.willRetry, isNull);
        },
      );
    },
  );

  group('Given a serverpod server with a diagnostic event handler', () {
    late Client client;
    var exceptionHandler = TestExceptionHandler();
    late Serverpod pod;

    setUp(() async {
      exceptionHandler = TestExceptionHandler();
      pod = IntegrationTestServer.create(
        experimentalFeatures: ExperimentalFeatures(
          diagnosticEventHandlers: [exceptionHandler],
        ),
      );
      await pod.startWithDatabase();
      client = Client(pod.apiUrl);
    });

    tearDown(() async {
      await pod.shutdown(exitProcess: false);
      exceptionHandler.eventsStreamController.close();
    });

    test('when a client calls an endpoint method that throws an exception '
        'then the diagnostic event handler gets called', () async {
      final result = client.exceptionTest.throwNormalException();
      await expectLater(result, throwsA(isA<Exception>()));

      final record = await exceptionHandler.events.first.timeout(timeout);
      expect(record.event.exception, isA<Exception>());
      expect(record.space, equals(OriginSpace.application));
      expect(record.context, isA<MethodCallOpContext>());
      expect(
        record.context.toJson(),
        allOf([
          containsPair('serverId', 'default'),
          containsPair('serverName', 'Server default'),
          containsPair('serverRunMode', 'production'),
          containsPair('operationType', 'OperationType.method'),
          contains('sessionId'),
          containsPair('userAuthInfo', null),
          contains('remoteInfo'),
          containsPair(
            'uri',
            '${pod.apiUrl}exceptionTest/throwNormalException',
          ),
          containsPair('endpoint', 'exceptionTest'),
          containsPair('methodName', 'throwNormalException'),
        ]),
      );
    });

    test('when a client calls streaming method outStreamThrowsException '
        'then the diagnostic event handler gets called', () async {
      final stream = client.methodStreaming.outStreamThrowsException();
      await expectLater(stream, emitsError(isA<ConnectionClosedException>()));

      await Future.delayed(const Duration(seconds: 1));

      final record = await exceptionHandler.events.first.timeout(timeout);

      expect(record.event.exception, isA<Exception>());
      expect(record.space, equals(OriginSpace.application));
      expect(record.context, isA<StreamOpContext>());
    });

    test(
      'when a client calls streaming method outStreamThrowsSerializableException '
      'then the diagnostic event handler gets called',
      () async {
        var stream = client.methodStreaming
            .outStreamThrowsSerializableException();
        await expectLater(stream, emitsError(isA<ExceptionWithData>()));

        final record = await exceptionHandler.events.first.timeout(timeout);
        expect(record.event.exception, isA<Exception>());
        expect(record.space, equals(OriginSpace.application));
        expect(record.context, isA<StreamOpContext>());
      },
    );

    test(
      'when a client calls streaming method exceptionThrownBeforeStreamReturn '
      'then the diagnostic event handler gets called',
      () async {
        var stream = client.methodStreaming.exceptionThrownBeforeStreamReturn();
        await expectLater(stream, emitsError(isA<ConnectionClosedException>()));

        final record = await exceptionHandler.events.first.timeout(timeout);
        expect(record.event.exception, isA<Exception>());
        expect(record.space, equals(OriginSpace.application));
        expect(record.context, isA<StreamOpContext>());
      },
    );

    test('when a client calls streaming method exceptionThrownInStreamReturn '
        'then the diagnostic event handler gets called', () async {
      var stream = client.methodStreaming.exceptionThrownInStreamReturn();
      await expectLater(stream, emitsError(isA<ConnectionClosedException>()));

      final record = await exceptionHandler.events.first.timeout(timeout);
      expect(record.event.exception, isA<Exception>());
      expect(record.space, equals(OriginSpace.application));
      expect(record.context, isA<StreamOpContext>());
    });

    test('when a client calls method url with a wrongly typed argument '
        'then a bad request is returned and the diagnostic event handler '
        'is not called', () async {
      var response = await http.post(
        Uri.parse('${pod.apiUrl}simple/hello'),
        body: '{"name": [42]}',
      );

      expect(response.statusCode, HttpStatus.badRequest);
      await expectLater(
        exceptionHandler.events.first.timeout(timeout),
        throwsA(isA<TimeoutException>()),
      );
    });
  });

  group(
    'Given a serverpod server with a web route and a diagnostic event handler',
    () {
      var exceptionHandler = TestExceptionHandler();
      late Serverpod pod;

      setUp(() async {
        exceptionHandler = TestExceptionHandler();
        pod = IntegrationTestServer.create(
          experimentalFeatures: ExperimentalFeatures(
            diagnosticEventHandlers: [exceptionHandler],
          ),
        );
        pod.webServer.addRoute(ExceptionRoute(), '/exception');
        await pod.startWithDatabase();
      });

      tearDown(() async {
        await pod.shutdown(exitProcess: false);
        exceptionHandler.eventsStreamController.close();
      });

      test('when a client calls web url with malformed json '
          'then the diagnostic event handler gets called', () async {
        var response = http.get(
          Uri.parse('${pod.webUrl}exception'),
        );
        await response;

        final record = await exceptionHandler.events.first.timeout(timeout);
        expect(record.event.exception, isA<UnimplementedError>());
        expect(record.space, equals(OriginSpace.application));
        expect(record.context, isA<WebCallOpContext>());
      });
    },
  );

  group(
    'Given a serverpod server with a diagnostic event handler and a missing database, '
    'when starting serverpod',
    () {
      var exceptionHandler = TestExceptionHandler();
      late Serverpod pod;
      late DiagnosticEventRecord<ExceptionEvent> record;

      setUpAll(() async {
        exceptionHandler = TestExceptionHandler();

        final config = ServerpodConfig(
          database: DatabaseConfig(
            host: 'localhost',
            port: 9999,
            user: 'postgres',
            password: 'postgres',
            name: 'postgres',
          ),
          apiServer: ServerConfig(
            port: 8080,
            publicHost: 'localhost',
            publicPort: 8080,
            publicScheme: 'http',
          ),
        );
        pod = IntegrationTestServer.create(
          config: config,
          experimentalFeatures: ExperimentalFeatures(
            diagnosticEventHandlers: [exceptionHandler],
          ),
        );
        await pod.ensureDatabase();
        final result = pod
            .start(runInGuardedZone: false)
            .timeout(const Duration(seconds: 2));
        await expectLater(result, throwsA(isA<TimeoutException>()));
        record = await exceptionHandler.events.first.timeout(timeout);
      });

      tearDownAll(() async {
        await pod.shutdown(exitProcess: false);
        exceptionHandler.eventsStreamController.close();
      });

      test(
        'then the diagnostic event handler gets called with a Exception',
        () async {
          expect(record.event.exception, isA<SocketException>());
        },
      );

      test('then the diagnostic event exception message is correct', () async {
        expect(
          (record.event.exception as SocketException).message,
          contains('Connection refused'),
        );
      });

      test('then the diagnostic event message is correct', () async {
        expect(
          record.event.message,
          startsWith('Failed to connect to the database'),
        );
      });

      test('then the diagnostic event space is framework', () async {
        expect(record.space, equals(OriginSpace.framework));
      });

      test(
        'then the diagnostic event context is a DiagnosticEventContext',
        () async {
          expect(record.context.runtimeType, DiagnosticEventContext);
        },
      );

      test(
        'then the diagnostic event context has the expected content',
        () async {
          expect(
            record.context.toJson(),
            allOf([
              containsPair('serverId', 'default'),
              containsPair('serverName', ''),
              containsPair('serverRunMode', 'production'),
            ]),
          );
        },
      );
    },
  );
}
