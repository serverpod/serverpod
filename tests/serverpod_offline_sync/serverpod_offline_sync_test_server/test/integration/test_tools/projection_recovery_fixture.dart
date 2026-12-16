import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart';
import 'package:serverpod_offline_sync_test_server/src/generated/protocol.dart'
    as server;
import 'package:test/test.dart';

/// Compiles the worker once so each process can start directly at its test step.
Future<String> buildProjectionRecoveryWorker() async {
  final directory = await Directory.systemTemp.createTemp('projection_worker_');
  addTearDown(() => directory.delete(recursive: true));
  final build = await Process.run(Platform.resolvedExecutable, [
    'build',
    'cli',
    '--target=test/integration/test_tools/projection_recovery_worker.dart',
    '--output=${directory.path}',
  ]);
  if (build.exitCode != 0) {
    fail('Worker build failed: ${build.stdout} ${build.stderr}');
  }
  return '${directory.path}/bundle/bin/projection_recovery_worker';
}

class ProjectionRecoveryFixture {
  ProjectionRecoveryFixture._(
    this._raw,
    this._executable,
    this._path,
    this._databaseName,
  );

  final DatabaseSession _raw;
  final String _executable;
  final String _path;
  final String _databaseName;
  final _firstUser = const Uuid().v7obj();
  final _secondUser = const Uuid().v7obj();
  late final _session = OfflineSyncDatabaseSession.wraps(
    _raw,
    syncTables: server.syncTables,
  );

  static Future<ProjectionRecoveryFixture> open(
    DatabaseSession raw, {
    required String workerExecutable,
    required String databasePath,
  }) async {
    final databaseName = raw.db.dialect == DatabaseDialect.postgres
        ? (await raw.db.unsafeQuery('SELECT current_database()')).first.first as String
        : '';
    return ProjectionRecoveryFixture._(
      raw,
      workerExecutable,
      databasePath,
      databaseName,
    );
  }

  Future<Map<String, Object?>> rebuildConflictingNamesInTwoSpaces() async {
    await _insertConflictingNames(_firstUser);
    await _insertConflictingNames(_secondUser);
    await _raw.db.unsafeExecute(
      'UPDATE offline_sync_spaces SET "projectionSchemaHash" = NULL',
    );
    await OfflineSyncDatabaseSession.wraps(
      _raw,
      syncTables: server.syncTables,
    ).db.initialize();
    final reference = await snapshot();
    expect(reference['attempts'], hasLength(2));
    expect(reference['domain'], hasLength(4));
    return reference;
  }

  Future<void> _insertConflictingNames(UuidValue space) async {
    final local = await _session.db.transactionForUser(
      space,
      (tx) => server.Unique.db.insertRow(
        _session,
        server.Unique(name: 'shared'),
        transaction: tx,
      ),
    );
    final inserted = (await CrdtDataRow.db.findFirstRow(
      _raw,
      where: (t) => t.uuidRowId.equals(local.id),
    ))!;
    final other = server.Unique(id: const Uuid().v7obj(), name: 'shared');
    await _session.db.mergeChanges([
      CrdtMergeInsert(
        uuidSpaceId: space,
        tableName: server.Unique.t.tableName,
        uuidRowId: other.id!,
        uuidNodeId: const Uuid().v7obj(),
        hlcDatetime: inserted.hlcDatetime.add(const Duration(seconds: 1)),
        hlcCounter: 0,
        data: other,
      ),
    ], userId: space);
  }

  Future<void> leaveStaleProjectionsAndMissingColumn() async {
    await _raw.db.unsafeExecute(
      "UPDATE \"unique\" SET name = 'stale' WHERE name <> 'shared'",
    );
    await _raw.db.unsafeExecute(
      'UPDATE crdt_data_rows SET visibility = ${CrdtDataRowVisibility.foreignKeyCascade.index}',
    );
    await _removeCityNameColumn();
  }

  Future<CrdtSchemaColumn?> _cityNameColumn() => CrdtSchemaColumn.db.findFirstRow(
    _raw,
    where: (t) => t.tbl.name.equals('city') & t.name.equals('name'),
  );

  Future<void> _removeCityNameColumn() async {
    await CrdtSchemaColumn.db.deleteRow(_raw, (await _cityNameColumn())!);
  }

  Future<void> interruptReadAfterRegistryCommit() async {
    await _killAt('after-registry-commit', operation: 'read');

    expect(await _cityNameColumn(), isNotNull);
    expect(await _staleSpaceCount(), 2);
  }

  Future<void> interruptWriteBeforeSpaceCommit() async {
    await _killAt('before-space-commit', operation: 'write');

    expect(await _staleSpaceCount(), 2);
    expect(await _staleRowCount(), 2);
  }

