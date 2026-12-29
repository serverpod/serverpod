import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    show AuthSuccess, ClientAuthSessionManagerExtension;
import 'package:serverpod_client/serverpod_client.dart';

import '../protocol/protocol.dart';
import 'email_flow.dart';

/// Represents the screens of the passwordless email authentication flow.
enum EmailOtpFlowScreen {
  /// Start screen - user enters email to receive a one-time password, or
  /// optionally signs in with a password instead.
  start,

  /// Verify screen - user enters the one-time password received by email to
  /// sign in.
  verify,

  /// Complete registration screen - shown after verifying the one-time
  /// password when no account exists for the email. The user accepts the
  /// terms and optionally sets a password to create the account.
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

/// The passwordless email authentication flow, where users sign in or sign up
/// with a one-time password (OTP) sent to their email, without any dependency
/// on a UI framework.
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
/// final flow = EmailOtpAuthFlow(
///   client: client,
///   onChanged: () {
///     // Render `flow.currentScreen` and `flow.state`.
///   },
/// );
///
/// await flow.startOtpLogin(email: email);
///
/// // Signs in existing accounts.
/// await flow.verifyOtpCode(verificationCode: code);
///
/// // Create the account for an email without one.
/// await flow.finishOtpRegistration();
/// ```
class EmailOtpAuthFlow extends EmailFlow<EmailOtpFlowScreen> {
  /// Whether users can choose to sign in with their password on the
  /// [EmailOtpFlowScreen.start] screen.
  ///
  /// Defaults to `false`.
  final bool allowPasswordSignIn;

  /// Creates a passwordless email authentication flow.
  EmailOtpAuthFlow({
    required super.client,
    this.allowPasswordSignIn = false,
    super.onAuthenticated,
    super.onError,
    super.emailValidation,
    super.onChanged,
    super.onClearInputs,
  }) : super(startScreen: EmailOtpFlowScreen.start);

  bool _isPasswordSignInExpanded = false;

  bool _otpAllowPassword = false;

  bool _isRegistrationPasswordExpanded = false;

  /// The token to complete the sign-in of an existing account, kept after the
  /// one-time password was verified so that [verifyOtpCode] can retry the
  /// completion if it fails, without verifying the already used code again.
  String? _otpLoginToken;

  /// Whether the password sign-in is expanded on the
  /// [EmailOtpFlowScreen.start] screen.
  bool get isPasswordSignInExpanded =>
      allowPasswordSignIn && _isPasswordSignInExpanded;

  /// Whether the server allows setting a password when creating an account
  /// through the passwordless flow.
  ///
  /// Set when the one-time password is verified for an email without account.
  bool get otpAllowPassword => _otpAllowPassword;

  /// Whether the optional password field is expanded on the
  /// [EmailOtpFlowScreen.completeRegistration] screen.
  bool get isRegistrationPasswordExpanded =>
      otpAllowPassword && _isRegistrationPasswordExpanded;

  EndpointEmailOtpIdpBase get _otpEndpoint {
    final endpoint = emailEndpoint;
    if (endpoint is EndpointEmailOtpIdpBase) return endpoint;
    throw StateError(
      'The email authentication endpoint does not support passwordless '
      'logins. Make sure your server endpoint extends '
      '"EmailOtpIdpBaseEndpoint" instead of "EmailIdpBaseEndpoint".',
    );
  }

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
  void togglePasswordSignIn() {
    if (!allowPasswordSignIn) return;
    _isPasswordSignInExpanded = !_isPasswordSignInExpanded;
    clearInputs({EmailFlowInput.password});
    setState(EmailAuthState.idle);
  }

  /// Expands or collapses the optional password field on the
  /// [EmailOtpFlowScreen.completeRegistration] screen.
  ///
  /// Collapsing clears the password, so that a hidden password is not set for
  /// the account. Does nothing if [otpAllowPassword] is `false`.
  void toggleRegistrationPassword() {
    if (!otpAllowPassword) return;
    _isRegistrationPasswordExpanded = !_isRegistrationPasswordExpanded;
    clearInputs({EmailFlowInput.password});
    setState(EmailAuthState.idle);
  }

  @override
  void navigateTo(
    EmailOtpFlowScreen screen, {
    UuidValue? requestId,
    String? finishRequestToken,
  }) {
    final isRegistration = screen == EmailOtpFlowScreen.completeRegistration;
    final isVerification =
        screen == EmailOtpFlowScreen.verify ||
        screen == EmailOtpFlowScreen.verifyPasswordReset;
    final isCompletion =
        isRegistration || screen == EmailOtpFlowScreen.completePasswordReset;

    // Leaving or restarting the verification abandons the pending sign-in.
    _otpLoginToken = null;
    if (isRegistration) _isRegistrationPasswordExpanded = false;
    if (!isVerification) this.requestId = null;
    if (!isCompletion) this.finishRequestToken = null;
    if (requestId != null) this.requestId = requestId;
    if (finishRequestToken != null) {
      this.finishRequestToken = finishRequestToken;
    }

    clearInputs({
      if (isRegistration) EmailFlowInput.legalNoticeAccepted,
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
      EmailOtpFlowScreen.start ||
      EmailOtpFlowScreen.verify ||
      EmailOtpFlowScreen.completeRegistration ||
      EmailOtpFlowScreen.requestPasswordReset => EmailOtpFlowScreen.start,
      EmailOtpFlowScreen.verifyPasswordReset ||
      EmailOtpFlowScreen.completePasswordReset =>
        EmailOtpFlowScreen.requestPasswordReset,
    });

    return true;
  }

