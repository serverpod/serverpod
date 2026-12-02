import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:ci/ci.dart' as ci;
import 'package:serverpod_cli/src/util/desktop_notifier.dart';
import 'package:serverpod_shared/development_notifications.dart';
import 'package:serverpod_shared/log.dart' show serverpodLogEvent;
import 'package:serverpod_tui/serverpod_tui.dart' show AlertMessage;
import 'package:vm_service/vm_service.dart';

/// Presents eligible session alerts only in the runner that owns the server.
/// Attach clients, log replay, and Flutter VM events never enter this path.
class DevelopmentNotifications {
  DevelopmentNotifications({
    required String runMode,
    required String projectName,
    bool enableDevelopmentNotifications = false,
    DesktopNotifier? notifier,
    bool? isCI,
    Map<String, String>? environment,
  }) : _projectName = projectName,
       _notifier = notifier ?? DesktopNotifier(),
       _enabled =
           enableDevelopmentNotifications &&
           runMode == 'development' &&
           !(isCI ?? ci.isCI) &&
           !(environment ?? Platform.environment).containsKey(
             'SSH_CONNECTION',
           ) &&
           !(environment ?? Platform.environment).containsKey('SSH_CLIENT');

  final String _projectName;
  final DesktopNotifier _notifier;
  final bool _enabled;
  final String _token = _createToken();
  String? _pending;
  bool _sending = false;
  bool _closed = false;

  /// Always overrides inherited capabilities, including in non-development mode.
  Map<String, String> get environment => {
    developmentNotificationTokenEnv: _enabled ? _token : '',
  };

  /// Accepts only fresh events belonging to this server process.
  void handleEvent(Event event) {
    if (_closed || !_enabled || event.extensionKind != serverpodLogEvent) {
      return;
    }
    final data = event.extensionData?.data;
    if (data == null || data['type'] != 'log') return;
    final metadata = data['metadata'];
    if (metadata is! Map ||
        metadata['alert'] != true ||
        metadata[developmentNotificationTokenMetadata] != _token) {
      return;
    }
    final message = data['message'];
    if (message is! String ||
        message.trim().isEmpty ||
        message.length > 1024 ||
        RegExp(r'[\x00-\x08\x0b-\x1f\x7f]').hasMatch(message)) {
      return;
    }
    // Keep the alert wording and the same copy-markup rendering as the TUI.
    // A burst retains only its newest alert while a system helper is running.
    _pending = AlertMessage.parse(message).displayText;
    if (!_sending) unawaited(_deliver());
  }

  Future<void> _deliver() async {
    _sending = true;
    try {
      while (!_closed && _pending != null) {
        final notification = _pending!;
        _pending = null;
        await _notifier.show(
          title: '$_projectName — Serverpod development',
          body: notification,
        );
      }
    } finally {
      _sending = false;
    }
  }

  /// Drops queued codes and terminates any helper when the child exits/restarts.
  void close() {
    _closed = true;
    _pending = null;
    _notifier.close();
  }

  static String _createToken() {
    final random = Random.secure();
    return List.generate(
      32,
      (_) => random.nextInt(256),
    ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }
}
