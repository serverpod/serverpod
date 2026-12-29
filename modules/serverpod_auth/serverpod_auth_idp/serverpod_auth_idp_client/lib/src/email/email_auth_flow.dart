import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    show ClientAuthSessionManagerExtension;
import 'package:serverpod_client/serverpod_client.dart';

import 'email_flow.dart';

/// Represents the different screens in the email authentication flow.
enum EmailFlowScreen {
  /// Login screen - user enters email and password to sign in.
  login,

  /// Start registration screen - user enters email and terms checkbox to start
  /// the registration process.
  startRegistration,

  /// Verify registration code screen - user enters verification code to proceed
  /// with the registration process.
  verifyRegistration,

  /// Complete registration screen - user enters password to complete the
  /// registration process.
  completeRegistration,

  /// Request password reset screen - user enters email to request password
  /// reset.
  requestPasswordReset,

  /// Verify password reset screen - user enters verification code to proceed
  /// with the password reset process.
  verifyPasswordReset,

  /// Complete password reset screen - user enters new password to complete the
  /// password reset process.
  completePasswordReset,
}

/// The email authentication flow with login, registration and password reset,
/// without any dependency on a UI framework.
///
/// The values entered by the user are passed to the methods, and state changes
/// are reported through [onChanged].
///
/// Example usage:
/// ```dart
/// final flow = EmailAuthFlow(
///   client: client,
///   onChanged: () {
///     // Render `flow.currentScreen` and `flow.state`.
///   },
/// );
///
/// await flow.startRegistration(email: email);
/// await flow.verifyRegistrationCode(verificationCode: code);
/// await flow.finishRegistration(password: password);
/// ```
class EmailAuthFlow extends EmailFlow<EmailFlowScreen> {
  /// Creates an email authentication flow.
  EmailAuthFlow({
    required super.client,
    super.startScreen = EmailFlowScreen.login,
    super.onAuthenticated,
    super.onError,
    super.emailValidation,
    super.onChanged,
    super.onClearInputs,
  });

  @override
  EmailFlowScreen get verifyPasswordResetScreen =>
      EmailFlowScreen.verifyPasswordReset;

  @override
  EmailFlowScreen get completePasswordResetScreen =>
      EmailFlowScreen.completePasswordReset;

  /// Navigates to a specific screen in the authentication flow.
  ///
  /// The [requestId] and [finishRequestToken] parameters can be used to
  /// navigate to account creation or password reset verification screens
  /// directly. This is useful when starting the flow from a deep link or push
  /// notification.
  @override
  void navigateTo(
    EmailFlowScreen screen, {
    UuidValue? requestId,
    String? finishRequestToken,
  }) {
    final isVerification =
        screen == EmailFlowScreen.verifyRegistration ||
        screen == EmailFlowScreen.verifyPasswordReset;
    final isCompletion =
        screen == EmailFlowScreen.completeRegistration ||
        screen == EmailFlowScreen.completePasswordReset;

    if (!isVerification) this.requestId = null;
    if (!isCompletion) this.finishRequestToken = null;
    if (requestId != null) this.requestId = requestId;
    if (finishRequestToken != null) {
      this.finishRequestToken = finishRequestToken;
    }

    clearInputs({
      if (screen == EmailFlowScreen.startRegistration)
        EmailFlowInput.legalNoticeAccepted,
      if (isVerification) EmailFlowInput.verificationCode,
      if (isCompletion) EmailFlowInput.password,
    });

    showScreen(screen);
  }

  /// Whether it is possible to navigate back to the previous screen.
  ///
  /// Returns `true` if the current screen is not the start screen.
  bool get canNavigateBack => currentScreen != startScreen;

  /// Navigates back to the previous screen in the authentication flow.
  ///
  /// Returns `true` if the navigation was successful, and `false` if already on
  /// the start screen and there is no previous screen to navigate back to.
  bool navigateBack() {
    if (!canNavigateBack) return false;

    navigateTo(switch (currentScreen) {
      EmailFlowScreen.login => EmailFlowScreen.startRegistration,
      EmailFlowScreen.startRegistration => EmailFlowScreen.login,
      EmailFlowScreen.verifyRegistration => EmailFlowScreen.startRegistration,
      EmailFlowScreen.completeRegistration => EmailFlowScreen.startRegistration,
      EmailFlowScreen.requestPasswordReset => EmailFlowScreen.login,
      EmailFlowScreen.verifyPasswordReset =>
        EmailFlowScreen.requestPasswordReset,
      EmailFlowScreen.completePasswordReset =>
        EmailFlowScreen.requestPasswordReset,
    });

    return true;
  }

  /// Starts the registration process for a new user with [email].
  ///
  /// Validates the email and transitions to the verification screen.
  /// On failure, transitions to error state with the error.
  Future<void> startRegistration({required String email}) async {
    await runGuarded(() async {
      final trimmedEmail = email.trim();
      emailValidation?.call(trimmedEmail);
      requestId = await emailEndpoint.startRegistration(email: trimmedEmail);
      return EmailFlowScreen.verifyRegistration;
    });
  }

  /// Verifies the registration [verificationCode].
  ///
  /// On success, transitions to the screen to complete the registration.
  /// On failure, transitions to error state with the error.
  Future<void> verifyRegistrationCode({
    required String verificationCode,
  }) async {
    await runGuarded(() async {
      final registrationRequestId = requestId;
      if (registrationRequestId == null) {
        throw StateError('No registration request was found to verify.');
      }

      finishRequestToken = await emailEndpoint.verifyRegistrationCode(
        accountRequestId: registrationRequestId,
        verificationCode: verificationCode.trim(),
      );
      return EmailFlowScreen.completeRegistration;
    });
  }

  /// Completes the registration process by setting the [password].
  ///
  /// On success, updates the session manager and calls [onAuthenticated].
  /// On failure, transitions to error state with the error.
  Future<void> finishRegistration({required String password}) async {
    await runGuarded(() async {
      final finishRequestToken = this.finishRequestToken;
      if (finishRequestToken == null) {
        throw StateError('No registration request was found to finish.');
      }

      final authSuccess = await emailEndpoint.finishRegistration(
        registrationToken: finishRequestToken,
        password: password,
      );

      await client.auth.updateSignedInUser(authSuccess);
      return null;
    });
  }

  /// Resends the verification code to [email] based on the current screen.
  ///
  /// Define the resend code according to the current screen (registration or
  /// password reset verification). Throws an error if the current screen is not
  /// a verification screen.
  @override
  Future<void> resendVerificationCode({required String email}) async {
    await switch (currentScreen) {
      EmailFlowScreen.verifyRegistration => startRegistration(email: email),
      EmailFlowScreen.verifyPasswordReset => startPasswordReset(email: email),
      _ => throw StateError('Cannot resend code on screen: $currentScreen'),
    };
  }
}
