import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';
import 'package:test/fake.dart';

/// A client exposing a fake email authentication endpoint.
class TestClient extends ServerpodClientShared {
  TestClient({
    bool accountExists = true,
    bool allowPassword = true,
    this.exposesOtp = true,
  }) : super(
         'http://localhost:8080/',
         _TestSerializationManager(),
         streamingConnectionTimeout: null,
         connectionTimeout: null,
       ) {
    email = TestEmailIdp(
      accountExists: accountExists,
      allowPassword: allowPassword,
    );
    authKeyProvider = ClientAuthSessionManager(
      caller: CoreClientCaller(this),
      storage: _InMemoryStorage(),
    );
  }

  /// Whether the server exposes the passwordless email endpoint, or only the
  /// password based one.
  final bool exposesOtp;

  late final TestEmailIdp email;

  final _passwordOnlyEmail = _TestPasswordOnlyEmailIdp();

  /// Whether a user is signed in on the session manager of this client.
  bool get isSignedIn =>
      (authKeyProvider as ClientAuthSessionManager).isAuthenticated;

  @override
  Map<String, EndpointRef> get endpointRefLookup => {
    'emailIdp': exposesOtp ? email : _passwordOnlyEmail,
  };

  @override
  Map<String, ModuleEndpointCaller> get moduleLookup => {};
}

/// A fake email endpoint recording the calls it receives as `method(args)`.
class TestEmailIdp extends Fake implements EndpointEmailOtpIdpBase {
  TestEmailIdp({required this.accountExists, required this.allowPassword});

  final bool accountExists;
  final bool allowPassword;
  final List<String> calls = [];

  final Map<String, List<Object>> _failures = {};

  /// Makes the next call to [method] throw [error].
  void failNext(String method, Object error) {
    _failures.putIfAbsent(method, () => []).add(error);
  }

  final requestId = const Uuid().v7obj();

  static const registrationToken = 'registration-token';
  static const passwordResetToken = 'password-reset-token';
  static const otpToken = 'otp-token';

  AuthSuccess get _authSuccess => AuthSuccess(
    authStrategy: AuthStrategy.session.name,
    token: 'session-key',
    authUserId: const Uuid().v7obj(),
    scopeNames: {},
  );

  void _record(String call) {
    calls.add(call);
    final failures = _failures[call.split('(').first];
    if (failures != null && failures.isNotEmpty) throw failures.removeAt(0);
  }

  @override
  Future<AuthSuccess> login({
    required String email,
    required String password,
  }) async {
    _record('login($email, $password)');
    return _authSuccess;
  }

  @override
  Future<UuidValue> startRegistration({required String email}) async {
    _record('startRegistration($email)');
    return requestId;
  }

  @override
  Future<String> verifyRegistrationCode({
    required UuidValue accountRequestId,
    required String verificationCode,
  }) async {
    _record('verifyRegistrationCode($accountRequestId, $verificationCode)');
    return registrationToken;
  }

  @override
  Future<AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) async {
    _record('finishRegistration($registrationToken, $password)');
    return _authSuccess;
  }

  @override
  Future<UuidValue> startPasswordReset({required String email}) async {
    _record('startPasswordReset($email)');
    return requestId;
  }

  @override
  Future<String> verifyPasswordResetCode({
    required UuidValue passwordResetRequestId,
    required String verificationCode,
  }) async {
    _record(
      'verifyPasswordResetCode($passwordResetRequestId, $verificationCode)',
    );
    return passwordResetToken;
  }

  @override
  Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) async {
    _record('finishPasswordReset($finishPasswordResetToken, $newPassword)');
  }

  @override
  Future<UuidValue> startOtpLogin({required String email}) async {
    _record('startOtpLogin($email)');
    return requestId;
  }

  @override
  Future<EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required UuidValue otpLoginRequestId,
    required String verificationCode,
  }) async {
    _record('verifyOtpLoginCode($otpLoginRequestId, $verificationCode)');
    return EmailAccountOtpVerificationResult(
      token: otpToken,
      accountExists: accountExists,
      allowPassword: allowPassword,
    );
  }

  @override
  Future<AuthSuccess> finishOtpLogin({required String otpLoginToken}) async {
    _record('finishOtpLogin($otpLoginToken)');
    return _authSuccess;
  }

  @override
  Future<AuthSuccess> finishOtpRegistration({
    required String otpLoginToken,
    String? password,
  }) async {
    _record('finishOtpRegistration($otpLoginToken, $password)');
    return _authSuccess;
  }
}

class _TestPasswordOnlyEmailIdp extends Fake implements EndpointEmailIdpBase {}

class _InMemoryStorage implements ClientAuthSuccessStorage {
  AuthSuccess? _data;

  @override
  Future<void> set(AuthSuccess? data) async => _data = data;

  @override
  Future<AuthSuccess?> get() async => _data;
}

class _TestSerializationManager extends SerializationManager {}
