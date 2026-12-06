import 'package:serverpod_cli/src/commands/setup.dart';
import 'package:test/test.dart';

void main() {
  group('Given a SetupCommand,', () {
    late SetupCommand command;

    setUp(() {
      command = SetupCommand();
    });

    test('when parsing configuration without arguments, '
        'then it will ask before changing anything', () {
      final config = command.resolveConfiguration(command.argParser.parse([]));

      expect(config.errors, isEmpty);
      expect(config.value(SetupOption.yes), isFalse);
    });

    test('when parsing configuration with --yes, then it will not ask', () {
      final config = command.resolveConfiguration(
        command.argParser.parse(['--yes']),
      );

      expect(config.errors, isEmpty);
      expect(config.value(SetupOption.yes), isTrue);
    });
  });
}
