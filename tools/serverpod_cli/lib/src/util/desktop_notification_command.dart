import 'dart:io';

import 'package:path/path.dart' as p;

import 'desktop_notification_commands/linux.dart';
import 'desktop_notification_commands/macos.dart';
import 'desktop_notification_commands/windows.dart';

/// A text notification command, with content kept separate from script syntax.
/// Platform implementations prepare the command; the notifier runs it.
class DesktopNotificationCommand {
  const DesktopNotificationCommand(
    this.executable,
    this.arguments, {
    this.input,
  });

  final String executable;
  final List<String> arguments;
  final String? input;

  /// Resolves existing OS tools. Returns null on unsupported/headless hosts.
  static DesktopNotificationCommand? resolve({
    required String title,
    required String body,
    String? operatingSystem,
    Map<String, String>? environment,
    String? wslPowerShell,
  }) {
    final os = operatingSystem ?? Platform.operatingSystem;
    final env = environment ?? Platform.environment;
    if (os == 'macos') {
      return MacOsDesktopNotificationCommand(title: title, body: body);
    }
    if (os == 'windows' || (os == 'linux' && wslPowerShell != null)) {
      final root = env['SystemRoot'] ?? env['WINDIR'];
      if (os == 'windows' && (root == null || root.isEmpty)) return null;
      return WindowsDesktopNotificationCommand(
        executable:
            wslPowerShell ??
            p.windows.join(
              root!,
              'System32',
              'WindowsPowerShell',
              'v1.0',
              'powershell.exe',
            ),
        title: title,
        body: body,
      );
    }
    if (os == 'linux' &&
        (env['DISPLAY']?.isNotEmpty == true ||
            env['WAYLAND_DISPLAY']?.isNotEmpty == true)) {
      return LinuxDesktopNotificationCommand(title: title, body: body);
    }
    return null;
  }
}
