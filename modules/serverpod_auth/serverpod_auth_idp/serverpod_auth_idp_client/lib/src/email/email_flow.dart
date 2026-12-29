import 'dart:async';

import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    show ClientAuthSessionManagerExtension;
import 'package:serverpod_client/serverpod_client.dart';

import '../protocol/client.dart';

/// Represents the state of the email authentication flow.
enum EmailAuthState {
  /// Initial idle state of each screen.
  idle,

  /// Loading state while processing any request.
  loading,

  /// A request ended with error. The error can be retrieved from the flow.
  error,

  /// Authentication was successful, either by login, registration, or password reset.
  authenticated,
}

/// The values a user enters during an email authentication flow.
///
/// The flow does not hold these values. They are passed to its methods, and
/// the flow asks for them to be cleared through [EmailFlow.onClearInputs].
enum EmailFlowInput {
  /// The email address.
  email,

  /// The password.
  password,

  /// The verification code received by email.
  verificationCode,

  /// The acceptance of the terms and conditions / privacy policy.
  legalNoticeAccepted,
}

/// Base class for the email authentication flows, holding the state and
/// requests shared by all of them, without any dependency on a UI framework.
///
/// The screens of a flow are values of [S]. Subclasses define the navigation
/// between them, and which screens the shared requests lead to.
abstract class EmailFlow<S extends Enum> {
  /// The Serverpod client instance.
  final ServerpodClientShared client;

  /// The screen to display when starting the flow.
  final S startScreen;

  /// Callback when authentication is successful.
  final void Function()? onAuthenticated;

  /// Callback when a request fails, called with the error as it was thrown.
  final void Function(Object error)? onError;

  /// Optional validation of the email before a request that starts with it.
  ///
  /// This function should throw if the email is invalid.
  final void Function(String email)? emailValidation;

  /// Callback when the state, screen or error of the flow changes.
  final void Function()? onChanged;

  /// Callback when the flow requires the given user inputs to be cleared,
  /// called before the change that requires it is reported to [onChanged].
  final void Function(Set<EmailFlowInput> inputs)? onClearInputs;

  /// Creates an email authentication flow.
  EmailFlow({
    required this.client,
    required this.startScreen,
    this.onAuthenticated,
    this.onError,
    this.emailValidation,
    this.onChanged,
    this.onClearInputs,
  }) : _currentScreen = startScreen;

  S _currentScreen;

  EmailAuthState _state = EmailAuthState.idle;

  /// The request ID of the current flow, if any.
  UuidValue? requestId;

  /// The token to finish the current request, set after its verification code
  /// is verified.
  String? finishRequestToken;

  /// The current screen in the authentication flow.
  S get currentScreen => _currentScreen;

  /// The current state of the authentication flow.
  EmailAuthState get state => _state;

  /// The screen showing the verification of the password reset code.
  S get verifyPasswordResetScreen;

  /// The screen for setting the new password of a password reset.
  S get completePasswordResetScreen;

  /// Navigates to a specific screen in the authentication flow.
  ///
  /// The [requestId] and [finishRequestToken] parameters can be used to
  /// navigate to verification or completion screens directly. This is useful
  /// when starting the flow from a deep link or push notification.
  void navigateTo(
    S screen, {
    UuidValue? requestId,
    String? finishRequestToken,
  });

  /// Shows [screen] and resets the state to idle.
  ///
  /// To be called by [navigateTo] after preparing the flow for the screen.
  void showScreen(S screen) {
    _currentScreen = screen;
    setState(EmailAuthState.idle);
  }

  /// Requests [inputs] to be cleared through [onClearInputs].
  void clearInputs(Set<EmailFlowInput> inputs) {
    if (inputs.isEmpty) return;
    onClearInputs?.call(inputs);
  }

  /// Clears the text inputs and the pending request. Pass [notify] as `false`
  /// if calling before [navigateTo] to avoid reporting the change twice.
  void resetState({bool notify = true}) {
    clearInputs({
      EmailFlowInput.email,
      EmailFlowInput.password,
      EmailFlowInput.verificationCode,
    });
    requestId = null;
    finishRequestToken = null;
    setState(_state, notify: notify);
  }

  /// Whether the flow is currently processing a request.
  bool get isLoading => _state == EmailAuthState.loading;

  /// Whether the user is authenticated.
  bool get isAuthenticated => client.auth.isAuthenticated;

  /// The current error message, if any.
  String? get errorMessage => _error?.toString();

  /// The current error, if any.
  Object? get error => _state == EmailAuthState.error ? _error : null;
  Object? _error;

