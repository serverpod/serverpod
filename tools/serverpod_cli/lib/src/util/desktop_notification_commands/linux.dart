import 'dart:convert';

import '../desktop_notification_command.dart';

/// Uses notify-send with literal option prefixes and escaped body markup.
class LinuxDesktopNotificationCommand extends DesktopNotificationCommand {
  LinuxDesktopNotificationCommand({required String title, required String body})
    : super('notify-send', [
        '--app-name=Serverpod',
        '--expire-time=15000',
        '--',
        title,
        const HtmlEscape().convert(body),
      ]);
}
