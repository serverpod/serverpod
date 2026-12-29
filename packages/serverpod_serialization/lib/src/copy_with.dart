import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import 'pgvector.dart';
import 'postgis/geography_geometry_collection.dart'
    show GeographyGeometryCollection;
import 'postgis/geography_line_string.dart' show GeographyLineString;
import 'postgis/geography_point.dart' show GeographyPoint;
import 'postgis/geography_polygon.dart' show GeographyPolygon;

/// Adds clone method that create a deep copy of a ByteData.
extension CloneByteData on ByteData {
  /// Creates a deep copy of the ByteData, mutations to the original will
  /// not affect the copy.
  ByteData clone() {
    Int8List uint8ListView = buffer.asInt8List();
    return Int8List.fromList(uint8ListView).buffer.asByteData(
      offsetInBytes,
      lengthInBytes,
    );
  }
}

/// Adds clone method that create a deep copy of a ByteData.
extension CloneVector on Vector {
  /// Creates a deep copy of the Vector, mutations to the original will
  /// not affect the copy.
  Vector clone() {
    return Vector(toList());
  }
}

/// Adds clone method that create a deep copy of a HalfVector.
extension CloneHalfVector on HalfVector {
  /// Creates a deep copy of the HalfVector, mutations to the original will
  /// not affect the copy.
  HalfVector clone() {
    return HalfVector(toList());
  }
}

/// Adds clone method that create a deep copy of a SparseVector.
extension CloneSparseVector on SparseVector {
  /// Creates a deep copy of the SparseVector, mutations to the original will
  /// not affect the copy.
  SparseVector clone() {
    // fromMap takes 1-based keys, like pgvector's text format.
    return SparseVector.fromMap({
      for (var i = 0; i < indices.length; i++) indices[i] + 1: values[i],
    }, dimensions);
  }
}

/// Adds clone method that create a deep copy of a Bit vector.
extension CloneBit on Bit {
  /// Creates a deep copy of the Bit vector, mutations to the original will
  /// not affect the copy.
  Bit clone() {
    return Bit.fromBinary(toBinary());
  }
}

/// List of types that are not mutable and therefore do not need to be
/// copied or handled in a copyWith method.
final nonMutableTypeNames = _nonMutableTypes.map((t) => t.toString()).toList();

/// List of types that has a clone method extension and therefore can be
/// copied by calling clone().
const hasCloneExtensionTypes = [
  'ByteData',
  'Vector',
  'HalfVector',
  'SparseVector',
  'Bit',
];

const _nonMutableTypes = [
  Null,
  String,
  int,
  double,
  bool,
  DateTime,
  Duration,
  UuidValue,
  Uri,
  BigInt,
  GeographyPoint,
  GeographyLineString,
  GeographyPolygon,
  GeographyGeometryCollection,
];
