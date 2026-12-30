import 'package:path/path.dart' as path;
import 'package:recase/recase.dart';
import 'package:serverpod_cli/analyzer.dart';
import 'package:serverpod_cli/src/generator/dart/client_code_generator.dart';
import 'package:test/test.dart';

import '../../../test_util/builders/endpoint_definition_builder.dart';
import '../../../test_util/builders/generator_config_builder.dart';
import '../../../test_util/builders/method_definition_builder.dart';
import '../../../test_util/builders/parameter_definition_builder.dart';
import '../../../test_util/builders/type_definition_builder.dart';

void main() {
  const projectName = 'example_project';
  final config = GeneratorConfigBuilder().withName(projectName).build();
  const generator = DartClientCodeGenerator();
  final expectedFileName = path.join(
    '..',
    'example_project_client',
    'lib',
    'src',
    'protocol',
    'client.dart',
  );

  group(
    'Given endpoint method parameters with default values when generating the client file',
    () {
      const endpointName = 'testing';
      late String generatedClient;

      setUpAll(() {
        var protocolDefinition = ProtocolDefinition(
          endpoints: [
            EndpointDefinitionBuilder()
                .withClassName('${endpointName.pascalCase}Endpoint')
                .withName(endpointName)
                .withMethods([
                  MethodDefinitionBuilder()
                      .withName('positionalMethodWithDefault')
                      .withParametersPositional([
                        ParameterDefinitionBuilder()
                            .withName('positional')
                            .withType(
                              TypeDefinitionBuilder()
                                  .withClassName('int')
                                  .build(),
                            )
                            .withDefaultValue('42')
                            .build(),
                      ])
                      .buildMethodCallDefinition(),
                  MethodDefinitionBuilder()
                      .withName('namedMethodWithDefaults')
                      .withParametersNamed([
                        ParameterDefinitionBuilder()
                            .withName('intWithDefaultValue')
                            .withType(
                              TypeDefinitionBuilder()
                                  .withClassName('int')
                                  .build(),
                            )
                            .withDefaultValue('42')
                            .build(),
                        ParameterDefinitionBuilder()
                            .withName('string')
                            .withType(
                              TypeDefinitionBuilder()
                                  .withClassName('String')
                                  .withNullable(true)
                                  .build(),
                            )
                            .withDefaultValue("'default'")
                            .build(),
                      ])
                      .buildMethodCallDefinition(),
                ])
                .build(),
          ],
          models: [],
          futureCalls: [],
        );

        generatedClient = generator.generateProtocolCode(
          protocolDefinition: protocolDefinition,
          config: config,
        )[expectedFileName]!;
      });

      test(
        'then optional positional parameters keep their default values.',
        () {
          expect(generatedClient, contains('[int positional = 42]'));
        },
      );

      test(
        'then non-nullable named parameters with defaults are not required.',
        () {
          expect(generatedClient, contains('int intWithDefaultValue = 42'));
          expect(
            generatedClient,
            isNot(contains('required int intWithDefaultValue')),
          );
        },
      );

      test('then nullable named parameters keep their default values.', () {
        expect(generatedClient, contains("String? string = 'default'"));
      });
    },
  );
}
