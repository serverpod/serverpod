import 'dart:async';
import 'dart:io';

import 'package:ci/ci.dart' as ci;
import 'package:serverpod_cli/src/util/desktop_notifier.dart';
import 'package:serverpod_shared/log.dart' show serverpodLogEvent;
import 'package:serverpod_tui/serverpod_tui.dart' show AlertMessage;
import 'package:vm_service/vm_service.dart';

/// Presents session alerts only in the local runner that owns the server.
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

  static const _maxBodyLength = 1024;

  final String _projectName;
  final DesktopNotifier _notifier;
  final bool _enabled;
  String? _pending;
  bool _sending = false;
  bool _closed = false;

  /// Consumes the owned server's live VM log stream. No server changes or
  /// notification-specific metadata are required; `alert: true` is sufficient.
  void handleEvent(Event event) {
    if (_closed || !_enabled || event.extensionKind != serverpodLogEvent) {
      return;
    }
    final data = event.extensionData?.data;
    if (data == null || data['type'] != 'log') return;
    final metadata = data['metadata'];
    if (metadata is! Map || metadata['alert'] != true) {
      return;
    }
    final message = data['message'];
    if (message is! String ||
        message.trim().isEmpty ||
        RegExp(r'[\x00-\x08\x0b-\x1f\x7f]').hasMatch(message)) {
      return;
    }
    // Keep the alert wording and the same copy-markup rendering as the TUI.
    // A burst retains only its newest alert while a system helper is running.
    var displayText = AlertMessage.parse(message).displayText;
    if (displayText.length > _maxBodyLength) {
      var end = _maxBodyLength - 1;
      // Keep a UTF-16 surrogate pair intact at the cut before the ellipsis.
      final last = displayText.codeUnitAt(end - 1);
      if (last >= 0xd800 && last <= 0xdbff) end--;
      displayText = '${displayText.substring(0, end)}…';
    }
    _pending = displayText;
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
}
