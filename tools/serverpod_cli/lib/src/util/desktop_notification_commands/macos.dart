import '../desktop_notification_command.dart';

/// Uses AppleScript with notification text supplied as arguments.
class MacOsDesktopNotificationCommand extends DesktopNotificationCommand {
  MacOsDesktopNotificationCommand({required String title, required String body})
    : super('/usr/bin/osascript', [
        '-l',
        'AppleScript',
        '-',
        title,
        body,
      ], input: _appleScript);
}

const _appleScript = '''
on run argv
  display notification (item 2 of argv) with title (item 1 of argv)
end run
''';
