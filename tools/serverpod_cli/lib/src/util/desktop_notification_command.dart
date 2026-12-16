import 'dart:io';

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
    String? Function()? findWslPowerShell,
  }) {
    final os = operatingSystem ?? Platform.operatingSystem;
    final env = environment ?? Platform.environment;
    // Windows precedes Linux so WSL uses the Windows desktop when available.
    for (final tryResolve in [
      () => MacOsDesktopNotificationCommand.tryResolve(
        title: title,
        body: body,
        operatingSystem: os,
      ),
      () => WindowsDesktopNotificationCommand.tryResolve(
        title: title,
        body: body,
        operatingSystem: os,
        environment: env,
        findWslPowerShell: findWslPowerShell,
      ),
      () => LinuxDesktopNotificationCommand.tryResolve(
        title: title,
        body: body,
        operatingSystem: os,
        environment: env,
      ),
    ]) {
      final command = tryResolve();
      if (command != null) return command;
    }
    return null;
  }
}
