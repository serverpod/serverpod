/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

part of 'stream_event.dart';

/// Confirms that every accepted space in the batch committed durably.
abstract class OfflineSyncCommitted extends _icw2tu00.OfflineSyncStreamEvent
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  OfflineSyncCommitted._({
    required this.batchId,
    this.skippedSpaces,
  });

  factory OfflineSyncCommitted({
    required int batchId,
    List<_iss.UuidValue>? skippedSpaces,
  }) = _OfflineSyncCommittedImpl;

  factory OfflineSyncCommitted.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return OfflineSyncCommitted(
      batchId: jsonSerialization['batchId'] as int,
      skippedSpaces: jsonSerialization['skippedSpaces'] == null
          ? null
          : _icw2tu00.Protocol().deserialize<List<_iss.UuidValue>>(
              jsonSerialization['skippedSpaces'],
            ),
    );
  }

  int batchId;

  /// Spaces of the batch the receiver no longer accepts and did not commit.
  /// Null when it committed every space.
  List<_iss.UuidValue>? skippedSpaces;

  /// Returns a shallow copy of this [OfflineSyncCommitted]
  /// with some or all fields replaced by the given arguments.
  @override
  @_iss.useResult
  OfflineSyncCommitted copyWith({
    int? batchId,
    List<_iss.UuidValue>? skippedSpaces =
        const _iss.$UndefinedList<_iss.UuidValue>(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod_offline_sync.OfflineSyncCommitted',
      'batchId': batchId,
      if (skippedSpaces != null)
        'skippedSpaces': skippedSpaces?.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'serverpod_offline_sync.OfflineSyncCommitted',
      'batchId': batchId,
      if (skippedSpaces != null)
        'skippedSpaces': skippedSpaces?.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _OfflineSyncCommittedImpl extends OfflineSyncCommitted {
  _OfflineSyncCommittedImpl({
    required int batchId,
    List<_iss.UuidValue>? skippedSpaces,
  }) : super._(
         batchId: batchId,
         skippedSpaces: skippedSpaces,
       );

  /// Returns a shallow copy of this [OfflineSyncCommitted]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  OfflineSyncCommitted copyWith({
    int? batchId,
    List<_iss.UuidValue>? skippedSpaces =
        const _iss.$UndefinedList<_iss.UuidValue>(),
  }) {
    return OfflineSyncCommitted(
      batchId: batchId ?? this.batchId,
      skippedSpaces: skippedSpaces is _iss.UndefinedSentinel
          ? this.skippedSpaces?.map((e0) => e0).toList()
          : skippedSpaces,
    );
  }
}
