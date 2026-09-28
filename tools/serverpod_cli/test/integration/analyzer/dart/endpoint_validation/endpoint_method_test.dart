import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:path/path.dart' as path;
import 'package:serverpod_cli/analyzer.dart';
import 'package:serverpod_cli/src/analyzer/dart/definitions.dart';
import 'package:serverpod_cli/src/analyzer/models/stateful_analyzer.dart';
import 'package:serverpod_cli/src/generator/code_generation_collector.dart';
import 'package:serverpod_cli/src/util/analysis_helpers.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';
import 'package:test/test.dart';

import '../../../../test_util/builders/generator_config_builder.dart';
import '../../../../test_util/builders/model_source_builder.dart';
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

  group('Given a valid endpoint with a method, when analyzed,', () {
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
      endpointDefinitions = await analyzer.analyze(
        collector: collector,
        models: StatefulAnalyzer(config, []).models,
      );
    });

    test('then no validation errors are reported.', () {
      expect(collector.errors, isEmpty);
    });

    test('then endpoint definition is created.', () {
      expect(endpointDefinitions, hasLength(1));
    });

    group('then endpoint method definition', () {
      test('has expected name.', () {
        var name = endpointDefinitions.firstOrNull?.methods.firstOrNull?.name;
        expect(name, 'hello');
      });

      test('has no documentation.', () {
        var documentation = endpointDefinitions
            .firstOrNull
            ?.methods
            .firstOrNull
            ?.documentationComment;
        expect(documentation, isNull);
      });

      test('has expected return type.', () {
        var returnType =
            endpointDefinitions.firstOrNull?.methods.firstOrNull?.returnType;
        expect(returnType?.className, 'Future');
        expect(returnType?.generics, hasLength(1));
        expect(returnType?.generics.firstOrNull?.className, 'String');
      });
    });
  });

  group(
    'Given a valid endpoint method with a first positional nullable `Session` parameter, '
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
        var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session? session, String name) async {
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
      test('then a hint message is reported.', () {
        expect(collector.errors, hasLength(1));
        expect(
          collector.errors.first.message,
          'The "Session" argument in an endpoint method does not have to be nullable, consider making it non-nullable.',
        );
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then an endpoint method definition is created.', () {
        var methods = endpointDefinitions.firstOrNull?.methods;
        expect(methods, hasLength(1));
      });

      group('then endpoint method definition', () {
        test('has expected name.', () {
          var name = endpointDefinitions.firstOrNull?.methods.firstOrNull?.name;
          expect(name, 'hello');
        });

        test('has no documentation.', () {
          var documentation = endpointDefinitions
              .firstOrNull
              ?.methods
              .firstOrNull
              ?.documentationComment;
          expect(documentation, isNull);
        });

        test('has expected return type.', () {
          var returnType =
              endpointDefinitions.firstOrNull?.methods.firstOrNull?.returnType;
          expect(returnType?.className, 'Future');
          expect(returnType?.generics, hasLength(1));
          expect(returnType?.generics.firstOrNull?.className, 'String');
        });
      });
    },
  );

  group(
    'Given an endpoint with a method that has a `Session` as second positional parameter, '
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
        var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(String name, Session session) async {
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

      test('then no endpoint definition methods are created.', () {
        expect(endpointDefinitions.firstOrNull?.methods, isEmpty);
      });
    },
  );

  group(
    'Given an endpoint with a method that has a `Session` as required named parameter, '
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
        var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello({
  required Session session,
}) async {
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

      test('then no endpoint definition methods are created.', () {
        expect(endpointDefinitions.firstOrNull?.methods, isEmpty);
      });
    },
  );

  group(
    'Given an endpoint method without a first positional `Session` param and the other parameters are not a `Session` parameter, '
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
        var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(String name, int num) async {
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
      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then no endpoint method definition is created.', () {
        var methods = endpointDefinitions.firstOrNull?.methods;
        expect(methods, isEmpty);
      });
    },
  );

  group(
    'Given an endpoint method without a first positional `Session` param and the first parameter instead contains a named `Session` parameter, '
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
        var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello({required Session session, required String name}) async {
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
      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then no endpoint method definition is created.', () {
        var methods = endpointDefinitions.firstOrNull?.methods;
        expect(methods, isEmpty);
      });
    },
  );

  group(
    'Given an endpoint method without a first positional `Session` param and the first parameter instead contains an optional `Session` parameter, '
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
        var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello([Session? session, String name = "name"]) async {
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
      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then no endpoint method definition is created.', () {
        var methods = endpointDefinitions.firstOrNull?.methods;
        expect(methods, isEmpty);
      });
    },
  );

  test(
    'Given an endpoint method with a Stream<void> return, '
    'when analyzed, '
    'then an error is reported.',
    () async {
      var collector = CodeGenerationCollector();
      var testDirectory = Directory(
        path.join(testProjectDirectory.path, const Uuid().v4()),
      );

      late EndpointsAnalyzer analyzer;

      var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
      endpointFile.createSync(recursive: true);
      endpointFile.writeAsStringSync('''
import 'dart:async';
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Stream<void> hello(Session session) async* {
    yield 'Hello';
    yield 'World';
  }
}
''');
      analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
      await analyzer.analyze(
        collector: collector,
        models: StatefulAnalyzer(config, []).models,
      );

      expect(collector.errors, isNotEmpty);
      expect(
        collector.errors.first.message,
        'The type "void" is not supported for streams.',
      );
    },
  );

  group(
    'Given an endpoint method with a stream return type, when analyzed,',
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
import 'dart:async';
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Stream<String> hello(Session session) async* {
    yield 'Hello';
    yield 'World';
  }
}
''');
        analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
        endpointDefinitions = await analyzer.analyze(
          collector: collector,
          models: StatefulAnalyzer(config, []).models,
        );
      });

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      group('then endpoint method definition', () {
        test('is a method stream definition.', () {
          var methodDefinition =
              endpointDefinitions.firstOrNull?.methods.firstOrNull;
          expect(methodDefinition, isA<MethodStreamDefinition>());
        });

        test('has stream return type.', () {
          var returnType =
              endpointDefinitions.firstOrNull?.methods.firstOrNull?.returnType;
          expect(returnType?.className, 'Stream');
          expect(returnType?.generics, hasLength(1));
          expect(returnType?.generics.firstOrNull?.className, 'String');
        });
      });
    },
  );

  group('Given an endpoint method with a stream parameter, when analyzed,', () {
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
import 'dart:async';
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, Stream<String> stream) async {
    return 'Hello \${await stream.first}';
  }
}
''');
      analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
      endpointDefinitions = await analyzer.analyze(
        collector: collector,
        models: StatefulAnalyzer(config, []).models,
      );
    });

    test('then no validation errors are reported.', () {
      expect(collector.errors, isEmpty);
    });

    test('then endpoint definition is created.', () {
      expect(endpointDefinitions, hasLength(1));
    });

    test('then endpoint method definition is a streaming method.', () {
      var methodDefinition =
          endpointDefinitions.firstOrNull?.methods.firstOrNull;
      expect(methodDefinition, isA<MethodStreamDefinition>());
    });
  });

  group(
    'Given an endpoint method that does not return Future, when analyzed,',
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

class ExampleEndpoint extends Endpoint {
  String hello(Session session, String name) {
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

      test('then a validation errors is reported.', () {
        expect(collector.errors, hasLength(1));
      });

      test('then validation error informs that return type must be future', () {
        expect(
          collector.errors.firstOrNull?.message,
          'Return type must be a Future or a Stream.',
        );
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then no endpoint method definition is created.', () {
        var methods = endpointDefinitions.firstOrNull?.methods;
        expect(methods, isEmpty);
      });
    },
  );

  group(
    'Given an endpoint method that returns a Future missing defined type, '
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
        var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future hello(Session session, String name) async {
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

      test('then a validation error is reported.', () {
        expect(collector.errors, hasLength(1));
      });

      test(
        'then validation error informs that return type needs explicit type argument.',
        () {
          expect(
            collector.errors.first.message,
            'Use an explicit Future type argument. E.g. Future<String> or '
            'Future<dynamic>.',
          );
        },
      );

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then no endpoint method definition is created.', () {
        var methods = endpointDefinitions.firstOrNull?.methods;
        expect(methods, isEmpty);
      });
    },
  );

  group(
    'Given an endpoint method that returns a Stream missing defined type, '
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
        var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Stream hello(Session session, String name) async* {
    yield 'Hello';
    yield 'World';
  }
}
''');
        analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
        endpointDefinitions = await analyzer.analyze(
          collector: collector,
          models: StatefulAnalyzer(config, []).models,
        );
      });

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      group('then endpoint method definition', () {
        test('is a method stream definition.', () {
          var methodDefinition =
              endpointDefinitions.firstOrNull?.methods.firstOrNull;
          expect(methodDefinition, isA<MethodStreamDefinition>());
        });

        test('has dynamic stream return type.', () {
          var returnType =
              endpointDefinitions.firstOrNull?.methods.firstOrNull?.returnType;
          expect(returnType?.className, 'Stream');
          expect(returnType?.generics, hasLength(1));
          expect(returnType?.generics.firstOrNull?.className, 'dynamic');
        });
      });
    },
  );

  group(
    'Given an endpoint method that returns a Stream with nullable type, '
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
        var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Stream<String?> hello(Session session, String name) async* {
    yield 'Hello';
    yield 'World';
  }
}
''');
        analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
        endpointDefinitions = await analyzer.analyze(
          collector: collector,
          models: StatefulAnalyzer(config, []).models,
        );
      });

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      group('then endpoint method definition', () {
        test('is a method stream definition.', () {
          var methodDefinition =
              endpointDefinitions.firstOrNull?.methods.firstOrNull;
          expect(methodDefinition, isA<MethodStreamDefinition>());
        });

        test('has stream return type.', () {
          var returnType =
              endpointDefinitions.firstOrNull?.methods.firstOrNull?.returnType;
          expect(returnType?.className, 'Stream');
          expect(returnType?.generics, hasLength(1));
          expect(returnType?.generics.firstOrNull?.className, 'String');
          expect(returnType?.generics.firstOrNull?.nullable, isTrue);
        });
      });
    },
  );

  group(
    'Given an endpoint method that returns a Stream with dynamic type, '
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
        var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Stream<dynamic> hello(Session session, String name) async* {
    yield 'Hello';
    yield 'World';
  }
}
''');
        analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
        endpointDefinitions = await analyzer.analyze(
          collector: collector,
          models: StatefulAnalyzer(config, []).models,
        );
      });

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      group('then endpoint method definition', () {
        test('is a method stream definition.', () {
          var methodDefinition =
              endpointDefinitions.firstOrNull?.methods.firstOrNull;
          expect(methodDefinition, isA<MethodStreamDefinition>());
        });

        test('has dynamic stream return type.', () {
          var returnType =
              endpointDefinitions.firstOrNull?.methods.firstOrNull?.returnType;
          expect(returnType?.className, 'Stream');
          expect(returnType?.generics, hasLength(1));
          expect(returnType?.generics.firstOrNull?.className, 'dynamic');
        });
      });
    },
  );

  group(
    'Given an endpoint method with Stream parameter that returns a Future with nullable type, '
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
        var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String?> hello2(Session session, Stream<String> stream) async {
    return 'Hello \${await stream.first}';
  }
}
''');
        analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
        endpointDefinitions = await analyzer.analyze(
          collector: collector,
          models: StatefulAnalyzer(config, []).models,
        );
      });

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      group('then endpoint method definition', () {
        test('is a method stream definition.', () {
          var methodDefinition =
              endpointDefinitions.firstOrNull?.methods.firstOrNull;
          expect(methodDefinition, isA<MethodStreamDefinition>());
        });

        test('has future return type.', () {
          var returnType =
              endpointDefinitions.firstOrNull?.methods.firstOrNull?.returnType;
          expect(returnType?.className, 'Future');
          expect(returnType?.generics, hasLength(1));
          expect(returnType?.generics.firstOrNull?.className, 'String');
          expect(returnType?.generics.firstOrNull?.nullable, isTrue);
        });
      });
    },
  );

  group(
    'Given an endpoint method that returns a Future null type, when analyzed,',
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

class ExampleEndpoint extends Endpoint {
  Future<Null> hello(Session session, String name) async {
    return null;
  }
}
''');
        analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
        endpointDefinitions = await analyzer.analyze(
          collector: collector,
          models: StatefulAnalyzer(config, []).models,
        );
      });

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then endpoint method definition is created.', () {
        var methods = endpointDefinitions.firstOrNull?.methods;
        expect(methods, isNotEmpty);
      });
    },
  );

  group(
    'Given an endpoint method that returns a Future with dynamic type, '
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
        var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<dynamic> hello(Session session, String name) async {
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

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then the endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then the endpoint method definition is created.', () {
        var methods = endpointDefinitions.firstOrNull?.methods;
        expect(methods, isNotEmpty);
      });

      test(
        'then the endpoint method definition has the correct return type.',
        () {
          var returnType =
              endpointDefinitions.firstOrNull?.methods.firstOrNull?.returnType;
          expect(returnType, isNotNull);
          expect(returnType!.className, 'Future');
          expect(returnType.generics, hasLength(1));
          expect(returnType.generics.firstOrNull?.className, 'dynamic');
        },
      );
    },
  );

  group('Given a valid endpoint with private method, when analyzed,', () {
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
  Future<String> _hello(Session session, String name) async {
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

    test('then no validation errors are reported.', () {
      expect(collector.errors, isEmpty);
    });

    test('then endpoint definition is created.', () {
      expect(endpointDefinitions, hasLength(1));
    });

    test('then endpoint definition has does not have method defined.', () {
      var methods = endpointDefinitions.firstOrNull?.methods;
      expect(methods, isEmpty);
    });
  });

  group('Given a valid endpoint with static method, when analyzed,', () {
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
  static Future<String> hello(Session session, String name) async {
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

    test('then endpoint definition does not have method defined.', () {
      var methods = endpointDefinitions.firstOrNull?.methods;
      expect(methods, isEmpty);
    });
  });

  group(
    'Given a valid endpoint with static and instance methods, when analyzed,',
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

class ExampleEndpoint extends Endpoint {
  static Future<String> staticHelper(Session session, String name) async {
    return 'Hello \$name';
  }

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

      test('then endpoint definition has only the instance method.', () {
        var methods = endpointDefinitions.firstOrNull?.methods;
        expect(methods, hasLength(1));
        expect(methods?.firstOrNull?.name, 'hello');
      });
    },
  );

  group(
    'Given a valid endpoint with multiple methods defined, when analyzed,',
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

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }

  Future<String> world(Session session, String name) async {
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

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then endpoint definition has two methods defined.', () {
        var methods = endpointDefinitions.firstOrNull?.methods;
        expect(methods, hasLength(2));
      });

      test('then endpoint definition has expected method names.', () {
        var methods = endpointDefinitions.firstOrNull?.methods;
        expect(methods?.firstOrNull?.name, 'hello');
        expect(methods?.lastOrNull?.name, 'world');
      });
    },
  );

  group('Given a valid endpoint method with documentation, when analyzed,', () {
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
  /// This is a method comment.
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

    test('then no validation errors are reported.', () {
      expect(collector.errors, isEmpty);
    });

    test('then endpoint definition is created.', () {
      expect(endpointDefinitions, hasLength(1));
    });

    test('then endpoint definition method has expected documentation.', () {
      var documentation = endpointDefinitions
          .firstOrNull
          ?.methods
          .firstOrNull
          ?.documentationComment;
      expect(documentation, '/// This is a method comment.');
    });
  });

  group(
    'Given a valid endpoint method with {@macro} reference and template defined in same class,',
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

class BaseEndpoint extends Endpoint {
  /// {@template example.method.hello}
  /// This is the template documentation.
  /// It spans multiple lines.
  /// {@endtemplate}
  Future<String> templateMethod(Session session) async {
    return 'Template';
  }
}

class ExampleEndpoint extends Endpoint {
  /// {@macro example.method.hello}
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

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definitions are created.', () {
        expect(endpointDefinitions, hasLength(2));
      });

      test('then macro reference is resolved to template content.', () {
        var exampleEndpoint = endpointDefinitions.firstWhere(
          (e) => e.className == 'ExampleEndpoint',
        );
        var documentation =
            exampleEndpoint.methods.firstOrNull?.documentationComment;
        expect(
          documentation,
          '''/// This is the template documentation.
/// It spans multiple lines.''',
        );
      });

      test(
        'then template markers are stripped from template method documentation.',
        () {
          var baseEndpoint = endpointDefinitions.firstWhere(
            (e) => e.className == 'BaseEndpoint',
          );
          var documentation =
              baseEndpoint.methods.firstOrNull?.documentationComment;
          expect(
            documentation,
            '''/// This is the template documentation.
/// It spans multiple lines.''',
          );
        },
      );
    },
  );

  group(
    'Given a valid endpoint method with {@macro} reference but no matching template,',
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

class ExampleEndpoint extends Endpoint {
  /// {@macro nonexistent.template}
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

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then macro reference is kept as-is when not found.', () {
        var documentation = endpointDefinitions
            .firstOrNull
            ?.methods
            .firstOrNull
            ?.documentationComment;
        expect(documentation, '/// {@macro nonexistent.template}');
      });
    },
  );

  group(
    'Given a valid endpoint method with "@Deprecated(<string literal>)" annotation,',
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

class ExampleEndpoint extends Endpoint {
  @Deprecated('This method is deprecated.')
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

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then endpoint definition method has expected annotations.', () {
        var annotations =
            endpointDefinitions.firstOrNull?.methods.firstOrNull?.annotations;
        expect(annotations?.length, 1);
        expect(annotations![0].name, 'Deprecated');
        expect(annotations[0].arguments, ["'This method is deprecated.'"]);
        expect(
          annotations[0].methodCallAnalyzerIgnoreRule,
          'deprecated_member_use_from_same_package',
        );
      });
    },
  );

  group(
    'Given a valid endpoint method with "@Deprecated(<string const expr>)" annotation,',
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

const deprecatedMessage = 'is deprecated';

class ExampleEndpoint extends Endpoint {
  @Deprecated('This method \${deprecatedMessage}.')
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

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then endpoint definition method has expected annotations.', () {
        var annotations =
            endpointDefinitions.firstOrNull?.methods.firstOrNull?.annotations;
        expect(annotations?.length, 1);
        expect(annotations![0].name, 'Deprecated');
        expect(annotations[0].arguments, ["'This method is deprecated.'"]);
        expect(
          annotations[0].methodCallAnalyzerIgnoreRule,
          'deprecated_member_use_from_same_package',
        );
      });
    },
  );

  group('Given a valid endpoint method with "@deprecated" annotation,', () {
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
  @deprecated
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

    test('then no validation errors are reported.', () {
      expect(collector.errors, isEmpty);
    });

    test('then endpoint definition is created.', () {
      expect(endpointDefinitions, hasLength(1));
    });

    test('then endpoint definition method has expected annotations.', () {
      var annotations =
          endpointDefinitions.firstOrNull?.methods.firstOrNull?.annotations;
      expect(annotations?.length, 1);
      expect(annotations![0].name, 'deprecated');
      expect(annotations[0].arguments, null);
      expect(
        annotations[0].methodCallAnalyzerIgnoreRule,
        'deprecated_member_use_from_same_package',
      );
    });
  });

  group('Given an endpoint method with a void return type,', () {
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
  Future<void> hello(Session session) async {
    print('Hello world');
    return;
  }
}
''');
      analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
      endpointDefinitions = await analyzer.analyze(
        collector: collector,
        models: StatefulAnalyzer(config, []).models,
      );
    });

    test('then no validation errors are reported.', () {
      expect(collector.errors, isEmpty);
    });

    test('then endpoint definition is created.', () {
      expect(endpointDefinitions, hasLength(1));
    });

    test('then endpoint method definition is created.', () {
      expect(endpointDefinitions.firstOrNull?.methods, hasLength(1));
    });
  });

  group('Given an endpoint method with a record return type,', () {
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
  Future<(String, String)> hello(Session session) async {
    return ('Hello', 'World');
  }
}
''');
      analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
      endpointDefinitions = await analyzer.analyze(
        collector: collector,
        models: StatefulAnalyzer(config, []).models,
      );
    });

    test('then no validation errors are reported.', () {
      expect(collector.errors, isEmpty);
    });

    test('then endpoint definition is created.', () {
      expect(endpointDefinitions, hasLength(1));
    });

    group('then endpoint method definition', () {
      test('has expected name.', () {
        var name = endpointDefinitions.firstOrNull?.methods.firstOrNull?.name;
        expect(name, 'hello');
      });

      test('has no documentation.', () {
        var documentation = endpointDefinitions
            .firstOrNull
            ?.methods
            .firstOrNull
            ?.documentationComment;
        expect(documentation, isNull);
      });

      test('has expected return type.', () {
        var returnType =
            endpointDefinitions.firstOrNull?.methods.firstOrNull?.returnType;
        expect(returnType?.className, 'Future');
        expect(returnType?.generics, hasLength(1));
        expect(returnType?.generics.single.isRecordType, isTrue);
      });
    });
  });

  group('Given an endpoint method with a function as return type,', () {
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

typedef TestFunctionBuilder = String Function();

class ExampleEndpoint extends Endpoint {
  Future<TestFunctionBuilder> hello(Session session) async {
    return () => 'Hello world';
  }
}
''');
      analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
      endpointDefinitions = await analyzer.analyze(
        collector: collector,
        models: StatefulAnalyzer(config, []).models,
      );
    });

    test(
      'then a validation error is reported that the type is not supported.',
      () {
        expect(collector.errors, hasLength(1));
        expect(
          collector.errors.firstOrNull?.message,
          'The type "String Function()" is not a supported endpoint return type.',
        );
      },
    );

    test('then toString reports that the type is not supported.', () {
      //These RegEx patterns are used to match the error message because the output
      //is slightly different between Windows and macOS. Fox example, macOS outputs
      //╷ in the error message, while Windows outputs ,. This may be something to review
      var regexPattern = r'''Found 1 issue\.

Error on line 6, column 31 of .+: The type "String Function\(\)" is not a supported endpoint return type\.
.*6.*Future<TestFunctionBuilder> hello\(Session session\) async {
.*\^\^\^\^\^
.*''';

      var actual = collector.toString();

      expect(
        RegExp(regexPattern, multiLine: true, dotAll: true).hasMatch(actual),
        isTrue,
      );
    });

    test('then endpoint definition is created.', () {
      expect(endpointDefinitions, hasLength(1));
    });

    test('then endpoint method definition is not created.', () {
      expect(endpointDefinitions.firstOrNull?.methods, isEmpty);
    });
  });

  group(
    'Given valid endpoint with a single method marked as `@doNotGenerate`, '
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
        var endpointFile = File(path.join(testDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  @doNotGenerate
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

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then no methods are collected.', () {
        expect(
          endpointDefinitions.firstOrNull?.methods,
          isEmpty,
        );
      });
    },
  );

  group(
    'Given an endpoint method that has non serializable parameters after the first positional Session parameter, '
    'when analyzing,',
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

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, Object data) async {
    return 'Hello \$data';
  }
}
''');
        analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
        endpointDefinitions = await analyzer.analyze(
          collector: collector,
          models: StatefulAnalyzer(config, []).models,
        );
      });

      test('then a validation errors is reported.', () {
        expect(collector.errors, hasLength(1));
      });

      test(
        'then validation error informs that the non serializable parameter type is not supported',
        () {
          expect(
            collector.errors.firstOrNull?.message,
            'The type has an invalid datatype "Object". If this is a custom model, make sure it is added to config/generator.yaml so Serverpod can generate the necessary serialization code.',
          );
        },
      );

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then no endpoint method definition is created.', () {
        var methods = endpointDefinitions.firstOrNull?.methods;
        expect(methods, isEmpty);
      });
    },
  );

  group('Given an endpoint method with a non serializable model return type, '
      'when analyzing,', () {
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
  Future<Object> hello(Session session, String name) async {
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

    test('then a validation errors is reported.', () {
      expect(collector.errors, hasLength(1));
    });

    test(
      'then validation error informs that the non serializable parameter type is not supported',
      () {
        expect(
          collector.errors.firstOrNull?.message,
          'The return type has an invalid datatype "Object". If this is a custom model, make sure it is added to config/generator.yaml so Serverpod can generate the necessary serialization code.',
        );
      },
    );

    test('then endpoint definition is created.', () {
      expect(endpointDefinitions, hasLength(1));
    });

    test('then no endpoint method definition is created.', () {
      var methods = endpointDefinitions.firstOrNull?.methods;
      expect(methods, isEmpty);
    });
  });

  final exampleModelSource = ModelSourceBuilder().withYaml('''
class: Example
fields:
  name: String
''').build();

  group(
    'Given an endpoint method with a direct registered custom model return type, '
    'when analyzing,',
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

class Example {}

class ExampleEndpoint extends Endpoint {
  Future<Example> hello(Session session, String name) async {
    return Example();
  }
}
''');
        analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
        endpointDefinitions = await analyzer.analyze(
          collector: collector,
          models: StatefulAnalyzer(config, [exampleModelSource]).validateAll(),
        );
      });

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then endpoint method definition is created.', () {
        expect(endpointDefinitions.firstOrNull?.methods, hasLength(1));
      });

      test('then endpoint method definition has expected return type.', () {
        var returnType =
            endpointDefinitions.firstOrNull?.methods.firstOrNull?.returnType;
        expect(returnType?.className, 'Future');
        expect(returnType?.generics, hasLength(1));
        expect(returnType?.generics.firstOrNull?.className, 'Example');
      });
    },
  );

  group(
    'Given an endpoint method with a return type whose generic type argument is a registered custom model, '
    'when analyzing,',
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

class Example {}

class ExampleEndpoint extends Endpoint {
  Future<List<Example>> hello(Session session, String name) async {
    return [];
  }
}
''');
        analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
        endpointDefinitions = await analyzer.analyze(
          collector: collector,
          models: StatefulAnalyzer(config, [exampleModelSource]).validateAll(),
        );
      });

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then endpoint method definition is created.', () {
        expect(endpointDefinitions.firstOrNull?.methods, hasLength(1));
      });

      test('then endpoint method definition has expected return type.', () {
        var returnType =
            endpointDefinitions.firstOrNull?.methods.firstOrNull?.returnType;
        expect(returnType?.className, 'Future');
        expect(returnType?.generics, hasLength(1));
        expect(returnType?.generics.firstOrNull?.className, 'List');
        expect(
          returnType?.generics.firstOrNull?.generics.firstOrNull?.className,
          'Example',
        );
      });
    },
  );

  group(
    'Given an endpoint method with a map parameter whose value type is a registered custom model, '
    'when analyzing,',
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

class Example {}

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, Map<String, Example> data) async {
    return 'Hello';
  }
}
''');
        analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
        endpointDefinitions = await analyzer.analyze(
          collector: collector,
          models: StatefulAnalyzer(config, [exampleModelSource]).validateAll(),
        );
      });

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then endpoint method definition is created.', () {
        expect(endpointDefinitions.firstOrNull?.methods, hasLength(1));
      });

      test('then endpoint method definition has expected parameter type.', () {
        var parameterType = endpointDefinitions
            .firstOrNull
            ?.methods
            .firstOrNull
            ?.parameters
            .firstOrNull
            ?.type;
        expect(parameterType?.className, 'Map');
        expect(parameterType?.generics, hasLength(2));
        expect(parameterType?.generics.firstOrNull?.className, 'String');
        expect(parameterType?.generics.lastOrNull?.className, 'Example');
      });
    },
  );

  group(
    'Given an endpoint method with a parameter whose generic type argument is a registered custom model, '
    'when analyzing,',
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

class Example {}

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, List<Example> data) async {
    return 'Hello';
  }
}
''');
        analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
        endpointDefinitions = await analyzer.analyze(
          collector: collector,
          models: StatefulAnalyzer(config, [exampleModelSource]).validateAll(),
        );
      });

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then endpoint definition is created.', () {
        expect(endpointDefinitions, hasLength(1));
      });

      test('then endpoint method definition is created.', () {
        expect(endpointDefinitions.firstOrNull?.methods, hasLength(1));
      });

      test('then endpoint method definition has expected parameter type.', () {
        var parameterType = endpointDefinitions
            .firstOrNull
            ?.methods
            .firstOrNull
            ?.parameters
            .firstOrNull
            ?.type;
        expect(parameterType?.className, 'List');
        expect(parameterType?.generics, hasLength(1));
        expect(parameterType?.generics.firstOrNull?.className, 'Example');
      });
    },
  );

  group(
    'Given an endpoint method with a return type whose generic type argument is not serializable, '
    'when analyzing,',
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

class ExampleEndpoint extends Endpoint {
  Future<List<Object>> hello(Session session, String name) async {
    return [];
  }
}
''');
        analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
        endpointDefinitions = await analyzer.analyze(
          collector: collector,
          models: StatefulAnalyzer(config, []).models,
        );
      });

      test('then a validation error is reported.', () {
        expect(collector.errors, hasLength(1));
      });

      test(
        'then validation error informs that the nested return type is not supported',
        () {
          expect(
            collector.errors.firstOrNull?.message,
            'The return type has an invalid datatype "List". If this is a custom model, make sure it is added to config/generator.yaml so Serverpod can generate the necessary serialization code.',
          );
        },
      );

      test('then no endpoint method definition is created.', () {
        var methods = endpointDefinitions.firstOrNull?.methods;
        expect(methods, isEmpty);
      });
    },
  );

  group(
    'Given an endpoint method with a parameter whose generic type argument is not serializable, '
    'when analyzing,',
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

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, List<Object> data) async {
    return 'Hello \$data';
  }
}
''');
        analyzer = EndpointsAnalyzer(testDirectory, collection: collection);
        endpointDefinitions = await analyzer.analyze(
          collector: collector,
          models: StatefulAnalyzer(config, []).models,
        );
      });

      test('then a validation error is reported.', () {
        expect(collector.errors, hasLength(1));
      });

      test(
        'then validation error informs that the nested parameter type is not supported',
        () {
          expect(
            collector.errors.firstOrNull?.message,
            'The type has an invalid datatype "List". If this is a custom model, make sure it is added to config/generator.yaml so Serverpod can generate the necessary serialization code.',
          );
        },
      );

      test('then no endpoint method definition is created.', () {
        var methods = endpointDefinitions.firstOrNull?.methods;
        expect(methods, isEmpty);
      });
    },
  );
}
