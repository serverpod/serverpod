import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:serverpod_cli/src/generator/analyzers.dart';
import 'package:test/test.dart';

import '../../test_util/builders/generator_config_builder.dart';
import '../../test_util/endpoint_validation_helpers.dart';
import '../../test_util/file_system_entity_helpers.dart';

void main() {
  group(
    'Given an endpoint override with a copied parent default and unsupported child default when generating',
    () {
      late Directory projectDir;
      late GenerateResult result;

      setUpAll(() async {
        projectDir = Directory.systemTemp.createTempSync('cli_test_');
        await createTestEnvironment(projectDir, sdkConstraint: '^3.12.2');

        File(
            path.join(
              projectDir.path,
              'lib',
              'src',
              'endpoints',
              'inherited_endpoint.dart',
            ),
          )
          ..createSync(recursive: true)
          ..writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

const serverDefaultValue = 100;
const serverStringDefault = 'server-default';

class NullableDefaultEndpoint extends Endpoint {
  Future<String?> nullableMethod(
    Session session, {
    String? value = serverStringDefault,
  }) async {
    return value;
  }
}

class GrandparentEndpoint extends Endpoint {
  Future<int> method(Session session, {int value = 21}) async {
    return value;
  }
}

class BaseEndpoint extends GrandparentEndpoint {
  @override
  Future<int> method(Session session, {int value = 42}) async {
    return value;
  }
}

class ChildEndpoint extends BaseEndpoint {
  @override
  Future<int> method(
    Session session, {
    int value = serverDefaultValue,
  }) async {
    return value;
  }
}
''');

        var config = buildTestServerConfig(projectDir);
        var analyzers = await Analyzers.create(config);
        result = await analyzers.performGenerate(config: config);
      });

      tearDownAll(() async {
        await projectDir.deleteWithRetry(recursive: true);
      });

      test('then generation succeeds.', () {
        expect(result.success, isTrue);
      });

      test(
        'then parent and child generated signatures both require the parameter.',
        () {
          var client = File(
            path.join(
              projectDir.path,
              'test_client',
              'lib',
              'src',
              'protocol',
              'client.dart',
            ),
          ).readAsStringSync();

          expect(
            '_ida.Future<int> method({required int value})'.allMatches(client),
            hasLength(3),
          );
          expect(client, isNot(contains('int value = 42')));
          expect(client, contains('nullableMethod({String? value})'));
          expect(client, isNot(contains('serverStringDefault')));
        },
      );

      test(
        'then the generated client analyzes without override errors.',
        () async {
          var serverpodRoot = await resolveServerpodRoot();
          var clientDir = Directory(
            path.join(projectDir.path, 'test_client'),
          );
          File(path.join(clientDir.path, 'pubspec.yaml')).writeAsStringSync('''
name: test_client

environment:
  sdk: '^3.12.2'

dependencies:
  serverpod_client:
    path: $serverpodRoot/packages/serverpod_client
''');

          var pubGet = await Process.run(
            'dart',
            ['pub', 'get'],
            workingDirectory: clientDir.path,
          );
          expect(pubGet.exitCode, 0, reason: pubGet.stderr.toString());

          var analyze = await Process.run(
            'dart',
            ['analyze', '--no-fatal-warnings'],
            workingDirectory: clientDir.path,
          );
          expect(
            analyze.exitCode,
            0,
            reason: '${analyze.stdout}${analyze.stderr}',
          );
        },
      );
    },
  );
}
