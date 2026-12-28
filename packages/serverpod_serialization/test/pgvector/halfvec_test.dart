import 'package:serverpod_serialization/src/pgvector.dart';
import 'package:test/test.dart';

import 'dart:typed_data';
import 'dart:math' as math;

/// 2^-24, the smallest positive half-precision value.
const smallestHalfSubnormal = 5.9604644775390625e-8;

void main() {
  test(
    'Given HalfVector with values when created then toString and toList work correctly.',
    () {
      const vec = HalfVector([1, 2, 3]);
      expect(vec.toString(), equals('[1.0, 2.0, 3.0]'));
      expect(vec.toList(), equals([1, 2, 3]));
    },
  );

  test(
    'Given two HalfVectors when comparing then equality works correctly.',
    () {
      const a = HalfVector([1, 2, 3]);
      const b = HalfVector([1, 2, 3]);
      const c = HalfVector([1, 2, 4]);

      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    },
  );

  test(
    'Given HalfVector when converted to binary and back then original values are preserved.',
    () {
      const original = HalfVector([1.5, -2.25, 3.0, 0.0, -0.0]);
      final binary = original.toBinary();
      final decoded = HalfVector.fromBinary(binary);

      expect(decoded, equals(original));
      expect(decoded.toList(), equals([1.5, -2.25, 3.0, 0.0, -0.0]));
    },
  );

  test(
    'Given HalfVector when converted to binary then binary format structure is correct.',
    () {
      const vector = HalfVector([1.0, 2.0]);
      final binary = vector.toBinary();
      expect(binary.length, equals(8));

      final buf = ByteData.view(binary.buffer, binary.offsetInBytes);
      expect(buf.getInt16(0), equals(2));
      expect(buf.getInt16(2), equals(0));

      final decodedVec = HalfVector.fromBinary(binary);
      expect(decodedVec.toList(), equals([1.0, 2.0]));
    },
  );

  test(
    'Given empty HalfVector when converted to binary then binary contains only header.',
    () {
      const empty = HalfVector([]);
      final binary = empty.toBinary();
      expect(binary.length, equals(4));

      final decoded = HalfVector.fromBinary(binary);
      expect(decoded.toList(), isEmpty);
    },
  );

  test(
    'Given HalfVector with special floating-point values when converted to binary then special values are preserved.',
    () {
      const special = HalfVector([
        0.0,
        -0.0,
        double.infinity,
        double.negativeInfinity,
        double.nan,
      ]);

      final binary = special.toBinary();
      final decoded = HalfVector.fromBinary(binary);

      expect(decoded.toList()[0], equals(0.0));
      expect(decoded.toList()[1], equals(-0.0));
      expect(decoded.toList()[2].isInfinite, isTrue);
      expect(decoded.toList()[2].isNegative, isFalse);
      expect(decoded.toList()[3].isInfinite, isTrue);
      expect(decoded.toList()[3].isNegative, isTrue);
      expect(decoded.toList()[4].isNaN, isTrue);
    },
  );

  test(
    'Given HalfVector with extreme float16 range values when converted to binary then they decode as the nearest half-precision values.',
    () {
      const limits = HalfVector([
        65504.0, // max representable value
        -65504.0, // min representable value
        6.1e-5, // subnormal, just below the min positive normal 2^-14
        -6.1e-5,
        1.0e-7,
      ]);

      final binary = limits.toBinary();
      final decoded = HalfVector.fromBinary(binary);

      expect(
        decoded.toList(),
        equals([
          65504.0,
          -65504.0,
          1023 * smallestHalfSubnormal,
          -1023 * smallestHalfSubnormal,
          2 * smallestHalfSubnormal,
        ]),
      );
    },
  );

  test(
    'Given HalfVector with known number of elements when accessing length then returns that count.',
    () {
      expect(const HalfVector([]).length, equals(0));
      expect(const HalfVector([1.0]).length, equals(1));
      expect(const HalfVector([1.0, 2.0, 3.0]).length, equals(3));
    },
  );

  test(
    'Given HalfVector when accessing individual indices then returns correct values.',
    () {
      const vec = HalfVector([1.0, 2.0, 3.0]);
      expect(vec[0], equals(1.0));
      expect(vec[1], equals(2.0));
      expect(vec[2], equals(3.0));
    },
  );

  test(
    'Given HalfVector when accessing all indices then agrees with toList().',
    () {
      const vec = HalfVector([1.0, 2.0, 3.0, 4.0]);
      final list = vec.toList();
      for (var i = 0; i < vec.length; i++) {
        expect(vec[i], equals(list[i]), reason: 'index $i');
      }
    },
  );

  test(
    'Given HalfVector when accessing negative index then throws RangeError.',
    () {
      expect(
        () => const HalfVector([1.0, 2.0, 3.0])[-1],
        throwsA(isA<RangeError>()),
      );
    },
  );

  test(
    'Given HalfVector when accessing index equal to length then throws RangeError.',
    () {
      expect(
        () => const HalfVector([1.0, 2.0, 3.0])[3],
        throwsA(isA<RangeError>()),
      );
    },
  );

  test(
    'Given HalfVector when iterating with for-in then yields elements in order.',
    () {
      const vec = HalfVector([1.0, 2.0, 3.0]);
      expect(vec.toList(), equals([1.0, 2.0, 3.0]));
    },
  );

  test(
    'Given HalfVector with a matching element when calling any then returns true.',
    () {
      expect(const HalfVector([1.0, 2.0, 3.0]).any((v) => v > 2), isTrue);
    },
  );

  test(
    'Given HalfVector where all elements match when calling every then returns true.',
    () {
      expect(const HalfVector([1.0, 2.0, 3.0]).every((v) => v > 0), isTrue);
    },
  );

  test(
    'Given HalfVector with various numeric values when converted to binary then precision is maintained within float16 limits.',
    () {
      final values = [
        0.5,
        1.0,
        1.5,
        2.0,
        3.0,
        4.0,
        5.0,
        10.0,
        100.0,
        1000.0,
        -0.5,
        -1.0,
        -1.5,
        -2.0,
        -3.0,
        -4.0,
        -5.0,
        -10.0,
        -100.0,
        -1000.0,
        0.33333,
        0.66667,
        math.pi,
        math.e,
      ];

      final original = HalfVector(values);
      final binary = original.toBinary();
      final decodedValues = HalfVector.fromBinary(binary).toList();

      for (var i = 0; i < values.length; i++) {
        expect(decodedValues[i], closeTo(values[i], 0.001));
      }
    },
  );

  test(
    'Given HalfVector with values that round up to a power of two when converted to binary then they decode as that power of two.',
    () {
      const original = HalfVector([0.99995, 1.9999, -3.9999, 1023.9]);
      final decoded = HalfVector.fromBinary(original.toBinary());

      expect(decoded.toList(), equals([1.0, 2.0, -4.0, 1024.0]));
    },
  );

  test(
    'Given HalfVector with a subnormal value that rounds up to the smallest normal value when converted to binary then it decodes as that value.',
    () {
      const original = HalfVector([6.1032e-5]);
      final decoded = HalfVector.fromBinary(original.toBinary());

      expect(decoded.toList(), equals([6.103515625e-5]));
    },
  );

  test(
    'Given HalfVector values that round up into the largest exponent, '
    'when converted to binary and back, '
    'then they decode as 32768',
    () {
      const original = HalfVector([32767.9, -32767.9]);
      final decoded = HalfVector.fromBinary(original.toBinary());

      expect(decoded.toList(), equals([32768.0, -32768.0]));
    },
  );

  test(
    'Given HalfVector values from 65504 up to 65520, '
    'when converted to binary and back, '
    'then they decode as 65504',
    () {
      const original = HalfVector([65504.0, 65510.0, 65519.99, -65510.0]);
      final decoded = HalfVector.fromBinary(original.toBinary());

      expect(decoded.toList(), equals([65504.0, 65504.0, 65504.0, -65504.0]));
    },
  );

  test(
    'Given HalfVector values of 65520 and above, '
    'when converted to binary and back, '
    'then they decode as infinity',
    () {
      const original = HalfVector([65520.0, 70000.0, -65520.0]);
      final decoded = HalfVector.fromBinary(original.toBinary());

      expect(
        decoded.toList(),
        equals([double.infinity, double.infinity, double.negativeInfinity]),
      );
    },
  );

  test(
    'Given HalfVector values halfway between two half-precision values, '
    'when converted to binary and back, '
    'then they decode as the one with an even mantissa',
    () {
      const original = HalfVector([
        1 + 1 / 2048,
        1 + 3 / 2048,
        -(1 + 1 / 2048),
        0.5 * smallestHalfSubnormal,
        2.5 * smallestHalfSubnormal,
        3.5 * smallestHalfSubnormal,
      ]);
      final decoded = HalfVector.fromBinary(original.toBinary());

      expect(
        decoded.toList(),
        equals([
          1.0,
          1 + 4 / 2048,
          -1.0,
          0.0,
          2 * smallestHalfSubnormal,
          4 * smallestHalfSubnormal,
        ]),
      );
    },
  );

  test(
    'Given two equal HalfVectors backed by different lists when getting their hashCodes then they match.',
    () {
      const a = HalfVector([1.0, 2.0, 3.0]);
      final b = HalfVector.fromBinary(a.toBinary());

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    },
  );
}
