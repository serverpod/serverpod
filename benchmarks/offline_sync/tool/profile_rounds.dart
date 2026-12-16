/// Pairs sampled server frames with benchmark rounds on one monotonic timeline.
///
/// Usage: dart run benchmarks/offline_sync/tool/profile_rounds.dart EVIDENCE_DIRECTORY LABEL
///
/// The runner receipt points to the immutable client and server event files.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

typedef _Json = Map<String, dynamic>;

void main(List<String> arguments) {
  if (arguments.length != 2) {
    throw ArgumentError('Usage: profile_rounds.dart EVIDENCE_DIRECTORY LABEL');
  }
  final [directory, label] = arguments;
  final receipt = _read(p.join(directory, '$label.json'));
  final collector = receipt['collector'] as _Json;
  _require(
    collector['stopped'] == true && (collector['gaps'] as List).isEmpty,
    'Incomplete collector: ${jsonEncode(collector)}',
  );
  final collected = _records(receipt['serverEvents'] as String);
  var sequence = collected.first['sequence'] as int;
  for (final record in collected) {
    _require(record['sequence'] == sequence++, 'Incomplete collector sequence');
  }
  _require(
    sequence == (collector['cursor'] as int) + 1,
    'Incomplete collector sequence',
  );

  final server = [
    for (final e in collected)
      if (e['runId'] == receipt['runId']) e,
  ];
  List<_Json> ofType(String type) => [
    for (final e in server)
      if (e['type'] == type) e,
  ];
  final client = _records(p.join(receipt['output'] as String, 'events.jsonl'));
  final rounds = {
    for (final e in client)
      if (e['type'] == 'round' && e['phase'] == 'exercise')
        (e['user'] as int, e['round'] as int): e,
  };
  final userIndices = receipt['sampleUserIndices'] as List;
  final userIds = receipt['sampleUserIds'] as List;
  final traces = {for (final e in ofType('syncTrace')) e['requestId']: e};
  _require(traces.length == 2 * userIds.length, 'Expected two traces per sampled user');
  _require(
    traces.values.every(
      (e) => (e['unfinishedSpans'] as List).isEmpty && e['droppedDetails'] == 0,
    ),
    'A sampled trace has unfinished spans or dropped details',
  );
  final frames = ofType('syncFrame');
  final merges = {
    for (final e in ofType('mergeTrace')) (e['requestId'], e['batchId']): e,
  };
  final transactions = ofType('syncTransaction');
  final captures = <Object?, List<(_Json, _Json)>>{};
  final starts = <(Object?, Object?), _Json>{};
  for (final record in ofType('syncTimeline')) {
    final event = record['event'] as _Json;
    final key = (record['requestId'], event['spanId']);
    if (event['kind'] == 'start') starts[key] = event;
    if (event['kind'] == 'end') {
      final start = starts.remove(key) ?? (throw StateError('Span $key never started'));
      if (event['name'] == 'sync.outboundCapture') {
        (captures[record['requestId']] ??= []).add((start, event));
      }
    }
  }
  _require(starts.isEmpty, 'Unfinished spans');

  final ordered = rounds.entries.toList()
    ..sort((a, b) {
      final byUser = a.key.$1.compareTo(b.key.$1);
      return byUser != 0 ? byUser : a.key.$2.compareTo(b.key.$2);
    });
  final rows = <_Json>[];
  for (
    var sample = 0;
    sample < userIndices.length && sample < userIds.length;
    sample++
  ) {
    final user = userIndices[sample];
    final userId = userIds[sample];
    for (final MapEntry(key: (index, round), value: measured) in ordered) {
      if (index != user) continue;
      final writer = measured['writer'];
      final matching = [
        for (final f in frames)
          if (f['userId'] == userId &&
              ((f['rounds'] as List?) ?? const []).any(
                (r) => r['round'] == round && r['writer'] == writer,
              ))
            f,
      ];
      Set<(Object?, Object?)> batches(String direction) => {
        for (final f in matching)
          if (f['direction'] == direction) (f['requestId'], f['batchId']),
      };
      final incoming = batches('received');
      final outgoing = batches('yielded');
      _require(
        incoming.length == 1 && outgoing.length == 1,
        'User $user round $round: received in $incoming, yielded in $outgoing',
      );
      final source = incoming.single;
      final peer = outgoing.single;
      _require(source.$1 != peer.$1, 'User $user round $round stayed on one request');
      final merge = merges[source] ?? (throw StateError('No merge trace for $source'));
      final ends = [
        for (final f in frames)
          if ((f['requestId'], f['batchId']) == peer &&
              f['direction'] == 'yielded' &&
              f['frame'] == 'end')
            f,
      ];
      _require(ends.length == 1, 'Expected one yielded end frame for $peer');
      final sent = ends.single['processMicros'] as num;
      final origin = merge['processOriginMicros'] as num;
      final begin = origin + (merge['startMicros'] as num);
      final end = origin + (merge['endMicros'] as num);
      // The latest capture that ended before the frame was sent; the first on ties.
      final capture = (captures[peer.$1] ?? const <(_Json, _Json)>[])
          .where((c) => (c.$2['processMicros'] as num) <= sent)
          .reduce(
            (a, b) =>
                (b.$2['processMicros'] as num) > (a.$2['processMicros'] as num) ? b : a,
          );
      final captureStart = capture.$1['processMicros'] as num;
      final captureEnd = capture.$2['processMicros'] as num;
      final captureTransactions = [
        for (final t in transactions)
          if (t['requestId'] == peer.$1 && t['parentId'] == capture.$1['spanId']) t,
      ];
      final mergeTransactions = merge['transactions'] as List;
      _require(
        captureTransactions.length == 1 && mergeTransactions.length == 1,
        'Expected one merge and one capture transaction for $source and $peer',
      );
      final tx = mergeTransactions.single as _Json;
      final captureTx = captureTransactions.single;
      final timings = (merge['timings'] as Map).cast<String, num>();
      final queue = _sum([
        for (final MapEntry(:key, :value) in timings.entries)
          if (key.startsWith('queue.')) value,
      ]);
      final preparation = timings['merge.prepareSources'] ?? 0;
      final total = measured['writeToAllPeersMicros'] as num;
      final parts = <String, num>{
        'mergeQueue': queue,
        'mergeSourcePreparation': preparation,
        'mergeConnectionAndBegin': tx['connectionWaitAndBeginMicros'] as num,
        'mergeSql': tx['sqlWallMicros'] as num,
        'mergeNonSql': tx['unattributedBodyMicros'] as num,
        'mergeCommitAndRelease': tx['commitOrRollbackAndReleaseMicros'] as num,
        'mergeOther':
            (merge['micros'] as num) - queue - preparation - (tx['micros'] as num),
        'afterMergeBeforeCapture': captureStart - end,
        'captureConnectionAndBegin': captureTx['connectionWaitAndBeginMicros'] as num,
        'captureSql': captureTx['sqlWallMicros'] as num,
        'captureNonSql': captureTx['unattributedBodyMicros'] as num,
        'captureCommitAndRelease': captureTx['commitOrRollbackAndReleaseMicros'] as num,
        'captureOther': captureEnd - captureStart - (captureTx['micros'] as num),
        'afterCaptureBeforeYield': sent - captureEnd,
        'transportAndClientResidual': total - (sent - begin),
      };
      rows.add({
        'user': user,
        'round': round,
        'writer': writer,
        'sourceRequest': source.$1,
        'sourceBatch': source.$2,
        'peerRequest': peer.$1,
        'peerBatch': peer.$2,
        'totalMicros': total,
        'serverPathMicros': sent - begin,
        'parts': parts,
        'mergeTransaction': tx,
        'captureTransaction': captureTx,
      });
    }
  }

  final expected = rounds.keys.where((key) => userIndices.contains(key.$1)).length;
  _require(
    rows.length == expected && expected > 0,
    'Paired ${rows.length} of $expected sampled rounds',
  );
  num totalOf(_Json row) => row['totalMicros'] as num;
  Map<String, num> partsOf(_Json row) => row['parts'] as Map<String, num>;
  final invalid = rows.where((r) {
    final parts = partsOf(r).values;
    return parts.any((v) => v < 0) || (_sum(parts) - totalOf(r)).abs() > 2;
  }).length;
  final result = <String, Object?>{
    'label': label,
    'status': invalid > 0 ? 'rejected' : 'valid',
    'matching':
        'Explicit authored benchmark round and writer, request and numbered batch. '
        'Same-isolate monotonic timestamps; no wall-clock conversion or ordinal pairing.',
    'populationLatency': _distribution([
      for (final r in rounds.values) r['writeToAllPeersMicros'] as num,
    ]),
    'sampledLatency': _distribution(rows.map(totalOf)),
    'invalidPartitions': invalid,
    'collectorRetries': collector['errors'],
    'rows': rows,
    'limits':
        'SQL includes transport and scheduling. Connection includes BEGIN. '
        'Residual includes client work and both network directions. '
        'Sample overhead is measured separately. No invalid residual is clamped.',
  };
  if (invalid == 0) {
    result['meanPartsMs'] = {
      for (final key in partsOf(rows.first).keys)
        key: _mean(rows.map((r) => partsOf(r)[key]!)) / 1000,
    };
    // Stable by total, so equal totals keep their pairing order.
    final byTotal = [for (var i = 0; i < rows.length; i++) (i, rows[i])]
      ..sort((a, b) {
        final byValue = totalOf(a.$2).compareTo(totalOf(b.$2));
        return byValue != 0 ? byValue : a.$1.compareTo(b.$1);
      });
    result['sampledP95Round'] = byTotal[(byTotal.length * .95).ceil() - 1].$2;
  }
  const json = JsonEncoder.withIndent('  ');
  File(
    p.join(directory, '$label-correlated.json'),
  ).writeAsStringSync('${json.convert(result)}\n');
  print(
    json.convert({
      for (final MapEntry(:key, :value) in result.entries)
        if (key != 'rows' && key != 'sampledP95Round') key: value,
    }),
  );
  _require(invalid == 0, '$invalid invalid partitions retained');
}

void _require(bool condition, String message) {
  if (!condition) throw StateError(message);
}

_Json _read(String path) => jsonDecode(File(path).readAsStringSync()) as _Json;

List<_Json> _records(String path) => [
  for (final line in File(path).readAsLinesSync()) jsonDecode(line) as _Json,
];

num _sum(Iterable<num> values) => values.fold<num>(0, (sum, value) => sum + value);

double _mean(Iterable<num> values) => _sum(values) / values.length;

Map<String, Object> _distribution(Iterable<num> micros) {
  final values = micros.toList()..sort();
  final middle = values.length ~/ 2;
  final median = values.length.isOdd
      ? values[middle]
      : (values[middle - 1] + values[middle]) / 2;
  return {
    'n': values.length,
    'minMs': values.first / 1000,
    'meanMs': _mean(values) / 1000,
    'medianMs': median / 1000,
    'p95Ms': values[(values.length * .95).ceil() - 1] / 1000,
    'maxMs': values.last / 1000,
  };
}
