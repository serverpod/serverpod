@Timeout(Duration(minutes: 2))
library;

import 'dart:io';

import 'package:test/test.dart';

import 'test_utils/development_notification_probe.dart';

void main() {
  setUpAll(DevelopmentNotificationProbe.prepare);

  tearDownAll(DevelopmentNotificationProbe.disposeFixture);

  group('Given a development server launched by an opted-in local runner,', () {
    late DevelopmentNotificationProbe probe;

    setUpAll(() async {
      probe = await DevelopmentNotificationProbe.start();
      addTearDown(probe.close);
    });

    test('when a native client requests a login code over loopback, '
        'then the CLI displays the normal verification code.', () async {
      final result = await probe.send();

      expect(result.notifications, [
        (
          title: 'Notification test — Serverpod development',
          body: 'Login code for user@example.com: 123456',
        ),
      ]);
    });

    test('when a local browser requests a registration code, '
        'then the CLI displays its registration code.', () async {
      final result = await probe.send(
        purpose: 'Registration',
        headers: {
          'Origin': 'http://localhost:54321',
        },
      );

      expect(result.notifications, [
        (
          title: 'Notification test — Serverpod development',
          body: 'Registration code for user@example.com: ABC123',
        ),
      ]);
    });

    test('when a local client requests a password reset, '
        'then the CLI displays its reset code.', () async {
      final result = await probe.send(purpose: 'Password reset');

      expect(result.notifications, [
        (
          title: 'Notification test — Serverpod development',
          body: 'Password reset code for user@example.com: ABC123',
        ),
      ]);
    });

    test(
      'when another callback uses session.alert, '
      'then the same notification path carries its existing message.',
      () async {
        final result = await probe.send(purpose: 'Custom alert');

        expect(result.notifications, [
          (
            title: 'Notification test — Serverpod development',
            body: 'Local task completed: ready',
          ),
        ]);
      },
    );

    test('when an ordinary log resembles a verification alert, '
        'then it cannot request a notification.', () async {
      final result = await probe.send(purpose: 'Ordinary log');

      expect(result.notifications, isEmpty);
      expect(result.alerts, isEmpty);
    });

    test('when a non-loopback peer supplies local Host and Origin, '
        'then the CLI still displays the existing alert.', () async {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      );
      final address = interfaces.expand((i) => i.addresses).firstOrNull;
      if (address == null) {
        markTestSkipped(
          'No non-loopback IPv4 interface for a real remote-peer request.',
        );
        return;
      }
      final result = await probe.send(
        address: address.address,
        headers: {
          'Host': 'localhost:${probe.port}',
          'Origin': 'http://localhost:54321',
        },
      );

      expect(
        result.notifications.single.body,
        'Login code for user@example.com: 123456',
      );
    });

    test('when an internal sender has no HTTP request, '
        'then its existing alert still reaches the desktop.', () async {
      final result = await probe.send(noRequest: true);

      expect(
        result.notifications.single.body,
        'Login code for user@example.com: 123456',
      );
    });

    test(
      'when a request carries remote Host and Origin and forwarding headers, '
      'then those headers do not change CLI delivery.',
      () async {
        final result = await probe.send(
          headers: {
            'Host': 'example.com:${probe.port}',
            'Origin': 'https://example.com',
            'Forwarded': 'for=203.0.113.1',
            'X-Forwarded-For': '203.0.113.1',
          },
        );

        expect(
          result.notifications.single.body,
          'Login code for user@example.com: 123456',
        );
        expect(result.alerts, ['Login code for user@example.com: <123456>']);
      },
    );
  });

  group('Given a development runner with notifications disabled,', () {
    late DevelopmentNotificationProbe probe;

    setUpAll(() async {
      probe = await DevelopmentNotificationProbe.start(
        enableDevelopmentNotifications: false,
      );
      addTearDown(probe.close);
    });

    test('when a local client requests a code, '
        'then no desktop notification is delivered.', () async {
      final result = await probe.send();

      expect(result.notifications, isEmpty);
      expect(result.alerts, ['Login code for user@example.com: <123456>']);
    });
  });

  group('Given a development server configured with a public hostname,', () {
    late DevelopmentNotificationProbe probe;

    setUpAll(() async {
      probe = await DevelopmentNotificationProbe.start(
        publicHost: 'example.com',
      );
      addTearDown(probe.close);
    });

    test('when a loopback client requests a code, '
        'then the opted-in CLI displays the existing alert.', () async {
      final result = await probe.send();

      expect(
        result.notifications.single.body,
        'Login code for user@example.com: 123456',
      );
    });
  });

  group(
    'Given an opted-in runner launching a production server,',
    () {
      late DevelopmentNotificationProbe probe;

      setUpAll(() async {
        probe = await DevelopmentNotificationProbe.start(mode: 'production');
        addTearDown(probe.close);
      });

      test(
        'when a loopback client requests a code, '
        'then normal email delivery continues without a notification.',
        () async {
          final result = await probe.send();

          expect(result.notifications, isEmpty);
          expect(result.emailsSent, 1);
        },
      );

      test(
        'when the email run-mode override claims development, '
        'then the runner launch mode still prevents desktop delivery.',
        () async {
          final result = await probe.send(overrideMode: 'development');

          expect(result.notifications, isEmpty);
        },
      );
    },
  );

  group(
    'Given an opted-in runner launching a staging server,',
    () {
      late DevelopmentNotificationProbe probe;

      setUpAll(() async {
        probe = await DevelopmentNotificationProbe.start(mode: 'staging');
        addTearDown(probe.close);
      });

      test(
        'when a loopback client requests a code, '
        'then normal email delivery continues without a notification.',
        () async {
          final result = await probe.send();

          expect(result.notifications, isEmpty);
          expect(result.emailsSent, 1);
        },
      );
    },
  );

  group(
    'Given an opted-in runner launching a test-mode server,',
    () {
      late DevelopmentNotificationProbe probe;

      setUpAll(() async {
        probe = await DevelopmentNotificationProbe.start(mode: 'test');
        addTearDown(probe.close);
      });

      test('when a loopback client requests a code, '
          'then no desktop notification is delivered.', () async {
        final result = await probe.send();

        expect(result.notifications, isEmpty);
      });
    },
  );
}
