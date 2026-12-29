import 'dart:collection';
import 'dart:typed_data';
import 'dart:math' as math;

import 'utils.dart';

/// Represents a vector of half-precision float values.
class HalfVector extends IterableBase<double> {
  final List<double> _vec;

  /// Creates a new [HalfVector] from a list of double values.
  const HalfVector(this._vec);

  @override
  int get length => _vec.length;

  /// Returns the element at [index].
  ///
  /// Throws [RangeError] if [index] is outside `0..<length`.
  double operator [](int index) {
    RangeError.checkValidIndex(index, this, 'index', _vec.length);
    return _vec[index];
  }

  @override
  double elementAt(int index) => this[index];

  @override
  Iterator<double> get iterator => _vec.iterator;

  /// Creates a [HalfVector] from its binary representation.
  factory HalfVector.fromBinary(Uint8List bytes) {
    var buf = ByteData.view(bytes.buffer, bytes.offsetInBytes);
    var dim = buf.getInt16(0);

    var unused = buf.getInt16(2);
    if (unused != 0) {
      throw const FormatException('expected unused to be 0');
    }

    var vec = <double>[];
    for (var i = 0; i < dim; i++) {
      int halfFloat = buf.getUint16(4 + i * 2);
      vec.add(_halfToFloat(halfFloat));
    }

    return HalfVector(vec);
  }

  /// Converts the [HalfVector] to its binary representation.
  Uint8List toBinary() {
    var dim = _vec.length;
    var bytes = Uint8List(4 + 2 * dim); // 2 bytes per float16 value
    var buf = ByteData.view(bytes.buffer, bytes.offsetInBytes);

    buf.setInt16(0, dim);
    buf.setInt16(2, 0);

    for (var i = 0; i < dim; i++) {
      int halfFloat = _floatToHalf(_vec[i]);
      buf.setUint16(4 + i * 2, halfFloat);
    }

    return bytes;
  }

  /// Convert half-precision float (16-bit) to double.
  static double _halfToFloat(int half) {
    final sign = (half >> 15) & 0x1;
    final exponent = (half >> 10) & 0x1F;
    final mantissa = half & 0x3FF;

    // Special cases
    if (exponent == 0) {
      if (mantissa == 0) return sign == 0 ? 0.0 : -0.0;
      // Denormalized half
      final value = mantissa * 5.960464477539063e-8; // 2^-24
      return sign == 0 ? value : -value;
    } else if (exponent == 31) {
      if (mantissa == 0) {
        return sign == 0 ? double.infinity : double.negativeInfinity;
      }
      return double.nan;
    }

    // Normalized number
    var value = (1.0 + mantissa / 1024.0);
    if (exponent < 15) {
      value = value / (1 << (15 - exponent));
    } else {
      value = value * (1 << (exponent - 15));
    }
    return sign == 0 ? value : -value;
  }

  // Convert double to half-precision float (16-bit)
  static int _floatToHalf(double value) {
    // Handle special cases
    if (value.isNaN) return 0x7FFF;
    if (value.isInfinite) return value.isNegative ? 0xFC00 : 0x7C00;
    if (value == 0) return value.isNegative ? 0x8000 : 0x0000;

    // Extract components from float
    final sign = value < 0 ? 1 : 0;
    value = value.abs();

    // Handle values too small for half float
    if (value < 6.103515625e-5) {
      // Return subnormal value. A mantissa rounded up to 1024 (0x0400) is
      // the smallest normal value.
      var mantissa = _roundHalfToEven(value / 5.960464477539063e-8);
      return (sign << 15) | mantissa;
    }

    // 65520 lies halfway from 65504, the largest finite half, to 2^16.
    if (value >= 65520.0) {
      return (sign << 15) | 0x7C00;
    }

    int exponent;
    double mantissa;

    if (value >= 1.0) {
      // Normalized values
      exponent = (math.log(value) / math.log(2)).floor();
      mantissa = value / (1 << exponent) - 1.0;
    } else {
      // Find the exponent for values < 1.0
      exponent = 0;
      double temp = value;
      while (temp < 1.0) {
        temp *= 2.0;
        exponent--;
      }
      mantissa = temp - 1.0;
    }

    final halfExponent = exponent + 15;
    final halfMantissa = _roundHalfToEven(mantissa * 1024.0);

    // Adding instead of masking lets a mantissa rounded up to 1024 carry into
    // the exponent, e.g. 1.9999 becomes 2.0 instead of 1.0.
    final magnitude = (halfExponent << 10) + halfMantissa;
    assert(
      magnitude >= 0x0400 && magnitude < 0x7C00,
      'The guards above keep $value in [2^-14, 65520), a finite normal half',
    );
    return (sign << 15) | magnitude;
  }

  /// Rounds [x] to the nearest integer and a tie to the even one, as IEEE 754
  /// and pgvector's float to half conversion do.
  static int _roundHalfToEven(double x) {
    final floor = x.floor();
    final rest = x - floor;
    return rest > 0.5 || (rest == 0.5 && floor.isOdd) ? floor + 1 : floor;
  }

  /// Returns the half-precision vector as a list of double values.
  @override
  List<double> toList({bool growable = true}) =>
      List<double>.of(_vec, growable: growable);

  @override
  String toString() => _vec.toString();

  @override
  bool operator ==(Object other) =>
      other is HalfVector && other._vec.equals(_vec);

  @override
  int get hashCode => Object.hashAll(_vec);
}