  /// The email authentication endpoint of the [client].
  EndpointEmailIdpBase get emailEndpoint {
    try {
      return client.getEndpointOfType<EndpointEmailIdpBase>();
    } on ServerpodClientEndpointNotFound catch (_) {
      throw StateError(
        'No email authentication endpoint found. Make sure you have extended '
        '"EndpointEmailIdpBase" in your server and exposed it.',
      );
    }
  }

  /// Checks [email] as typed by the user with [emailValidation].
  ///
  /// Transitions to error state if it is invalid, and to idle state if it is
  /// valid or empty.
  void checkEmail(String email) {
    if (email.isEmpty) return setState(EmailAuthState.idle);
    try {
      emailValidation?.call(email.trim());
      setState(EmailAuthState.idle);
    } catch (e) {
      _error = e;
      setState(EmailAuthState.error);
    }
  }

  /// Logs in a user with [email] and [password].
  ///
  /// On success, updates the session manager and calls [onAuthenticated].
  /// On failure, transitions to error state with the error.
  Future<void> login({
    required String email,
    required String password,
  }) async {
    await runGuarded(() async {
      final authSuccess = await emailEndpoint.login(
        email: email.trim(),
        password: password,
      );

      await client.auth.updateSignedInUser(authSuccess);
      return null;
    });
  }

  /// Starts the password reset process.
  ///
  /// Sends a password reset email to [email].
  /// On success, transitions to the [verifyPasswordResetScreen].
  /// On failure, transitions to error state with the error.
  Future<void> startPasswordReset({required String email}) async {
    await runGuarded(() async {
      requestId = await emailEndpoint.startPasswordReset(email: email.trim());
      return verifyPasswordResetScreen;
    });
  }

  /// Verifies the password reset [verificationCode].
  ///
  /// On success, stores the finish password reset token to be used with
  /// [finishPasswordReset]. On failure, transitions to error state with the
  /// error.
  Future<void> verifyPasswordResetCode({
    required String verificationCode,
  }) async {
    await runGuarded(() async {
      final passwordResetRequestId = requestId;
      if (passwordResetRequestId == null) {
        throw StateError('No password reset request was found to verify.');
      }

      finishRequestToken = await emailEndpoint.verifyPasswordResetCode(
        passwordResetRequestId: passwordResetRequestId,
        verificationCode: verificationCode.trim(),
      );
      return completePasswordResetScreen;
    });
  }

  /// Completes the password reset process with [newPassword], then logs in
  /// with [email].
  ///
  /// On success, updates the session manager and calls [onAuthenticated]. On
  /// failure, transitions to error state with the error.
  Future<void> finishPasswordReset({
    required String email,
    required String newPassword,
  }) async {
    await runGuarded(() async {
      final finishRequestToken = this.finishRequestToken;
      if (finishRequestToken == null) {
        throw StateError('No password reset request was found to finish.');
      }

      await emailEndpoint.finishPasswordReset(
        finishPasswordResetToken: finishRequestToken,
        newPassword: newPassword,
      );

      final authSuccess = await emailEndpoint.login(
        email: email.trim(),
        password: newPassword,
      );

      await client.auth.updateSignedInUser(authSuccess);
      return null;
    });
  }

  /// Resends the verification code to [email] based on the current screen.
  ///
  /// Throws an error if the current screen is not a verification screen.
  Future<void> resendVerificationCode({required String email});

  /// Sets the current state of the authentication flow and calls [onChanged].
  void setState(EmailAuthState newState, {bool notify = true}) {
    if (newState != EmailAuthState.error) _error = null;
    _state = newState;
    if (notify) onChanged?.call();
  }

  /// Executes the given action and navigates to the screen it returns, or
  /// transitions to the authenticated state and calls [onAuthenticated] if it
  /// returns `null`.
  ///
  /// In case of an error, transitions to error state and calls [onError].
  Future<void> runGuarded(Future<S?> Function() action) async {
    setState(EmailAuthState.loading);
    try {
      final targetScreen = await action();
      if (targetScreen != null) {
        navigateTo(targetScreen);
      } else {
        setState(EmailAuthState.authenticated);
        onAuthenticated?.call();
      }
    } catch (e) {
      _error = e;
      setState(EmailAuthState.error);

      // If we have a network error, start a timer to enable the action button
      // again after a short delay.
      if (e is ServerpodClientNetworkException) {
        Timer(const Duration(seconds: 1), () {
          setState(EmailAuthState.idle);
        });
      }

      onError?.call(e);
    }
  }
}
