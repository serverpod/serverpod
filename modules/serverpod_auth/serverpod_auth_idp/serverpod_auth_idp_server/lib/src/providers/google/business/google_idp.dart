import 'package:serverpod/serverpod.dart';

import '../../../../../core.dart';
import 'google_idp_admin.dart';
import 'google_idp_config.dart';
import 'google_idp_utils.dart';

/// Main class for the Google identity provider.
/// The methods defined here are intended to be called from an endpoint.
///
/// The `admin` property provides access to [GoogleIdpAdmin], which contains
/// admin-related methods for managing Google-backed accounts.
///
/// The `utils` property provides access to [GoogleIdpUtils], which contains
/// utility methods for working with Google-backed accounts. These can be used
/// to implement custom authentication flows if needed.
///
/// If you would like to modify the authentication flow, consider creating
/// custom implementations of the relevant methods.
class GoogleIdp implements IdentityProvider {
  /// The method used when authenticating with the Google identity provider.
  @override
  String get method => 'google';

  /// Admin operations to work with Google-backed accounts.
  final GoogleIdpAdmin admin;

  /// Utility functions for the Google identity provider.
  final GoogleIdpUtils utils;

  /// The configuration for the Google identity provider.
  final GoogleIdpConfig config;

  final TokenIssuer _tokenIssuer;

  final UserProfiles _userProfiles;

  GoogleIdp._(
    this.config,
    this._tokenIssuer,
    this.utils,
    this.admin,
    this._userProfiles,
  );

  /// Creates a new instance of [GoogleIdp].
  factory GoogleIdp(
    GoogleIdpConfig config, {
    required TokenIssuer tokenIssuer,
    AuthUsers authUsers = const AuthUsers(),
    UserProfiles userProfiles = const UserProfiles(),
  }) {
    final utils = GoogleIdpUtils(
      config: config,
      authUsers: authUsers,
    );
    final admin = GoogleIdpAdmin(
      utils: utils,
    );
    return GoogleIdp._(
      config,
      tokenIssuer,
      utils,
      admin,
      userProfiles,
    );
  }

  /// {@macro google_idp_base_endpoint.login}
  Future<AuthSuccess> login(
    Session session, {
    required String idToken,
    required String? accessToken,
    Transaction? transaction,
  }) async {
    return await DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) async {
        final account = await utils.authenticate(
          session,
          idToken: idToken,
          accessToken: accessToken,
          transaction: transaction,
        );

        final image = account.details.image;
        if (account.newAccount) {
          await _userProfiles.createUserProfile(
            session,
            account.authUserId,
            UserProfileData(
              fullName: account.details.fullName?.trim(),
              email: account.details.email,
            ),
            transaction: transaction,
            imageSource: image != null ? UserImageFromUrl(image) : null,
          );
        } else if (image != null) {
          try {
            final user = await UserProfile.db.findFirstRow(
              session,
              where: (t) => t.authUserId.equals(account.authUserId),
              transaction: transaction,
            );
            if (user != null && user.imageId == null) {
              await _userProfiles.setUserImageFromUrl(
                session,
                account.authUserId,
                image,
                transaction: transaction,
              );
            }
          } catch (e, stackTrace) {
            session.log(
              'Failed to update user profile image for existing Google user.',
              level: LogLevel.error,
              exception: e,
              stackTrace: stackTrace,
            );
          }
        }

        await AccountLinkRequests.attachToActiveLinkRequest(
          session,
          authUserId: account.authUserId,
          method: method,
          newAccount: account.newAccount,
          transaction: transaction,
        );

        return _tokenIssuer.issueToken(
          session,
          authUserId: account.authUserId,
          transaction: transaction,
          method: method,
          // New-account callbacks may have changed the user's scopes.
          scopes: account.newAccount ? null : account.scopes,
        );
      },
    );
  }

  /// {@macro google_idp_base_endpoint.login_with_code}
  Future<AuthSuccess> loginWithCode(
    Session session, {
    required String code,
    required String codeVerifier,
    required String redirectUri,
    Transaction? transaction,
  }) async {
    final tokens = await utils.exchangeCodeForToken(
      session,
      code: code,
      codeVerifier: codeVerifier,
      redirectUri: redirectUri,
    );

    return login(
      session,
      idToken: tokens.idToken,
      accessToken: tokens.accessToken,
      transaction: transaction,
    );
  }

  /// Determines whether the current session has an associated Google account.
  Future<bool> hasAccount(Session session) async =>
      await utils.getAccount(session) != null;

  /// Migrates all [GoogleAccount]s from [userToRemoveId] to [userToKeepId].
  @override
  Future<void> mergeAuthUsers(
    Session session, {
    required UuidValue userToKeepId,
    required UuidValue userToRemoveId,
    required Transaction transaction,
  }) async {
    await GoogleAccount.db.updateWhere(
      session,
      where: (t) => t.authUserId.equals(userToRemoveId),
      columnValues: (t) => [
        t.authUserId(userToKeepId),
      ],
      transaction: transaction,
    );
  }
}

/// Extension to get the GoogleIdp instance from the AuthServices.
extension GoogleIdpGetter on AuthServices {
  /// Returns the GoogleIdp instance from the AuthServices.
  GoogleIdp get googleIdp => AuthServices.getIdentityProvider<GoogleIdp>();
}
