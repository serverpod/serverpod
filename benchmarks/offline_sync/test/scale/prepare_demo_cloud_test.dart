// The export runs the Serverpod CLI and code generation as subprocesses.
@TestOn('posix')
library;

import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import 'prepare_cloud_test.dart' show cloudUploadIgnores, runDart;

void main() {
  late String root;
  late Directory scratch;
  late Map<String, String> environment;

  setUpAll(() async {
    final library = await Isolate.resolvePackageUri(
      Uri.parse('package:serverpod_offline_sync_benchmark/scale/common.dart'),
    );
    root = p.normalize(p.join(File.fromUri(library!).parent.path, '../../../..'));
    scratch = await Directory.systemTemp.createTemp('demo-cloud-test-');
    environment = {
      'CI': 'true',
      'PATH':
          '${p.dirname(Platform.resolvedExecutable)}:${Platform.environment['PATH']}',
    };
  });

  tearDownAll(() async {
    await scratch.delete(recursive: true);
  });

  group('Given a Cloud project for the demo, without its web app,', () {
    group(
      'when the export is prepared,',
      () {
        late String output;
        late ProcessResult prepared;
        late ProcessResult analyzed;
        late String endpoints;
        late String entrypoint;
        late Map<dynamic, dynamic> development;
        late Map<dynamic, dynamic> link;
        late Map<String, bool> uploadIgnored;

        setUpAll(() async {
          output = p.join(scratch.path, 'prepared');
          prepared = await runDart(
            [
              'run',
              'benchmarks/offline_sync/tool/prepare_demo_cloud.dart',
              '--output',
              output,
              '--project',
              'demo-project',
              '--no-web',
            ],
            root,
            environment,
          );
          if (prepared.exitCode != 0) {
            fail('Preparation failed:\n${prepared.stdout}\n${prepared.stderr}');
          }

          final server = p.join(output, 'server');
          analyzed = await runDart(['analyze'], output, environment);
          endpoints = await File(
            p.join(server, 'lib/src/generated/endpoints.dart'),
          ).readAsString();
          entrypoint = await File(p.join(server, 'bin/main.dart')).readAsString();
          development = loadYaml(
            await File(
              p.join(server, 'config/development.yaml'),
            ).readAsString(),
          ) as Map;
          link =
              loadYaml(await File(p.join(server, 'scloud.yaml')).readAsString()) as Map;
          await File(
            p.join(server, 'config/passwords.yaml'),
          ).writeAsString('shared: {}\n');
          uploadIgnored = await cloudUploadIgnores(
            p.join(scratch.path, 'upload-rules'),
            ignoreFiles: [
              File(p.join(output, '.gitignore')),
              File(p.join(output, '.scloudignore')),
            ],
            paths: [
              'server/config/passwords.yaml',
              'server/bin/main.dart',
              'server/migrations/migration_registry.txt',
              'pubspec.lock',
            ],
          );
        });

        test('then the export analyzes cleanly.', () {
          expect(
            analyzed.exitCode,
            0,
            reason: '${analyzed.stdout}\n${analyzed.stderr}',
          );
        });

        test('then the server keeps the demo endpoints the app calls.', () {
          expect(endpoints, contains('DemoAuthEndpoint'));
          expect(endpoints, contains('DemoDebugEndpoint'));
        });

        test('then the server starts as it does in the repository.', () {
          expect(entrypoint, contains('await run(args);'));
        });

        test(
          'then the next steps set the variables that give the server a SQLite '
          'file and apply its migrations at startup.',
          () {
            expect(
              '${prepared.stdout}',
              allOf(
                contains('scloud variable set SERVERPOD_DATABASE_FILE_PATH demo.db\n'),
                contains('scloud variable set SERVERPOD_APPLY_MIGRATIONS true\n'),
              ),
            );
          },
        );

        test('then local runs keep the SQLite development database.', () {
          expect(development['database'], {'filePath': 'development.db'});
        });

        test('then the export is linked to the Cloud project.', () {
          expect(link, {
            'project': {'projectId': 'demo-project'},
          });
        });

        test('then passwords stay out of the Cloud upload, '
            'while server files are included.', () {
          expect(uploadIgnored, {
            'server/config/passwords.yaml': true,
            'server/bin/main.dart': false,
            'server/migrations/migration_registry.txt': false,
            'pubspec.lock': false,
          });
        });
      },
      timeout: const Timeout(Duration(minutes: 8)),
    );
  });

  group('Given no Cloud project or API URL for the web app,', () {
    late ProcessResult prepared;
    late String output;

    group('when the export is prepared with its web app,', () {
      setUpAll(() async {
        output = p.join(scratch.path, 'without-url');
        prepared = await runDart(
          [
            'run',
            'benchmarks/offline_sync/tool/prepare_demo_cloud.dart',
            '--output',
            output,
          ],
          root,
          environment,
        );
      });

      test('then it fails before creating its output.', () {
        expect(prepared.exitCode, isNot(0));
        expect('${prepared.stderr}', contains('--project or --server-url'));
        expect(Directory(output).existsSync(), isFalse);
      });
    });
  });
}
