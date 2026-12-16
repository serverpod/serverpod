import 'package:serverpod_offline_sync/src/database/native_watch_effects.dart';
import 'package:test/test.dart';

void main() {
  group('Given a query started before a visibility change,', () {
    late NativeWatchEffects effects;
    late NativeWatchSnapshot queryStart;

    setUp(() {
      effects = NativeWatchEffects();
      queryStart = effects.capture({'notes'});
    });

    group('when the change commits before the query completes,', () {
      setUp(() {
        final transaction = Object();
        effects
          ..begin(transaction)
          ..record(transaction, {'notes'})
          ..seal(transaction)
          ..committed(transaction);
      });

      test('then acknowledging the query start retains the change.', () {
        expect(effects.shouldQuery({'notes'}, queryStart), isTrue);
      });
    });
  });

  group('Given an acknowledged watch,', () {
    late NativeWatchEffects effects;
    late NativeWatchSnapshot acknowledged;

    setUp(() {
      effects = NativeWatchEffects();
      acknowledged = effects.capture({'notes'});
    });

    group('when a relevant commit dispatches before its Future resolves,', () {
      setUp(() {
        final transaction = Object();
        effects
          ..begin(transaction)
          ..record(transaction, {'notes'})
          ..seal(transaction);
      });

      test('then its sealed effects require a query.', () {
        expect(effects.shouldQuery({'notes'}, acknowledged), isTrue);
      });
    });

    group('when a different table commits,', () {
      setUp(() {
        final transaction = Object();
        effects
          ..begin(transaction)
          ..record(transaction, {'tasks'})
          ..seal(transaction)
          ..committed(transaction);
      });

      test('then metadata alone does not require its query.', () {
        expect(effects.shouldQuery({'notes'}, acknowledged), isFalse);
      });
    });
  });

  group('Given a transaction with a classified write,', () {
    late NativeWatchEffects effects;
    late NativeWatchSnapshot acknowledged;
    late Object transaction;

    setUp(() {
      effects = NativeWatchEffects();
      acknowledged = effects.capture({'notes'});
      transaction = Object();
      effects
        ..begin(transaction)
        ..record(transaction, {'tasks'});
    });

    group('when an additional write is unclassified,', () {
      setUp(() {
        effects
          ..unknown(transaction)
          ..seal(transaction)
          ..committed(transaction);
      });

      test('then every watch must query after commit.', () {
        expect(effects.shouldQuery({'notes'}, acknowledged), isTrue);
      });
    });
  });

  group('Given nested savepoints with a visibility change and an unknown write,', () {
    late NativeWatchEffects effects;
    late NativeWatchSnapshot acknowledged;
    late Object transaction;
    late Object outer;

    setUp(() {
      effects = NativeWatchEffects();
      acknowledged = effects.capture({'notes'});
      transaction = Object();
      outer = Object();
      final inner = Object();
      effects
        ..begin(transaction)
        ..savepoint(transaction, outer)
        ..record(transaction, {'notes'})
        ..savepoint(transaction, inner)
        ..unknown(transaction);
    });

    group('when rollback returns to the outer savepoint twice,', () {
      setUp(() {
        effects
          ..rollbackTo(transaction, outer)
          ..record(transaction, {'notes'})
          ..rollbackTo(transaction, outer)
          ..seal(transaction)
          ..committed(transaction);
      });

      test('then its retained checkpoint restores known empty effects.', () {
        expect(effects.shouldQuery({'notes'}, acknowledged), isFalse);
      });
    });
  });

  group('Given a visibility change inside a savepoint,', () {
    late NativeWatchEffects effects;
    late NativeWatchSnapshot acknowledged;
    late Object transaction;
    late Object savepoint;

    setUp(() {
      effects = NativeWatchEffects();
      acknowledged = effects.capture({'notes'});
      transaction = Object();
      savepoint = Object();
      effects
        ..begin(transaction)
        ..savepoint(transaction, savepoint)
        ..record(transaction, {'notes'});
    });

    group('when the savepoint is released and the transaction commits,', () {
      setUp(() {
        effects
          ..release(transaction, savepoint)
          ..seal(transaction)
          ..committed(transaction);
      });

      test('then the affected watch still queries.', () {
        expect(effects.shouldQuery({'notes'}, acknowledged), isTrue);
      });
    });
  });

  group('Given sealed effects for an acknowledged watch,', () {
    late NativeWatchEffects effects;
    late NativeWatchSnapshot acknowledged;
    late Object transaction;

    setUp(() {
      effects = NativeWatchEffects();
      acknowledged = effects.capture({'notes'});
      transaction = Object();
      effects
        ..begin(transaction)
        ..record(transaction, {'notes'})
        ..unknown(transaction)
        ..seal(transaction);
    });

    group('when commit fails,', () {
      setUp(() {
        effects.aborted(transaction);
      });

      test('then the discarded effects do not advance committed versions.', () {
        expect(effects.shouldQuery({'notes'}, acknowledged), isFalse);
      });
    });
  });

  group('Given a write in an unobserved transaction,', () {
    late NativeWatchEffects effects;

    setUp(() {
      effects = NativeWatchEffects()..unknown(Object());
    });

    group('when a watch acknowledges a read before the eventual commit,', () {
      late NativeWatchSnapshot afterWrite;

      setUp(() {
        afterWrite = effects.capture({'notes'});
      });

      test('then later metadata events remain eligible without a timeout.', () {
        expect(effects.shouldQuery({'notes'}, afterWrite), isTrue);
      });
    });
  });
}
