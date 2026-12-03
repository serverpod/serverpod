import 'package:serverpod_database/serverpod_database.dart';
import 'package:serverpod_database/src/adapters/postgres/value_encoder.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';
import 'package:test/test.dart';

class _LegacyIntColumn extends ColumnInt {
  _LegacyIntColumn(super.columnName, super.table);

  @override
  Expression inSet(Set<int> values) => super.inSet(values);

  @override
  Expression notInSet(Set<int> values) => super.notInSet(values);
}

void main() {
  setUp(() => ValueEncoder.set(const PostgresValueEncoder()));

  test('Given an existing column subclass with a narrower set parameter, '
      'when filtering with integer values, '
      'then its override remains compatible.', () {
    final column = _LegacyIntColumn('age', Table<int?>(tableName: 'people'));

    final result = column.inSet({1, 2});

    expect(result.toString(), '"people"."age" IN (1, 2)');
  });

  test('Given an existing column subclass with a narrower exclusion parameter, '
      'when excluding integer values, '
      'then its override remains compatible.', () {
    final column = _LegacyIntColumn('age', Table<int?>(tableName: 'people'));

    final result = column.notInSet({1, 2});

    expect(
      result.toString(),
      '("people"."age" NOT IN (1, 2) OR "people"."age" IS NULL)',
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