  Future<void> interruptCaptureAfterSpaceCommit() async {
    await _killAt('after-space-commit', operation: 'capture');

    expect(await _staleSpaceCount(), 1);
    expect(await _staleRowCount(), 1);
  }

  Future<void> recoverWithCompetingReader() async {
    final waiter = await _openWorker('start-on-command', 'read');
    await waiter.expectLine('connected');
    final recovering = await _openWorker('before-space-commit', 'read');
    await recovering.expectLine('before-space-commit');

    waiter.resume();
    await waiter.expectLine('opening');
    expect(await _staleSpaceCount(), 1);
    await recovering.kill();

    await waiter.expectVisibleRowsAndExit();
    expect(await _staleSpaceCount(), 0);
  }

  Future<void> verifyCompetingRegistryWriters() async {
    await _removeCityNameColumn();
    final first = await _openWorker('before-registry-commit', 'read');
    await first.expectLine('before-registry-commit');
    final second = await _openWorker('none', 'read');
    await second.expectLine('opening');
    await _waitForBlockedRegistryWriter();

    first.resume();
    await first.expectVisibleRowsAndExit();
    await second.expectVisibleRowsAndExit();
  }

  Future<void> _killAt(String checkpoint, {required String operation}) async {
    final worker = await _openWorker(checkpoint, operation);
    await worker.expectLine(checkpoint);
    await worker.kill();
  }

  Future<_Worker> _openWorker(String checkpoint, String operation) =>
      _Worker.start(_executable, [
        _raw.db.dialect.name,
        _path,
        _databaseName,
        checkpoint,
        operation,
        _firstUser.toString(),
      ]);

  Future<int> _staleSpaceCount() => OfflineSyncSpace.db.count(
    _raw,
    where: (t) => t.projectionSchemaHash.equals(null),
  );

  Future<int> _staleRowCount() => server.Unique.db.count(
    _raw,
    where: (t) => t.name.equals('stale'),
  );

  Future<void> _waitForBlockedRegistryWriter() async {
    final elapsed = Stopwatch()..start();
    while (elapsed.elapsed < const Duration(seconds: 10)) {
      final blocked = await _raw.db.unsafeQuery('''
SELECT 1 FROM pg_stat_activity
WHERE datname = current_database() AND cardinality(pg_blocking_pids(pid)) > 0
''');
      if (blocked.isNotEmpty) return;
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    fail('The second database process never waited on the first registry transaction.');
  }

  Future<Map<String, Object?>> snapshot() async {
    final domain = await server.Unique.db.find(_raw, orderBy: (t) => t.id);
    final rows = await CrdtDataRow.db.find(_raw, orderBy: (t) => t.id);
    final fields = await CrdtDataField.db.find(_raw, orderBy: (t) => t.id);
    final attempts = await CrdtDataAttemptedValue.db.find(_raw, orderBy: (t) => t.id);
    final spaces = await OfflineSyncSpace.db.find(_raw, orderBy: (t) => t.id);
    return {
      'domain': [for (final row in domain) row.toJson()],
      'facts and visibility': [for (final row in rows) row.toJson()],
      'fields': [for (final field in fields) field.toJson()],
      'attempts': [for (final attempt in attempts) attempt.toJson()],
      'spaces': [for (final space in spaces) space.toJson()],
    };
  }
}

class _Worker {
  _Worker(this.process)
    : lines = StreamIterator(
        process.stdout.transform(utf8.decoder).transform(const LineSplitter()),
      ),
      errors = process.stderr.transform(utf8.decoder).join();

  final Process process;
  final StreamIterator<String> lines;
  final Future<String> errors;

  static Future<_Worker> start(String executable, List<String> args) async {
    final worker = _Worker(await Process.start(executable, args));
    addTearDown(() async {
      worker.process.kill(ProcessSignal.sigkill);
      await worker.process.exitCode;
      await worker.lines.cancel();
    });
    return worker;
  }

  Future<void> expectLine(String value) async {
    while (await lines.moveNext().timeout(const Duration(seconds: 45))) {
      if (lines.current == value) return;
    }
    fail(
      'Worker exited with ${await process.exitCode} before "$value": ${await errors}',
    );
  }

  Future<void> expectVisibleRowsAndExit() async {
    await expectLine('visible 4');
    await expectLine('ready');
    expect(await process.exitCode, 0);
  }

  void resume() => process.stdin.writeln('continue');

  Future<void> kill() async {
    expect(process.kill(ProcessSignal.sigkill), isTrue);
    expect(await process.exitCode, isNonZero);
  }
}
