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
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_offline_sync_server/src/generated/protocol.dart'
    as _it9toamf;

/// Committed space revisions one server process announces to the others.
/// Hints carry no row data and grant no access or checkpoint progress.
abstract class OfflineSyncCommitHint
    implements _is.SerializableModel, _is.ProtocolSerialization {
  OfflineSyncCommitHint._({
    required this.origin,
    required this.revisions,
  });

  factory OfflineSyncCommitHint({
    required String origin,
    required Map<_is.UuidValue, int> revisions,
  }) = _OfflineSyncCommitHintImpl;

  factory OfflineSyncCommitHint.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return OfflineSyncCommitHint(
      origin: jsonSerialization['origin'] as String,
      revisions: _it9toamf.Protocol().deserialize<Map<_is.UuidValue, int>>(
        jsonSerialization['revisions'],
      ),
    );
  }

  /// Identifies the publishing transport, which drops its own messages.
  String origin;

  /// The committed revision of each changed space, keyed by space UUID.
  Map<_is.UuidValue, int> revisions;

  /// Returns a shallow copy of this [OfflineSyncCommitHint]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  OfflineSyncCommitHint copyWith({
    String? origin,
    Map<_is.UuidValue, int>? revisions,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod_offline_sync.OfflineSyncCommitHint',
      'origin': origin,
      'revisions': revisions.toJson(keyToJson: (k) => k.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _OfflineSyncCommitHintImpl extends OfflineSyncCommitHint {
  _OfflineSyncCommitHintImpl({
    required String origin,
    required Map<_is.UuidValue, int> revisions,
  }) : super._(
         origin: origin,
         revisions: revisions,
       );

  /// Returns a shallow copy of this [OfflineSyncCommitHint]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  OfflineSyncCommitHint copyWith({
    String? origin,
    Map<_is.UuidValue, int>? revisions,
  }) {
    return OfflineSyncCommitHint(
      origin: origin ?? this.origin,
      revisions:
          revisions ??
          this.revisions.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
    );
  }
}
