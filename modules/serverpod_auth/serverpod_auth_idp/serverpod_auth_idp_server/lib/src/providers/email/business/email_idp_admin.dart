import 'package:serverpod/serverpod.dart';

import '../../../../../core.dart';
import '../util/email_string_extension.dart';
import 'email_idp_server_exceptions.dart';
import 'email_idp_utils.dart';

/// Collection of email-account admin methods.
///
/// The attempts logged for rate limiting are not cleaned up automatically. Call
/// [deleteFailedLoginAttempts], [deletePasswordResetAttempts],
/// [deleteOtpLoginAttempts] and [deleteRegistrationAttempts] regularly to remove
/// the ones that no longer count towards a limit.
class EmailIdpAdmin {
  final EmailIdpUtils _utils;

  /// Creates a new instance of [EmailIdpAdmin].
  EmailIdpAdmin({
    required EmailIdpUtils utils,
  }) : _utils = utils;

  /// {@macro email_idp_account_creation_util.create_email_authentication}
  Future<UuidValue> createEmailAuthentication(
    Session session, {
    required UuidValue authUserId,
    required String email,
    required String? password,
    Transaction? transaction,
  }) async {
    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) => _utils.accountCreation.createEmailAuthentication(
        session,
        authUserId: authUserId,
        email: email,
        password: password,
        transaction: transaction,
      ),
    );
  }

  /// {@macro email_idp_account_creation_util.delete_email_account_request_by_id}
  Future<void> deleteEmailAccountRequestById(
    Session session,
    UuidValue accountRequestId, {
    Transaction? transaction,
  }) async {
    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) => _utils.accountCreation.deleteEmailAccountRequestById(
        session,
        accountRequestId,
        transaction: transaction,
      ),
    );
  }

  /// {@macro email_idp_account_creation_util.delete_expired_account_requests}
  Future<void> deleteExpiredAccountRequests(
    Session session, {
    Transaction? transaction,
  }) async {
    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) => _utils.accountCreation.deleteExpiredAccountRequests(
        session,
        transaction: transaction,
      ),
    );
  }

  /// {@macro email_idp_account_creation_util.delete_registration_attempts}
  Future<void> deleteRegistrationAttempts(
    Session session, {
    Duration? olderThan,
    String? email,
    Transaction? transaction,
  }) async {
    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) => _utils.accountCreation.deleteRegistrationAttempts(
        session,
        olderThan: olderThan,
        email: email,
        transaction: transaction,
      ),
    );
  }

  /// {@macro email_idp_password_reset_util.delete_password_reset_attempts}
  Future<void> deletePasswordResetAttempts(
    Session session, {
    Duration? olderThan,
    String? email,
    Transaction? transaction,
  }) async {
    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) => _utils.passwordReset.deletePasswordResetRequestAttempts(
        session,
        olderThan: olderThan,
        email: email,
        transaction: transaction,
      ),
    );
  }

  /// Deletes all password reset request attempts for an email.
  ///
  /// This is useful when you want to allow a user to request a new password
  /// even though they have hit the rate limit.
  ///
  /// Equivalent to calling [deletePasswordResetAttempts] with the [email] and
  /// `olderThan` set to [Duration.zero].
  @Deprecated(
    'Use deletePasswordResetAttempts with the email and olderThan set to '
    'Duration.zero. Will be removed in a future release.',
  )
  Future<void> deletePasswordResetRequestsAttemptsForEmail(
    Session session, {
    required String email,
    Transaction? transaction,
  }) async {
    return deletePasswordResetAttempts(
      session,
      olderThan: Duration.zero,
      email: email,
      transaction: transaction,
    );
  }

  /// Deletes all expired password reset requests.
  Future<void> deleteExpiredPasswordResetRequests(
    Session session, {
    Transaction? transaction,
  }) async {
    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) => _utils.passwordReset.deletePasswordResetRequests(
        session,
        olderThan: null,
        emailAccountId: null,
        transaction: transaction,
      ),
    );
  }

  /// {@macro email_idp_otp_login_util.delete_expired_otp_login_requests}
  Future<void> deleteExpiredOtpLoginRequests(
    Session session, {
    Transaction? transaction,
  }) async {
    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) => _utils.otpLogin.deleteExpiredOtpLoginRequests(
        session,
        transaction: transaction,
      ),
    );
  }

  /// {@macro email_idp_otp_login_util.delete_otp_login_attempts}
  Future<void> deleteOtpLoginAttempts(
    Session session, {
    Duration? olderThan,
    String? email,
    Transaction? transaction,
  }) async {
    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) => _utils.otpLogin.deleteOtpLoginAttempts(
        session,
        olderThan: olderThan,
        email: email,
        transaction: transaction,
      ),
    );
  }

  /// {@macro email_idp_authentication_utils.delete_failed_login_attempts}
  Future<void> deleteFailedLoginAttempts(
    Session session, {
    Duration? olderThan,
    String? email,
    Transaction? transaction,
  }) async {
    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) => _utils.authentication.deleteFailedLoginAttempts(
        session,
        olderThan: olderThan,
        email: email,
        transaction: transaction,
      ),
    );
  }

  /// Deletes an email account by email address.
  ///
  /// This will delete the email authentication account for the given email
  /// address. Related data such as password reset requests will be
  /// automatically deleted due to cascade delete constraints.
  ///
  /// Throws an [EmailAccountNotFoundException] if no account exists for the
  /// given email address.
  Future<void> deleteEmailAccount(
    Session session, {
    required String email,
    Transaction? transaction,
  }) async {
    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) async {
        final deleted = await _utils.account.deleteAccount(
          session,
          email: email,
          authUserId: null,
          transaction: transaction,
        );

        if (deleted.isEmpty) {
          throw EmailAccountNotFoundException();
        }
      },
    );
  }

  /// Deletes all email accounts by authentication user ID.
  ///
  /// This will delete all email authentication accounts for the given auth user
  /// ID. Related data such as password reset requests will be automatically
  /// deleted due to cascade delete constraints.
  ///
  /// Throws an [EmailAccountNotFoundException] if no accounts exist for the
  /// given auth user ID.
  Future<void> deleteEmailAccountByAuthUserId(
    Session session, {
    required UuidValue authUserId,
    Transaction? transaction,
  }) async {
    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) async {
        final deleted = await _utils.account.deleteAccount(
          session,
          email: null,
          authUserId: authUserId,
          transaction: transaction,
        );

        if (deleted.isEmpty) {
          throw EmailAccountNotFoundException();
        }
      },
    );
  }

  /// Gets an email authentication exists for the given email address.
  Future<EmailAccount?> findAccount(
    Session session, {
    required String email,
    Transaction? transaction,
  }) async {
    return (await DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) => _utils.account.listAccounts(
        session,
        email: email,
        transaction: transaction,
      ),
    )).firstOrNull;
  }

  /// {@macro email_idp_account_creation_util.find_active_email_account_request}
  Future<EmailAccountRequest?> findActiveEmailAccountRequest(
    Session session, {
    required UuidValue accountRequestId,
    Transaction? transaction,
  }) async {
    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) => _utils.accountCreation.findActiveEmailAccountRequest(
        session,
        accountRequestId: accountRequestId,
        transaction: transaction,
      ),
    );
  }

  /// Sets the password for the authentication belonging to the given email.
  ///
  /// The [password] argument is not checked against the configured password
  /// policy.
  ///
  /// Throws an [EmailAccountNotFoundException] in case no account exists for
  /// the given email address.
  Future<void> setPassword(
    Session session, {
    required String email,
    required String password,
    Transaction? transaction,
  }) async {
    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) async {
        email = email.normalizedEmail;

        final account = (await _utils.account.listAccounts(
          session,
          email: email,
          transaction: transaction,
        )).singleOrNull;

        if (account == null) {
          throw EmailAccountNotFoundException();
        }

        return _utils.passwordReset.setPassword(
          session,
          emailAccount: account,
          password: password,
          transaction: transaction,
        );
      },
    );
  }
}

/// Extension methods for [EmailAccount].
extension EmailAccountExtension on EmailAccount {
  /// Checks whether the email account has a password set.
  bool get hasPassword => passwordHash.isNotEmpty;
}
