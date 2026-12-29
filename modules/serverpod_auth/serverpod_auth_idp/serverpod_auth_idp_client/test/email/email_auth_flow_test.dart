import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';
import 'package:test/test.dart';

import '../test_utils/test_client.dart';

void main() {
  const email = 'user@serverpod.dev';
  const code = '123456';
  const password = 'StrongPassword123!';

  late TestClient client;
  late List<EmailAuthState> reportedStates;
  late List<Set<EmailFlowInput>> clearedInputs;
  late List<Object> reportedErrors;
  late int authenticatedCalls;

  EmailAuthFlow createFlow({void Function(String email)? emailValidation}) {
    late final EmailAuthFlow flow;
    return flow = EmailAuthFlow(
      client: client,
      emailValidation: emailValidation,
      onAuthenticated: () => authenticatedCalls++,
      onError: reportedErrors.add,
      onChanged: () => reportedStates.add(flow.state),
      onClearInputs: clearedInputs.add,
    );
  }

  setUp(() {
    client = TestClient();
    reportedStates = [];
    clearedInputs = [];
    reportedErrors = [];
    authenticatedCalls = 0;
  });

  group('Given an EmailAuthFlow', () {
    late EmailAuthFlow flow;

    setUp(() {
      flow = createFlow();
    });

    test(
      'when logging in, '
      'then the user is signed in with the trimmed email and the flow is authenticated.',
      () async {
        await flow.login(email: ' $email ', password: password);

        expect(client.email.calls, ['login($email, $password)']);
        expect(client.isSignedIn, isTrue);
        expect(flow.isAuthenticated, isTrue);
        expect(reportedStates, [
          EmailAuthState.loading,
          EmailAuthState.authenticated,
        ]);
        expect(authenticatedCalls, 1);
        expect(reportedErrors, isEmpty);
      },
    );

    test(
      'when logging in fails, '
      'then the flow is in error state and the error is reported as thrown.',
      () async {
        final failure = EmailAccountLoginException(
          reason: EmailAccountLoginExceptionReason.invalidCredentials,
        );
        client.email.failNext('login', failure);

        await flow.login(email: email, password: password);

        expect(flow.state, EmailAuthState.error);
        expect(flow.error, same(failure));
        expect(reportedErrors, [same(failure)]);
        expect(reportedStates, [EmailAuthState.loading, EmailAuthState.error]);
        expect(client.isSignedIn, isFalse);
        expect(authenticatedCalls, 0);
      },
    );

    test(
      'when starting the registration, '
      'then the code is requested for the trimmed email and the verification screen is shown with a cleared code.',
      () async {
        await flow.startRegistration(email: ' $email ');

        expect(client.email.calls, ['startRegistration($email)']);
        expect(flow.currentScreen, EmailFlowScreen.verifyRegistration);
        expect(flow.requestId, client.email.requestId);
        expect(flow.state, EmailAuthState.idle);
        expect(clearedInputs, [
          {EmailFlowInput.verificationCode},
        ]);
      },
    );

    test(
      'when verifying a registration code without a started registration, '
      'then the flow is in error state and no request is sent.',
      () async {
        await flow.verifyRegistrationCode(verificationCode: code);

        expect(flow.error, isA<StateError>());
        expect(client.email.calls, isEmpty);
      },
    );

    test(
      'when navigating to the registration verification with a request ID, '
      'then the request ID is used to verify the code.',
      () async {
        final requestId = const Uuid().v7obj();
        flow.navigateTo(
          EmailFlowScreen.verifyRegistration,
          requestId: requestId,
        );

        await flow.verifyRegistrationCode(verificationCode: code);

        expect(client.email.calls, [
          'verifyRegistrationCode($requestId, $code)',
        ]);
      },
    );

    test(
      'when navigating to the start of the registration, '
      'then the acceptance of the legal notice is cleared.',
      () {
        flow.navigateTo(EmailFlowScreen.startRegistration);

        expect(clearedInputs, [
          {EmailFlowInput.legalNoticeAccepted},
        ]);
      },
    );

    test(
      'when resending the verification code outside of a verification screen, '
      'then it throws a StateError.',
      () async {
        await expectLater(
          flow.resendVerificationCode(email: email),
          throwsStateError,
        );
      },
    );

    test(
      'when navigating back on the start screen, '
      'then it stays on the start screen.',
      () {
        final navigated = flow.navigateBack();

        expect(navigated, isFalse);
        expect(flow.currentScreen, EmailFlowScreen.login);
      },
    );

    test(
      'when resetting the state, '
      'then the text inputs are cleared.',
      () {
        flow.resetState();

        expect(clearedInputs, [
          {
            EmailFlowInput.email,
            EmailFlowInput.password,
            EmailFlowInput.verificationCode,
          },
        ]);
      },
    );
  });

  group('Given an EmailAuthFlow with an email validation', () {
    late EmailAuthFlow flow;
    late List<String> validatedEmails;

    setUp(() {
      validatedEmails = [];
      flow = createFlow(
        emailValidation: (email) {
          validatedEmails.add(email);
          if (!email.contains('@')) throw const FormatException('Invalid');
        },
      );
    });

    test(
      'when starting the registration with an invalid email, '
      'then the flow is in error state and no request is sent.',
      () async {
        await flow.startRegistration(email: 'invalid');

        expect(flow.error, isA<FormatException>());
        expect(reportedErrors, [isA<FormatException>()]);
        expect(flow.currentScreen, EmailFlowScreen.login);
        expect(client.email.calls, isEmpty);
      },
    );

    test(
      'when checking an invalid email, '
      'then the trimmed email is validated and the flow is in error state.',
      () {
        flow.checkEmail(' invalid ');

        expect(validatedEmails, ['invalid']);
        expect(flow.error, isA<FormatException>());
        expect(reportedErrors, isEmpty);
      },
    );

    test(
      'when checking a valid email after an invalid one, '
      'then the error is cleared.',
      () {
        flow.checkEmail('invalid');

        flow.checkEmail(email);

        expect(flow.state, EmailAuthState.idle);
        expect(flow.error, isNull);
      },
    );

    test(
      'when checking an empty email, '
      'then the flow is idle without validating.',
      () {
        flow.checkEmail('');

        expect(validatedEmails, isEmpty);
        expect(flow.state, EmailAuthState.idle);
      },
    );
  });

  group('Given an EmailAuthFlow with a started registration', () {
    late EmailAuthFlow flow;

    setUp(() async {
      flow = createFlow();
      await flow.startRegistration(email: email);
      client.email.calls.clear();
      clearedInputs.clear();
    });

    test(
      'when verifying the code, '
      'then the trimmed code is verified for the request and the completion screen is shown with a cleared password.',
      () async {
        await flow.verifyRegistrationCode(verificationCode: ' $code ');

        expect(client.email.calls, [
          'verifyRegistrationCode(${client.email.requestId}, $code)',
        ]);
        expect(flow.currentScreen, EmailFlowScreen.completeRegistration);
        expect(flow.finishRequestToken, TestEmailIdp.registrationToken);
        expect(clearedInputs, [
          {EmailFlowInput.password},
        ]);
      },
    );

    test(
      'when resending the verification code, '
      'then a new code is requested for the email.',
      () async {
        await flow.resendVerificationCode(email: email);

        expect(client.email.calls, ['startRegistration($email)']);
        expect(flow.currentScreen, EmailFlowScreen.verifyRegistration);
      },
    );

    test(
      'when navigating back, '
      'then the start of the registration is shown and the request is dropped.',
      () {
        final navigated = flow.navigateBack();

        expect(navigated, isTrue);
        expect(flow.currentScreen, EmailFlowScreen.startRegistration);
        expect(flow.requestId, isNull);
      },
    );

    test(
      'when resetting the state, '
      'then the request is dropped.',
      () {
        flow.resetState();

        expect(flow.requestId, isNull);
      },
    );
  });

  test(
    'Given an EmailAuthFlow with a verified registration code '
    'when finishing the registration, '
    'then the account is created with the password and the user is signed in.',
    () async {
      final flow = createFlow();
      await flow.startRegistration(email: email);
      await flow.verifyRegistrationCode(verificationCode: code);
      client.email.calls.clear();

      await flow.finishRegistration(password: password);

      expect(client.email.calls, [
        'finishRegistration(${TestEmailIdp.registrationToken}, $password)',
      ]);
      expect(client.isSignedIn, isTrue);
      expect(flow.state, EmailAuthState.authenticated);
      expect(authenticatedCalls, 1);
    },
  );

  test(
    'Given an EmailAuthFlow with a verified password reset code '
    'when finishing the password reset, '
    'then the password is reset and the user is signed in with the new password.',
    () async {
      final flow = createFlow();
      await flow.startPasswordReset(email: email);
      await flow.verifyPasswordResetCode(verificationCode: code);
      client.email.calls.clear();

      await flow.finishPasswordReset(email: email, newPassword: password);

      expect(client.email.calls, [
        'finishPasswordReset(${TestEmailIdp.passwordResetToken}, $password)',
        'login($email, $password)',
      ]);
      expect(client.isSignedIn, isTrue);
      expect(flow.state, EmailAuthState.authenticated);
      expect(authenticatedCalls, 1);
    },
  );
}
