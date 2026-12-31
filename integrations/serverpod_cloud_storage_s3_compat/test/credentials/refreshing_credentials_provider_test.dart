import 'dart:async';

import 'package:serverpod_cloud_storage_s3_compat/serverpod_cloud_storage_s3_compat.dart';
import 'package:test/test.dart';

void main() {
  late DateTime now;
  late int fetchCount;
  late Future<S3Credentials> Function() fetch;
  late RefreshingCredentialsProvider provider;

  S3Credentials credentialsExpiringIn(Duration duration) {
    return S3Credentials(
      accessKeyId: 'key-$fetchCount',
      secretAccessKey: 'secret',
      sessionToken: 'token',
      expiration: now.add(duration),
    );
  }

  setUp(() {
    now = DateTime.utc(2026, 1, 1, 12);
    fetchCount = 0;
    fetch = () async => credentialsExpiringIn(const Duration(hours: 1));
    provider = RefreshingCredentialsProvider(
      () {
        fetchCount++;
        return fetch();
      },
      now: () => now,
    );
  });

  test(
    'Given cached credentials that are not near expiration, '
    'when resolving again, '
    'then the cached credentials are returned without fetching',
    () async {
      final first = await provider.resolve();
      final second = await provider.resolve();

      expect(second, same(first));
      expect(fetchCount, 1);
    },
  );

  test(
    'Given cached credentials that expire within the refresh window, '
    'when resolving, '
    'then new credentials are fetched',
    () async {
      await provider.resolve();
      now = now.add(const Duration(minutes: 56));

      final credentials = await provider.resolve();

      expect(fetchCount, 2);
      expect(credentials.accessKeyId, 'key-2');
    },
  );

  test(
    'Given a fetch in progress, '
    'when resolving concurrently, '
    'then a single fetch is shared',
    () async {
      final completer = Completer<S3Credentials>();
      fetch = () => completer.future;

      final first = provider.resolve();
      final second = provider.resolve();
      completer.complete(credentialsExpiringIn(const Duration(hours: 1)));

      expect(await second, same(await first));
      expect(fetchCount, 1);
    },
  );

  test(
    'Given cached credentials that are near but not past expiration, '
    'when the refresh fails, '
    'then the cached credentials are returned',
    () async {
      final cached = await provider.resolve();
      now = now.add(const Duration(minutes: 58));
      fetch = () async => throw Exception('unreachable');

      final credentials = await provider.resolve();

      expect(credentials, same(cached));
    },
  );

  test(
    'Given cached credentials that have expired, '
    'when the refresh fails, '
    'then the error is thrown',
    () async {
      await provider.resolve();
      now = now.add(const Duration(hours: 2));
      fetch = () async => throw Exception('unreachable');

      await expectLater(provider.resolve(), throwsException);
    },
  );

  test(
    'Given a fetch that throws synchronously, '
    'when resolving again after it is fixed, '
    'then the new fetch is used',
    () async {
      fetch = () => throw Exception('unreachable');
      await expectLater(provider.resolve(), throwsException);

      fetch = () async => credentialsExpiringIn(const Duration(hours: 1));
      final credentials = await provider.resolve();

      expect(credentials.accessKeyId, 'key-2');
    },
  );
}
