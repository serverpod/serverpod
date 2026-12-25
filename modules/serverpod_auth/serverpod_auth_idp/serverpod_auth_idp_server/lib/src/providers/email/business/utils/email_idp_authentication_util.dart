import 'package:serverpod/serverpod.dart';

import '../../../../../core.dart';
import '../../util/email_string_extension.dart';
import '../email_idp_config.dart';
import '../email_idp_server_exceptions.dart';
import 'email_rate_limiter_extension.dart';

/// {@template email_idp_authentication_util}
/// Authentication utilities for the email identity provider.
///
/// The main entry point is the [authenticate] method, which can be used to authenticate a user.
///
/// This class also contains utility functions for administration tasks, such as deleting failed login attempts.
/// {@endtemplate}
class EmailIdpAuthenticationUtil {
  final Argon2HashUtil _hashUtil;
  final DatabaseRateLimiter _rateLimitUtil;

  /// Creates a new instance of [EmailIdpAuthenticationUtil].
  EmailIdpAuthenticationUtil({
    required Argon2HashUtil hashUtil,
    required RateLimit failedLoginRateLimit,
  }) : _hashUtil = hashUtil,
       _rateLimitUtil = DatabaseRateLimiter(
         RateLimiterConfig(
           domain: 'email',
           source: 'failed_login',
           maxAttempts: failedLoginRateLimit.maxAttempts,
           timeframe: failedLoginRateLimit.timeframe,
         ),
       );

  /// Returns the [AuthUser]'s ID upon successful email/password verification.
  ///
  /// Can throw the following [EmailLoginServerException] subclasses:
  /// - [EmailAccountNotFoundException] if the email address is not registered
  ///   in the database.
  /// - [EmailAuthenticationInvalidCredentialsException] if the password is not
  ///   valid for an existing account.
  /// - [EmailAuthenticationTooManyAttemptsException] if the user has made
  ///   too many failed attempts.
  ///
  /// The attempt is logged to the database outside of the [transaction] and
  /// can not be rolled back. A successful authentication clears the log for
  /// [email], so the count only ever accumulates over failures.
  Future<UuidValue> authenticate(
    Session session, {
    required String email,
    required String password,
    required Transaction? transaction,
  }) async {
    email = email.normalizedEmail;

    // Records the attempt and reads the count as one atomic step. Counting
    // first and recording the failure afterwards left the account lookup and
    // the Argon2 verification inside the window, so requests sent together all
    // read the same pre-attempt count and the budget bounded a batch rather
    // than a time window.
    if (!await _rateLimitUtil.tryRecordAttempt(session, key: email)) {
      throw EmailAuthenticationTooManyAttemptsException();
    }

    final account = await EmailAccount.db.findFirstRow(
      session,
      where: (t) => t.email.equals(email),
      transaction: transaction,
    );

    if (account == null) {
      throw EmailAccountNotFoundException();
    }

    if (!await _hashUtil.validateHashFromString(
      secret: password,
      hashString: account.passwordHash,
    )) {
      throw EmailAuthenticationInvalidCredentialsException();
    }

    // The attempt had to be counted before the outcome was known. Clearing on
    // success keeps this a limit on *failed* logins, so someone who mistypes a
    // few times and then gets it right is not left locked out.
    await _rateLimitUtil.deleteAttempts(
      session,
      key: email,
    );

    return account.authUserId;
  }

  /// {@template email_idp_authentication_utils.delete_failed_login_attempts}
  /// Deletes the log of failed login attempts.
  ///
  /// If [olderThan] is [Duration.zero], this removes all matching attempts,
  /// including those timestamped at or after the current time.
  ///
  /// If [olderThan] is `null`, this will remove all attempts outside the time
  /// window that is checked upon login, as configured in
  /// [EmailIdpConfig.failedLoginRateLimit].timeframe.
  ///
  /// Other durations remove only attempts strictly older than [olderThan].
  ///
  /// If [email] is provided, only attempts for the given email will be deleted.
  /// Passing it with [olderThan] set to [Duration.zero] allows a user to log in
  /// again even though they hit the rate limit.
  /// {@endtemplate}
  Future<void> deleteFailedLoginAttempts(
    Session session, {
    Duration? olderThan,
    String? email,
    required Transaction transaction,
  }) async {
    await _rateLimitUtil.deleteEmailAttempts(
      session,
      olderThan: olderThan,
      email: email,
      transaction: transaction,
    );
  }
}
