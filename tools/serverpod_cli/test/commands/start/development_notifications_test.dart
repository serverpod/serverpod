import 'dart:async';

import 'package:serverpod_cli/src/commands/start/development_notifications.dart';
import 'package:serverpod_cli/src/util/desktop_notifier.dart';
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

    test('when an unchanged server publishes its existing alert, '
        'then it reaches the desktop without a terminal subscriber.', () async {
      notifications.handleEvent(_event());
      await desktop.delivered.future;

      expect(desktop.messages, [
        (
          title: 'My app — Serverpod development',
          body: 'Login code for user@example.com: 123456',
        ),
      ]);
    });

    test('when a Flutter event contains the alert metadata, '
        'then it never reaches the desktop.', () {
      notifications.handleEvent(
        _event(kind: 'Flutter.Error'),
      );

      expect(desktop.messages, isEmpty);
    });

    test('when an alert contains terminal control characters, '
        'then the malformed event never reaches the desktop.', () {
      notifications.handleEvent(
        _event(code: '\x1b[31m123456'),
      );

      expect(desktop.messages, isEmpty);
    });

    test('when an ordinary log resembles an alert, '
        'then it never reaches the desktop.', () {
      notifications.handleEvent(
        _event(alert: false),
      );

      expect(desktop.messages, isEmpty);
    });

    test('when a scope event carries alert metadata, '
        'then it never reaches the desktop.', () {
      notifications.handleEvent(_event(type: 'scope_start'));

      expect(desktop.messages, isEmpty);
    });

    test('when a generic alert contains literal command syntax, '
        'then its text is passed unchanged to the desktop boundary.', () async {
      notifications.handleEvent(
        _event(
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
        'then it delivers a bounded preview with an ellipsis.', () async {
      notifications.handleEvent(
        _event(message: 'a' * 1025),
      );
      await desktop.delivered.future;

      expect(desktop.messages.single.body, '${'a' * 1023}…');
    });

    test('when an alert fits exactly at the display limit, '
        'then its full text is delivered.', () async {
      notifications.handleEvent(_event(message: 'a' * 1024));
      await desktop.delivered.future;

      expect(desktop.messages.single.body, 'a' * 1024);
    });

    test('when a surrogate pair crosses the truncation boundary, '
        'then the preview ends before the intact character.', () async {
      notifications.handleEvent(_event(message: '${'a' * 1022}😀suffix'));
      await desktop.delivered.future;

      expect(desktop.messages.single.body, '${'a' * 1022}…');
    });

    test('when copy markup surrounds text that fits the display limit, '
        'then the displayed text is not truncated.', () async {
      notifications.handleEvent(_event(message: '<${'a' * 1024}>'));
      await desktop.delivered.future;

      expect(desktop.messages.single.body, 'a' * 1024);
    });

    test('when an alert message has the wrong type, '
        'then it is ignored without throwing.', () {
      notifications.handleEvent(
        _event(message: 123456),
      );

      expect(desktop.messages, isEmpty);
    });

    test('when the server is disposed before an event arrives, '
        'then stale events never reach the desktop.', () {
      notifications.close();
      notifications.handleEvent(_event());

      expect(desktop.messages, isEmpty);
    });

    test('when several codes arrive while a helper runs, '
        'then only the newest pending code is delivered next.', () async {
      desktop.hold = Completer<void>();
      notifications.handleEvent(
        _event(code: '111111'),
      );
      notifications.handleEvent(
        _event(code: '222222'),
      );
      notifications.handleEvent(
        _event(code: '333333'),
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
        _event(code: '111111'),
      );
      notifications.handleEvent(
        _event(code: '222222'),
      );
      notifications.close();
      desktop.hold!.complete();
      await desktop.delivered.future;

      expect(desktop.messages.map((m) => m.body).toList(), [
        'Login code for user@example.com: 111111',
      ]);
    });
  });

  test('Given a project that has not opted into notifications, '
      'when a server alert arrives, '
      'then no desktop notification is delivered.', () {
    final desktop = _Desktop();
    final runner = DevelopmentNotifications(
      runMode: 'development',
      projectName: 'My app',

      notifier: desktop,
      isCI: false,
      environment: const {},
    );
    addTearDown(runner.close);

    runner.handleEvent(_event());

    expect(desktop.messages, isEmpty);
  });

  test('Given a project explicitly opting out of notifications, '
      'when a server alert arrives, '
      'then no desktop notification is delivered.', () {
    final desktop = _Desktop();
    final runner = DevelopmentNotifications(
      runMode: 'development',
      projectName: 'My app',
      enableDevelopmentNotifications: false,
      notifier: desktop,
      isCI: false,
      environment: const {},
    );
    addTearDown(runner.close);

    runner.handleEvent(_event());

    expect(desktop.messages, isEmpty);
  });

  test('Given a production runner with notifications enabled, '
      'when a server alert arrives, '
      'then no desktop notification is delivered.', () {
    final desktop = _Desktop();
    final runner = DevelopmentNotifications(
      runMode: 'production',
      projectName: 'My app',
      enableDevelopmentNotifications: true,
      notifier: desktop,
      isCI: false,
      environment: const {},
    );
    addTearDown(runner.close);

    runner.handleEvent(_event());

    expect(desktop.messages, isEmpty);
  });

  test('Given a staging runner with notifications enabled, '
      'when a server alert arrives, '
      'then no desktop notification is delivered.', () {
    final desktop = _Desktop();
    final runner = DevelopmentNotifications(
      runMode: 'staging',
      projectName: 'My app',
      enableDevelopmentNotifications: true,
      notifier: desktop,
      isCI: false,
      environment: const {},
    );
    addTearDown(runner.close);

    runner.handleEvent(_event());

    expect(desktop.messages, isEmpty);
  });

  test('Given a test-mode runner with notifications enabled, '
      'when a server alert arrives, '
      'then no desktop notification is delivered.', () {
    final desktop = _Desktop();
    final runner = DevelopmentNotifications(
      runMode: 'test',
      projectName: 'My app',
      enableDevelopmentNotifications: true,
      notifier: desktop,
      isCI: false,
      environment: const {},
    );
    addTearDown(runner.close);

    runner.handleEvent(_event());

    expect(desktop.messages, isEmpty);
  });

  test('Given a CI runner with notifications enabled, '
      'when a server alert arrives, '
      'then no desktop notification is delivered.', () {
    final desktop = _Desktop();
    final runner = DevelopmentNotifications(
      runMode: 'development',
      projectName: 'My app',
      enableDevelopmentNotifications: true,
      notifier: desktop,
      isCI: true,
      environment: const {},
    );
    addTearDown(runner.close);

    runner.handleEvent(_event());

    expect(desktop.messages, isEmpty);
  });

  test('Given an SSH connection with notifications enabled, '
      'when a server alert arrives, '
      'then no desktop notification is delivered.', () {
    final desktop = _Desktop();
    final runner = DevelopmentNotifications(
      runMode: 'development',
      projectName: 'My app',
      enableDevelopmentNotifications: true,
      notifier: desktop,
      isCI: false,
      environment: const {'SSH_CONNECTION': 'remote connection'},
    );
    addTearDown(runner.close);

    runner.handleEvent(_event());

    expect(desktop.messages, isEmpty);
  });

  test('Given an SSH client session with notifications enabled, '
      'when a server alert arrives, '
      'then no desktop notification is delivered.', () {
    final desktop = _Desktop();
    final runner = DevelopmentNotifications(
      runMode: 'development',
      projectName: 'My app',
      enableDevelopmentNotifications: true,
      notifier: desktop,
      isCI: false,
      environment: const {'SSH_CLIENT': 'remote client'},
    );
    addTearDown(runner.close);

    runner.handleEvent(_event());

    expect(desktop.messages, isEmpty);
  });

  test('Given a restarted development runner, '
      'when an old event and a new live event arrive, '
      'then only the new server alert is delivered.', () async {
    final oldDesktop = _Desktop();
    final newDesktop = _Desktop();
    final oldRunner = DevelopmentNotifications(
      runMode: 'development',
      projectName: 'My app',
      enableDevelopmentNotifications: true,
      notifier: oldDesktop,
      isCI: false,
      environment: const {},
    );
    final newRunner = DevelopmentNotifications(
      runMode: 'development',
      projectName: 'My app',
      enableDevelopmentNotifications: true,
      notifier: newDesktop,
      isCI: false,
      environment: const {},
    );
    addTearDown(newRunner.close);
    oldRunner.close();

    oldRunner.handleEvent(_event(code: '111111'));
    newRunner.handleEvent(_event(code: '222222'));
    await newDesktop.delivered.future;

    expect(oldDesktop.messages, isEmpty);
    expect(
      newDesktop.messages.single.body,
      'Login code for user@example.com: 222222',
    );
  });
}

Event _event({
  String kind = serverpodLogEvent,
  String type = 'log',
  String code = '123456',
  Object? message,
  bool alert = true,
}) => Event(
  extensionKind: kind,
  extensionData: ExtensionData.parse({
    'type': type,
    'message': message ?? 'Login code for user@example.com: <$code>',
    'metadata': {'alert': alert},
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
