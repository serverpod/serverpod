import 'dart:async';

import 'package:email_validator/email_validator.dart';
import 'package:flutter/widgets.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';

import '../common/widgets/password_requirements/requirements.dart';
import 'email_auth_exceptions.dart';

export 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    show EmailAuthState;

/// Base class for the controllers of the email authentication flows, holding
/// the state, text inputs and requests shared by all of them.
///
/// The screens of a flow are values of [S]. Subclasses define the navigation
/// between them, and which screens the shared requests lead to.
abstract class EmailFlowController<S extends Enum> extends ChangeNotifier {
  /// The Serverpod client instance.
  final ServerpodClientShared client;

  /// The screen to display when starting the flow.
  final S startScreen;

  /// Callback when authentication is successful.
  final VoidCallback? onAuthenticated;

  /// Callback when an error occurs during authentication.
  ///
  /// The [error] parameter is an exception that should be shown to the user.
  /// Exceptions that should not be shown to the user are shown in the debug
  /// log, but not passed to the callback.
  final Function(Object error)? onError;

  /// The validation function to use for email validation.
  ///
  /// This function should throw an [InvalidEmailException] if the email is
  /// invalid, so the error can be displayed to the user.
  final void Function(String email) emailValidation;

  /// Optional list of password requirements to display to the user.
  ///
  /// If provided, these requirements will be shown in password forms to guide
  /// users on password creation. If null, will use a recommended safe default
  /// defined at [PasswordRequirement.defaultRequirements].
  final List<PasswordRequirement> passwordRequirements;

  /// Text controller for email input.
  late final emailController = TextEditingController();

  /// Text controller for password input.
  late final passwordController = TextEditingController();

  /// Text controller for verification code input.
  late final verificationCodeController = TextEditingController();

  /// Notifier for terms and conditions / privacy policy acceptance checkbox.
  late final legalNoticeAcceptedNotifier = ValueNotifier<bool>(false);

