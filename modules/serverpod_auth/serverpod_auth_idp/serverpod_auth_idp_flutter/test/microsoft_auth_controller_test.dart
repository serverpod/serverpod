import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('flutter_web_auth_2');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late MicrosoftAuthController controller;
  late List<MicrosoftAuthState> states;
  late List<Object> errors;
  late bool authenticated;

  setUpAll(() async {
    await MicrosoftSignInService.instance.ensureInitialized(
      clientId: 'test-client',
      redirectUri: 'test-app://callback',
      useWebview: false,
    );
  });

  setUp(() {
    states = [];
    errors = [];
    authenticated = false;
    controller = MicrosoftAuthController(
      client: _UnusedClient(),
      onAuthenticated: () => authenticated = true,
      onError: errors.add,
    );
    controller.addListener(() => states.add(controller.state));
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    controller.dispose();
  });

  void failAuthenticationWith(PlatformException exception) {
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'authenticate') {
        throw exception;
      }
      return null;
    });
  }

  group('Given a MicrosoftAuthController,', () {
    test(
      'when the platform reports CANCELED during sign-in, '
      'then it returns to idle without reporting an error or authenticating.',
      () async {
        failAuthenticationWith(
          PlatformException(code: 'CANCELED', message: 'User canceled login'),
        );

        await controller.signIn();

        expect(states, [MicrosoftAuthState.loading, MicrosoftAuthState.idle]);
        expect(controller.state, MicrosoftAuthState.idle);
        expect(controller.isLoading, isFalse);
        expect(controller.error, isNull);
        expect(controller.errorMessage, isNull);
        expect(errors, isEmpty);
        expect(authenticated, isFalse);
      },
    );

    test(
      'when a canceled sign-in follows a failed attempt, '
      'then it clears the previous error and returns to idle.',
      () async {
        failAuthenticationWith(PlatformException(code: 'TIMEOUT'));
        await controller.signIn();
        expect(controller.state, MicrosoftAuthState.error);
        expect(controller.error, isA<OAuth2PkceUnknownException>());
        states.clear();
        errors.clear();
        failAuthenticationWith(PlatformException(code: 'CANCELED'));

        await controller.signIn();

        expect(states, [MicrosoftAuthState.loading, MicrosoftAuthState.idle]);
        expect(controller.state, MicrosoftAuthState.idle);
        expect(controller.error, isNull);
        expect(controller.errorMessage, isNull);
        expect(errors, isEmpty);
        expect(authenticated, isFalse);
      },
    );

    test(
      'when the platform reports a different error during sign-in, '
      'then it enters the error state and retains the failure.',
      () async {
        failAuthenticationWith(PlatformException(code: 'TIMEOUT'));

        await controller.signIn();

        expect(states, [MicrosoftAuthState.loading, MicrosoftAuthState.error]);
        expect(controller.state, MicrosoftAuthState.error);
        expect(controller.isLoading, isFalse);
        expect(controller.error, isA<OAuth2PkceUnknownException>());
        expect(controller.errorMessage, isNotNull);
        expect(authenticated, isFalse);
      },
    );
  });
}

class _UnusedClient implements ServerpodClientShared {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw StateError('Unexpected client access: ${invocation.memberName}');
  }
}
