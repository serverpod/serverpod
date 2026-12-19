import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:path/path.dart' as path;
import 'package:serverpod_cli/src/analyzer/dart/endpoints_analyzer.dart';
import 'package:serverpod_cli/src/generator/code_generation_collector.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';
import 'package:test/test.dart';

import '../../../../test_util/endpoint_validation_helpers.dart';
import '../../../../test_util/file_system_entity_helpers.dart';

late Directory testProjectDirectory;
late AnalysisContextCollection collection;

void main() {
  setUpAll(() async {
    testProjectDirectory = Directory.systemTemp.createTempSync('cli_test_');
    await createTestEnvironment(testProjectDirectory);
    collection = await createCachedAnalysisContextCollection(
      testProjectDirectory,
    );
  });

  tearDownAll(() async {
    await collection.dispose();
    await testProjectDirectory.deleteWithRetry(recursive: true);
  });

  group('Given an empty tracked and analyzed directory,', () {
    late Directory trackedDirectory;

    late EndpointsAnalyzer analyzer;
    setUpAll(() async {
      trackedDirectory = Directory(
        path.join(testProjectDirectory.path, const Uuid().v4()),
      );
      analyzer = EndpointsAnalyzer(trackedDirectory, collection: collection);
      await analyzer.analyze(collector: CodeGenerationCollector());
    });

    test('when the file context is updated with a file without an endpoint '
        'definition in the tracked directory'
        'then false is returned.', () async {
      var emptyFile = File(path.join(trackedDirectory.path, 'empty_file.dart'));
      emptyFile.createSync(recursive: true);
      emptyFile.writeAsStringSync('');

      await expectLater(
        analyzer.updateFileContexts({emptyFile.path}),
        completion(false),
      );
    });

    test('when the file context is updated with an endpoint file outside '
        'of the tracked directory '
        'then false is returned.', () async {
      var endpointFile = File(
        path.join(testProjectDirectory.path, 'endpoint.dart'),
      );
      endpointFile.createSync(recursive: true);
      endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }
}
''');

      await expectLater(
        analyzer.updateFileContexts({endpointFile.path}),
        completion(false),
      );
    });

    test('when the file context is updated with a new endpoint file in the '
        'tracked directory '
        'then true is returned.', () async {
      var endpointFile = File(
        path.join(trackedDirectory.path, 'endpoint.dart'),
      );
      endpointFile.createSync(recursive: true);
      endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }
}
''');

      await expectLater(
        analyzer.updateFileContexts({endpointFile.path}),
        completion(true),
      );
    });
  });
  group('Given a tracked and analyzed directory with valid endpoint file,', () {
    late Directory trackedDirectory;

    late File endpointFile;
    late EndpointsAnalyzer analyzer;
    setUpAll(() async {
      trackedDirectory = Directory(
        path.join(testProjectDirectory.path, const Uuid().v4()),
      );
      endpointFile = File(path.join(trackedDirectory.path, 'endpoint.dart'));
      endpointFile.createSync(recursive: true);
      endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }
}
''');
      analyzer = EndpointsAnalyzer(trackedDirectory, collection: collection);
      await analyzer.analyze(collector: CodeGenerationCollector());
    });

    test('when the file context is updated with the removal of the tracked '
        'endpoint file '
        'then true is returned.', () async {
      endpointFile.deleteSync();

      await expectLater(
        analyzer.updateFileContexts({endpointFile.path}),
        completion(true),
      );
    });

    test('when the file context is updated with the update of the endpoint '
        'file in the tracked folder '
        'then true is returned.', () async {
      endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> goodbye(Session session, String name) async {
    return 'Goodbye \$name';
  }
}
''');

      await expectLater(
        analyzer.updateFileContexts({endpointFile.path}),
        completion(true),
      );
    });

    test('when the file context is updated with a non endpoint file '
        'then false is returned.', () async {
      var nonEndpointFile = File(
        path.join(trackedDirectory.path, 'non_endpoint.dart'),
      );
      nonEndpointFile.createSync(recursive: true);
      nonEndpointFile.writeAsStringSync('''
class ExampleClass {}
''');

      await expectLater(
        analyzer.updateFileContexts({nonEndpointFile.path}),
        completion(false),
      );
    });

    test('when the file context is updated with a new endpoint file '
        'then true is returned.', () async {
      var newEndpointFile = File(
        path.join(trackedDirectory.path, 'new_endpoint.dart'),
      );
      newEndpointFile.createSync(recursive: true);
      newEndpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class NewEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  });
}
''');

      await expectLater(
        analyzer.updateFileContexts({newEndpointFile.path}),
        completion(true),
      );
    });
  });

  group(
    'Given a tracked and analyzed directory with valid non-endpoint file,',
    () {
      late Directory trackedDirectory;

      late File trackedFile;
      late EndpointsAnalyzer analyzer;
      setUpAll(() async {
        trackedDirectory = Directory(
          path.join(testProjectDirectory.path, const Uuid().v4()),
        );
        trackedFile = File(path.join(trackedDirectory.path, 'tracked.dart'));
        trackedFile.createSync(recursive: true);
        trackedFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleClass {
  Future<String> hello(String name) async {
    return 'Hello \$name';
  }
}
''');
        analyzer = EndpointsAnalyzer(trackedDirectory, collection: collection);
        await analyzer.analyze(collector: CodeGenerationCollector());
      });

      test('when the file context is updated with an endpoint definition added '
          'to the tracked file '
          'then true is returned.', () async {
        trackedFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }
}
''');

        await expectLater(
          analyzer.updateFileContexts({trackedFile.path}),
          completion(true),
        );
      });
    },
  );

  group(
    'Given a tracked and analyzed directory with invalid dart endpoint file,',
    () {
      late Directory trackedDirectory;

      late File endpointFile;
      late EndpointsAnalyzer analyzer;
      setUpAll(() async {
        trackedDirectory = Directory(
          path.join(testProjectDirectory.path, const Uuid().v4()),
        );
        endpointFile = File(path.join(trackedDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        // Class is missing closing brackets
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }
''');
        analyzer = EndpointsAnalyzer(trackedDirectory, collection: collection);
        await analyzer.analyze(collector: CodeGenerationCollector());
      });

      test('when the file context is updated with a valid endpoint definition '
          'added to the tracked file '
          'then true is returned.', () async {
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }
}
''');

        await expectLater(
          analyzer.updateFileContexts({endpointFile.path}),
          completion(true),
        );
      });
    },
  );

  group(
    'Given a tracked and analyzed directory with a persistently invalid dart endpoint file,',
    () {
      late Directory trackedDirectory;

      late EndpointsAnalyzer analyzer;
      setUpAll(() async {
        trackedDirectory = Directory(
          path.join(testProjectDirectory.path, const Uuid().v4()),
        );
        var endpointFile = File(
          path.join(trackedDirectory.path, 'endpoint.dart'),
        );
        endpointFile.createSync(recursive: true);
        // Class is missing closing brackets
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }
''');
        analyzer = EndpointsAnalyzer(trackedDirectory, collection: collection);
        await analyzer.analyze(collector: CodeGenerationCollector());
      });

      test(
        'when the file context is updated with an unrelated non-endpoint file while the error persists '
        'then false is returned.',
        () async {
          // Regression: a persistent error must not turn every unrelated change
          // into a regeneration, or watch mode loops forever (each generation
          // touches generated files, whose events regenerate again).
          var nonEndpointFile = File(
            path.join(trackedDirectory.path, 'helper.dart'),
          );
          nonEndpointFile.createSync(recursive: true);
          nonEndpointFile.writeAsStringSync('''
class HelperClass {}
''');

          await expectLater(
            analyzer.updateFileContexts({nonEndpointFile.path}),
            completion(false),
          );
        },
      );
    },
  );

  group(
    'Given a tracked and analyzed endpoint file that depends on an invalid dart file,',
    () {
      late Directory trackedDirectory;

      late File invalidDartFile;
      late EndpointsAnalyzer analyzer;
      setUpAll(() async {
        trackedDirectory = Directory(
          path.join(testProjectDirectory.path, const Uuid().v4()),
        );
        var endpointFile = File(
          path.join(trackedDirectory.path, 'endpoint.dart'),
        );
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';
import 'invalid_dart.dart';

class ExampleClass extends Endpoint {
  Future<String> hello(Session session, String name) async {
    InvalidClass example = InvalidClass();
    return 'Hello \$name';
  }
}
''');
        invalidDartFile = File(
          path.join(trackedDirectory.path, 'invalid_dart.dart'),
        );
        invalidDartFile.createSync(recursive: true);
        // Class keyword is combined with class name
        invalidDartFile.writeAsStringSync('''
classInvalidClass {}
''');
        analyzer = EndpointsAnalyzer(trackedDirectory, collection: collection);
        await analyzer.analyze(collector: CodeGenerationCollector());
      });

      test(
        'when the file context is updated with a fix for the invalid dart file '
        'then true is returned.',
        () async {
          invalidDartFile.writeAsStringSync('''
class InvalidClass {}
''');

          await expectLater(
            analyzer.updateFileContexts({invalidDartFile.path}),
            completion(true),
          );
        },
      );
    },
  );

  group(
    'Given an analyzed endpoint file cached under its real-cased path,',
    () {
      late Directory trackedDirectory;
      late File endpointFile;
      late EndpointsAnalyzer analyzer;
      setUpAll(() async {
        trackedDirectory = Directory(
          path.join(testProjectDirectory.path, const Uuid().v4()),
        );
        endpointFile = File(path.join(trackedDirectory.path, 'endpoint.dart'));
        endpointFile.createSync(recursive: true);
        endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }
}
''');
        analyzer = EndpointsAnalyzer(trackedDirectory, collection: collection);
        await analyzer.analyze(collector: CodeGenerationCollector());
      });

      test(
        'when the file context is updated with the same file under a '
        'differently cased path '
        'then it is re-analyzed as the same endpoint file.',
        () async {
          // The file watcher canonicalizes paths, which lowercases them on
          // Windows. The analyzer must not treat that as a second file.
          endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }

  Future<String> goodbye(Session session, String name) async {
    return 'Goodbye \$name';
  }
}
''');
          var changedPath = path.canonicalize(endpointFile.path);
          await expectLater(
            analyzer.updateFileContexts({changedPath}),
            completion(true),
          );

          var collector = CodeGenerationCollector();
          var definitions = await analyzer.analyze(
            collector: collector,
            models: [],
            changedFiles: {changedPath},
          );

          expect(collector.errors, isEmpty);
          expect(definitions, hasLength(1));
          expect(definitions.single.filePath, endpointFile.path);
          expect(
            definitions.single.methods.map((m) => m.name),
            containsAll(['hello', 'goodbye']),
          );
        },
      );
    },
  );

  group(
    'Given a tracked and analyzed directory with a base class extending Endpoint',
    () {
      late Directory trackedDirectory;
      late EndpointsAnalyzer analyzer;
      setUpAll(() async {
        trackedDirectory = Directory(
          path.join(testProjectDirectory.path, const Uuid().v4()),
        );
        var baseFile = File(path.join(trackedDirectory.path, 'base.dart'));
        baseFile.createSync(recursive: true);
        baseFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

abstract class BaseApi extends Endpoint {}
''');
        analyzer = EndpointsAnalyzer(trackedDirectory, collection: collection);
        await analyzer.analyze(collector: CodeGenerationCollector());
      });

      test(
        'when the file context is updated with a new file whose class only extends the base class '
        'then true is returned.',
        () async {
          var endpointFile = File(
            path.join(trackedDirectory.path, 'indirect_endpoint.dart'),
          );
          endpointFile.createSync(recursive: true);
          endpointFile.writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

import 'base.dart';

class IndirectApi extends BaseApi {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }
}
''');

          await expectLater(
            analyzer.updateFileContexts({endpointFile.path}),
            completion(true),
          );
        },
      );

      test(
        'when the file context is updated with a new file that only mentions extending the base class in a comment '
        'then false is returned.',
        () async {
          var commentFile = File(
            path.join(trackedDirectory.path, 'base_comment.dart'),
          );
          commentFile.createSync(recursive: true);
          commentFile.writeAsStringSync('''
import 'base.dart';

// class CommentedApi extends BaseApi {}

/// Helper for a class that extends BaseApi, see [BaseApi].
class HelperClass {}
''');

          await expectLater(
            analyzer.updateFileContexts({commentFile.path}),
            completion(false),
          );
        },
      );

      test(
        'when the file context is updated with a new file that only mentions extending Endpoint in a comment '
        'then false is returned.',
        () async {
          var commentFile = File(
            path.join(trackedDirectory.path, 'comment.dart'),
          );
          commentFile.createSync(recursive: true);
          commentFile.writeAsStringSync('''
/// Helper for a class that extends Endpoint.
class HelperClass {}
''');

          await expectLater(
            analyzer.updateFileContexts({commentFile.path}),
            completion(false),
          );
        },
      );
    },
  );

  group(
    'Given an analyzed directory with an endpoint file and a plain file',
    () {
      late Directory trackedDirectory;
      late EndpointsAnalyzer analyzer;
      setUpAll(() async {
        trackedDirectory = Directory(
          path.join(testProjectDirectory.path, const Uuid().v4()),
        );
        File(path.join(trackedDirectory.path, 'declaring.dart'))
          ..createSync(recursive: true)
          ..writeAsStringSync('''
import 'package:serverpod/serverpod.dart';

class ExampleEndpoint extends Endpoint {
  Future<String> hello(Session session, String name) async {
    return 'Hello \$name';
  }
}
''');
        File(path.join(trackedDirectory.path, 'plain.dart'))
          ..createSync(recursive: true)
          ..writeAsStringSync('''
class HelperClass {}
''');
        analyzer = EndpointsAnalyzer(trackedDirectory, collection: collection);
        await analyzer.analyze(collector: CodeGenerationCollector());
      });

      test(
        'when asked for its endpoint files '
        'then only the declaring file is reported.',
        () {
          expect(analyzer.endpointFiles, [
            path.join(trackedDirectory.path, 'declaring.dart'),
          ]);
        },
      );
    },
  );
}
