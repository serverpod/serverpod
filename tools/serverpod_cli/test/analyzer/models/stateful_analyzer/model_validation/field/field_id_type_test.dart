import 'package:serverpod_cli/src/analyzer/code_analysis_collector.dart';
import 'package:serverpod_cli/src/analyzer/models/definitions.dart';
import 'package:serverpod_cli/src/analyzer/models/stateful_analyzer.dart';
import 'package:serverpod_cli/src/generator/code_generation_collector.dart';
import 'package:serverpod_cli/src/util/model_helper.dart';
import 'package:test/test.dart';

import '../../../../../test_util/builders/generator_config_builder.dart';
import '../../../../../test_util/builders/model_source_builder.dart';

const _timestampCollisionMessage =
    'The "now" default does not guarantee unique IDs. Batched inserts '
    'can collide, and PostgreSQL database defaults reuse the same '
    'timestamp within a transaction. Use distinct caller-supplied timestamps '
    'or change the ID type to UuidValue with a random or random_v7 default.';

void main() {
  group('Given a class with a table defined and no id field,', () {
    late CodeGenerationCollector collector;
    late ModelClassDefinition definition;
    late List<ModelSource> sources;

    setUpAll(() {
      sources = [
        ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  name: String
''').build(),
      ];
      collector = CodeGenerationCollector();
    });

    group('when analyzing the model,', () {
      setUpAll(() {
        final definitions = StatefulAnalyzer(
          GeneratorConfigBuilder().build(),
          sources,
          onErrorsCollector(collector),
        ).validateAll();
        definition = definitions.single as ModelClassDefinition;
      });

      test('then no errors are reported.', () {
        expect(collector.errors, isEmpty);
      });

      test('then an id field is added first in the generated model.', () {
        expect(definition.fields.first.name, 'id');
      });

      test('then the id type is "int".', () {
        expect(definition.fields.first.type.className, 'int');
      });

      test('then the id type is nullable.', () {
        expect(definition.fields.first.type.nullable, true);
      });

      test('then the default model value is null.', () {
        expect(definition.fields.first.defaultModelValue, isNull);
      });

      test('then the default persist is "serial".', () {
        expect(definition.fields.first.defaultPersistValue, defaultIntSerial);
      });
    });
  });

  test(
    'Given a table with a nullable integer ID without an explicit default, '
    'when analyzing the model, '
    'then the ID type and defaults are preserved.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: int?
''').build();
      final collector = CodeGenerationCollector();

      final definitions = StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();
      final model = definitions.single as ModelClassDefinition;

      expect(collector.errors, isEmpty);
      expect(model.idField.type.className, 'int');
      expect(model.idField.type.nullable, true);
      expect(model.idField.defaultPersistValue, 'serial');
      expect(model.idField.defaultModelValue, isNull);
    },
  );

  test(
    'Given a table with a required integer ID without a default, '
    'when analyzing the model, '
    'then the ID type and defaults are preserved.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: int
''').build();
      final collector = CodeGenerationCollector();

      final definitions = StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();
      final model = definitions.single as ModelClassDefinition;

      expect(collector.errors, isEmpty);
      expect(model.idField.type.className, 'int');
      expect(model.idField.type.nullable, false);
      expect(model.idField.defaultPersistValue, isNull);
      expect(model.idField.defaultModelValue, isNull);
    },
  );

  test(
    'Given a table with a required UUID ID without a default, '
    'when analyzing the model, '
    'then the ID type and defaults are preserved.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: UuidValue
''').build();
      final collector = CodeGenerationCollector();

      final definitions = StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();
      final model = definitions.single as ModelClassDefinition;

      expect(collector.errors, isEmpty);
      expect(model.idField.type.className, 'UuidValue');
      expect(model.idField.type.nullable, false);
      expect(model.idField.defaultPersistValue, isNull);
      expect(model.idField.defaultModelValue, isNull);
    },
  );

  test(
    'Given a table with a required String ID without a default, '
    'when analyzing the model, '
    'then the ID type and defaults are preserved.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: String
''').build();
      final collector = CodeGenerationCollector();

      final definitions = StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();
      final model = definitions.single as ModelClassDefinition;

      expect(collector.errors, isEmpty);
      expect(model.idField.type.className, 'String');
      expect(model.idField.type.nullable, false);
      expect(model.idField.defaultPersistValue, isNull);
      expect(model.idField.defaultModelValue, isNull);
    },
  );

  test(
    'Given a table with a required DateTime ID without a default, '
    'when analyzing the model, '
    'then the ID type and defaults are preserved.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: DateTime
''').build();
      final collector = CodeGenerationCollector();

      final definitions = StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();
      final model = definitions.single as ModelClassDefinition;

      expect(collector.errors, isEmpty);
      expect(model.idField.type.className, 'DateTime');
      expect(model.idField.type.nullable, false);
      expect(model.idField.defaultPersistValue, isNull);
      expect(model.idField.defaultModelValue, isNull);
    },
  );

  test(
    'Given a table with a required Duration ID without a default, '
    'when analyzing the model, '
    'then the ID type and defaults are preserved.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: Duration
''').build();
      final collector = CodeGenerationCollector();

      final definitions = StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();
      final model = definitions.single as ModelClassDefinition;

      expect(collector.errors, isEmpty);
      expect(model.idField.type.className, 'Duration');
      expect(model.idField.type.nullable, false);
      expect(model.idField.defaultPersistValue, isNull);
      expect(model.idField.defaultModelValue, isNull);
    },
  );

  test(
    'Given a table with a nullable UUID ID with a random generator, '
    'when analyzing the model, '
    'then the ID type and defaults are preserved.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: UuidValue?, defaultPersist=random
''').build();
      final collector = CodeGenerationCollector();

      final definitions = StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();
      final model = definitions.single as ModelClassDefinition;

      expect(collector.errors, isEmpty);
      expect(model.idField.type.className, 'UuidValue');
      expect(model.idField.type.nullable, true);
      expect(model.idField.defaultPersistValue, 'random');
      expect(model.idField.defaultModelValue, isNull);
    },
  );

  test(
    'Given a table with a required UUID ID with a random_v7 generator, '
    'when analyzing the model, '
    'then the ID type and defaults are preserved.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: UuidValue, defaultModel=random_v7
''').build();
      final collector = CodeGenerationCollector();

      final definitions = StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();
      final model = definitions.single as ModelClassDefinition;

      expect(collector.errors, isEmpty);
      expect(model.idField.type.className, 'UuidValue');
      expect(model.idField.type.nullable, false);
      expect(model.idField.defaultPersistValue, 'random_v7');
      expect(model.idField.defaultModelValue, 'random_v7');
    },
  );

  test(
    'Given a table with a nullable DateTime ID with a database now generator, '
    'when analyzing the model, '
    'then the generator is accepted with a timestamp collision diagnostic.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: DateTime?, defaultPersist=now
''').build();
      final collector = CodeGenerationCollector();

      final definitions = StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();
      final model = definitions.single as ModelClassDefinition;

      expect(collector.hasSevereErrors, isFalse);
      expect(collector.errors.single.message, _timestampCollisionMessage);
      expect(
        (collector.errors.single as SourceSpanSeverityException).severity,
        SourceSpanSeverity.info,
      );
      expect(model.idField.type.className, 'DateTime');
      expect(model.idField.type.nullable, true);
      expect(model.idField.defaultPersistValue, 'now');
      expect(model.idField.defaultModelValue, isNull);
    },
  );

  test(
    'Given a table with a required DateTime ID with a model now generator, '
    'when analyzing the model, '
    'then the generator is accepted with a timestamp collision diagnostic.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: DateTime, defaultModel=now
''').build();
      final collector = CodeGenerationCollector();

      final definitions = StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();
      final model = definitions.single as ModelClassDefinition;

      expect(collector.hasSevereErrors, isFalse);
      expect(collector.errors.single.message, _timestampCollisionMessage);
      expect(
        (collector.errors.single as SourceSpanSeverityException).severity,
        SourceSpanSeverity.info,
      );
      expect(model.idField.type.className, 'DateTime');
      expect(model.idField.type.nullable, false);
      expect(model.idField.defaultPersistValue, 'now');
      expect(model.idField.defaultModelValue, 'now');
    },
  );

  test(
    'Given a table inheriting a DateTime ID with a now generator, '
    'when analyzing the models, '
    'then the collision diagnostic does not prevent generation.',
    () {
      final sources = [
        ModelSourceBuilder().withFileName('parent').withYaml('''
class: Parent
fields:
  id: DateTime, defaultModel=now
''').build(),
        ModelSourceBuilder().withFileName('child').withYaml('''
class: Child
extends: Parent
table: child
''').build(),
      ];
      final collector = CodeGenerationCollector();

      final definitions = StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        sources,
        onErrorsCollector(collector),
      ).validateAll();

      expect(definitions, hasLength(2));
      expect(collector.hasSevereErrors, isFalse);
      expect(
        collector.errors.single.message,
        'The inherited "id" field: $_timestampCollisionMessage',
      );
      expect(
        (collector.errors.single as SourceSpanSeverityException).severity,
        SourceSpanSeverity.info,
      );
    },
  );

  test(
    'Given a nullable UuidValue ID without a default, '
    'when analyzing the model, '
    'then a missing default error is reported.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: UuidValue?
''').build();
      final collector = CodeGenerationCollector();

      StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();

      expect(collector.errors, hasLength(1));
      expect(
        collector.errors.single.message,
        'The type "UuidValue" must have a default value. Use either the '
        '"defaultModel" key or the "defaultPersist" key to set it.',
      );
    },
  );

  test(
    'Given a nullable String ID without a default, '
    'when analyzing the model, '
    'then the diagnostic explains that the ID must be non-nullable.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: String?
''').build();
      final collector = CodeGenerationCollector();

      StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();

      expect(collector.errors, hasLength(1));
      expect(
        collector.errors.single.message,
        'The id type "String" has no default generator and must be non-nullable. '
        'Remove the "?" operator (e.g. id: String).',
      );
    },
  );

  test(
    'Given a nullable DateTime ID without a default, '
    'when analyzing the model, '
    'then a missing default error is reported.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: DateTime?
''').build();
      final collector = CodeGenerationCollector();

      StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();

      expect(collector.errors, hasLength(1));
      expect(
        collector.errors.single.message,
        'The type "DateTime" must have a default value. Use either the '
        '"defaultModel" key or the "defaultPersist" key to set it.',
      );
    },
  );

  test(
    'Given a nullable Duration ID without a default, '
    'when analyzing the model, '
    'then the diagnostic explains that the ID must be non-nullable.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: Duration?
''').build();
      final collector = CodeGenerationCollector();

      StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();

      expect(collector.errors, hasLength(1));
      expect(
        collector.errors.single.message,
        'The id type "Duration" has no default generator and must be non-nullable. '
        'Remove the "?" operator (e.g. id: Duration).',
      );
    },
  );

  test(
    'Given a String ID with a literal String default, '
    'when analyzing the model, '
    'then the constant default is rejected.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: String, defaultModel='constant'
''').build();
      final collector = CodeGenerationCollector();

      StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();

      expect(collector.errors, hasLength(1));
      expect(
        collector.errors.single.message,
        'The default value "\'constant\'" is not supported for the id type '
        '"String". This type does not support default generators.',
      );
    },
  );

  test(
    'Given a DateTime ID with a literal DateTime default, '
    'when analyzing the model, '
    'then the constant default is rejected.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: DateTime, defaultModel=2026-01-01T00:00:00.000Z
''').build();
      final collector = CodeGenerationCollector();

      StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();

      expect(collector.errors, hasLength(1));
      expect(
        collector.errors.single.message,
        'The default value "2026-01-01T00:00:00.000Z" is not supported for the id type '
        '"DateTime". Valid options are: "now".',
      );
    },
  );

  test(
    'Given a Duration ID with a literal Duration default, '
    'when analyzing the model, '
    'then the constant default is rejected.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
table: example
fields:
  id: Duration, defaultModel=1d
''').build();
      final collector = CodeGenerationCollector();

      StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();

      expect(collector.errors, hasLength(1));
      expect(
        collector.errors.single.message,
        'The default value "1d" is not supported for the id type '
        '"Duration". This type does not support default generators.',
      );
    },
  );

  test(
    'Given a class without a table, '
    'when analyzing the model, '
    'then no ID field is added.',
    () {
      final source = ModelSourceBuilder().withYaml('''
class: Example
fields:
  name: String
''').build();
      final collector = CodeGenerationCollector();

      final definitions = StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        [source],
        onErrorsCollector(collector),
      ).validateAll();

      expect(collector.errors, isEmpty);
      expect(
        (definitions.single as ClassDefinition).fields.single.name,
        'name',
      );
    },
  );
}
