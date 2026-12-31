import 'package:clock/clock.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart';
import 'package:test/test.dart';

import '../../serverpod_test_tools.dart';

void main() {
  final jwt = Jwt(
    config: JwtConfig(
      algorithm: JwtAlgorithm.hmacSha512(
        SecretKey('test-private-key-for-HS512'),
      ),
      refreshTokenHashPepper: 'test-pepper',
    ),
  );
  withServerpod('Given no active JWT sessions,', (
    sessionBuilder,
    endpoints,
  ) {
    late Session session;

    setUp(() async {
      session = sessionBuilder.build();
    });

    test(
      'when calling the authentication handler with an non-JWT String, then it returns `null`.',
      () async {
        final authInfo = await jwt.authenticationHandler(
          session,
          'yolo',
        );

        expect(authInfo, isNull);
      },
    );

    test(
      'when calling the authentication handler with an invalid JWT String, then it returns `null`.',
      () async {
        final authInfo = await jwt.authenticationHandler(
          session,
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c',
        );

        expect(authInfo, isNull);
      },
    );

    test(
      'when calling the authentication handler with a non-JWT String, then no log entry is written.',
      () async {
        final loggingSession = _LogRecordingSession(
          server: Serverpod.instance.server,
        );

        await jwt.authenticationHandler(
          loggingSession,
          'sas_not-a-jwt',
        );

        expect(loggingSession.logMessages, isEmpty);
      },
    );

    test(
      'when calling the authentication handler with an invalid JWT String, then an invalid token log entry is written.',
      () async {
        final loggingSession = _LogRecordingSession(
          server: Serverpod.instance.server,
        );

        await jwt.authenticationHandler(
          loggingSession,
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c',
        );

        expect(loggingSession.logMessages, ['Invalid JWT access token']);
      },
    );
  });

  withServerpod(
    'Given a valid `TokenPair` for a refresh token with scopes and extra claims,',
    (
      sessionBuilder,
      endpoints,
    ) {
      const String scopeName = 'test scope';
      late Session session;
      late UuidValue authUserId;
      late AuthSuccess authSuccess;

      setUp(() async {
        session = sessionBuilder.build();

        final authUser = await jwt.authUsers.create(session);
        authUserId = authUser.id;

        authSuccess = await jwt.createTokens(
          session,
          authUserId: authUserId,
          scopes: {const Scope(scopeName)},
          extraClaims: {'string': 'foo', 'int': 1},
          method: 'test',
        );
      });

      test(
        'when calling the authentication handler, then it returns the user and scopes.',
        () async {
          final authInfo = await jwt.authenticationHandler(
            session,
            authSuccess.token,
          );

          expect(authInfo, isNotNull);
          expect(authInfo!.authUserId, authUserId);
          expect(authInfo.scopes, {const Scope(scopeName)});
        },
      );

      test(
        'when calling the authentication handler, then the extra claims are available on the auth info.',
        () async {
          final authInfo = await jwt.authenticationHandler(
            session,
            authSuccess.token,
          );

          expect(authInfo?.extraClaims, equals({'string': 'foo', 'int': 1}));
        },
      );

      test(
        'when calling the authentication handler after the expiration time has elapsed, then it returns `null`.',
        () async {
          final authInfo = await withClock(
            Clock.fixed(DateTime.now().add(const Duration(minutes: 11))),
            () => jwt.authenticationHandler(
              session,
              authSuccess.token,
            ),
          );

          expect(authInfo, isNull);
        },
      );

      test(
        'when calling the authentication handler after the secret key has been changed, then it returns `null`.',
        () async {
          final differentJwt = Jwt(
            config: JwtConfig(
              algorithm: JwtAlgorithm.hmacSha512(
                SecretKey('test-private-key-for-HS512-different'),
              ),
              refreshTokenHashPepper: 'test-pepper',
            ),
          );
          final authInfo = await differentJwt.authenticationHandler(
            session,
            authSuccess.token,
          );

          expect(authInfo, isNull);
        },
      );
    },
  );

  withServerpod(
    'Given a valid `TokenPair` for a refresh token with scopes and extra claims,',
    (
      sessionBuilder,
      endpoints,
    ) {
      const String scopeName = 'test scope';
      late Session session;
      late UuidValue authUserId;
      late AuthSuccess authSuccess;

      setUp(() async {
        session = sessionBuilder.build();

        final authUser = await jwt.authUsers.create(session);
        authUserId = authUser.id;

        authSuccess = await jwt.createTokens(
          session,
          authUserId: authUserId,
          scopes: {const Scope(scopeName)},
          extraClaims: {'string': 'foo', 'int': 1},
          method: 'test',
        );
      });

      test(
        'when rotating the tokens, then both the old (non-expired) and new access token are valid.',
        () async {
          final newTokenPair = await jwt.admin.rotateRefreshToken(
            session,
            refreshToken: authSuccess.refreshToken!,
          );

          expect(
            await jwt.authenticationHandler(
              session,
              authSuccess.token,
            ),
            isNotNull,
          );

          expect(
            await jwt.authenticationHandler(
              session,
              newTokenPair.accessToken,
            ),
            isNotNull,
          );
        },
      );

      test(
        'when deleting all refresh tokens for the user, then the access token is still valid until it expires.',
        () async {
          await jwt.revokeAllRefreshTokens(
            session,
            authUserId: authUserId,
          );

          final authInfo = await jwt.authenticationHandler(
            session,
            authSuccess.token,
          );

          expect(authInfo, isNotNull);
        },
      );
    },
  );
}

class _LogRecordingSession extends InternalSession {
  final List<String> logMessages = [];

  _LogRecordingSession({required super.server}) : super(enableLogging: false);

  @override
  void log(
    String message, {
    LogLevel? level,
    dynamic exception,
    StackTrace? stackTrace,
    Map<String, Object?>? metadata,
  }) {
    logMessages.add(message);
  }
}
