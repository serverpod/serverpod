import 'package:serverpod_cli/src/commands/setup.dart';
import 'package:test/test.dart';

import '../../test_util/resolve_command_config.dart';

void main() {
  group('Given a SetupCommand,', () {
    late SetupCommand command;

    setUp(() {
      command = SetupCommand();
    });

    test('when parsing configuration without arguments, '
        'then it will ask before changing anything', () {
      final config = resolveCommandConfig(command.options, []);

      expect(config.errors, isEmpty);
      expect(config.value(SetupOption.yes), isFalse);
    });

    test('when parsing configuration with --yes, then it will not ask', () {
      final config = resolveCommandConfig(command.options, ['--yes']);

      expect(config.errors, isEmpty);
      expect(config.value(SetupOption.yes), isTrue);
    });
  });
}
