import 'package:serverpod_database/serverpod_database.dart';
import 'package:serverpod_database/src/adapters/postgres/value_encoder.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';
import 'package:test/test.dart';

class _NullableIntColumn extends ColumnInt {
  _NullableIntColumn(super.columnName, super.table);

  // Exercise the override contract even though the implementation delegates.
  @override
  // ignore: unnecessary_overrides
  Expression inSet(Set<int?> values) => super.inSet(values);

  // Exercise the override contract even though the implementation delegates.
  @override
  // ignore: unnecessary_overrides
  Expression notInSet(Set<int?> values) => super.notInSet(values);
}

void main() {
  setUp(() => ValueEncoder.set(const PostgresValueEncoder()));

  test('Given a custom integer column with nullable set overrides, '
      'when filtering integer values through a ColumnInt reference, '
      'then the override accepts the inferred set.', () {
    final ColumnInt column = _NullableIntColumn(
      'age',
      Table<int?>(tableName: 'people'),
    );

    final result = column.inSet({1, 2});

    expect(result.toString(), '"people"."age" IN (1, 2)');
  });

  test('Given a custom integer column with nullable set overrides, '
      'when excluding integer values through a ColumnInt reference, '
      'then the override accepts the inferred set.', () {
    final ColumnInt column = _NullableIntColumn(
      'age',
      Table<int?>(tableName: 'people'),
    );

    final result = column.notInSet({1, 2});

    expect(
      result.toString(),
      '("people"."age" NOT IN (1, 2) OR "people"."age" IS NULL)',
    );
  });

  test('Given a custom integer column with nullable set overrides, '
      'when filtering for an integer or null through a ColumnInt reference, '
      'then both integer and null membership are handled.', () {
    final ColumnInt column = _NullableIntColumn(
      'age',
      Table<int?>(tableName: 'people'),
    );

    final result = column.inSet({1, null});

    expect(
      result.toString(),
      '("people"."age" IN (1) OR "people"."age" IS NULL)',
    );
  });

  test('Given a custom integer column with nullable set overrides, '
      'when excluding an integer and null through a ColumnInt reference, '
      'then both integer and null membership are excluded.', () {
    final ColumnInt column = _NullableIntColumn(
      'age',
      Table<int?>(tableName: 'people'),
    );

    final result = column.notInSet({1, null});

    expect(
      result.toString(),
      '("people"."age" NOT IN (1) AND "people"."age" IS NOT NULL)',
    );
  });

  test('Given an ordinary integer column, '
      'when filtering for an integer or null, '
      'then null membership has the same meaning as on IDs.', () {
    final column = ColumnInt('age', Table<int?>(tableName: 'people'));

    final result = column.inSet({1, null});

    expect(
      result.toString(),
      '("people"."age" IN (1) OR "people"."age" IS NULL)',
    );
  });

  test('Given a nullable UUID primary key, '
      'when filtering for a UUID or null, '
      'then the UUID is encoded and null is matched separately.', () {
    final table = Table<UuidValue?>(tableName: 'people');
    final id = UuidValue.fromString('0193a4a0-0000-7000-8000-000000000001');

    final result = table.id.inSet({id, null});

    expect(
      result.toString(),
      '("people"."id" IN (\'0193a4a0-0000-7000-8000-000000000001\') OR "people"."id" IS NULL)',
    );
  });

  test('Given a nullable UUID primary key, '
      'when excluding a UUID and null, '
      'then both are excluded.', () {
    final table = Table<UuidValue?>(tableName: 'people');
    final id = UuidValue.fromString('0193a4a0-0000-7000-8000-000000000001');

    final result = table.id.notInSet({id, null});

    expect(
      result.toString(),
      '("people"."id" NOT IN (\'0193a4a0-0000-7000-8000-000000000001\') AND "people"."id" IS NOT NULL)',
    );
  });

  test('Given an ordinary string column, '
      'when filtering with a set literal, '
      'then string values and null are accepted.', () {
    final column = ColumnString('id', Table<int?>(tableName: 'people'));

    final result = column.inSet({'a', null});

    expect(
      result.toString(),
      '("people"."id" IN (\'a\') OR "people"."id" IS NULL)',
    );
  });

  test('Given the widened ordinary integer column method, '
      'when assigning it to an existing non-nullable callback type, '
      'then the callback remains callable.', () {
    final column = ColumnInt('age', Table<int?>(tableName: 'people'));

    final Expression Function(Set<int>) filter = column.inSet;
    final result = filter({1});

    expect(result.toString(), '"people"."age" IN (1)');
  });
}
