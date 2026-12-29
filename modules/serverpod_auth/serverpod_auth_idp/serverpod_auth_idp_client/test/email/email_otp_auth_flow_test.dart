import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';
import 'package:test/test.dart';

import '../test_utils/test_client.dart';

void main() {
  const email = 'user@serverpod.dev';
  const code = '123456';
  const password = 'StrongPassword123!';

  late TestClient client;
  late List<Set<EmailFlowInput>> clearedInputs;
  late int authenticatedCalls;

  EmailOtpAuthFlow createFlow({bool allowPasswordSignIn = false}) {
    return EmailOtpAuthFlow(
      client: client,
      allowPasswordSignIn: allowPasswordSignIn,
      onAuthenticated: () => authenticatedCalls++,
      onClearInputs: clearedInputs.add,
    );
  }

  setUp(() {
    clearedInputs = [];
    authenticatedCalls = 0;
  });

  group('Given an EmailOtpAuthFlow', () {
    late EmailOtpAuthFlow flow;

    setUp(() {
      client = TestClient();
      flow = createFlow();
    });

    test(
      'when starting the login, '
      'then the code is requested for the trimmed email and the verification screen is shown with a cleared code.',
      () async {
        await flow.startOtpLogin(email: ' $email ');

        expect(client.email.calls, ['startOtpLogin($email)']);
        expect(flow.currentScreen, EmailOtpFlowScreen.verify);
        expect(flow.requestId, client.email.requestId);
        expect(clearedInputs, [
          {EmailFlowInput.verificationCode},
        ]);
      },
    );

    test(
      'when verifying a code without a started login, '
      'then the flow is in error state and no request is sent.',
      () async {
        await flow.verifyOtpCode(verificationCode: code);

        expect(flow.error, isA<StateError>());
        expect(client.email.calls, isEmpty);
      },
    );

    test(
      'when toggling the password sign-in, '
      'then it stays collapsed.',
      () {
        flow.togglePasswordSignIn();

        expect(flow.isPasswordSignInExpanded, isFalse);
        expect(clearedInputs, isEmpty);
      },
    );
  });

  test(
    'Given an EmailOtpAuthFlow allowing the password sign-in '
    'when toggling the password sign-in, '
    'then it is expanded and the password is cleared.',
    () {
      client = TestClient();
      final flow = createFlow(allowPasswordSignIn: true);

      flow.togglePasswordSignIn();

      expect(flow.isPasswordSignInExpanded, isTrue);
      expect(clearedInputs, [
        {EmailFlowInput.password},
      ]);
    },
  );

  test(
    'Given an EmailOtpAuthFlow for a server without the passwordless endpoint '
    'when starting the login, '
    'then the flow is in error state.',
    () async {
      client = TestClient(exposesOtp: false);
      final flow = createFlow();

      await flow.startOtpLogin(email: email);

      expect(flow.error, isA<StateError>());
      expect(flow.currentScreen, EmailOtpFlowScreen.start);
    },
  );

  group('Given an EmailOtpAuthFlow with a requested code for an account', () {
    late EmailOtpAuthFlow flow;

    setUp(() async {
      client = TestClient(accountExists: true);
      flow = createFlow();
      await flow.startOtpLogin(email: email);
      client.email.calls.clear();
    });

    test(
      'when verifying the code, '
      'then the trimmed code is verified and the user is signed in.',
      () async {
        await flow.verifyOtpCode(verificationCode: ' $code ');

        expect(client.email.calls, [
          'verifyOtpLoginCode(${client.email.requestId}, $code)',
          'finishOtpLogin(${TestEmailIdp.otpToken})',
        ]);
        expect(client.isSignedIn, isTrue);
        expect(flow.state, EmailAuthState.authenticated);
        expect(authenticatedCalls, 1);
      },
    );

    test(
      'when the server rejects the completion of the sign-in, '
      'then the error is an OtpLoginRejectedException with the server exception.',
      () async {
        final rejection = EmailAccountRequestException(
          reason: EmailAccountRequestExceptionReason.expired,
        );
        client.email.failNext('finishOtpLogin', rejection);

        await flow.verifyOtpCode(verificationCode: code);

        expect(
          flow.error,
          isA<OtpLoginRejectedException>().having(
            (e) => e.serverException,
            'serverException',
            same(rejection),
          ),
        );
        expect(client.isSignedIn, isFalse);
      },
    );

    test(
      'when verifying the code again after the server rejected the completion of the sign-in, '
      'then the code is verified again.',
      () async {
        client.email.failNext(
          'finishOtpLogin',
          EmailAccountRequestException(
            reason: EmailAccountRequestExceptionReason.expired,
          ),
        );
        await flow.verifyOtpCode(verificationCode: code);
        client.email.calls.clear();

        await flow.verifyOtpCode(verificationCode: code);

        expect(client.email.calls, [
          'verifyOtpLoginCode(${client.email.requestId}, $code)',
          'finishOtpLogin(${TestEmailIdp.otpToken})',
        ]);
      },
    );
  });

  group('Given an EmailOtpAuthFlow with a verified code '
      'whose sign-in completion failed', () {
    late EmailOtpAuthFlow flow;

    setUp(() async {
      client = TestClient(accountExists: true);
      flow = createFlow();
      await flow.startOtpLogin(email: email);
      client.email.failNext('finishOtpLogin', Exception('Connection lost'));
      await flow.verifyOtpCode(verificationCode: code);
      client.email.calls.clear();
    });

    test(
      'when verifying the code again, '
      'then only the completion is retried and the user is signed in.',
      () async {
        await flow.verifyOtpCode(verificationCode: code);

        expect(client.email.calls, [
          'finishOtpLogin(${TestEmailIdp.otpToken})',
        ]);
        expect(client.isSignedIn, isTrue);
        expect(flow.state, EmailAuthState.authenticated);
      },
    );

    test(
      'when verifying a newly requested code, '
      'then the new code is verified.',
      () async {
        await flow.resendVerificationCode(email: email);
        client.email.calls.clear();

        await flow.verifyOtpCode(verificationCode: code);

        expect(client.email.calls, [
          'verifyOtpLoginCode(${client.email.requestId}, $code)',
          'finishOtpLogin(${TestEmailIdp.otpToken})',
        ]);
      },
    );

    test(
      'when verifying the code again after resetting the state, '
      'then the flow is in error state and no request is sent.',
      () async {
        flow.resetState();

        await flow.verifyOtpCode(verificationCode: code);

        expect(flow.error, isA<StateError>());
        expect(client.email.calls, isEmpty);
      },
    );
  });

  group('Given an EmailOtpAuthFlow with a verified code for an email '
      'without account on a server allowing passwords', () {
    late EmailOtpAuthFlow flow;

    setUp(() async {
      client = TestClient(accountExists: false, allowPassword: true);
      flow = createFlow();
      await flow.startOtpLogin(email: email);
      clearedInputs.clear();
      await flow.verifyOtpCode(verificationCode: code);
      client.email.calls.clear();
    });

    test(
      'when the code was verified, '
      'then the account creation screen is shown with cleared legal notice and password.',
      () {
        expect(flow.currentScreen, EmailOtpFlowScreen.completeRegistration);
        expect(flow.otpAllowPassword, isTrue);
        expect(flow.isRegistrationPasswordExpanded, isFalse);
        expect(clearedInputs, [
          {EmailFlowInput.legalNoticeAccepted, EmailFlowInput.password},
        ]);
        expect(client.isSignedIn, isFalse);
      },
    );

    test(
      'when finishing the registration with a password, '
      'then the account is created with the password and the user is signed in.',
      () async {
        await flow.finishOtpRegistration(password: password);

        expect(client.email.calls, [
          'finishOtpRegistration(${TestEmailIdp.otpToken}, $password)',
        ]);
        expect(client.isSignedIn, isTrue);
        expect(authenticatedCalls, 1);
      },
    );

    test(
      'when finishing the registration with an empty password, '
      'then the account is created without a password.',
      () async {
        await flow.finishOtpRegistration(password: '');

        expect(client.email.calls, [
          'finishOtpRegistration(${TestEmailIdp.otpToken}, null)',
        ]);
      },
    );

    test(
      'when toggling the registration password, '
      'then it is expanded and the password is cleared.',
      () {
        clearedInputs.clear();

        flow.toggleRegistrationPassword();

        expect(flow.isRegistrationPasswordExpanded, isTrue);
        expect(clearedInputs, [
          {EmailFlowInput.password},
        ]);
      },
    );
  });

  test(
    'Given an EmailOtpAuthFlow with a verified code for an email without '
    'account on a server not allowing passwords '
    'when finishing the registration with a password, '
    'then the account is created without a password.',
    () async {
      client = TestClient(accountExists: false, allowPassword: false);
      final flow = createFlow();
      await flow.startOtpLogin(email: email);
      await flow.verifyOtpCode(verificationCode: code);
      client.email.calls.clear();

      await flow.finishOtpRegistration(password: password);

      expect(flow.otpAllowPassword, isFalse);
      expect(client.email.calls, [
        'finishOtpRegistration(${TestEmailIdp.otpToken}, null)',
      ]);
    },
  );
}
