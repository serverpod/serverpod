import 'package:serverpod_cli/src/commands/create.dart';
import 'package:test/test.dart';

import '../test_util/resolve_command_config.dart';

void main() {
  group('Given a create command', () {
    late CreateCommand command;

    setUp(() {
      command = CreateCommand();
    });

    test('when resolving the configuration with a valid --org '
        'then the org is resolved without errors', () {
      final config = resolveCommandConfig(command.options, [
        'my_project',
        '--org',
        'com.example',
      ]);

      expect(config.errors, isEmpty);
      expect(config.optionalValue(CreateOption.org), 'com.example');
    });

    test('when resolving the configuration with a malformed --org '
        'then an error is reported', () {
      final config = resolveCommandConfig(command.options, [
        'my_project',
        '--org',
        'com.1example',
      ]);

      expect(
        config.errors,
        contains(contains('organization must be dot-separated segments')),
      );
    });
  });
}
