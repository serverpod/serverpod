import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:serverpod_cli/src/commands/start/development_notifications.dart';
import 'package:serverpod_cli/src/util/desktop_notifier.dart';
import 'package:vm_service/vm_service.dart';
import 'package:vm_service/vm_service_io.dart';

class DevelopmentNotificationProbe {
  DevelopmentNotificationProbe._(
    this.directory,
    this.process,
    this.vm,
    this.port,
    this._notifications,
    this._desktop,
  );
  final Directory directory;
  final Process process;
  final VmService vm;
  final int port;
  final DevelopmentNotifications _notifications;
  final _Desktop _desktop;
  static late Directory _fixtureDirectory;

  static Future<void> prepare() async {
    _fixtureDirectory = await Directory.systemTemp.createTemp(
      'auth_notification_kernel_',
    );
    final result = await Process.run(Platform.resolvedExecutable, [
      'compile',
      'kernel',
      'test/test_utils/development_notification_server.dart',
      '-o',
      '${_fixtureDirectory.path}/server.dill',
    ]);
    if (result.exitCode != 0) {
      throw StateError('${result.stdout}\n${result.stderr}');
    }
  }

  static Future<void> disposeFixture() =>
      _fixtureDirectory.delete(recursive: true);

  static Future<DevelopmentNotificationProbe> start({
    String mode = 'development',
    bool enableDevelopmentNotifications = true,
    String publicHost = 'localhost',
  }) async {
    final dir = await Directory.systemTemp.createTemp('auth_notification_');
    await Directory('${dir.path}/config').create();
    await File('${dir.path}/config/passwords.yaml').writeAsString(
      'shared:\n  emailSecretHashPepper: test-pepper\n  scloudAuthEmailKey: test-token\n',
    );
    final process = await Process.start(
      Platform.resolvedExecutable,
      [
        '--enable-vm-service=0',
        '${_fixtureDirectory.path}/server.dill',
        dir.path,
        mode,
        publicHost,
      ],
    );
    final error = StringBuffer();
    process.stderr.transform(utf8.decoder).listen(error.write);
    final ready = Completer<({int port, Uri vmServiceUri})>();
    process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
          if (line.startsWith('READY:')) {
            final data = jsonDecode(line.substring(6)) as Map<String, dynamic>;
            ready.complete((
              port: data['port'] as int,
              vmServiceUri: Uri.parse(data['vmServiceUri'] as String),
            ));
          }
        });
    unawaited(
      process.exitCode.then((code) {
        if (!ready.isCompleted) {
          ready.completeError(StateError('Child exit $code: $error'));
        }
      }),
    );
    try {
      final (:port, vmServiceUri: uri) = await ready.future.timeout(
        const Duration(seconds: 45),
      );
      final vm = await vmServiceConnectUri(
        uri.replace(scheme: 'ws', path: '${uri.path}ws').toString(),
      );
      await vm.streamListen(EventStreams.kExtension);
      final desktop = _Desktop();
      final notifications = DevelopmentNotifications(
        runMode: mode,
        projectName: 'Notification test',
        enableDevelopmentNotifications: enableDevelopmentNotifications,
        notifier: desktop,
        isCI: false,
        environment: const {},
      );
      return DevelopmentNotificationProbe._(
        dir,
        process,
        vm,
        port,
        notifications,
        desktop,
      );
    } catch (_) {
      process.kill();
      await process.exitCode;
      await dir.delete(recursive: true);
      rethrow;
    }
  }

  Future<
    ({
      List<({String title, String body})> notifications,
      List<String> alerts,
      int emailsSent,
    })
  >
  send({
    String? overrideMode,
    bool noRequest = false,
    String purpose = 'Login',
    Map<String, String> headers = const {},
    String address = 'localhost',
  }) async {
    final firstNotification = _desktop.messages.length;
    final alerts = <String>[];
    final barrier = Completer<void>();
    final subscription = vm.onExtensionEvent.listen((event) {
      _notifications.handleEvent(event);
      if (event.extensionKind == 'ext.serverpod.log') {
        final data = event.extensionData!.data;
        final metadata = data['metadata'];
        if (data['type'] == 'log' &&
            metadata is Map &&
            metadata['alert'] == true) {
          alerts.add(data['message'] as String);
        }
      } else if (event.extensionKind == 'ext.notificationTest.complete') {
        barrier.complete();
      }
    });
    final client = HttpClient();
    try {
      final request = await client.postUrl(
        Uri.parse('http://$address:$port/send'),
      );
      headers.forEach(request.headers.set);
      request.write(
        jsonEncode({
          'overrideMode': overrideMode,
          'noRequest': noRequest,
          'purpose': purpose,
        }),
      );
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode != 200) {
        throw StateError('HTTP ${response.statusCode}: $body');
      }
      await barrier.future.timeout(const Duration(seconds: 5));
      return (
        notifications: _desktop.messages
            .skip(firstNotification)
            .toList(growable: false),
        alerts: alerts,
        emailsSent:
            (jsonDecode(body) as Map<String, dynamic>)['emailsSent'] as int,
      );
    } finally {
      await subscription.cancel();
      client.close(force: true);
    }
  }

  Future<void> close() async {
    _notifications.close();
    await vm.dispose();
    await process.stdin.close();
    await process.exitCode.timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        process.kill();
        return -1;
      },
    );
    await directory.delete(recursive: true);
  }
}

// Only the OS desktop boundary is substituted. Events pass through the real CLI.
class _Desktop extends DesktopNotifier {
  final messages = <({String title, String body})>[];

  @override
  Future<bool> show({required String title, required String body}) async {
    messages.add((title: title, body: body));
    return true;
  }
}
