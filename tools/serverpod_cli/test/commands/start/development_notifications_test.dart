import 'dart:async';

import 'package:serverpod_cli/src/commands/start/development_notifications.dart';
import 'package:serverpod_cli/src/util/desktop_notifier.dart';
import 'package:serverpod_shared/development_notifications.dart';
import 'package:serverpod_shared/log.dart' show serverpodLogEvent;
import 'package:test/test.dart';
import 'package:vm_service/vm_service.dart';

void main() {
  group('Given a local development runner,', () {
    late _Desktop desktop;
    late DevelopmentNotifications notifications;

    setUp(() {
      desktop = _Desktop();
      notifications = DevelopmentNotifications(
        runMode: 'development',
        projectName: 'My app',
        enableDevelopmentNotifications: true,
        notifier: desktop,
        isCI: false,
        environment: const {},
      );
    });

    tearDown(() => notifications.close());

    test('when the server publishes an eligible code, '
        'then it reaches the desktop without a terminal subscriber.', () async {
      notifications.handleEvent(_event(notifications.environment));
      await desktop.delivered.future;

      expect(desktop.messages, [
        (
          title: 'My app — Serverpod development',
          body: 'Login code for user@example.com: 123456',
        ),
      ]);
    });

    test('when an event belongs to another server process, '
        'then it never reaches the desktop.', () {
      notifications.handleEvent(
        _event({developmentNotificationTokenEnv: 'b' * 64}),
      );

      expect(desktop.messages, isEmpty);
    });

    test('when a Flutter event contains the alert metadata, '
        'then it never reaches the desktop.', () {
      notifications.handleEvent(
        _event(notifications.environment, kind: 'Flutter.Error'),
      );

      expect(desktop.messages, isEmpty);
    });

    test('when an alert contains terminal control characters, '
        'then the malformed event never reaches the desktop.', () {
      notifications.handleEvent(
        _event(notifications.environment, code: '\x1b[31m123456'),
      );

      expect(desktop.messages, isEmpty);
    });

    test('when an ordinary log carries a matching token, '
        'then it never reaches the desktop.', () {
      notifications.handleEvent(
        _event(notifications.environment, alert: false),
      );

      expect(desktop.messages, isEmpty);
    });

    test('when an alert lacks server request eligibility, '
        'then it never reaches the desktop.', () {
      notifications.handleEvent(
        _event(notifications.environment, eligible: false),
      );

      expect(desktop.messages, isEmpty);
    });

    test('when a generic alert contains literal command syntax, '
        'then its text is passed unchanged to the desktop boundary.', () async {
      notifications.handleEvent(
        _event(
          notifications.environment,
          message: r'Local task: $(echo hello) & ready',
        ),
      );
      await desktop.delivered.future;

      expect(
        desktop.messages.single.body,
        r'Local task: $(echo hello) & ready',
      );
    });

    test('when an alert exceeds the display limit, '
        'then it never reaches the desktop.', () {
      notifications.handleEvent(
        _event(notifications.environment, message: 'a' * 1025),
      );

      expect(desktop.messages, isEmpty);
    });

    test('when an alert message has the wrong type, '
        'then it is ignored without throwing.', () {
      notifications.handleEvent(
        _event(notifications.environment, message: 123456),
      );

      expect(desktop.messages, isEmpty);
    });

    test('when the server is disposed before an event arrives, '
        'then stale events never reach the desktop.', () {
      notifications.close();
      notifications.handleEvent(_event(notifications.environment));

      expect(desktop.messages, isEmpty);
    });

    test('when several codes arrive while a helper runs, '
        'then only the newest pending code is delivered next.', () async {
      desktop.hold = Completer<void>();
      notifications.handleEvent(
        _event(notifications.environment, code: '111111'),
      );
      notifications.handleEvent(
        _event(notifications.environment, code: '222222'),
      );
      notifications.handleEvent(
        _event(notifications.environment, code: '333333'),
      );
      desktop.hold!.complete();
      await desktop.secondDelivery.future;

      expect(desktop.messages.map((m) => m.body).toList(), [
        'Login code for user@example.com: 111111',
        'Login code for user@example.com: 333333',
      ]);
    });

    test('when the server exits while another code is pending, '
        'then the pending code is discarded.', () async {
      desktop.hold = Completer<void>();
      notifications.handleEvent(
        _event(notifications.environment, code: '111111'),
      );
      notifications.handleEvent(
        _event(notifications.environment, code: '222222'),
      );
      notifications.close();
      desktop.hold!.complete();
      await desktop.delivered.future;

      expect(desktop.messages.map((m) => m.body).toList(), [
        'Login code for user@example.com: 111111',
      ]);
    });
  });

  test(
    'Given a project that has not opted into notifications, '
    'when its development runner receives an alert, '
    'then no desktop notification or usable child capability is produced.',
    () {
      final desktop = _Desktop();
      final runner = DevelopmentNotifications(
        runMode: 'development',
        projectName: 'My app',
        notifier: desktop,
        isCI: false,
        environment: {developmentNotificationTokenEnv: 'a' * 64},
      );
      addTearDown(runner.close);

      runner.handleEvent(_event({developmentNotificationTokenEnv: 'a' * 64}));

      expect(desktop.messages, isEmpty);
      expect(runner.environment, {developmentNotificationTokenEnv: ''});
    },
  );

  test('Given a production runner, when notifications are configured, '
      'then its child receives no usable notification capability.', () {
    final runner = DevelopmentNotifications(
      runMode: 'production',
      projectName: 'My app',
      enableDevelopmentNotifications: true,
      isCI: false,
      environment: const {},
    );
    addTearDown(runner.close);

    expect(runner.environment, {developmentNotificationTokenEnv: ''});
  });

  test('Given a CI runner, when development mode is selected, '
      'then its child receives no usable notification capability.', () {
    final runner = DevelopmentNotifications(
      runMode: 'development',
      projectName: 'My app',
      enableDevelopmentNotifications: true,
      isCI: true,
      environment: const {},
    );
    addTearDown(runner.close);

    expect(runner.environment, {developmentNotificationTokenEnv: ''});
  });

  test('Given an SSH session, when development mode is selected, '
      'then its child receives no usable notification capability.', () {
    final runner = DevelopmentNotifications(
      runMode: 'development',
      projectName: 'My app',
      enableDevelopmentNotifications: true,
      isCI: false,
      environment: const {'SSH_CONNECTION': 'remote connection'},
    );
    addTearDown(runner.close);

    expect(runner.environment, {developmentNotificationTokenEnv: ''});
  });

  test(
    'Given a restarted development server, when a new runner handler is created, '
    'then the previous child capability is not reused.',
    () {
      final first = DevelopmentNotifications(
        runMode: 'development',
        projectName: 'My app',
        enableDevelopmentNotifications: true,
        isCI: false,
        environment: const {},
      );
      final second = DevelopmentNotifications(
        runMode: 'development',
        projectName: 'My app',
        enableDevelopmentNotifications: true,
        isCI: false,
        environment: const {},
      );
      addTearDown(first.close);
      addTearDown(second.close);

      expect(first.environment, isNot(second.environment));
      expect(
        isValidDevelopmentNotificationToken(
          second.environment[developmentNotificationTokenEnv]!,
        ),
        isTrue,
      );
    },
  );
}

Event _event(
  Map<String, String> environment, {
  String kind = serverpodLogEvent,
  String code = '123456',
  Object? message,
  bool alert = true,
  bool eligible = true,
}) => Event(
  extensionKind: kind,
  extensionData: ExtensionData.parse({
    'type': 'log',
    'message': message ?? 'Login code for user@example.com: <$code>',
    'metadata': {
      'alert': alert,
      if (eligible)
        developmentNotificationTokenMetadata:
            environment[developmentNotificationTokenEnv],
    },
  }),
);

// The OS is the external boundary. No notification is shown by automated tests.
class _Desktop extends DesktopNotifier {
  final messages = <({String title, String body})>[];
  final delivered = Completer<void>();
  final secondDelivery = Completer<void>();
  Completer<void>? hold;

  @override
  Future<bool> show({required String title, required String body}) async {
    messages.add((title: title, body: body));
    await hold?.future;
    if (!delivered.isCompleted) delivered.complete();
    if (messages.length == 2 && !secondDelivery.isCompleted) {
      secondDelivery.complete();
    }
    return true;
  }
}
