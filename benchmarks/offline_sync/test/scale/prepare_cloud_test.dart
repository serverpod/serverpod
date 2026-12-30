// The Serverpod CLIs on PATH are shell scripts.
@TestOn('posix')
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;
import 'package:serverpod_offline_sync_benchmark/scale/server.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

void main() {
  late String root;
  late Directory scratch;
  late Map<String, String> environment;
  late Map<String, String> workspaceVersions;

  setUpAll(() async {
    final library = await Isolate.resolvePackageUri(
      Uri.parse('package:serverpod_offline_sync_benchmark/scale/common.dart'),
    );
    root = p.normalize(p.join(File.fromUri(library!).parent.path, '../../../..'));
    scratch = await Directory.systemTemp.createTemp('benchmark-cloud-test-');
    environment = {
      'CI': 'true',
      'PATH':
          '${p.dirname(Platform.resolvedExecutable)}:${Platform.environment['PATH']}',
    };
    workspaceVersions = await serverpodWorkspaceVersions(root);
  });

  tearDownAll(() async {
    await scratch.delete(recursive: true);
  });

  group('Given the Serverpod CLI at the version the export resolves,', () {
    late Map<String, String> cliEnvironment;

    setUpAll(() async {
      cliEnvironment = await serverpodOnPath(
        scratch,
        'resolved-cli',
        'exec "${Platform.resolvedExecutable}" run serverpod_cli "\$@"',
      );
    });

    group(
      'when preparation and the standard generation hook run,',
      () {
        late String output;
        late ProcessResult prepared;
        late ProcessResult generated;
        late ProcessResult analyzed;
        late bool dependenciesResolved;
        late String endpoints;
        late String protocol;
        late String endpointList;
        late Map<dynamic, dynamic> passwords;
        late Map<String, dynamic> metadata;
        late String metadataText;
        late String resolvedPasswordName;
        late Map<String, bool> uploadIgnored;
        late Map<dynamic, dynamic> lockedPackages;
        late String runtimeDiagnosticsSource;
        late String exportedRuntimeDiagnostics;

        setUpAll(() async {
          output = p.join(scratch.path, 'prepared');
          prepared = await runDart(
            [
              'run',
              'benchmarks/offline_sync/tool/prepare_cloud.dart',
              '--output',
              output,
            ],
            root,
            cliEnvironment,
          );
          if (prepared.exitCode != 0) {
            fail('Preparation failed:\n${prepared.stdout}\n${prepared.stderr}');
          }

          dependenciesResolved = File(
            p.join(output, '.dart_tool/package_config.json'),
          ).existsSync();
          // scloud launch runs its hook command through a shell on PATH.
          generated = await Process.run(
            'sh',
            ['-c', 'serverpod --no-analytics generate'],
            workingDirectory: p.join(output, 'benchmark'),
            environment: cliEnvironment,
          );
          analyzed = await runDart(['analyze'], output, environment);
          endpoints = await File(
            p.join(output, 'benchmark/lib/src/generated/endpoints.dart'),
          ).readAsString();
          protocol = await File(
            p.join(output, 'benchmark/lib/src/generated/protocol.dart'),
          ).readAsString();
          endpointList = await File(
            p.join(output, 'benchmark/lib/src/generated/protocol.yaml'),
          ).readAsString();
          passwords = loadYaml(
            await File(
              p.join(output, 'benchmark/config/passwords.yaml'),
            ).readAsString(),
          ) as Map;
          metadataText = await File(p.join(output, 'PREPARED.json')).readAsString();
          metadata = jsonDecode(metadataText) as Map<String, dynamic>;
          resolvedPasswordName = benchmarkPasswordName(p.join(output, 'benchmark'));
          lockedPackages =
              (loadYaml(await File(p.join(output, 'pubspec.lock')).readAsString())
                      as Map)['packages']
                  as Map;
          runtimeDiagnosticsSource = await File(
            p.join(root, 'benchmarks/offline_sync/lib/scale/runtime_diagnostics.dart'),
          ).readAsString();
          exportedRuntimeDiagnostics = await File(
            p.join(output, 'benchmark/lib/scale/runtime_diagnostics.dart'),
          ).readAsString();
          uploadIgnored = await cloudUploadIgnores(
            p.join(scratch.path, 'upload-rules'),
            ignoreFiles: [
              File(p.join(output, '.gitignore')),
              File(p.join(output, '.scloudignore')),
            ],
            paths: [
              'benchmark/config/passwords.yaml',
              'benchmark/config/production.yaml',
              'benchmark/config/benchmark_build.json',
              'benchmark/bin/main.dart',
              'benchmark/lib/scale/runtime_diagnostics.dart',
              'pubspec.yaml',
              'pubspec.lock',
            ],
          );
        });

        test('then dependencies and regeneratable application models are ready.', () {
          expect(dependenciesResolved, isTrue);
          expect(
            generated.exitCode,
            0,
            reason: '${generated.stdout}\n${generated.stderr}',
          );
          expect(protocol, contains('City'));
          expect(endpoints, contains('BenchmarkEndpoint'));
        });

        test('then the export has no analysis issues.', () {
          // The export combines the module's source with published packages, so
          // it can't build while the module needs API they don't have yet.
          if (workspaceVersions['serverpod_database'] == '4.2.0') {
            return markTestSkipped(
              'The module needs `findBreakingSyncChanges`, which '
              'serverpod_database 4.2.0 does not have.',
            );
          }
          expect(
            analyzed.exitCode,
            0,
            reason: '${analyzed.stdout}\n${analyzed.stderr}',
          );
        });

        test(
          "then the export locks this repo's Serverpod packages at their published version.",
          () {
            final serverpodPackages = lockedPackages.keys
                .cast<String>()
                .where((name) => name.startsWith('serverpod'))
                .toList();

            expect(serverpodPackages, contains('serverpod'));
            for (final name in serverpodPackages) {
              final published = workspaceVersions[name];
              if (published == null) continue;
              final exported = lockedPackages[name] as Map;

              // The workspace lock omits this repo's own packages, and its
              // unpublished dependency constraints can be ahead of the
              // published release. The deployment cannot see those paths, so
              // it locks the published version instead.
              expect(exported['source'], 'hosted', reason: name);
              expect(exported['version'], published, reason: name);
            }
          },
        );

        test('then the server includes sources it only imports transitively.', () {
          expect(exportedRuntimeDiagnostics, runtimeDiagnosticsSource);
        });

        test('then the generated endpoints are only the benchmark control method.', () {
          expect(endpointList, 'benchmark:\n  - control:\n');
          expect(endpoints, isNot(contains('DemoAuthEndpoint')));
          expect(endpoints, isNot(contains('DemoDebugEndpoint')));
        });

        test(
          'then a private launch password is kept out of status and provenance.',
          () {
            final secret =
                (passwords['production'] as Map)[metadata['passwordName']] as String;

            expect(base64Url.decode(secret), hasLength(32));
            expect('${prepared.stdout}${prepared.stderr}', isNot(contains(secret)));
            expect(metadataText, isNot(contains(secret)));
          },
        );

        test(
          'then the launch password has an export-specific name the server resolves.',
          () {
            final passwordName = metadata['passwordName'] as String;

            expect(passwordName, matches(RegExp(r'^benchmarkSecret_[0-9a-f]{32}$')));
            expect((passwords['production'] as Map).keys, [passwordName]);
            expect(resolvedPasswordName, passwordName);
          },
        );

        test('then the launch password is excluded from the Cloud upload, '
            'while server files are included.', () {
          expect(uploadIgnored, {
            'benchmark/config/passwords.yaml': true,
            'benchmark/config/production.yaml': false,
            'benchmark/config/benchmark_build.json': false,
            'benchmark/bin/main.dart': false,
            'benchmark/lib/scale/runtime_diagnostics.dart': false,
            'pubspec.yaml': false,
            'pubspec.lock': false,
          });
        });
      },
      timeout: const Timeout(Duration(minutes: 8)),
    );
  });

  group('Given a Serverpod CLI at another version than the export resolves,', () {
    late String resolved;
    late Map<String, String> cliEnvironment;

    setUpAll(() async {
      final lock = loadYaml(await File(p.join(root, 'pubspec.lock')).readAsString());
      final lockedCli = ((lock as Map)['packages'] as Map)['serverpod_cli'];
      resolved = lockedCli is Map && lockedCli['version'] is String
          ? lockedCli['version'] as String
          : workspaceVersions['serverpod_cli']!;
      cliEnvironment = await serverpodOnPath(
        scratch,
        'other-cli',
        'echo "Serverpod version: 0.0.1"',
      );
    });

    group('when preparation runs,', () {
      late String output;
      late ProcessResult prepared;

      setUpAll(() async {
        output = p.join(scratch.path, 'other-cli-output');
        prepared = await runDart(
          [
            'run',
            'benchmarks/offline_sync/tool/prepare_cloud.dart',
            '--output',
            output,
          ],
          root,
          cliEnvironment,
        );
      });

      test('then it fails with the command that installs the resolved version.', () {
        expect(prepared.exitCode, isNot(0));
        expect(
          prepared.stderr,
          contains(
            'scloud launch runs `serverpod generate` with the Serverpod CLI on PATH, '
            'which is 0.0.1. This export requires $resolved: '
            'dart pub global activate serverpod_cli $resolved',
          ),
        );
      });

      test('then its incomplete output is removed.', () {
        expect(Directory(output).existsSync(), isFalse);
      });
    }, timeout: const Timeout(Duration(minutes: 3)));
  });

  group('Given a preparation that has created its output,', () {
    late String output;
    late Process preparation;

    setUpAll(() async {
      output = p.join(scratch.path, 'interrupted');
      preparation = await Process.start(
        Platform.resolvedExecutable,
        ['run', 'benchmarks/offline_sync/tool/prepare_cloud.dart', '--output', output],
        workingDirectory: root,
        environment: environment,
      );
      addTearDown(() => stopProcess(preparation));
      preparation.stdout.drain<void>().ignore();
      preparation.stderr.drain<void>().ignore();
      final deadline = DateTime.now().add(const Duration(minutes: 1));
      while (!Directory(output).existsSync()) {
        if (DateTime.now().isAfter(deadline)) fail('No output was created.');
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });

    group('when it is interrupted,', () {
      late int exitCode;

      setUpAll(() async {
        preparation.kill(ProcessSignal.sigint);
        exitCode = await preparation.exitCode.timeout(const Duration(minutes: 1));
      });

      test('then it fails.', () {
        expect(exitCode, isNot(0));
      });

      test('then its incomplete output is removed.', () {
        expect(Directory(output).existsSync(), isFalse);
      });
    }, timeout: const Timeout(Duration(minutes: 3)));
  });

  group('Given an existing output directory with an earlier export,', () {
    late String output;

    setUpAll(() async {
      output = p.join(scratch.path, 'existing');
      await Directory(output).create();
      await File(p.join(output, 'PREPARED.json')).writeAsString('earlier export');
    });

    group('when preparation targets it,', () {
      late ProcessResult prepared;

      setUpAll(() async {
        prepared = await runDart(
          [
            'run',
            'benchmarks/offline_sync/tool/prepare_cloud.dart',
            '--output',
            output,
          ],
          root,
          environment,
        );
      });

      test('then it is refused.', () {
        expect(prepared.exitCode, isNot(0));
        expect(prepared.stderr, contains('Refusing to overwrite $output'));
      });

      test('then the earlier export is preserved.', () {
        expect(
          File(p.join(output, 'PREPARED.json')).readAsStringSync(),
          'earlier export',
        );
      });
    });
  });

  group('Given a dangling symbolic link at the output path,', () {
    late String output;
    late String target;

    setUpAll(() async {
      output = p.join(scratch.path, 'dangling');
      target = p.join(scratch.path, 'missing-target');
      await Link(output).create(target);
    });

    group('when preparation targets it,', () {
      late ProcessResult prepared;

      setUpAll(() async {
        prepared = await runDart(
          [
            'run',
            'benchmarks/offline_sync/tool/prepare_cloud.dart',
            '--output',
            output,
          ],
          root,
          environment,
        );
      });

      test('then it is refused.', () {
        expect(prepared.exitCode, isNot(0));
        expect(prepared.stderr, contains('Refusing to overwrite $output'));
      });

      test('then the link and its missing target are left as they were.', () {
        expect(Link(output).targetSync(), target);
        expect(FileSystemEntity.typeSync(target), FileSystemEntityType.notFound);
      });
    });
  });
}

/// Versions of Serverpod packages in this repo. The workspace lockfile does
/// not record them, because they are the workspace itself.
Future<Map<String, String>> serverpodWorkspaceVersions(String root) async {
  final versions = <String, String>{};
  await for (final entity in Directory(
    root,
  ).list(recursive: true, followLinks: false)) {
    if (entity is! File || p.basename(entity.path) != 'pubspec.yaml') continue;
    final relative = p.relative(entity.path, from: root);
    if (p
        .split(relative)
        .any(
          (part) =>
              part == '.dart_tool' ||
              part == 'build' ||
              part == 'templates' ||
              part == 'test_assets',
        )) {
      continue;
    }
    final spec = loadYaml(await entity.readAsString());
    if (spec is! Map) continue;
    final name = spec['name'];
    final version = spec['version'];
    if (name is! String || !name.startsWith('serverpod') || version is! String) {
      continue;
    }
    final previous = versions[name];
    if (previous != null && previous != version) {
      fail('$name has versions $previous and $version');
    }
    versions[name] = version;
  }
  return versions;
}

Future<ProcessResult> runDart(
  List<String> arguments,
  String directory,
  Map<String, String> environment,
) {
  return Process.run(
    Platform.resolvedExecutable,
    arguments,
    workingDirectory: directory,
    environment: environment,
  );
}

/// Ends an owned test [process] if it still runs: interrupts it as a user
/// would, so it removes its output, then kills it if it does not exit in time.
Future<void> stopProcess(Process process) async {
  final exited = process.exitCode.then((_) => true);
  if (await exited.timeout(Duration.zero, onTimeout: () => false)) return;
  process.kill(ProcessSignal.sigint);
  if (await exited.timeout(const Duration(seconds: 30), onTimeout: () => false)) {
    return;
  }
  process.kill(ProcessSignal.sigkill);
  await process.exitCode;
}

/// Puts an executable `serverpod` [script] first on PATH, where
/// `dart pub global activate serverpod_cli` would install it.
Future<Map<String, String>> serverpodOnPath(
  Directory scratch,
  String name,
  String script,
) async {
  final bin = await Directory(p.join(scratch.path, name)).create();
  final command = File(p.join(bin.path, 'serverpod'));
  await command.writeAsString('#!/bin/sh\n$script\n');
  final mode = await Process.run('chmod', ['+x', command.path]);
  if (mode.exitCode != 0) fail('Could not make ${command.path} executable.');
  return {
    'CI': 'true',
    'PATH':
        '${bin.path}:${p.dirname(Platform.resolvedExecutable)}:${Platform.environment['PATH']}',
  };
}

/// Whether Cloud's upload filter ignores each of [paths]. Cloud applies
/// gitignore rules from a hidden-file default, `.gitignore`, and
/// `.scloudignore`, in that order; git evaluates the same rules here.
Future<Map<String, bool>> cloudUploadIgnores(
  String directory, {
  required List<File> ignoreFiles,
  required List<String> paths,
}) async {
  await Directory(directory).create();
  final rules = ['.**', for (final file in ignoreFiles) await file.readAsString()];
  await File(p.join(directory, '.gitignore')).writeAsString(rules.join('\n'));
  final init = await Process.run('git', ['init', '-q', directory]);
  if (init.exitCode != 0) fail('git init failed: ${init.stderr}');
  return {
    for (final path in paths)
      path: switch ((await Process.run('git', [
        '-C',
        directory,
        'check-ignore',
        '--no-index',
        '-q',
        path,
      ])).exitCode) {
        0 => true,
        1 => false,
        final code => fail('git check-ignore failed with $code for $path'),
      },
  };
}