  /// Creates the controller of an email authentication flow.
  EmailFlowController({
    required this.client,
    required this.startScreen,
    this.onAuthenticated,
    this.onError,
    void Function(String email)? emailValidation,
    List<PasswordRequirement>? passwordRequirements,
  }) : emailValidation = emailValidation ?? validateEmail,
       passwordRequirements =
           passwordRequirements ?? PasswordRequirement.defaultRequirements {
    emailController.addListener(() {
      if (state == EmailAuthState.loading) return;
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 500), () {
        flow.checkEmail(emailController.text);
      });
    });

    passwordController.addListener(() {
      if (passwordController.text.isEmpty ||
          passwordController.text != _lastPassword) {
        setState(EmailAuthState.idle);
      }
      _lastPassword = passwordController.text;
    });

    legalNoticeAcceptedNotifier.addListener(notifyListeners);
  }

  String _lastPassword = '';

  Timer? _debounce;

  /// Default email validation function.
  ///
  /// This is the default validation function used by the controller. The
  /// [allowTopLevelDomains] and [allowEmailAliases] parameters can be used to
  /// customize the validation behavior.
  ///
  /// If [allowTopLevelDomains], users will be able to type only the top-level
  /// domain (e.g. email@example). This is useful when the email address is used
  /// for authentication, but a default domain is inferred by the app.
  ///
  /// If [allowEmailAliases] is `false`, users will not be able to use email
  /// aliases (e.g. email+alias@example.com), to keep a single user from
  /// creating multiple accounts. Aliases are allowed by default, since they
  /// are commonly used, e.g. to test an app with several accounts on one
  /// inbox.
  static void validateEmail(
    String email, {
    bool allowTopLevelDomains = false,
    bool allowEmailAliases = true,
  }) {
    if (!EmailValidator.validate(email, allowTopLevelDomains)) {
      throw const InvalidEmailException('Invalid email address');
    }
    if (!allowEmailAliases && email.contains('+')) {
      throw const InvalidEmailException('Email aliases are not allowed');
    }
  }

  /// The flow holding the state and running the requests of this controller.
  @protected
  late final EmailFlow<S> flow = createFlow();

  /// Creates the [flow] of this controller.
  ///
  /// The default flow uses the [navigateTo] and [resendVerificationCode] of
  /// this controller.
  @protected
  EmailFlow<S> createFlow() =>
      _ControllerEmailFlow(this, onChanged: notifyListeners);

  /// Clears the given user [inputs].
  @protected
  void clearInputs(Set<EmailFlowInput> inputs) {
    for (final input in inputs) {
      switch (input) {
        case EmailFlowInput.email:
          emailController.clear();
        case EmailFlowInput.password:
          passwordController.clear();
        case EmailFlowInput.verificationCode:
          verificationCodeController.clear();
        case EmailFlowInput.legalNoticeAccepted:
          legalNoticeAcceptedNotifier.value = false;
      }
    }
  }

  /// Logs the [error] of a failed request, and calls [onError] if it should be
  /// shown to the user.
  @protected
  void reportError(Object error) {
    debugPrint('[$runtimeType] ${currentScreen.name}: $error');

    final userFriendlyError = convertToUserFacingException(error);
    if (userFriendlyError != null) {
      onError?.call(userFriendlyError);
    }
  }

  /// The request ID of the current flow, if any.
  @protected
  UuidValue? get requestId => flow.requestId;

  @protected
  set requestId(UuidValue? value) => flow.requestId = value;

  /// The token to finish the current request, set after its verification code
  /// is verified.
  @protected
  String? get finishRequestToken => flow.finishRequestToken;

  @protected
  set finishRequestToken(String? value) => flow.finishRequestToken = value;

  /// The current screen in the authentication flow.
  S get currentScreen => flow.currentScreen;

  /// The current state of the authentication flow.
  EmailAuthState get state => flow.state;

  /// The screen showing the verification of the password reset code.
  @protected
  S get verifyPasswordResetScreen;

  /// The screen for setting the new password of a password reset.
  @protected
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
  /// To be called by [navigateTo] after preparing the inputs for the screen.
  @protected
  void showScreen(S screen) => flow.showScreen(screen);

  /// Clears the text controllers and previously set request ID, if not on
  /// a verification code screen. Pass [notify] as `false` if calling before
  /// [navigateTo] to avoid notifying listeners twice.
  void resetState({bool notify = true}) => flow.resetState(notify: notify);

  /// Whether the controller is currently processing a request.
  bool get isLoading => flow.isLoading;

  /// Whether the user is authenticated.
  bool get isAuthenticated => flow.isAuthenticated;

  /// The current error message, if any.
  String? get errorMessage => flow.errorMessage;

  /// The current error, if any.
  Object? get error => flow.error;

  @override
  void dispose() {
    _debounce?.cancel();
    emailController.dispose();
    passwordController.dispose();
    verificationCodeController.dispose();
    super.dispose();
  }

  /// The email authentication endpoint of the [client].
  @protected
  EndpointEmailIdpBase get emailEndpoint => flow.emailEndpoint;

  /// Logs in a user with email and password from the text controllers.
  ///
  /// On success, updates the session manager and calls [onAuthenticated].
  /// On failure, transitions to error state with the error message.
  Future<void> login() => flow.login(
    email: emailController.text,
    password: passwordController.text,
  );

  /// Starts the password reset process.
  ///
  /// Sends a password reset email to the provided email address.
  /// On success, transitions to the [verifyPasswordResetScreen].
  /// On failure, transitions to error state with the error message.
  Future<void> startPasswordReset() =>
      flow.startPasswordReset(email: emailController.text);

  /// Verifies the password reset verification code.
  ///
  /// On success, stores the finish password reset token to be used with
  /// [finishPasswordReset]. On failure, transitions to error state with the
  /// error message.
  Future<void> verifyPasswordResetCode() => flow.verifyPasswordResetCode(
    verificationCode: verificationCodeController.text,
  );

  /// Completes the password reset process with a new password.
  ///
  /// Use the [passwordController] to provide the new password. On success,
  /// updates the session manager and calls [onAuthenticated]. On failure,
  /// transitions to error state with the error message.
  Future<void> finishPasswordReset() => flow.finishPasswordReset(
    email: emailController.text,
    newPassword: passwordController.text,
  );

  /// Resends the verification code based on the current screen.
  ///
  /// Throws an error if the current screen is not a verification screen.
  Future<void> resendVerificationCode();

  /// Sets the current state of the authentication flow and notifies listeners.
  @protected
  void setState(EmailAuthState newState, {bool notify = true}) =>
      flow.setState(newState, notify: notify);

  /// Executes the given action and navigates to the screen it returns, or
  /// transitions to the authenticated state and calls [onAuthenticated] if it
  /// returns `null`.
  ///
  /// In case of an error, transitions to error state and calls [onError] only
  /// for exceptions that should be shown to the user.
  @protected
  Future<void> runGuarded(Future<S?> Function() action) =>
      flow.runGuarded(action);
}

/// The flow of controllers that do not create their own, which navigates and
/// resends codes through the controller.
class _ControllerEmailFlow<S extends Enum> extends EmailFlow<S> {
  _ControllerEmailFlow(this._controller, {required super.onChanged})
    : super(
        client: _controller.client,
        startScreen: _controller.startScreen,
        onAuthenticated: _controller.onAuthenticated,
        onError: _controller.reportError,
        emailValidation: _controller.emailValidation,
        onClearInputs: _controller.clearInputs,
      );

  final EmailFlowController<S> _controller;

  @override
  S get verifyPasswordResetScreen => _controller.verifyPasswordResetScreen;

  @override
  S get completePasswordResetScreen => _controller.completePasswordResetScreen;

  @override
  void navigateTo(
    S screen, {
    UuidValue? requestId,
    String? finishRequestToken,
  }) => _controller.navigateTo(
    screen,
    requestId: requestId,
    finishRequestToken: finishRequestToken,
  );

  @override
  Future<void> resendVerificationCode({required String email}) =>
      _controller.resendVerificationCode();
}

/// Exception thrown when an email is invalid.
class InvalidEmailException implements Exception {
  /// The reason why the email is invalid. This must be a human-readable message
  /// that can be displayed to the user.
  final String reason;

  /// Creates a new [InvalidEmailException].
  const InvalidEmailException(this.reason);

  @override
  String toString() => reason;
}
