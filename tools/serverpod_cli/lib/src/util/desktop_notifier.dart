import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'desktop_notification_command.dart';

export 'desktop_notification_command.dart' show DesktopNotificationCommand;

/// Best-effort desktop delivery without installing or registering an app.
///
/// Each process is bounded and is killed on timeout or runner disposal. Output
/// is drained without logging it: helper errors can include the supplied code.
class DesktopNotifier {
  DesktopNotifier({this.timeout = const Duration(seconds: 8)});

  final Duration timeout;
  final Set<Process> _processes = {};
  bool _closed = false;

  Future<bool> show({required String title, required String body}) async {
    final command = DesktopNotificationCommand.resolve(
      title: title,
      body: body,
      wslPowerShell: _wslPowerShell(),
    );
    if (command == null) return false;
    return execute(command);
  }

  /// Executes a resolved command without a shell. Used by all platform paths.
  Future<bool> execute(DesktopNotificationCommand command) async {
    if (_closed) return false;
    Process? process;
    try {
      process = await Process.start(command.executable, command.arguments);
      if (_closed) {
        _terminate(process);
        return false;
      }
      _processes.add(process);
      final output = Future.wait([
        process.stdout.drain<void>(),
        process.stderr.drain<void>(),
      ]);
      final current = process;
      final completion = () async {
        if (command.input case final input?) current.stdin.write(input);
        await current.stdin.close();
        final code = await current.exitCode;
        await output;
        return code == 0;
      }();
      return await completion.timeout(
        timeout,
        onTimeout: () {
          _terminate(current);
          return false;
        },
      );
    } on Exception {
      if (process != null) _terminate(process);
      return false;
    } finally {
      _processes.remove(process);
    }
  }

  void close() {
    _closed = true;
    for (final process in _processes) {
      _terminate(process);
    }
  }

  static void _terminate(Process process) {
    process.kill(
      Platform.isWindows ? ProcessSignal.sigterm : ProcessSignal.sigkill,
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
