import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:path/path.dart' as path;
import 'package:serverpod_cli/src/analyzer/dart/definitions.dart';
import 'package:serverpod_cli/src/analyzer/dart/future_calls_analyzer.dart';
import 'package:serverpod_cli/src/analyzer/models/stateful_analyzer.dart';
import 'package:serverpod_cli/src/generator/code_generation_collector.dart';
import 'package:serverpod_cli/src/util/analysis_helpers.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';
import 'package:test/test.dart';

import '../../../../test_util/builders/generator_config_builder.dart';
import '../../../../test_util/endpoint_validation_helpers.dart';
import '../../../../test_util/file_system_entity_helpers.dart';

final config = GeneratorConfigBuilder().build();
late Directory testProjectDirectory;
late AnalysisContextCollection collection;

void main() {
  setUpAll(() async {
    testProjectDirectory = Directory.systemTemp.createTempSync('cli_test_');
    await createTestEnvironment(testProjectDirectory);
    collection = createAnalysisContextCollection(testProjectDirectory);
  });

  tearDownAll(() async {
    await collection.dispose();
    await testProjectDirectory.deleteWithRetry(recursive: true);
  });

  group('Given a valid future call class, when analyzed,', () {
    var collector = CodeGenerationCollector();
    late Directory testDirectory;

    late List<FutureCallDefinition> futureCallDefinitions;
    late FutureCallsAnalyzer analyzer;
    setUpAll(() async {
      testDirectory = Directory(
        path.join(testProjectDirectory.path, const Uuid().v4()),
      );
      var futureCallFile = File(
        path.join(testDirectory.path, 'future_call.dart'),
      );
      futureCallFile.createSync(recursive: true);
      futureCallFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleFutureCall extends FutureCall {
  Future<void> hello(Session session, String name) async {
     session.log('Hello \$name');
  }
}
''');

      analyzer = FutureCallsAnalyzer(
        directory: testDirectory,
        collection: collection,
      );
      futureCallDefinitions = await analyzer.analyze(
        collector: collector,
        analyzedModels: StatefulAnalyzer(config, []).validateAll(),
      );
    });

    test('then no validation errors are reported.', () {
      expect(collector.errors, isEmpty);
    });

    test('then future call definition is created.', () {
      expect(futureCallDefinitions, hasLength(1));
    });

    group('then future call definition', () {
      test('has expected name.', () {
        var name = futureCallDefinitions.firstOrNull?.name;
        expect(name, 'example');
      });

      test('has no documentation.', () {
        var documentation =
            futureCallDefinitions.firstOrNull?.documentationComment;
        expect(documentation, isNull);
      });

      test('has expected class name.', () {
        var className = futureCallDefinitions.firstOrNull?.className;
        expect(className, 'ExampleFutureCall');
      });

      test('has a method defined.', () {
        var methods = futureCallDefinitions.firstOrNull?.methods;
        expect(methods, hasLength(1));
      });

      test('has expected filePath.', () {
        var filePath = futureCallDefinitions.firstOrNull?.filePath;
        expect(
          filePath,
          path.join(
            Directory.current.path,
            testDirectory.path,
            'future_call.dart',
          ),
        );
      });
    });
  });

  group('Given a valid future call with documentation, when analyzed,', () {
    var collector = CodeGenerationCollector();
    late Directory testDirectory;

    late List<FutureCallDefinition> futureCallDefinitions;
    late FutureCallsAnalyzer analyzer;
    setUpAll(() async {
      testDirectory = Directory(
        path.join(testProjectDirectory.path, const Uuid().v4()),
      );
      var futureCallFile = File(
        path.join(testDirectory.path, 'future_call.dart'),
      );
      futureCallFile.createSync(recursive: true);
      futureCallFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

/// This is an example future call.
class ExampleFutureCall extends FutureCall {
  Future<void> hello(Session session, String name) async {
    session.log('Hello \$name');
  }
}
''');

      analyzer = FutureCallsAnalyzer(
        directory: testDirectory,
        collection: collection,
      );
      futureCallDefinitions = await analyzer.analyze(
        collector: collector,
        analyzedModels: StatefulAnalyzer(config, []).validateAll(),
      );
    });

    test('then no validation errors are reported.', () {
      expect(collector.errors, isEmpty);
    });

    test('then future call definition is created.', () {
      expect(futureCallDefinitions, hasLength(1));
    });

    test('then future call definition has expected documentation.', () {
      var documentation =
          futureCallDefinitions.firstOrNull?.documentationComment;
      expect(documentation, '/// This is an example future call.');
    });
  });

  group(
    'Given a future call class that implements InvokableFutureCall,',
    () {
      var collector = CodeGenerationCollector();
      late Directory testDirectory;
      late List<FutureCallDefinition> futureCallDefinitions;
      late FutureCallsAnalyzer analyzer;
      setUpAll(() async {
        testDirectory = Directory(
          path.join(testProjectDirectory.path, const Uuid().v4()),
        );
        var futureCallFile = File(
          path.join(testDirectory.path, 'future_call.dart'),
        );
        futureCallFile.createSync(recursive: true);
        futureCallFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleFutureCall extends FutureCall implements InvokableFutureCall {
  @override
  Future<void> invoke(Session session, SerializableModel? object) async {
    session.log('\$object');
  }
}
''');

        analyzer = FutureCallsAnalyzer(
          directory: testDirectory,
          collection: collection,
        );
        futureCallDefinitions = await analyzer.analyze(
          collector: collector,
          analyzedModels: StatefulAnalyzer(config, []).validateAll(),
        );
      });

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then no future call definition is created.', () {
        expect(futureCallDefinitions, isEmpty);
      });
    },
  );

  group(
    'Given a dart class that does not inherit from FutureCall, when analyzed,',
    () {
      var collector = CodeGenerationCollector();
      late Directory testDirectory;
      late List<FutureCallDefinition> futureCallDefinitions;
      late FutureCallsAnalyzer analyzer;
      setUpAll(() async {
        testDirectory = Directory(
          path.join(testProjectDirectory.path, const Uuid().v4()),
        );
        var futureCallFile = File(
          path.join(testDirectory.path, 'future_call.dart'),
        );
        futureCallFile.createSync(recursive: true);
        futureCallFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleFutureCall {
  Future<String> hello(Session session, String name) async {
    session.log('Hello, \$name!');
  }
}
''');

        analyzer = FutureCallsAnalyzer(
          directory: testDirectory,
          collection: collection,
        );
        futureCallDefinitions = await analyzer.analyze(
          collector: collector,
          analyzedModels: StatefulAnalyzer(config, []).validateAll(),
        );
      });

      test('then no validation errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then no future call definition is created.', () {
        expect(futureCallDefinitions, isEmpty);
      });
    },
  );

  group(
    'Given same future call class definition in multiple files, when analyzed,',
    () {
      var collector = CodeGenerationCollector();
      late Directory testDirectory;
      late List<FutureCallDefinition> futureCallDefinitions;
      late FutureCallsAnalyzer analyzer;
      setUpAll(() async {
        testDirectory = Directory(
          path.join(testProjectDirectory.path, const Uuid().v4()),
        );
        var firstFutureCallFile = File(
          path.join(testDirectory.path, 'future_call.dart'),
        );
        firstFutureCallFile.createSync(recursive: true);
        firstFutureCallFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleFutureCall extends FutureCall {
  Future<void> hello(Session session, String name) async {
    session.log('Hello, \$name!');
  }
}
''');
        var secondFutureCallFile = File(
          path.join(testDirectory.path, 'future_call2.dart'),
        );
        secondFutureCallFile.createSync(recursive: true);
        secondFutureCallFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleFutureCall extends FutureCall {
  Future<void> hello(Session session, String name) async {
    session.log('Hello, \$name!');
  }
}
''');

        analyzer = FutureCallsAnalyzer(
          directory: testDirectory,
          collection: collection,
        );
        futureCallDefinitions = await analyzer.analyze(
          collector: collector,
          analyzedModels: StatefulAnalyzer(config, []).validateAll(),
        );
      });

      test('then two validation errors are reported.', () {
        expect(collector.errors, hasLength(2));
      });

      test(
        'then validation error explains that multiple future call definitions exist.',
        () {
          expect(
            collector.errors.firstOrNull?.message,
            'Multiple future call definitions for ExampleFutureCall exists. Please provide a unique name for each future call class.',
          );
        },
      );

      test('then no future call definition is created.', () {
        expect(futureCallDefinitions, isEmpty);
      });
    },
  );

  group(
    'Given future call classes whose generated property would be named withRetryPolicy,'
    'when analyzed,',
    () {
      var collector = CodeGenerationCollector();
      late List<FutureCallDefinition> futureCallDefinitions;

      setUpAll(() async {
        var testDirectory = Directory(
          path.join(testProjectDirectory.path, const Uuid().v4()),
        );
        File(path.join(testDirectory.path, 'future_calls.dart'))
          ..createSync(recursive: true)
          ..writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class WithRetryPolicy extends FutureCall {
  Future<void> run(Session session) async {}
}

class WithRetryPolicyFutureCall extends FutureCall {
  Future<void> run(Session session) async {}
}
''');

        var analyzer = FutureCallsAnalyzer(directory: testDirectory);
        futureCallDefinitions = await analyzer.analyze(
          collector: collector,
          analyzedModels: StatefulAnalyzer(config, []).validateAll(),
        );
      });

      test(
        'then a validation error is reported for each of them.',
        () {
          expect(
            collector.errors.map((error) => error.message),
            unorderedEquals([
              'The future call WithRetryPolicy would be scheduled through a '
                  'property named withRetryPolicy, which clashes with the '
                  'method used to set a retry policy. Please rename the class.',
              'The future call WithRetryPolicyFutureCall would be scheduled '
                  'through a property named withRetryPolicy, which clashes '
                  'with the method used to set a retry policy. Please rename '
                  'the class.',
            ]),
          );
        },
      );

      test(
        'then no future call definition is created.',
        () {
          expect(futureCallDefinitions, isEmpty);
        },
      );
    },
  );

  group(
    'Given an abstract future call class whose name would give a property named withRetryPolicy,'
    'when analyzed,',
    () {
      var collector = CodeGenerationCollector();

      setUpAll(() async {
        var testDirectory = Directory(
          path.join(testProjectDirectory.path, const Uuid().v4()),
        );
        File(path.join(testDirectory.path, 'future_calls.dart'))
          ..createSync(recursive: true)
          ..writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

abstract class WithRetryPolicy extends FutureCall {
  Future<void> run(Session session) async {}
}
''');

        var analyzer = FutureCallsAnalyzer(directory: testDirectory);
        await analyzer.analyze(
          collector: collector,
          analyzedModels: StatefulAnalyzer(config, []).validateAll(),
        );
      });

      test(
        'then no validation error is reported.',
        () {
          expect(collector.errors, isEmpty);
        },
      );
    },
  );
}
