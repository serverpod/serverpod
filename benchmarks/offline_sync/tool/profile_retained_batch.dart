/// Collects post-GC live heap at real sync frame and acknowledgement barriers.
///
/// ```sh
/// dart run benchmarks/offline_sync/tool/profile_retained_batch.dart \
///     OUTPUT_DIRECTORY LABEL [ROWS] [PAYLOAD_BYTES]
/// ```
///
/// The probe runs on the same Dart SDK as this tool, uses a disposable SQLite
/// database and exposes its VM service only on loopback. Retained payload
/// counts are distinct from RSS or peak capture memory.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

typedef _Json = Map<String, dynamic>;

const _probe = 'benchmarks/offline_sync/tool/retained_batch_probe.dart';

const _sources = [
  'modules/serverpod_offline_sync/serverpod_offline_sync/lib/src/sync/session.dart',
  'modules/serverpod_offline_sync/serverpod_offline_sync/lib/src/sync/space_state.dart',
  _probe,
];

const _selectedClasses = {
  '_SyncSession',
  '_SentBatch',
  '_CrdtMergeInsertImpl',
  '_PersonImpl',
  'Hlc',
  '_HlcImpl',
};

/// The command that releases the probe from each barrier.
const _next = {
  'seeded': 'open',
  'held': 'acknowledge',
  'acknowledged': 'write',
  'closed': 'finish',
};

Future<void> main(List<String> arguments) async {
  if (arguments.length < 2 || arguments.length > 4) {
    throw ArgumentError(
      'Usage: profile_retained_batch.dart OUTPUT_DIRECTORY LABEL [ROWS] [PAYLOAD_BYTES]',
    );
  }
  final repository = p.dirname(
    p.dirname(p.dirname(p.dirname(p.fromUri(Platform.script)))),
  );
  final root = p.absolute(arguments[0]);
  await Directory(root).create(recursive: true);
  final label = arguments[1];
  if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(label)) {
    throw ArgumentError.value(label, 'LABEL', 'Use letters, digits, - and _');
  }
  final receipt = File(p.join(root, '$label.json'));
  if (receipt.existsSync()) throw StateError('Use a fresh result label.');
  final rows = arguments.length > 2 ? int.parse(arguments[2]) : 1000;
  final payload = arguments.length > 3 ? int.parse(arguments[3]) : 8192;
  if (rows <= 0 || payload < 16) {
    throw ArgumentError('ROWS must be positive and PAYLOAD_BYTES at least 16.');
  }
  final reserved = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final port = reserved.port;
  await reserved.close();
  final command = [
    Platform.resolvedExecutable,
    '--enable-vm-service=$port/127.0.0.1',
    'run',
    _probe,
    '$rows',
    '$payload',
  ];
  final sourceFiles = {
    for (final name in _sources)
      name: sha256.convert(File(p.join(repository, name)).readAsBytesSync()).toString(),
  };
  const json = JsonEncoder.withIndent('  ');

  final process = await Process.start(
    command.first,
    command.sublist(1),
    workingDirectory: repository,
  );
  int? probeExit;
  final exited = process.exitCode.then((code) => probeExit = code);
  final lines = StreamController<String>();
  var openStreams = 2;
  for (final stream in [process.stdout, process.stderr]) {
    stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(
          lines.add,
          onDone: () {
            if (--openStreams == 0) unawaited(lines.close());
          },
        );
  }
  final http = HttpClient();
  Uri? service;
  Future<_Json> rpc(String method, [Map<String, String>? parameters]) async {
    final uri = service!.resolve(method).replace(queryParameters: parameters);
    final value = await () async {
      final response = await (await http.getUrl(uri)).close();
      return jsonDecode(await response.transform(utf8.decoder).join()) as _Json;
    }().timeout(const Duration(seconds: 45));
    if (value.containsKey('error')) {
      throw StateError('VM service $method failed: ${jsonEncode(value)}');
    }
    return value['result'] as _Json;
  }

  final stages = <_Json>[];
  final log = File(p.join(root, '$label.log')).openWrite();
  try {
    final output = StreamIterator(lines.stream);
    final clock = Stopwatch()..start();
    String? isolate;
    while (await output.moveNext().timeout(
      const Duration(minutes: 3) - clock.elapsed,
    )) {
      final line = output.current;
      log.writeln(line);
      final match = RegExp(
        r'Dart VM service is listening on (http://127\.0\.0\.1:\S+)',
      ).firstMatch(line);
      if (match != null) {
        service = Uri.parse(match[1]!.endsWith('/') ? match[1]! : '${match[1]}/');
      }
      if (!line.startsWith('{')) continue;
      final stage = jsonDecode(line) as _Json;
      final name = stage['stage'];
      if (name == null) continue;
      if (isolate == null) {
        final vm = await rpc('getVM');
        isolate =
            (vm['isolates'] as List).firstWhere((i) => i['name'] == 'main')['id']
                as String;
        await File(
          p.join(root, '$label-vm.json'),
        ).writeAsString('${json.convert(vm)}\n');
      }
      final heap = await rpc('getAllocationProfile', {
        'isolateId': isolate,
        'gc': 'true',
      });
      await File(
        p.join(root, '$label-$name-heap.json'),
      ).writeAsString('${jsonEncode(heap)}\n');
      stage['memoryUsage'] = heap['memoryUsage'];
      stage['selectedObjects'] = {
        for (final c in heap['members'] as List)
          if (_selectedClasses.contains(c['class']['name']))
            c['class']['name']: {
              'instances': c['instancesCurrent'],
              'bytes': c['bytesCurrent'],
            },
      };
      stages.add(stage);
      print(jsonEncode(stage));
      process.stdin.writeln(_next[name] ?? (throw StateError('Unknown stage $name')));
      await process.stdin.flush();
    }
    final code = await exited.timeout(const Duration(seconds: 15));
    _require(code == 0, 'Probe failed with $code; see $label.log');
    _require(
      stages.map((s) => s['stage']).join(',') == _next.keys.join(','),
      'Unexpected stages: ${jsonEncode(stages)}',
    );
    _require(
      stages.every((s) => s['activeTransactions'] == 0),
      'A transaction was open at a barrier',
    );
  } finally {
    if (probeExit == null) {
      process.kill();
      try {
        await exited.timeout(const Duration(seconds: 10));
      } on TimeoutException {
        process.kill(ProcessSignal.sigkill);
        await exited;
      }
    }
    http.close(force: true);
    await log.close();
    await receipt.writeAsString(
      '${json.convert({'label': label, 'rows': rows, 'payloadBytesPerRow': payload, 'command': command, 'sourceFiles': sourceFiles, 'stages': stages, 'exitCode': probeExit})}\n',
    );
  }
}

void _require(bool condition, String message) {
  if (!condition) throw StateError(message);
}
