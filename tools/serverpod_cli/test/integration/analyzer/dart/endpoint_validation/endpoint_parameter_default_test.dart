import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:serverpod_cli/analyzer.dart';
import 'package:serverpod_cli/src/analyzer/dart/definitions.dart';
import 'package:serverpod_cli/src/generator/code_generation_collector.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';
import 'package:test/test.dart';

import '../../../../test_util/endpoint_validation_helpers.dart';
import '../../../../test_util/file_system_entity_helpers.dart';

var testProjectDirectory = Directory.systemTemp.createTempSync('cli_test_');

void main() {
  setUpAll(() async {
    await createTestEnvironment(testProjectDirectory);
  });

  tearDownAll(() async {
    await testProjectDirectory.deleteWithRetry(recursive: true);
  });

  group(
    'Given endpoint methods with client-compatible default values when analyzed',
    () {
      var collector = CodeGenerationCollector();
      var testDirectory = Directory(
        path.join(testProjectDirectory.path, const Uuid().v4()),
      );

      late List<EndpointDefinition> endpointDefinitions;

      setUpAll(() async {
        File(path.join(testDirectory.path, 'endpoint.dart'))
          ..createSync(recursive: true)
          ..writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String?> echoOptionalNamedArgWithDefault(
    Session session, {
    String? string = 'default',
  }) async {
    return string;
  }

  Future<bool> namedParametersMethod(
    Session session, {
    int intWithDefaultValue = 42,
    int? nullableIntWithDefaultValue = 42,
    int constExpression = 40 + 2,
  }) async {
    return true;
  }

  Future<int> positionalParameterMethod(
    Session session, [
    int value = 42,
  ]) async {
    return value;
  }

  Future<Duration> durationParameterMethod(
    Session session, {
    Duration duration = const Duration(seconds: 1),
  }) async {
    return duration;
  }
}
''');

        var analyzer = EndpointsAnalyzer(testDirectory);
        endpointDefinitions = await analyzer.analyze(collector: collector);
      });

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then nullable string named parameter default is preserved.', () {
        var parameter = _methodNamed(
          endpointDefinitions,
          'echoOptionalNamedArgWithDefault',
        ).parametersNamed.single;

        expect(parameter.defaultValue, "'default'");
      });

      test(
        'then non-nullable named parameter default is preserved and not required.',
        () {
          var parameter = _methodNamed(
            endpointDefinitions,
            'namedParametersMethod',
          ).parametersNamed.firstWhere((p) => p.name == 'intWithDefaultValue');

          expect(parameter.defaultValue, '42');
          expect(parameter.required, isFalse);
        },
      );

      test('then nullable named parameter default is preserved.', () {
        var parameter =
            _methodNamed(
              endpointDefinitions,
              'namedParametersMethod',
            ).parametersNamed.firstWhere(
              (p) => p.name == 'nullableIntWithDefaultValue',
            );

        expect(parameter.defaultValue, '42');
      });

      test(
        'then constant expressions without external references are preserved.',
        () {
          var parameter = _methodNamed(
            endpointDefinitions,
            'namedParametersMethod',
          ).parametersNamed.firstWhere((p) => p.name == 'constExpression');

          expect(parameter.defaultValue, '40 + 2');
        },
      );

      test('then optional positional parameter default is preserved.', () {
        var parameter = _methodNamed(
          endpointDefinitions,
          'positionalParameterMethod',
        ).parametersPositional.single;

        expect(parameter.defaultValue, '42');
      });

      test('then dart core constant constructor default is preserved.', () {
        var parameter = _methodNamed(
          endpointDefinitions,
          'durationParameterMethod',
        ).parametersNamed.single;

        expect(parameter.defaultValue, 'const Duration(seconds: 1)');
      });
    },
  );

  group(
    'Given an endpoint method default that references a server library symbol when analyzed',
    () {
      var collector = CodeGenerationCollector();
      var testDirectory = Directory(
        path.join(testProjectDirectory.path, const Uuid().v4()),
      );

      late List<EndpointDefinition> endpointDefinitions;

      setUpAll(() async {
        File(path.join(testDirectory.path, 'endpoint.dart'))
          ..createSync(recursive: true)
          ..writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

const serverDefaultValue = 'server-default';

class ExampleEndpoint extends Endpoint {
  Future<String> serverDefault(
    Session session, {
    String string = serverDefaultValue,
  }) async {
    return string;
  }
}
''');

        var analyzer = EndpointsAnalyzer(testDirectory);
        endpointDefinitions = await analyzer.analyze(collector: collector);
      });

      test('then the default value is not propagated to the definition.', () {
        var parameter = _methodNamed(
          endpointDefinitions,
          'serverDefault',
        ).parametersNamed.single;

        expect(parameter.defaultValue, isNull);
        expect(parameter.required, isTrue);
      });
    },
  );
}

MethodDefinition _methodNamed(
  List<EndpointDefinition> endpointDefinitions,
  String name,
) {
  return endpointDefinitions.single.methods.firstWhere((m) => m.name == name);
}