  @override
  void resetState({bool notify = true}) {
    _otpLoginToken = null;
    super.resetState(notify: notify);
  }

  @override
  Future<void> resendVerificationCode({required String email}) async {
    await switch (currentScreen) {
      EmailOtpFlowScreen.verify => startOtpLogin(email: email),
      EmailOtpFlowScreen.verifyPasswordReset => startPasswordReset(
        email: email,
      ),
      _ => throw StateError('Cannot resend code on screen: $currentScreen'),
    };
  }

  /// Starts a passwordless login by requesting a one-time password for
  /// [email].
  ///
  /// On success, transitions to the [EmailOtpFlowScreen.verify] screen.
  /// On failure, transitions to error state with the error.
  Future<void> startOtpLogin({required String email}) async {
    await runGuarded(() async {
      final trimmedEmail = email.trim();
      emailValidation?.call(trimmedEmail);
      requestId = await _otpEndpoint.startOtpLogin(email: trimmedEmail);
      return EmailOtpFlowScreen.verify;
    });
  }

  /// Verifies the one-time password given as [verificationCode].
  ///
  /// If an account exists for the email, the user is signed in and
  /// [onAuthenticated] is called. Otherwise, transitions to the
  /// [EmailOtpFlowScreen.completeRegistration] screen for the user to accept
  /// the terms and create the account with [finishOtpRegistration].
  /// On failure, transitions to error state with the error.
  ///
  /// If the code was verified but completing the sign-in failed, e.g. due to a
  /// network error, calling this again retries the completion without
  /// verifying the code again. If the server no longer accepts the completion,
  /// e.g. because its response was lost after it succeeded, the user has to
  /// request a new code.
  Future<void> verifyOtpCode({required String verificationCode}) async {
    await runGuarded(() async {
      final pendingOtpLoginToken = _otpLoginToken;
      if (pendingOtpLoginToken != null) {
        await _finishOtpLogin(pendingOtpLoginToken);
        return null;
      }

      final otpLoginRequestId = requestId;
      if (otpLoginRequestId == null) {
        throw StateError('No login request was found to verify.');
      }

      final result = await _otpEndpoint.verifyOtpLoginCode(
        otpLoginRequestId: otpLoginRequestId,
        verificationCode: verificationCode.trim(),
      );

      if (result.accountExists) {
        _otpLoginToken = result.token;
        await _finishOtpLogin(result.token);
        return null;
      }

      finishRequestToken = result.token;
      _otpAllowPassword = result.allowPassword;
      return EmailOtpFlowScreen.completeRegistration;
    });
  }

  Future<void> _finishOtpLogin(String otpLoginToken) async {
    final AuthSuccess authSuccess;
    try {
      authSuccess = await _otpEndpoint.finishOtpLogin(
        otpLoginToken: otpLoginToken,
      );
    } on EmailAccountRequestException catch (e) {
      // The server rejected the token, so retrying can not succeed. This also
      // happens if a previous completion succeeded but its response was lost.
      _otpLoginToken = null;
      throw OtpLoginRejectedException(e);
    }

    _otpLoginToken = null;
    await client.auth.updateSignedInUser(authSuccess);
  }

  /// Creates the account for an email verified through the passwordless flow.
  ///
  /// Must only be called after the user accepted the terms. The [password] is
  /// set for the account if not empty and [otpAllowPassword] is `true`.
  ///
  /// On success, updates the session manager and calls [onAuthenticated].
  /// On failure, transitions to error state with the error.
  Future<void> finishOtpRegistration({String? password}) async {
    await runGuarded(() async {
      final finishRequestToken = this.finishRequestToken;
      if (finishRequestToken == null) {
        throw StateError('No login request was found to finish.');
      }

      final setsPassword =
          _otpAllowPassword && password != null && password.isNotEmpty;
      final authSuccess = await _otpEndpoint.finishOtpRegistration(
        otpLoginToken: finishRequestToken,
        password: setsPassword ? password : null,
      );

      await client.auth.updateSignedInUser(authSuccess);
      return null;
    });
  }
}

/// Exception thrown when the server no longer accepts the completion of a
/// passwordless sign-in, e.g. because the code expired or was already used.
///
/// The user has to request a new code to sign in.
class OtpLoginRejectedException implements Exception {
  /// The exception with which the server rejected the completion.
  final EmailAccountRequestException serverException;

  /// Creates a new [OtpLoginRejectedException].
  const OtpLoginRejectedException(this.serverException);

  @override
  String toString() => 'OtpLoginRejectedException($serverException)';
}
