import 'package:serverpod/serverpod.dart';

import '../../../../../core.dart';
import 'firebase_idp_admin.dart';
import 'firebase_idp_config.dart';
import 'firebase_idp_utils.dart';

/// Main class for the Firebase identity provider.
///
/// The methods defined here are intended to be called from an endpoint.
///
/// The `admin` property provides access to [FirebaseIdpAdmin], which contains
/// admin-related methods for managing Firebase-backed accounts.
///
/// The `utils` property provides access to [FirebaseIdpUtils], which contains
/// utility methods for working with Firebase-backed accounts. These can be used
/// to implement custom authentication flows if needed.
///
/// If you would like to modify the authentication flow, consider creating
/// custom implementations of the relevant methods.
class FirebaseIdp implements IdentityProvider {
  /// The method used when authenticating with the Firebase identity provider.
  @override
  String get method => 'firebase';

  /// Admin operations to work with Firebase-backed accounts.
  final FirebaseIdpAdmin admin;

  /// Utility functions for the Firebase identity provider.
  final FirebaseIdpUtils utils;

  /// The configuration for the Firebase identity provider.
  final FirebaseIdpConfig config;

  final TokenIssuer _tokenIssuer;

  final UserProfiles _userProfiles;

  FirebaseIdp._(
    this.config,
    this._tokenIssuer,
    this.utils,
    this.admin,
    this._userProfiles,
  );

  /// Creates a new instance of [FirebaseIdp].
  factory FirebaseIdp(
    FirebaseIdpConfig config, {
    required TokenIssuer tokenIssuer,
    AuthUsers authUsers = const AuthUsers(),
    UserProfiles userProfiles = const UserProfiles(),
  }) {
    final utils = FirebaseIdpUtils(
      config: config,
      authUsers: authUsers,
    );
    final admin = FirebaseIdpAdmin(
      utils: utils,
    );
    return FirebaseIdp._(
      config,
      tokenIssuer,
      utils,
      admin,
      userProfiles,
    );
  }

  /// {@macro firebase_idp_base_endpoint.login}
  Future<AuthSuccess> login(
    Session session, {
    required String idToken,
    Transaction? transaction,
  }) async {
    return await DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) async {
        final account = await utils.authenticate(
          session,
          idToken: idToken,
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
              'Failed to update user profile image for existing Firebase user.',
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

  /// Determines whether the current session has an associated Firebase account.
  Future<bool> hasAccount(Session session) async =>
      await utils.getAccount(session) != null;

  /// Migrates all [FirebaseAccount]s from [userToRemoveId] to [userToKeepId].
  @override
  Future<void> mergeAuthUsers(
    Session session, {
    required UuidValue userToKeepId,
    required UuidValue userToRemoveId,
    required Transaction transaction,
  }) async {
    await FirebaseAccount.db.updateWhere(
      session,
      where: (t) => t.authUserId.equals(userToRemoveId),
      columnValues: (t) => [
        t.authUserId(userToKeepId),
      ],
      transaction: transaction,
    );
  }
}

/// Extension to get the FirebaseIdp instance from the AuthServices.
extension FirebaseIdpGetter on AuthServices {
  /// Returns the FirebaseIdp instance from the AuthServices.
  FirebaseIdp get firebaseIdp =>
      AuthServices.getIdentityProvider<FirebaseIdp>();
}
