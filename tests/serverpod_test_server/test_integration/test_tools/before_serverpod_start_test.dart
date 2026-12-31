import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'serverpod_test_tools.dart';

void main() {
  late Serverpod startedPod;
  late bool runningInCallback;

  withServerpod(
    'Given withServerpod initialized with a beforeServerpodStart callback, ',
    beforeServerpodStart: (serverpod) {
      startedPod = serverpod;
      runningInCallback = serverpod.server.running;
    },
    (sessionBuilder, _) {
      test(
        'when the group has started '
        'then the callback received the pod before it was running.',
        () {
          expect(runningInCallback, isFalse);
          expect(startedPod, same(sessionBuilder.build().serverpod));
          expect(startedPod.server.running, isTrue);
        },
      );
    },
  );
}
