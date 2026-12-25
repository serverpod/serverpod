import 'package:serverpod/serverpod.dart';

import '../../../../common/rate_limited_request_attempt/rate_limiter.dart';
import '../../util/email_string_extension.dart';

/// Shared attempt cleanup for the rate limiters of the email identity provider,
/// which all use the normalized email as the key.
extension EmailRateLimiterExtension on RateLimiter {
  /// Deletes attempts within this limiter's domain and source.
  ///
  /// If [olderThan] is [Duration.zero], this removes all matching attempts,
  /// including those timestamped at or after the current time.
  ///
  /// If [olderThan] is `null`, this removes all attempts outside the time
  /// window configured for this limiter.
  ///
  /// Other durations remove only attempts strictly older than [olderThan].
  ///
  /// If [email] is provided, only attempts for the given email are deleted. It
  /// is normalized before matching.
  Future<void> deleteEmailAttempts(
    Session session, {
    required Duration? olderThan,
    required String? email,
    required Transaction transaction,
  }) async {
    await deleteAttempts(
      session,
      olderThan: olderThan == Duration.zero
          ? null
          : olderThan ?? config.timeframe,
      key: email?.normalizedEmail,
      transaction: transaction,
    );
  }
}
