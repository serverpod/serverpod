import 'package:serverpod_cli/src/analyzer/models/stateful_analyzer.dart';
import 'package:serverpod_cli/src/generator/code_generation_collector.dart';
import 'package:test/test.dart';

import '../../../../../test_util/builders/generator_config_builder.dart';
import '../../../../../test_util/builders/model_source_builder.dart';

void main() {
  test(
    'Given a String foreign key referencing an integer primary key, '
    'when analyzing the parent relation, '
    'then the type mismatch is rejected.',
    () {
      final models = [
        ModelSourceBuilder().withFileName('child').withYaml('''
class: Child
table: child_table
fields:
  parentId: String, relation(parent=parent_table)
''').build(),
        ModelSourceBuilder().withFileName('parent').withYaml('''
class: Parent
table: parent_table
fields:
  id: int
''').build(),
      ];
      final collector = CodeGenerationCollector();

      StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        models,
        onErrorsCollector(collector),
      ).validateAll();

      expect(collector.errors.map((error) => error.message), [
        'The field "parentId" is of type "String" but reference field "id" '
            'on table "parent_table" is of type "int".',
      ]);
    },
  );

  test(
    'Given a DateTime foreign key referencing a String primary key, '
    'when analyzing the parent relation, '
    'then the type mismatch is rejected.',
    () {
      final models = [
        ModelSourceBuilder().withFileName('child').withYaml('''
class: Child
table: child_table
fields:
  parentId: DateTime, relation(parent=parent_table)
''').build(),
        ModelSourceBuilder().withFileName('parent').withYaml('''
class: Parent
table: parent_table
fields:
  id: String
''').build(),
      ];
      final collector = CodeGenerationCollector();

      StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        models,
        onErrorsCollector(collector),
      ).validateAll();

      expect(collector.errors.map((error) => error.message), [
        'The field "parentId" is of type "DateTime" but reference field "id" '
            'on table "parent_table" is of type "String".',
      ]);
    },
  );

  test(
    'Given a nullable String foreign key referencing a String primary key, '
    'when analyzing the parent relation, '
    'then the matching relation is accepted.',
    () {
      final models = [
        ModelSourceBuilder().withFileName('child').withYaml('''
class: Child
table: child_table
fields:
  parentId: String?, relation(parent=parent_table)
''').build(),
        ModelSourceBuilder().withFileName('parent').withYaml('''
class: Parent
table: parent_table
fields:
  id: String
''').build(),
      ];
      final collector = CodeGenerationCollector();

      StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        models,
        onErrorsCollector(collector),
      ).validateAll();

      expect(collector.errors, isEmpty);
    },
  );

  test(
    'Given a Duration foreign key referencing a Duration primary key, '
    'when analyzing the parent relation, '
    'then the matching relation is accepted.',
    () {
      final models = [
        ModelSourceBuilder().withFileName('child').withYaml('''
class: Child
table: child_table
fields:
  parentId: Duration, relation(parent=parent_table)
''').build(),
        ModelSourceBuilder().withFileName('parent').withYaml('''
class: Parent
table: parent_table
fields:
  id: Duration
''').build(),
      ];
      final collector = CodeGenerationCollector();

      StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        models,
        onErrorsCollector(collector),
      ).validateAll();

      expect(collector.errors, isEmpty);
    },
  );

  test(
    'Given a nullable integer foreign key referencing a UUID primary key, '
    'when analyzing the parent relation, '
    'then the existing ID types are checked for compatibility.',
    () {
      final models = [
        ModelSourceBuilder().withFileName('child').withYaml('''
class: Child
table: child_table
fields:
  parentId: int?, relation(parent=parent_table)
''').build(),
        ModelSourceBuilder().withFileName('parent').withYaml('''
class: Parent
table: parent_table
fields:
  id: UuidValue?, defaultPersist=random
''').build(),
      ];
      final collector = CodeGenerationCollector();

      StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        models,
        onErrorsCollector(collector),
      ).validateAll();

      expect(collector.errors.map((error) => error.message), [
        'The field "parentId" is of type "int" but reference field "id" '
            'on table "parent_table" is of type "UuidValue".',
      ]);
    },
  );

  test(
    'Given a nullable UUID foreign key referencing an implicit integer primary key, '
    'when analyzing the parent relation, '
    'then the existing ID types are checked for compatibility.',
    () {
      final models = [
        ModelSourceBuilder().withFileName('child').withYaml('''
class: Child
table: child_table
fields:
  parentId: UuidValue?, relation(parent=parent_table)
''').build(),
        ModelSourceBuilder().withFileName('parent').withYaml('''
class: Parent
table: parent_table
fields:
  name: String
''').build(),
      ];
      final collector = CodeGenerationCollector();

      StatefulAnalyzer(
        GeneratorConfigBuilder().build(),
        models,
        onErrorsCollector(collector),
      ).validateAll();

      expect(collector.errors.map((error) => error.message), [
        'The field "parentId" is of type "UuidValue" but reference field "id" '
            'on table "parent_table" is of type "int".',
      ]);
    },
  );
}
