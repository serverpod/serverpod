import 'package:serverpod_shared/development_notifications.dart';
import 'package:test/test.dart';

void main() {
  test('Given a fresh runner capability, '
      'when its format is validated, '
      'then 64 lowercase hex characters are accepted.', () {
    expect(isValidDevelopmentNotificationToken('ab01' * 16), isTrue);
  });

  test('Given a capability with a trailing newline, '
      'when its format is validated, '
      'then it is rejected.', () {
    expect(isValidDevelopmentNotificationToken('${'a' * 64}\n'), isFalse);
  });

  test('Given an empty inherited capability, '
      'when its format is validated, '
      'then it is rejected.', () {
    expect(isValidDevelopmentNotificationToken(''), isFalse);
  });

  test('Given a capability containing non-hex text, '
      'when its format is validated, '
      'then it is rejected.', () {
    expect(isValidDevelopmentNotificationToken('g' * 64), isFalse);
  });
}
