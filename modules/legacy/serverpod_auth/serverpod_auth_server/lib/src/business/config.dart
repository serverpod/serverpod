import 'dart:io';

import 'package:image/image.dart';
import 'package:serverpod/server.dart';
import 'package:serverpod_auth_server/serverpod_auth_server.dart';

import 'user_images.dart';

/// Defines the format of stored user images.
enum UserImageType {
  /// PNG image format.
  png,

  /// JPG image format.
  jpg,
}

/// Generates a default user image (avatar) for a user that hasn't uploaded a
/// user image.
typedef UserImageGenerator = Future<Image> Function(UserInfo userInfo);

/// Callback for user info being updated.
typedef UserInfoUpdateCallback =
    Future<void> Function(Session session, UserInfo userInfo);

/// Callback for user creation.
typedef UserInfoCreationCallback =
    Future<bool> Function(Session session, UserInfo userInfo, String? method);

/// Callback for emailing password resets.
typedef SendPasswordResetEmailCallback =
    Future<bool> Function(
      Session session,
      UserInfo userInfo,
      String validationCode,
    );

/// Callback for emailing validation codes at account setup.
typedef SendValidationEmailCallback =
    Future<bool> Function(Session session, String email, String validationCode);

/// Callback for generation of the hash password
typedef PasswordHashGenerator = Future<String> Function(String password);

/// Callback to validate the hash used by [PasswordHashGenerator]
typedef PasswordHashValidator =
    Future<PasswordValidationResult> Function({
      required String password,
      required String email,
      required String hash,
    });

/// Represents the result of validating a plaintext password against a
/// stored password hash.
///
/// This is a sealed hierarchy with the following concrete results:
/// - [PasswordValidationSuccess]: The provided password matches the stored hash.
/// - [PasswordValidationFailed]: The password did not match the stored hash.
sealed class PasswordValidationResult {
  const PasswordValidationResult();
}

/// Validation succeeded; the provided password matches the stored hash.
final class PasswordValidationSuccess extends PasswordValidationResult {
  ///
  const PasswordValidationSuccess();
}

/// Validation failed because the computed password hash did not match the
/// stored hash.
final class PasswordValidationFailed extends PasswordValidationResult {
  /// The hash computed from the provided password using the configured
  /// password hashing algorithm.
  final String passwordHash;

  /// The hash retrieved from storage (e.g., database) for the user.
  final String storedHash;

  ///
  PasswordValidationFailed({
    required this.passwordHash,
    required this.storedHash,
  });
}

/// Configuration options for the Auth module.
class AuthConfig {
  static AuthConfig _config = AuthConfig();

  /// Updates the configuration used by the Auth module.
  static void set(AuthConfig config) {
    _config = config;
  }

  /// Gets the current Auth module configuration.
  static AuthConfig get current => _config;

  /// Max allowed failed email sign in attempts within the reset period.
  /// Defaults to 5. (By default, a user can make 5 sign in attempts within a
  /// 5 minute window.) A password reset with a wrong code and an email counts
  /// as a failed sign in for that email.
  final int maxAllowedEmailSignInAttempts;

  /// The reset period for email sign in attempts. Defaults to 5 minutes.
  final Duration emailSignInFailureResetTime;

  /// True if users can update their profile images.
  final bool userCanEditUserImage;

  /// True if users can edit their user names.
  final bool userCanEditUserName;

  /// True if users can edit their full name.
  final bool userCanEditFullName;

  /// True if users can view their user name.
  final bool userCanSeeUserName;

  /// True if users can view their full name.
  final bool userCanSeeFullName;

  /// True if user images are enabled.
  final bool enableUserImages;

  /// True if user images should be imported when signing in with Google.
  final bool importUserImagesFromGoogleSignIn;

  /// The size of user images. Defaults to 256.
  final int userImageSize;

  /// The format used to store user images. Defaults to JPG images.
  final UserImageType userImageFormat;

  /// The quality setting for images if JPG format is used.
  final int userImageQuality;

  /// Generator used to produce default user images. By default a generator that
  /// mimics Google's default avatars is used.
  final UserImageGenerator userImageGenerator;

  /// The duration which user infos are cached locally in the server. Default
  /// is 1 minute.
  final Duration userInfoCacheLifetime;

  /// Called when a user is about to be created, gives a chance to abort the
  /// creation by returning false.
  final UserInfoCreationCallback? onUserWillBeCreated;

  /// Called after a user has been created. Listen to this callback if you need
  /// to do additional setup.
  final UserInfoUpdateCallback? onUserCreated;

