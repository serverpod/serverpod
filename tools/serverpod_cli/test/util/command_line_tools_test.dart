import 'package:serverpod_cli/src/util/command_line_tools.dart';
import 'package:test/test.dart';

void main() {
  test('Given an org '
      'when building the `flutter create` arguments '
      'then the org is passed as --org', () {
    expect(
      CommandLineTools.flutterCreateArguments(org: 'com.example'),
      ['create', '--org', 'com.example', '.'],
    );
  });

  test('Given no org '
      'when building the `flutter create` arguments '
      'then the default org is passed as --org', () {
    expect(
      CommandLineTools.flutterCreateArguments(),
      ['create', '--org', 'space.serverpod', '.'],
    );
  });
}
