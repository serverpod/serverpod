import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:path/path.dart' as path;
import 'package:serverpod_cli/src/analyzer/dart/definitions.dart';
import 'package:serverpod_cli/src/analyzer/dart/endpoints_analyzer.dart';
import 'package:serverpod_cli/src/analyzer/models/stateful_analyzer.dart';
import 'package:serverpod_cli/src/generator/code_generation_collector.dart';
import 'package:serverpod_cli/src/util/analysis_helpers.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';
import 'package:test/test.dart';

import '../../../../test_util/builders/generator_config_builder.dart';
import '../../../../test_util/endpoint_validation_helpers.dart';
import '../../../../test_util/file_system_entity_helpers.dart';

late Directory testProjectDirectory;
late AnalysisContextCollection collection;

void main() {
  var config = GeneratorConfigBuilder().build();
  setUpAll(() async {
    testProjectDirectory = Directory.systemTemp.createTempSync('cli_test_');
    await createTestEnvironment(testProjectDirectory);
    collection = createAnalysisContextCollection(testProjectDirectory);
  });

  tearDownAll(() async {
    await collection.dispose();
    await testProjectDirectory.deleteWithRetry(recursive: true);
  });

  group('Given a valid endpoint class, when analyzed,', () {
    var collector = CodeGenerationCollector();
    late Directory testDirectory;

    late List<EndpointDefinition> endpointDefinitions;
    late EndpointsAnalyzer analyzer;
    setUpAll(() async {
      testDirectory = Directory(
        path.join(testProjectDirectory.path, const Uuid().v4()),
      );
      var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
      endpointFile.createSync(recursive: true);
      endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }
}
''');
      analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
      endpointDefinitions = await analyzer.analyze(collector: collector);
    });

    test('then no validation errors are reported.', () {
      expect(collector.errors, isEmpty);
    });

    test('then endpoint definition is created.', () {
      expect(endpointDefinitions, hasLength(1));
    });

    group('then endpoint definition', () {
      test('has expected name.', () {
        var name = endpointDefinitions.firstOrNull?.name;
        expect(name, 'example');
      });

      test('has no documentation.', () {
        var documentation =
            endpointDefinitions.firstOrNull?.documentationComment;
        expect(documentation, isNull);
      });

      test('has expected class name.', () {
        var className = endpointDefinitions.firstOrNull?.className;
        expect(className, 'ExampleEndpoint');
      });

      test('has an endpoint method defined.', () {
        var methods = endpointDefinitions.firstOrNull?.methods;
        expect(methods, hasLength(1));
      });

      test('has expected filePath.', () {
        var filePath = endpointDefinitions.firstOrNull?.filePath;
        expect(
          filePath,
          path.join(
            Directory.current.path,
            testDirectory.path,
            'endpoint.dart',
          ),
        );
      });
    });
  });

  group('Given a valid endpoint with documentation, when analyzed,', () {
    var collector = CodeGenerationCollector();
    late Directory testDirectory;

    late List<EndpointDefinition> endpointDefinitions;
    late EndpointsAnalyzer analyzer;
    setUpAll(() async {
      testDirectory = Directory(
        path.join(testProjectDirectory.path, const Uuid().v4()),
      );
      var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
      endpointFile.createSync(recursive: true);
      endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

/// This is an example endpoint.
class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }
}
''');
      analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
      endpointDefinitions = await analyzer.analyze(collector: collector);
    });

    test('then no validation errors are reported.', () {
      expect(collector.errors, isEmpty);
    });

    test('then endpoint definition is created.', () {
      expect(endpointDefinitions, hasLength(1));
    });

    test('then endpoint definition has expected documentation.', () {
      var documentation = endpointDefinitions.firstOrNull?.documentationComment;
      expect(documentation, '/// This is an example endpoint.');
    });
  });

  group(
    'Given a dart class that does not inherit from Endpoint, when analyzed,',
    () {
      var collector = CodeGenerationCollector();
      late Directory testDirectory;

      late List<EndpointDefinition> endpointDefinitions;
      late EndpointsAnalyzer analyzer;
      setUpAll(() async {
        testDirectory = Directory(
          path.join(testProjectDirectory.path, const Uuid().v4()),
        );
        var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello, \$name!';
  }
}
''');
        analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
        endpointDefinitions = await analyzer.analyze(collector: collector);
      });

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then no endpoint definition are created.', () {
        expect(endpointDefinitions, isEmpty);
      });
    },
  );

  group(
    'Given same endpoint class definition in multiple files, '
    'when analyzed,',
    () {
      var collector = CodeGenerationCollector();
      late Directory testDirectory;

      late List<EndpointDefinition> endpointDefinitions;
      late EndpointsAnalyzer analyzer;
      setUpAll(() async {
        testDirectory = Directory(
          path.join(testProjectDirectory.path, const Uuid().v4()),
        );
        var firstEndpointFile = File(
          path.join(testDirectory.path, 'endpoint.dart'),
        );
        firstEndpointFile.createSync(recursive: true);
        firstEndpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }
}
''');
        var secondEndpointFile = File(
          path.join(testDirectory.path, 'endpoint2.dart'),
        );
        secondEndpointFile.createSync(recursive: true);
        secondEndpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }
}
''');
        analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
        endpointDefinitions = await analyzer.analyze(
          collector: collector,
          models: StatefulAnalyzer(config, []).models,
        );
      });

      test('then two validation errors are reported.', () {
        expect(collector.errors, hasLength(2));
      });

      test(
        'then validation error explains that multiple endpoint definitions exist.',
        () {
          expect(
            collector.errors.firstOrNull?.message,
            'Multiple endpoint definitions for ExampleEndpoint exists. Please provide a unique name for each endpoint class.',
          );
        },
      );

      test('then no endpoint definition are created.', () {
        expect(endpointDefinitions, isEmpty);
      });
    },
  );
}
