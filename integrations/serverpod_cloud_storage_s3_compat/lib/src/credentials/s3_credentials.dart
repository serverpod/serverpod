/// Credentials used to sign requests to S3-compatible storage.
///
/// Temporary credentials, such as those issued for an AWS IAM role, include a
/// [sessionToken] and an [expiration].
class S3Credentials {
  /// The access key ID.
  final String accessKeyId;

  /// The secret access key.
  final String secretAccessKey;

  /// The session token for temporary credentials, or `null` for long-lived
  /// keys.
  final String? sessionToken;

  /// When the credentials expire, or `null` if they do not expire.
  final DateTime? expiration;

  /// Creates a new set of credentials.
  const S3Credentials({
    required this.accessKeyId,
    required this.secretAccessKey,
    this.sessionToken,
    this.expiration,
  });

  /// Whether the credentials expire within [window] of [now].
  ///
  /// Credentials without an [expiration] never expire.
  bool expiresWithin(Duration window, {DateTime? now}) {
    final expiration = this.expiration;
    if (expiration == null) return false;
    return !(now ?? DateTime.now()).add(window).isBefore(expiration);
  }

  @override
  String toString() =>
      'S3Credentials(accessKeyId: $accessKeyId, '
      'sessionToken: ${sessionToken == null ? 'none' : 'present'}, '
      'expiration: $expiration)';
}
