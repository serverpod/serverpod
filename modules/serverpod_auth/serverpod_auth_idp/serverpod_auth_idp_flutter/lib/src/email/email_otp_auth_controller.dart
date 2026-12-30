import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';

import 'email_flow_controller.dart';

export 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    show EmailOtpFlowScreen, OtpLoginRejectedException;

/// Controller for the passwordless email authentication flow, where users sign
/// in or sign up with a one-time password (OTP) sent to their email.
///
/// The flow starts on [EmailOtpFlowScreen.start]. Requesting and verifying a
/// code signs in existing accounts, while emails without an account continue
/// to [EmailOtpFlowScreen.completeRegistration] to create one. If
/// [allowPasswordSignIn] is `true`, users can also sign in with their password
/// and reset it.
///
/// The server must expose an endpoint extending `EmailOtpIdpBaseEndpoint`,
/// and be configured to send the codes, see
/// `EmailIdpConfig.sendOtpLoginVerificationCode`.
///
/// Example usage:
/// ```dart
/// final controller = EmailOtpAuthController(
///   client: client,
///   onAuthenticated: () {
///     // Do something when the user is authenticated.
///   },
/// );
///
/// // Request a one-time password for the email in `emailController`.
/// await controller.startOtpLogin();
///
/// // Verify the code in `verificationCodeController`, which signs in existing
/// // accounts.
/// await controller.verifyOtpCode();
///
/// // Create the account for an email without one.
/// await controller.finishOtpRegistration();
/// ```
class EmailOtpAuthController extends EmailFlowController<EmailOtpFlowScreen> {
  /// Whether users can choose to sign in with their password on the
  /// [EmailOtpFlowScreen.start] screen.
  ///
  /// Defaults to `false`.
  final bool allowPasswordSignIn;

  /// Creates a passwordless email authentication controller.
  EmailOtpAuthController({
    required super.client,
    this.allowPasswordSignIn = false,
    super.onAuthenticated,
    super.onError,
    super.emailValidation,
    super.passwordRequirements,
  }) : super(startScreen: EmailOtpFlowScreen.start);

  late final _flow = _ControllerEmailOtpAuthFlow(
    this,
    onError: reportError,
    onChanged: notifyListeners,
    onClearInputs: clearInputs,
  );

  @override
  EmailFlow<EmailOtpFlowScreen> createFlow() => _flow;

  /// Whether the password sign-in is expanded on the
  /// [EmailOtpFlowScreen.start] screen.
  bool get isPasswordSignInExpanded => _flow.isPasswordSignInExpanded;

  /// Whether the server allows setting a password when creating an account
  /// through the passwordless flow.
  ///
  /// Set when the one-time password is verified for an email without account.
  bool get otpAllowPassword => _flow.otpAllowPassword;

  /// Whether the optional password field is expanded on the
  /// [EmailOtpFlowScreen.completeRegistration] screen.
  bool get isRegistrationPasswordExpanded =>
      _flow.isRegistrationPasswordExpanded;

  @override
  EmailOtpFlowScreen get verifyPasswordResetScreen =>
      EmailOtpFlowScreen.verifyPasswordReset;

  @override
  EmailOtpFlowScreen get completePasswordResetScreen =>
      EmailOtpFlowScreen.completePasswordReset;

  /// Expands or collapses the password sign-in on the
  /// [EmailOtpFlowScreen.start] screen.
  ///
  /// Does nothing if [allowPasswordSignIn] is `false`.
  void togglePasswordSignIn() => _flow.togglePasswordSignIn();

  /// Expands or collapses the optional password field on the
  /// [EmailOtpFlowScreen.completeRegistration] screen.
  ///
  /// Collapsing clears the password, so that a hidden password is not set for
  /// the account. Does nothing if [otpAllowPassword] is `false`.
  void toggleRegistrationPassword() => _flow.toggleRegistrationPassword();

  @override
  void navigateTo(
    EmailOtpFlowScreen screen, {
    UuidValue? requestId,
    String? finishRequestToken,
  }) => _flow.defaultNavigateTo(
    screen,
    requestId: requestId,
    finishRequestToken: finishRequestToken,
  );

  /// Whether it is possible to navigate back to the previous screen.
  ///
  /// Returns `true` if the current screen is not the start screen.
  bool get canNavigateBack => _flow.canNavigateBack;

  /// Navigates back to the previous screen in the authentication flow.
  ///
  /// Returns `true` if the navigation was successful, and `false` if already on
  /// the start screen and there is no previous screen to navigate back to.
  bool navigateBack() => _flow.navigateBack();

  @override
  Future<void> resendVerificationCode() async {
    await switch (currentScreen) {
      EmailOtpFlowScreen.verify => startOtpLogin(),
      EmailOtpFlowScreen.verifyPasswordReset => startPasswordReset(),
      _ => throw StateError('Cannot resend code on screen: $currentScreen'),
    };
  }

  /// Starts a passwordless login by requesting a one-time password for the
  /// email from the text controller.
  ///
  /// On success, transitions to the [EmailOtpFlowScreen.verify] screen.
  /// On failure, transitions to error state with the error message.
  Future<void> startOtpLogin() =>
      _flow.startOtpLogin(email: emailController.text);

  /// Verifies the one-time password from the verification code controller.
  ///
  /// If an account exists for the email, the user is signed in and
  /// [onAuthenticated] is called. Otherwise, transitions to the
  /// [EmailOtpFlowScreen.completeRegistration] screen for the user to accept
  /// the terms and create the account with [finishOtpRegistration].
  /// On failure, transitions to error state with the error message.
  ///
  /// If the code was verified but completing the sign-in failed, e.g. due to a
  /// network error, calling this again retries the completion without
  /// verifying the code again. If the server no longer accepts the completion,
  /// e.g. because its response was lost after it succeeded, the user has to
  /// request a new code.
  Future<void> verifyOtpCode() =>
      _flow.verifyOtpCode(verificationCode: verificationCodeController.text);

  /// Creates the account for an email verified through the passwordless flow.
  ///
  /// Must only be called after the user accepted the terms. The password from
  /// the [passwordController] is set for the account if not empty and
  /// [otpAllowPassword] is `true`.
  ///
  /// On success, updates the session manager and calls [onAuthenticated].
  /// On failure, transitions to error state with the error message.
  Future<void> finishOtpRegistration() =>
      _flow.finishOtpRegistration(password: passwordController.text);
}

/// The flow of an [EmailOtpAuthController], which navigates through the
/// controller so that overrides of its `navigateTo` apply.
class _ControllerEmailOtpAuthFlow extends EmailOtpAuthFlow {
  _ControllerEmailOtpAuthFlow(
    this._controller, {
    required super.onError,
    required super.onChanged,
    required super.onClearInputs,
  }) : super(
         client: _controller.client,
         allowPasswordSignIn: _controller.allowPasswordSignIn,
         onAuthenticated: _controller.onAuthenticated,
         emailValidation: _controller.emailValidation,
       );

  final EmailOtpAuthController _controller;

  @override
  void navigateTo(
    EmailOtpFlowScreen screen, {
    UuidValue? requestId,
    String? finishRequestToken,
  }) => _controller.navigateTo(
    screen,
    requestId: requestId,
    finishRequestToken: finishRequestToken,
  );

  void defaultNavigateTo(
    EmailOtpFlowScreen screen, {
    UuidValue? requestId,
    String? finishRequestToken,
  }) => super.navigateTo(
    screen,
    requestId: requestId,
    finishRequestToken: finishRequestToken,
  );
}
