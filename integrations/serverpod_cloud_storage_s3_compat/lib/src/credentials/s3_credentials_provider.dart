import 's3_credentials.dart';

/// Supplies the credentials used to sign requests to S3-compatible storage.
///
/// Implement this to sign with credentials that change over time, such as the
/// temporary credentials of an AWS IAM role.
abstract class S3CredentialsProvider {
  /// Returns credentials that are valid for signing a request now.
  Future<S3Credentials> resolve();
}

/// A provider that always returns the same [credentials].
class StaticCredentialsProvider implements S3CredentialsProvider {
  /// The credentials returned by [resolve].
  final S3Credentials credentials;

  /// Creates a provider that always returns [credentials].
  const StaticCredentialsProvider(this.credentials);

  @override
  Future<S3Credentials> resolve() async => credentials;
}

/// A provider that caches the credentials returned by a fetch function and
/// fetches new ones shortly before they expire.
///
/// Concurrent calls to [resolve] share a single fetch. If a fetch fails while
/// the cached credentials have not yet expired, the cached credentials are
/// returned and the next call tries again.
class RefreshingCredentialsProvider implements S3CredentialsProvider {
  final Future<S3Credentials> Function() _fetch;

  /// How long before expiration the credentials are refreshed.
  final Duration refreshBefore;

  final DateTime Function() _now;

  S3Credentials? _cached;
  Future<S3Credentials>? _inFlight;

  /// Creates a provider that caches the credentials returned by [fetch].
  ///
  /// [now] can be provided for testing.
  RefreshingCredentialsProvider(
    Future<S3Credentials> Function() fetch, {
    this.refreshBefore = const Duration(minutes: 5),
    DateTime Function()? now,
  }) : _fetch = fetch,
       _now = now ?? DateTime.now;

  @override
  Future<S3Credentials> resolve() async {
    final cached = _cached;
    if (cached != null && !cached.expiresWithin(refreshBefore, now: _now())) {
      return cached;
    }

    try {
      return await (_inFlight ?? _refresh());
    } catch (_) {
      if (cached != null && !cached.expiresWithin(Duration.zero, now: _now())) {
        return cached;
      }
      rethrow;
    }
  }

  Future<S3Credentials> _refresh() {
    final future = Future.sync(_fetch).then((credentials) {
      _cached = credentials;
      return credentials;
    });
    _inFlight = future;
    future.whenComplete(() {
      if (identical(_inFlight, future)) _inFlight = null;
    }).ignore();
    return future;
  }
}
