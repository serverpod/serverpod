import 'dart:convert';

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
