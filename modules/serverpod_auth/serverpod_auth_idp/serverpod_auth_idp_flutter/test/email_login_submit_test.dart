import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

void main() {
  Future<_RecordingEmailAuthController> pumpLoginForm(
    WidgetTester tester,
  ) async {
    final controller = _RecordingEmailAuthController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SignInLocalizationProvider(
            child: EmailSignInWidget(controller: controller),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return controller;
  }

  Finder passwordField() => find.byWidgetPredicate(
    (widget) => widget is TextField && widget.obscureText,
  );

  testWidgets(
    'Given the login form with an email and a password, '
    'when Enter is pressed in the password field, '
    'then the user is signed in.',
    (tester) async {
      final controller = await pumpLoginForm(tester);
      controller.emailController.text = 'user@serverpod.dev';
      controller.passwordController.text = 'password';
      await tester.pump();

      await tester.showKeyboard(passwordField());
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(controller.loginCalls, 1);
    },
  );

  testWidgets(
    'Given the login form without a password, '
    'when Enter is pressed in the password field, '
    'then no sign in is attempted.',
    (tester) async {
      final controller = await pumpLoginForm(tester);
      controller.emailController.text = 'user@serverpod.dev';
      await tester.pump();

      await tester.showKeyboard(passwordField());
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(controller.loginCalls, 0);
    },
  );
}

class _RecordingEmailAuthController extends EmailAuthController {
  _RecordingEmailAuthController() : super(client: _TestClient());

  int loginCalls = 0;

  @override
  Future<void> login() async {
    loginCalls++;
  }
}

class _TestClient extends ServerpodClientShared {
  _TestClient()
    : super(
        'http://localhost:8080/',
        _TestSerializationManager(),
        streamingConnectionTimeout: null,
        connectionTimeout: null,
      );

  @override
  Map<String, EndpointRef> get endpointRefLookup => {};

  @override
  Map<String, ModuleEndpointCaller> get moduleLookup => {};

  @override
  Future<T> callServerEndpoint<T>(
    String endpoint,
    String method,
    Map<String, dynamic> args, {
    bool authenticated = true,
  }) async {
    throw UnimplementedError('Not used by this test.');
  }

  @override
  dynamic callStreamingServerEndpoint<T, G>(
    String endpoint,
    String method,
    Map<String, dynamic> args,
    Map<String, Stream> streams, {
    bool authenticated = true,
  }) {
    throw UnimplementedError('Not used by this test.');
  }
}

class _TestSerializationManager extends SerializationManager {}
