import '../server/session.dart';
import 'authentication_info.dart';
import 'scope.dart';

/// Whether [secret] is long enough to be accepted as a service credential.
bool isValidServiceSecret(String? secret) {
  return secret != null && secret.length > 20;
}

/// The [AuthenticationHandler] for the servers service connection.
Future<AuthenticationInfo?> serviceAuthenticationHandler(
  Session session,
  String key,
) async {
  try {
    var parts = key.split(':');
    // var name = parts[0];
    var secret = parts[1];

    if (session.server.serverpod.config.serviceSecret == null) {
      return null;
    }

    if (secret == session.server.serverpod.config.serviceSecret) {
      return AuthenticationInfo('0', <Scope>{
        Scope.none,
      }, authId: 'service-auth');
    }
  } catch (e) {
    return null;
  }

  return null;
}
