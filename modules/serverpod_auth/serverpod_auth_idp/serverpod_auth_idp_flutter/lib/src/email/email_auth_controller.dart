import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';

import 'email_flow_controller.dart';

export 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    show EmailFlowScreen;

export 'email_flow_controller.dart' show EmailAuthState, InvalidEmailException;

/// Controller for managing email-based authentication flows.
///
/// This controller handles all the business logic for email authentication,
/// including login, registration, and email verification. It can be used
/// with any UI implementation.
///
/// Example usage:
/// ```dart
/// final controller = EmailAuthController(
///   client: client,
///   onAuthenticated: () {
///     // Do something when the user is authenticated.
///     //
///     // NOTE: You should not navigate to the home screen here, otherwise
///     // the user will have to sign in again every time they open the app.
///   },
/// );
///
/// // Login
/// await controller.login();
///
/// // Start registration
/// await controller.startRegistration();
///
/// // Finish registration
/// await controller.finishRegistration();
///
/// // Listen to state changes
/// controller.addListener(() {
///   // UI will rebuild automatically
///   // Can use `controller.state` to access the current state.
/// });
/// ```
class EmailAuthController extends EmailFlowController<EmailFlowScreen> {
  /// Creates an email authentication controller.
  EmailAuthController({
    required super.client,
    super.startScreen = EmailFlowScreen.login,
    super.onAuthenticated,
    super.onError,
    super.emailValidation,
    super.passwordRequirements,
  });

  late final _flow = _ControllerEmailAuthFlow(
    this,
    onError: reportError,
    onChanged: notifyListeners,
    onClearInputs: clearInputs,
  );

  @override
  EmailFlow<EmailFlowScreen> createFlow() => _flow;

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
  }) => EmailFlowController.validateEmail(
    email,
    allowTopLevelDomains: allowTopLevelDomains,
    allowEmailAliases: allowEmailAliases,
  );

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

  /// Starts the registration process for a new user with email only.
  ///
  /// Validates the email and transitions to the set password screen.
  /// On failure, transitions to error state with the error message.
  Future<void> startRegistration() =>
      _flow.startRegistration(email: emailController.text);

  /// Submits the registration process and sends verification email.
  ///
  /// Sends a verification email to the email address from the text controller.
  /// On success, transitions to verification screen.
  /// On failure, transitions to error state with the error message.
  Future<void> verifyRegistrationCode() => _flow.verifyRegistrationCode(
    verificationCode: verificationCodeController.text,
  );

  /// Completes the registration process with the verification code.
  ///
  /// On success, updates the session manager and calls [onAuthenticated].
  /// On failure, transitions to error state with the error message.
  Future<void> finishRegistration() =>
      _flow.finishRegistration(password: passwordController.text);

  /// Resends the verification code based on the current screen.
  ///
  /// Define the resend code according to the current screen (registration or
  /// password reset verification). Throws an error if the current screen is not
  /// a verification screen.
  @override
  Future<void> resendVerificationCode() async {
    await switch (currentScreen) {
      EmailFlowScreen.verifyRegistration => startRegistration(),
      EmailFlowScreen.verifyPasswordReset => startPasswordReset(),
      _ => throw StateError('Cannot resend code on screen: $currentScreen'),
    };
  }
}

/// The flow of an [EmailAuthController], which navigates through the
/// controller so that overrides of its `navigateTo` apply.
class _ControllerEmailAuthFlow extends EmailAuthFlow {
  _ControllerEmailAuthFlow(
    this._controller, {
    required super.onError,
    required super.onChanged,
    required super.onClearInputs,
  }) : super(
         client: _controller.client,
         startScreen: _controller.startScreen,
         onAuthenticated: _controller.onAuthenticated,
         emailValidation: _controller.emailValidation,
       );

  final EmailAuthController _controller;

  @override
  void navigateTo(
    EmailFlowScreen screen, {
    UuidValue? requestId,
    String? finishRequestToken,
  }) => _controller.navigateTo(
    screen,
    requestId: requestId,
    finishRequestToken: finishRequestToken,
  );

  void defaultNavigateTo(
    EmailFlowScreen screen, {
    UuidValue? requestId,
    String? finishRequestToken,
  }) => super.navigateTo(
    screen,
    requestId: requestId,
    finishRequestToken: finishRequestToken,
  );
}