  /// Called whenever a user has been updated. This can be when the user name
  /// is changed or if the user uploads a new profile picture.
  final UserInfoUpdateCallback? onUserUpdated;

  /// Called when a user should be sent a reset code by email.
  final SendPasswordResetEmailCallback? sendPasswordResetEmail;

  /// Called when a user should be sent a validation code on account setup.
  final SendValidationEmailCallback? sendValidationEmail;

  /// The length of the validation code used in the authentication process.
  /// This value determines the number of digits in the validation code. Default is 8.
  final int validationCodeLength;

  /// The time for password resets to be valid. Default is 15 minutes.
  final Duration passwordResetExpirationTime;

  /// True if the server should use the account's email address as part of the
  /// salt when storing password hashes (strongly recommended). Default is true.
  final bool extraSaltyHash;

  /// Firebase service account key JSON file. Generate and download from the
  /// Firebase console.
  final String firebaseServiceAccountKeyJson;

  /// The client identifiers Sign in with Apple identity tokens must be issued
  /// for: the app's bundle identifiers and, for the web flow, its services
  /// identifiers.
  ///
  /// Apple signs every developer team's tokens with the same keys, so the
  /// signature alone does not say which application a token was minted for.
  /// Sign in with Apple is disabled unless this is set.
  final Set<String> appleClientIds;

  /// How much clock drift to tolerate when checking the `exp` and `iat` claims
  /// of a Sign in with Apple identity token. Defaults to 1 minute.
  final Duration appleIdentityTokenClockSkewTolerance;

  /// The maximum length of passwords when signing up with email.
  /// Default is 128 characters.
  final int maxPasswordLength;

  /// The minimum length of passwords when signing up with email.
  /// Default is 8 characters.
  final int minPasswordLength;

  /// True if unsecure random number generation is allowed. If set to false, an
  /// error will be thrown if the platform does not support secure random number
  /// generation.
  final bool allowUnsecureRandom;

  /// True if [Emails.resetPassword] rejects a reset without the email of the
  /// user. Clients built before `resetPassword` took an email cannot reset
  /// passwords while this is on. Default is false.
  final bool requireEmailForPasswordReset;

  /// Create a custom hash for the password
  final PasswordHashGenerator passwordHashGenerator;

  /// Create a custom validation for the password in combinaison with [PasswordHashGenerator]
  final PasswordHashValidator passwordHashValidator;

  /// Creates a new Auth configuration. Use the [set] method to replace the
  /// default settings. Defaults to `config/firebase_service_account_key.json`.
  AuthConfig({
    this.maxAllowedEmailSignInAttempts = 5,
    this.emailSignInFailureResetTime = const Duration(minutes: 5),
    this.enableUserImages = true,
    this.importUserImagesFromGoogleSignIn = true,
    this.userImageSize = 256,
    this.userImageFormat = UserImageType.jpg,
    this.userImageQuality = 70,
    this.userImageGenerator = defaultUserImageGenerator,
    this.userCanEditUserImage = true,
    this.userCanEditUserName = true,
    this.userCanEditFullName = false,
    this.userCanSeeUserName = true,
    this.userCanSeeFullName = true,
    this.userInfoCacheLifetime = const Duration(minutes: 1),
    this.onUserWillBeCreated,
    this.onUserCreated,
    this.onUserUpdated,
    this.sendPasswordResetEmail,
    this.sendValidationEmail,
    this.validationCodeLength = 8,
    this.passwordResetExpirationTime = const Duration(minutes: 15),
    this.extraSaltyHash = true,
    this.firebaseServiceAccountKeyJson =
        'config/firebase_service_account_key.json',
    this.appleClientIds = const {},
    this.appleIdentityTokenClockSkewTolerance = const Duration(minutes: 1),
    this.maxPasswordLength = 128,
    this.minPasswordLength = 8,
    this.allowUnsecureRandom = false,
    this.requireEmailForPasswordReset = false,
    this.passwordHashGenerator = defaultGeneratePasswordHash,
    this.passwordHashValidator = defaultValidatePasswordHash,
  }) {
    if (validationCodeLength < 8) {
      stderr.writeln(
        'WARNING: Validation code length is less than 8. This makes the validation code more susceptible to brute force attacks.',
      );
    }

    if (validationCodeLength < 4) {
      throw ArgumentError.value(
        validationCodeLength,
        'validationCodeLength',
        'must be at least 4',
      );
    }
  }
}
