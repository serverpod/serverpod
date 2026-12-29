import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../desktop_notification_command.dart';

/// Uses the installed PowerShell sender on native Windows and through WSL.
class WindowsDesktopNotificationCommand extends DesktopNotificationCommand {
  WindowsDesktopNotificationCommand({
    required String executable,
    required String title,
    required String body,
  }) : super(
         executable,
         [
           '-NoLogo',
           '-NoProfile',
           '-NonInteractive',
           '-EncodedCommand',
           base64Encode(
             _powerShell.codeUnits
                 .expand((unit) => [unit & 255, unit >> 8])
                 .toList(),
           ),
         ],
         input: jsonEncode({
           'title': title,
           'body': body,
           'group':
               'Serverpod-${title.hashCode.toUnsigned(32).toRadixString(16)}',
         }),
       );

  /// Finds PowerShell on native Windows or a Windows drive mounted by WSL.
  static WindowsDesktopNotificationCommand? tryResolve({
    required String title,
    required String body,
    required String operatingSystem,
    required Map<String, String> environment,
    String? Function()? findWslPowerShell,
  }) {
    final String? executable;
    if (operatingSystem == 'windows') {
      final root = environment['SystemRoot'] ?? environment['WINDIR'];
      if (root == null || root.isEmpty) return null;
      executable = p.windows.join(
        root,
        'System32',
        'WindowsPowerShell',
        'v1.0',
        'powershell.exe',
      );
    } else if (operatingSystem == 'linux') {
      executable = (findWslPowerShell ?? _wslPowerShell)();
    } else {
      return null;
    }
    if (executable == null) return null;
    return WindowsDesktopNotificationCommand(
      executable: executable,
      title: title,
      body: body,
    );
  }

  static String? _wslPowerShell() {
    if (!Platform.isLinux) return null;
    try {
      final release = File('/proc/sys/kernel/osrelease').readAsStringSync();
      if (!release.toLowerCase().contains('microsoft')) return null;
      // WSL may exclude Windows executables from PATH, or mount Windows on a
      // drive other than C. Do not use WSL_DISTRO_NAME as the only detector.
      for (final drive in Directory('/mnt').listSync().whereType<Directory>()) {
        if (!RegExp(r'^[a-zA-Z]$').hasMatch(p.basename(drive.path))) continue;
        final executable = p.join(
          drive.path,
          'Windows',
          'System32',
          'WindowsPowerShell',
          'v1.0',
          'powershell.exe',
        );
        if (File(executable).existsSync()) return executable;
      }
    } on FileSystemException {
      // No accessible Windows tool: normal log delivery remains available.
    }
    return null;
  }
}

// An existing Windows PowerShell sender avoids app installation/registration.
// This intentionally has no activation action or clipboard side effect.
const _powerShell = r'''
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Console]::InputEncoding = [Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$data = [Console]::In.ReadToEnd() | ConvertFrom-Json
$null = [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
$null = [Windows.UI.Notifications.ToastNotification, Windows.UI.Notifications, ContentType = WindowsRuntime]
$null = [Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime]
$appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
$notifier = [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId)
if ($notifier.Setting.ToString() -ne 'Enabled') { exit 1 }
$xml = New-Object Windows.Data.Xml.Dom.XmlDocument
$xml.LoadXml('<toast duration="long"><visual><binding template="ToastGeneric"><text></text><text></text></binding></visual><audio silent="true"/></toast>')
$nodes = $xml.GetElementsByTagName('text')
$null = $nodes.Item(0).AppendChild($xml.CreateTextNode($data.title))
$null = $nodes.Item(1).AppendChild($xml.CreateTextNode($data.body))
$toast = [Windows.UI.Notifications.ToastNotification]::new($xml)
$toast.Tag = 'auth'
$toast.Group = $data.group
$toast.ExpirationTime = [DateTimeOffset]::Now.AddMinutes(1)
$notifier.Show($toast)
''';
