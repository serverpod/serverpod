/// Starts a [Supervisor] with its signal hooks enabled, for a test that
/// interrupts this process while the postmaster is being spawned.
///
/// Spawned as `dart interrupted_supervisor.dart <installDir> <dataRoot>`.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:serverpod_embedded_postgres/src/supervisor/supervisor.dart';
import 'package:serverpod_embedded_postgres/src/transport.dart';

Future<void> main(List<String> args) async {
  final [installDir, dataRoot] = args;

  await Supervisor.start(
    installDir: Directory(installDir),
    dataDir: Directory(p.join(dataRoot, 'pgdata')),
    runDir: Directory(p.join(dataRoot, 'run')),
    transport: const UnixTransport(),
    startTimeout: const Duration(seconds: 30),
    pidFile: File(p.join(dataRoot, 'postgres.pid')),
    logFile: File(p.join(dataRoot, 'postgres.log')),
    detach: false,
  );
}
