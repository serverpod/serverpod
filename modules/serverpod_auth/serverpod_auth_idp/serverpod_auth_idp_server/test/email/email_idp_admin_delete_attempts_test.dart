import 'package:clock/clock.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:test/test.dart';

import '../test_tools/serverpod_test_tools.dart';
import 'test_utils/email_idp_test_fixture.dart';

typedef _DeleteAttempts = Future<void> Function(
  EmailIdpAdmin admin,
  Session session, {
  Duration? olderThan,
  String? email,
});

/// The admin method that deletes the attempts of each rate limiter source.
final _deleteAttemptsBySource = <String, _DeleteAttempts>{
  'failed_login': (admin, session, {olderThan, email}) =>
      admin.deleteFailedLoginAttempts(
        session,
        olderThan: olderThan,
        email: email,
      ),
  'password_reset': (admin, session, {olderThan, email}) =>
      admin.deletePasswordResetAttempts(
        session,
        olderThan: olderThan,
        email: email,
      ),
  'otp_login': (admin, session, {olderThan, email}) =>
      admin.deleteOtpLoginAttempts(
        session,
        olderThan: olderThan,
        email: email,
      ),
  'account_creation': (admin, session, {olderThan, email}) =>
      admin.deleteRegistrationAttempts(
        session,
        olderThan: olderThan,
        email: email,
      ),
};

void main() {
  const email = 'test@serverpod.dev';
  const otherEmail = 'other@serverpod.dev';
  const rateLimit = RateLimit(maxAttempts: 1, timeframe: Duration(hours: 1));

  for (final MapEntry(key: source, value: deleteAttempts)
      in _deleteAttemptsBySource.entries) {
    withServerpod(
      'Given expired and current $source attempts for two emails '
      'alongside attempts of the other email rate limiters',
      rollbackDatabase: RollbackDatabase.disabled,
      (sessionBuilder, endpoints) {
        late Session session;
        late EmailIdpTestFixture fixture;
        late DateTime now;

        setUp(() async {
          session = sessionBuilder.build();
          fixture = EmailIdpTestFixture(
            config: const EmailIdpConfig(
              secretHashPepper: 'pepper',
              failedLoginRateLimit: rateLimit,
              maxPasswordResetAttempts: rateLimit,
              maxOtpLoginAttempts: rateLimit,
              maxRegistrationAttempts: rateLimit,
            ),
          );
          now = DateTime.now().toUtc();

          await RateLimitedRequestAttempt.db.insert(session, [
            for (final attemptSource in _deleteAttemptsBySource.keys)
              for (final key in [email, otherEmail])
                for (final age in [const Duration(hours: 2), Duration.zero])
                  RateLimitedRequestAttempt(
                    domain: 'email',
                    source: attemptSource,
                    key: key,
                    attemptedAt: now.subtract(age),
                  ),
          ]);
        });

        tearDown(() async {
          await fixture.tearDown(session);
        });

        /// The remaining attempts as `(key, isExpired)`.
        Future<List<(String, bool)>> remainingAttempts() async {
          final attempts = await RateLimitedRequestAttempt.db.find(
            session,
            where: (t) => t.domain.equals('email') & t.source.equals(source),
          );
          return [
            for (final attempt in attempts)
              (
                attempt.key,
                now.difference(attempt.attemptedAt) > rateLimit.timeframe,
              ),
          ];
        }

        test(
          'when deleting $source attempts without arguments then only expired attempts are deleted',
          () async {
            await withClock(
              Clock.fixed(now),
              () => deleteAttempts(fixture.emailIdp.admin, session),
            );

            expect(
              await remainingAttempts(),
              unorderedEquals([(email, false), (otherEmail, false)]),
            );
          },
        );

        test(
          'when deleting $source attempts with olderThan zero then all attempts are deleted, including those from the current clock tick',
          () async {
            await withClock(
              Clock.fixed(now),
              () => deleteAttempts(
                fixture.emailIdp.admin,
                session,
                olderThan: Duration.zero,
              ),
            );

            expect(await remainingAttempts(), isEmpty);
          },
        );

        test(
          'when deleting $source attempts with olderThan zero and a non-normalized email then only the attempts for that email are deleted',
          () async {
            await withClock(
              Clock.fixed(now),
              () => deleteAttempts(
                fixture.emailIdp.admin,
                session,
                olderThan: Duration.zero,
                email: ' ${email.toUpperCase()} ',
              ),
            );

            expect(
              await remainingAttempts(),
              unorderedEquals([(otherEmail, true), (otherEmail, false)]),
            );
          },
        );

        test(
          'when deleting $source attempts then the attempts of the other rate limiters are kept',
          () async {
            await deleteAttempts(
              fixture.emailIdp.admin,
              session,
              olderThan: Duration.zero,
            );

            final otherAttempts = await RateLimitedRequestAttempt.db.count(
              session,
              where: (t) =>
                  t.domain.equals('email') & t.source.notEquals(source),
            );
            expect(otherAttempts, (_deleteAttemptsBySource.length - 1) * 4);
          },
        );
      },
    );
  }
}
