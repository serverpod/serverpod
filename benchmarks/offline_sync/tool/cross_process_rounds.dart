/// Times two continuous devices only after proving distinct server processes.
///
/// ```sh
/// dart run benchmarks/offline_sync/tool/cross_process_rounds.dart \
///     --target URL --peer-target URL --client CLIENT --output DIRECTORY \
///     --label LABEL --deliver on|off --server-sha SHA256 --quota CORES
/// ```
///
/// `BENCHMARK_SECRET` must be supplied by the caller. Servers must enable the
/// benchmark commit-hint control. The two targets may be distinct local ports
/// or the same load-balancer address. A rejected placement exits 2 without
/// timing any rounds.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:args/args.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:serverpod_offline_sync_benchmark/scale/common.dart';
import 'package:serverpod_offline_sync_test_client/serverpod_offline_sync_test_client.dart';

typedef _Json = Map<String, dynamic>;

Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption('target', mandatory: true)
    ..addOption('peer-target', mandatory: true)
    ..addOption('client', mandatory: true)
    ..addOption('output', mandatory: true)
    ..addOption('label', mandatory: true)
    ..addOption('deliver', allowed: ['on', 'off'], mandatory: true)
    ..addOption('rounds', defaultsTo: '20')
    ..addOption('period-ms', defaultsTo: '1700')
    ..addOption('server-sha', mandatory: true)
    ..addOption('quota', mandatory: true);
  final ArgResults options;
  try {
    options = parser.parse(arguments);
    // The parser checks mandatory options only when they are read.
    final missing = [
      for (final MapEntry(:key, :value) in parser.options.entries)
        if (value.mandatory && !options.wasParsed(key)) '--$key',
    ];
    if (missing.isNotEmpty) {
      throw ArgParserException('Missing ${missing.join(', ')}.');
    }
  } on ArgParserException catch (error) {
    stderr
      ..writeln(error.message)
      ..writeln(parser.usage);
    exitCode = 64;
    return;
  }
  final secret = requireSecret();
  final label = options.option('label')!;
  final deliver = options.option('deliver') == 'on';
  final rounds = int.parse(options.option('rounds')!);
  final periodMs = int.parse(options.option('period-ms')!);
  final serverSha = options.option('server-sha')!;
  final quota = double.parse(options.option('quota')!);
  final clientPath = options.option('client')!;
  final targets = [options.option('target')!, options.option('peer-target')!];
  final output = p.join(options.option('output')!, label);
  if (Directory(output).existsSync()) {
    throw StateError('$output already exists; use a fresh label.');
  }
  await Directory(output).create(recursive: true);
  final random = Random.secure();
  final suffix = [
    for (var i = 0; i < 6; i++) random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
  final runId = 'cross-$label-$suffix';
  final userId = benchmarkId('$runId/user/0').toString();
  const json = JsonEncoder.withIndent('  ');
  final receipt = <String, Object?>{
    'runId': runId,
    'label': label,
    'deliver': deliver,
    'rounds': rounds,
    'periodMs': periodMs,
    'clientSha256': sha256.convert(await File(clientPath).readAsBytes()).toString(),
    'expectedServerSha256': serverSha,
    'expectedQuotaCores': quota,
    'clock': 'CLOCK_MONOTONIC_RAW',
    'comparison': 'delivered versus deliberately dropped hints',
  };
  void save() => File(
    p.join(output, 'receipt.json'),
  ).writeAsStringSync('${json.convert(receipt)}\n');

  // A fresh client per request opens a fresh connection, so a load balancer
  // that balances connections still reaches both processes.
  Future<_Json> call(String target, _Json body) async {
    final admin = Client(target)..authKeyProvider = BenchmarkAuth(secret);
    try {
      return await control(admin, body).timeout(const Duration(seconds: 45));
    } finally {
      admin.close();
    }
  }

  Future<Map<String, _Json>> allInstances(
    _Json body, {
    String Function(_Json)? identity,
    Set<String>? expected,
  }) async {
    final found = <String, _Json>{};
    for (var attempt = 0; attempt < 60; attempt++) {
      final result = await call(targets[attempt % 2], body);
      final instance = (identity ?? (r) => r['instanceId'] as String)(result);
      _require(
        expected == null || expected.contains(instance),
        'A server process changed during the comparison.',
      );
      found[instance] = result;
      if (found.length == 2) return found;
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    throw StateError('Could not reach two distinct server instances.');
  }

  Future<Map<String, _Json>> metrics() async {
    final found = await allInstances({
      'action': 'metrics',
      'exact': true,
    }, identity: (r) => r['server']['diagnosticInstanceId'] as String);
    for (final row in found.values) {
      _require(
        row['server']['executable']['executableSha256'] == serverSha,
        'A server runs an unexpected executable.',
      );
      _require(
        row['cpuCgroup']['quotaCores'] == quota,
        'A server has an unexpected CPU quota.',
      );
      _require(row['streams']['open'] == 0, 'A server has open streams.');
      _require(
        !(row['storage']['connections'] as List).any(
          (c) =>
              ((c['state'] as String?) ?? '').startsWith('idle in transaction') &&
              ((c['count'] as num?) ?? 0) != 0,
        ),
        'A server has an idle transaction.',
      );
      _require(
        row['commitHints']['connected'] == true,
        'A server commit-hint transport is disconnected.',
      );
    }
    return found;
  }

  Process? process;
  var running = false;
  try {
    final before = await metrics();
    receipt['before'] = before;
    final instances = before.keys.toSet();
    final configured = await allInstances({
      'action': 'hintDelivery',
      'deliver': deliver,
    }, expected: instances);
    _require(
      configured.values.every((r) => r['transport']['deliver'] == deliver),
      'Hint delivery was not configured on both processes.',
    );
    // Sampling controls are per instance, so verify their effect through the
    // instance-tagged status after each call. Use one atomic control response.
    final sampled = <String>{};
    for (var attempt = 0; attempt < 60; attempt++) {
      final result = await call(targets[attempt % 2], {
        'action': 'configureSampling',
        'runId': runId,
        'userIds': [userId],
      });
      sampled.add(result['instanceId'] as String);
      if (_sameSet(sampled, instances)) break;
    }
    _require(
      _sameSet(sampled, instances),
      'Sampling was not configured on both processes.',
    );
    final pages = await allInstances({
      'action': 'diagnostics',
      'tail': true,
    }, expected: instances);
    final cursors = {
      for (final MapEntry(:key, :value) in pages.entries)
        key: value['latestSequence'] as int,
    };
    final config = {
      'targets': targets,
      'runId': runId,
      'dataDir': p.join(output, 'data'),
      'rounds': rounds,
      'periodMs': periodMs,
    };
    await File(
      p.join(output, 'client.json'),
    ).writeAsString('${json.convert(config)}\n');
    save();

    final events = <_Json>[];
    final messages = StreamController<_Json>();
    final log = File(p.join(output, 'client.log')).openWrite();
    final eventLog = File(p.join(output, 'events.jsonl')).openWrite();
    final client = process = await Process.start(clientPath, [
      p.join(output, 'client.json'),
    ]);
    running = true;
    final exited = client.exitCode.whenComplete(() => running = false);
    void read(String line) {
      log.writeln(line);
      if (!line.startsWith('@benchmark ')) return;
      final event = jsonDecode(line.substring('@benchmark '.length)) as _Json;
      events.add(event);
      eventLog.writeln(jsonEncode(event));
      messages.add(event);
    }

    // Errors surface where these are awaited, not as uncaught zone errors.
    client.stdin.done.ignore();
    final reading =
        Future.wait([
            for (final stream in [client.stdout, client.stderr])
              stream
                  .transform(utf8.decoder)
                  .transform(const LineSplitter())
                  .forEach(read),
          ]).whenComplete(() {
            messages.add({'type': 'processEnded'});
            unawaited(messages.close());
          })
          ..ignore();

    final waiting = StreamIterator(messages.stream);
    final clock = Stopwatch()..start();
    while (true) {
      final remaining = const Duration(seconds: 180) - clock.elapsed;
      const minimum = Duration(milliseconds: 100);
      if (!await waiting.moveNext().timeout(
        remaining < minimum ? minimum : remaining,
      )) {
        throw StateError('Client output ended before the placement barrier.');
      }
      final type = waiting.current['type'];
      if (type == 'placementReady') break;
      if (type == 'fatal' || type == 'processEnded') {
        throw StateError(
          'Client failed before the placement barrier; inspect client.log.',
        );
      }
    }
    final placement = await allInstances({'action': 'hintStatus'}, expected: instances);
    receipt['placement'] = placement;
    final assigned = {
      for (final MapEntry(key: instance, value: row) in placement.entries)
        for (final trace in row['active'] as List)
          if (trace['runId'] == runId) trace['deviceId'] as String: instance,
    };
    final valid = assigned.length == 2 && _sameSet(assigned.values.toSet(), instances);
    receipt['deviceInstances'] = assigned;
    receipt['placementEligible'] = valid;
    client.stdin.writeln(valid ? 'exercise' : 'abort');
    await client.stdin.flush();
    final code = await exited.timeout(const Duration(seconds: 180));
    await reading.timeout(const Duration(seconds: 10), onTimeout: () => const []);
    await log.close();
    await eventLog.close();
    _require(code == 0, 'Cross-process client failed; inspect client.log.');
    if (valid) {
      final timed = [
        for (final e in events)
          if (e['type'] == 'round' && e['phase'] == 'exercise') e,
      ];
      _require(
        timed.length == rounds,
        'Expected $rounds timed rounds, got ${timed.length}.',
      );
      _require(
        timed.every((r) => r['ok'] == true && r['retries'] == 0),
        'A timed round failed or retried.',
      );
      _require(
        events.any((e) => e['type'] == 'verified'),
        'The client did not verify convergence.',
      );
      final values = [for (final r in timed) (r['writeToAllPeersMicros'] as num) / 1000]
        ..sort();
      final users = [
        for (final e in events)
          if (e['type'] == 'userCompleted') e,
      ];
      _require(users.length == 1, 'Expected one completed user, got ${users.length}.');
      final middle = values.length ~/ 2;
      final results = <String, Object?>{
        'count': values.length,
        'minMs': values.first,
        'meanMs': values.reduce((a, b) => a + b) / values.length,
        'medianMs': values.length.isOdd
            ? values[middle]
            : (values[middle - 1] + values[middle]) / 2,
        'p95Ms': values[(values.length * .95).ceil() - 1],
        'maxMs': values.last,
        'exactConvergence': true,
        'offeredRateMet': users.every(
          (e) => (e['elapsedMicros'] as num) <= (e['budgetMicros'] as num),
        ),
        'maxScheduleLagMs':
            timed.map((r) => r['scheduleLagMicros'] as num).reduce(max) / 1000,
      };
      receipt['results'] = results;
      _require(results['offeredRateMet'] == true, 'The offered schedule was not met.');
    } else {
      receipt['outcome'] = 'ineligible placement; no timed rounds';
    }

    // Drain all per-instance diagnostic pages after the timed interval. No
    // observer HTTP traffic competes with the measured continuous rounds.
    final done = <String>{};
    final gaps = <_Json>[];
    final serverLog = File(p.join(output, 'server.jsonl')).openWrite();
    try {
      for (var attempt = 0; !_sameSet(done, instances); attempt++) {
        _require(attempt < 300, 'Diagnostic drain did not finish.');
        final page = await call(targets[attempt % 2], {
          'action': 'diagnostics',
          'cursors': cursors,
        });
        final instance = page['instanceId'] as String;
        _require(
          instances.contains(instance),
          'A server process changed during the comparison.',
        );
        if ((page['oldestSequence'] as int) > cursors[instance]! + 1) {
          gaps.add({
            'instance': instance,
            'after': cursors[instance],
            'oldest': page['oldestSequence'],
          });
        }
        final records = page['records'] as List;
        for (final record in records) {
          serverLog.writeln(jsonEncode(record));
        }
        cursors[instance] = page['nextSequence'] as int;
        if (records.isEmpty) done.add(instance);
      }
    } finally {
      await serverLog.close();
    }
    receipt['diagnosticGaps'] = gaps;
    final after = await metrics();
    receipt['after'] = after;
    _require(
      _sameSet(after.keys.toSet(), instances),
      'A server process changed during the comparison.',
    );
    final counters = {
      for (final instance in instances)
        instance: {
          for (final key in ['received', 'suppressed', 'droppedRevisions'])
            key:
                (after[instance]!['commitHints'][key] as num) -
                (before[instance]!['commitHints'][key] as num),
        },
    };
    receipt['transportCounters'] = counters;
    if (valid) {
      _require(
        counters.values.every((row) => row['received']! > 0),
        'A server process received no hints.',
      );
      _require(
        counters.values.every((row) => (row['suppressed']! > 0) == !deliver),
        'Suppressed hints do not match --deliver.',
      );
    }
    save();
    print(
      jsonEncode({
        'label': label,
        'placementEligible': valid,
        'transportCounters': counters,
        'results': receipt['results'],
        'diagnosticGaps': gaps,
      }),
    );
    exitCode = valid ? 0 : 2;
  } on Object catch (error) {
    receipt['error'] = '$error';
    save();
    rethrow;
  } finally {
    if (process != null && running) {
      process.kill();
      try {
        await process.exitCode.timeout(const Duration(seconds: 15));
      } on TimeoutException {
        process.kill(ProcessSignal.sigkill);
        await process.exitCode.timeout(const Duration(seconds: 5));
      }
    }
  }
}

bool _sameSet(Set<String> a, Set<String> b) => a.length == b.length && a.containsAll(b);

void _require(bool condition, String message) {
  if (!condition) throw StateError(message);
}
