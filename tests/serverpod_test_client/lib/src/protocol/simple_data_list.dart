/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:serverpod_test_client/src/protocol/protocol.dart' as _iza9lbb5;

import 'simple_data.dart' as _i0zisc0t;

abstract class SimpleDataList
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SimpleDataList._({required this.rows});

  factory SimpleDataList({required List<_i0zisc0t.SimpleData> rows}) =
      _SimpleDataListImpl;

  factory SimpleDataList.fromJson(Map<String, dynamic> jsonSerialization) {
    return SimpleDataList(
      rows: _iza9lbb5.Protocol().deserialize<List<_i0zisc0t.SimpleData>>(
        jsonSerialization['rows'],
      ),
    );
  }

  List<_i0zisc0t.SimpleData> rows;

  /// Returns a shallow copy of this [SimpleDataList]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SimpleDataList copyWith({List<_i0zisc0t.SimpleData>? rows});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SimpleDataList',
      'rows': rows.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SimpleDataList',
      'rows': rows.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SimpleDataListImpl extends SimpleDataList {
  _SimpleDataListImpl({required List<_i0zisc0t.SimpleData> rows})
    : super._(rows: rows);

  /// Returns a shallow copy of this [SimpleDataList]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SimpleDataList copyWith({List<_i0zisc0t.SimpleData>? rows}) {
    return SimpleDataList(
      rows: rows ?? this.rows.map((e0) => e0.copyWith()).toList(),
    );
  }
}
