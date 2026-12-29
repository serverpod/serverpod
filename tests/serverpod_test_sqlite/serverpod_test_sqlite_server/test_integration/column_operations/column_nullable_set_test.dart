import 'package:serverpod/serverpod.dart';
import 'package:serverpod_test_sqlite_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import '../test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('[Nullable column set filters]', (sessionBuilder, endpoints) {
    late Session session;

    setUp(() {
      session = sessionBuilder.build();
    });

    group('Given rows with matching, different, and null UUID values,', () {
      late UuidValue matching;
      late UuidValue different;

      setUp(() async {
        matching = UuidValue.fromString('0193a4a0-0000-7000-8000-000000000001');
        different = UuidValue.fromString(
          '0193a4a0-0000-7000-8000-000000000002',
        );
        await ObjectWithUuid.db.insert(session, [
          ObjectWithUuid(uuid: matching, uuidNullable: matching),
          ObjectWithUuid(uuid: different, uuidNullable: different),
          ObjectWithUuid(uuid: matching),
        ]);
      });

      test(
        'when filtering for the matching UUID or null, '
        'then both matching and null rows are returned.',
        () async {
          final rows = await ObjectWithUuid.db.find(
            session,
            where: (table) => table.uuidNullable.inSet({matching, null}),
          );

          expect(
            rows.map((row) => row.uuidNullable),
            unorderedEquals([matching, null]),
          );
        },
      );

      test(
        'when excluding the matching UUID and null, '
        'then only the different UUID row is returned.',
        () async {
          final rows = await ObjectWithUuid.db.find(
            session,
            where: (table) => table.uuidNullable.notInSet({matching, null}),
          );

          expect(rows.map((row) => row.uuidNullable), [different]);
        },
      );

      test(
        'when excluding only the matching UUID, '
        'then different and null rows are returned.',
        () async {
          final rows = await ObjectWithUuid.db.find(
            session,
            where: (table) => table.uuidNullable.notInSet({matching}),
          );

          expect(
            rows.map((row) => row.uuidNullable),
            unorderedEquals([different, null]),
          );
        },
      );

      test(
        'when filtering for only null, '
        'then only the null row is returned.',
        () async {
          final rows = await ObjectWithUuid.db.find(
            session,
            where: (table) => table.uuidNullable.inSet({null}),
          );

          expect(rows.map((row) => row.uuidNullable), [null]);
        },
      );

      test(
        'when excluding only null, '
        'then both non-null rows are returned.',
        () async {
          final rows = await ObjectWithUuid.db.find(
            session,
            where: (table) => table.uuidNullable.notInSet({null}),
          );

          expect(
            rows.map((row) => row.uuidNullable),
            unorderedEquals([matching, different]),
          );
        },
      );

      test(
        'when filtering with an empty set, '
        'then no rows are returned.',
        () async {
          final rows = await ObjectWithUuid.db.find(
            session,
            where: (table) => table.uuidNullable.inSet({}),
          );

          expect(rows, isEmpty);
        },
      );

      test(
        'when excluding an empty set, '
        'then all rows are returned.',
        () async {
          final rows = await ObjectWithUuid.db.find(
            session,
            where: (table) => table.uuidNullable.notInSet({}),
          );

          expect(
            rows.map((row) => row.uuidNullable),
            unorderedEquals([matching, different, null]),
          );
        },
      );
    });
  });
}
