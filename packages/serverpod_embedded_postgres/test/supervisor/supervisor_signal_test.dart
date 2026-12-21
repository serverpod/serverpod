@TestOn('!windows')
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:serverpod_shared/process_io.dart';
import 'package:test/test.dart';

/// Path to the script that starts the supervisor (sibling of this test file).
final _interruptedSupervisorScript = p.join(
  Directory.current.path,
  'test',
  'supervisor',
  'interrupted_supervisor.dart',
);

/// A stand-in for `postgres -D <dataDir>` that records its PID and interrupts
/// the process that spawned it before doing anything else.
const _interruptingPostmaster = r'''
#!/bin/sh
trap 'exit 0' INT TERM
echo $$ > "$2/fake_postmaster.pid"
kill -INT $PPID
while :; do sleep 0.1; done
''';

void main() {
  group('Given a postmaster that is being spawned by a supervisor', () {
    late Directory root;
    late File postmasterPidFile;

    setUp(() async {
      root = Directory.systemTemp.createTempSync('supervisor_signal_');
      final dataDir = Directory(p.join(root.path, 'pgdata'))..createSync();
      postmasterPidFile = File(p.join(dataDir.path, 'fake_postmaster.pid'));

      final postgres = File(p.join(root.path, 'bin', 'postgres'))
        ..createSync(recursive: true)
        ..writeAsStringSync(_interruptingPostmaster);
      final chmod = await Process.run('chmod', ['+x', postgres.path]);
      expect(chmod.exitCode, 0, reason: '${chmod.stderr}');
    });

    tearDown(() {
      final pid = _readPid(postmasterPidFile);
      if (pid != null && isProcessAlive(pid)) {
        Process.killPid(pid, ProcessSignal.sigkill);
      }
      root.deleteSync(recursive: true);
    });

    test(
      'when the supervising process is interrupted '
      'then the postmaster is stopped before that process exits.',
      () async {
        final result = await Process.run(Platform.resolvedExecutable, [
          _interruptedSupervisorScript,
          root.path,
          root.path,
        ]);

        final pid = _readPid(postmasterPidFile);
        expect(pid, isNotNull, reason: '${result.stdout}\n${result.stderr}');
        expect(isProcessAlive(pid!), isFalse);
      },
      timeout: const Timeout(Duration(seconds: 90)),
    );
  });
}

int? _readPid(File file) =>
    file.existsSync() ? int.tryParse(file.readAsStringSync().trim()) : null;
