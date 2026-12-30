import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final oauth = OAuth2PkceUtil(
    config: OAuth2PkceProviderClientConfig(
      authorizationEndpoint: Uri.https('example.com', '/authorize'),
      clientId: 'test-client',
      redirectUri: 'test-app://callback',
      callbackUrlScheme: 'test-app',
    ),
    useWebview: false,
  );

  const channel = MethodChannel('flutter_web_auth_2');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  group('Given an OAuth2PkceUtil,', () {
    test(
      'when the platform reports CANCELED, '
      'then it throws OAuth2PkceUserCancelledException with the platform message.',
      () async {
        messenger.setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'authenticate') {
            throw PlatformException(
              code: 'CANCELED',
              message: 'User canceled login',
            );
          }
          return null;
        });

        await expectLater(
          oauth.authorize(),
          throwsA(
            isA<OAuth2PkceUserCancelledException>().having(
              (exception) => exception.message,
              'message',
              'User canceled login',
            ),
          ),
        );
      },
    );

    test(
      'when the platform reports CANCELED without a message, '
      'then it throws OAuth2PkceUserCancelledException with a default message.',
      () async {
        messenger.setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'authenticate') {
            throw PlatformException(code: 'CANCELED');
          }
          return null;
        });

        await expectLater(
          oauth.authorize(),
          throwsA(
            isA<OAuth2PkceUserCancelledException>().having(
              (exception) => exception.message,
              'message',
              'User canceled login',
            ),
          ),
        );
      },
    );

    test(
      'when the platform reports a different error, '
      'then it preserves the platform error details and stack trace.',
      () async {
        final exception = PlatformException(
          code: 'TIMEOUT',
          message: 'Attempt timed out.',
        );
        messenger.setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'authenticate') {
            throw exception;
          }
          return null;
        });

        await expectLater(
          oauth.authorize(),
          throwsA(
            isA<OAuth2PkceUnknownException>()
                .having(
                  (exception) => exception.originalException,
                  'originalException',
                  isA<PlatformException>()
                      .having(
                        (platformException) => platformException.code,
                        'code',
                        exception.code,
                      )
                      .having(
                        (platformException) => platformException.message,
                        'message',
                        exception.message,
                      ),
                )
                .having(
                  (exception) => exception.stackTrace,
                  'stackTrace',
                  isA<StackTrace>(),
                ),
          ),
        );
      },
    );

    test(
      'when an unexpected exception is thrown, '
      'then it preserves the original exception and its stack trace.',
      () async {
        final exception = Exception('Something went wrong');
        final stackTrace = StackTrace.current;
        messenger.setMockMessageHandler(channel.name, (_) {
          Error.throwWithStackTrace(exception, stackTrace);
        });

        await expectLater(
          oauth.authorize(),
          throwsA(
            isA<OAuth2PkceUnknownException>()
                .having(
                  (exception) => exception.originalException,
                  'originalException',
                  same(exception),
                )
                .having(
                  (exception) => exception.stackTrace,
                  'stackTrace',
                  isA<StackTrace>().having(
                    (trace) => trace.toString(),
                    'toString()',
                    stackTrace.toString(),
                  ),
                ),
          ),
        );
      },
    );

    test(
      'when an OAuth2PkceException is thrown, '
      'then it rethrows the same exception without wrapping it.',
      () async {
        const exception = OAuth2PkceUserCancelledException(
          'User canceled login',
        );
        messenger.setMockMessageHandler(channel.name, (_) {
          throw exception;
        });

        await expectLater(oauth.authorize(), throwsA(same(exception)));
      },
    );
  });
}
