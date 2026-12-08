import 'package:serverpod_cloud_storage_s3_compat/serverpod_cloud_storage_s3_compat.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime.utc(2026, 1, 1, 12);

  test(
    'Given credentials without an expiration, '
    'when checking whether they expire within a window, '
    'then they do not',
    () {
      const credentials = S3Credentials(
        accessKeyId: 'key',
        secretAccessKey: 'secret',
      );

      expect(
        credentials.expiresWithin(const Duration(days: 365), now: now),
        isFalse,
      );
    },
  );

  group('Given credentials that expire in 10 minutes', () {
    final credentials = S3Credentials(
      accessKeyId: 'key',
      secretAccessKey: 'secret',
      expiration: now.add(const Duration(minutes: 10)),
    );

    test(
      'when checking a 5 minute window '
      'then they do not expire within it',
      () {
        expect(
          credentials.expiresWithin(const Duration(minutes: 5), now: now),
          isFalse,
        );
      },
    );

    test(
      'when checking a 10 minute window '
      'then they expire within it',
      () {
        expect(
          credentials.expiresWithin(const Duration(minutes: 10), now: now),
          isTrue,
        );
      },
    );
  });

  test(
    'Given credentials with a session token, '
    'when converting them to a string, '
    'then the secret and the token are not included',
    () {
      const credentials = S3Credentials(
        accessKeyId: 'key',
        secretAccessKey: 'the-secret',
        sessionToken: 'the-token',
      );

      final string = credentials.toString();

      expect(string, contains('key'));
      expect(string, isNot(contains('the-secret')));
      expect(string, isNot(contains('the-token')));
    },
  );
}
