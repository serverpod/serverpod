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
        const HtmlEscape(HtmlEscapeMode.element).convert(body),
      ]);

  /// Creates a command only on Linux with an X11 or Wayland display.
  static LinuxDesktopNotificationCommand? tryResolve({
    required String title,
    required String body,
    required String operatingSystem,
    required Map<String, String> environment,
  }) {
    if (operatingSystem != 'linux' ||
        (environment['DISPLAY']?.isNotEmpty != true &&
            environment['WAYLAND_DISPLAY']?.isNotEmpty != true)) {
      return null;
    }
    return LinuxDesktopNotificationCommand(title: title, body: body);
  }
}
