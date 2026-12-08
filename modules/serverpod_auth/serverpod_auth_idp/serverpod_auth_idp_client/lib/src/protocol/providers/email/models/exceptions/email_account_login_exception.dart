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

import '../../../../providers/email/models/exceptions/email_account_login_exception_reason.dart'
    as _icxb3c96;

/// Exception to be thrown if the login via email/password fails.
///
/// Inspect the [reason] to determine whether this was due to invalid or unknown
/// credentials, or whether the client has been blocked outright.
abstract class EmailAccountLoginException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  EmailAccountLoginException._({required this.reason});

  factory EmailAccountLoginException({
    required _icxb3c96.EmailAccountLoginExceptionReason reason,
  }) = _EmailAccountLoginExceptionImpl;

  factory EmailAccountLoginException.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return EmailAccountLoginException(
      reason: _icxb3c96.EmailAccountLoginExceptionReason.fromJson(
        (jsonSerialization['reason'] as String),
      ),
    );
  }

  _icxb3c96.EmailAccountLoginExceptionReason reason;

  /// Returns a shallow copy of this [EmailAccountLoginException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  EmailAccountLoginException copyWith({
    _icxb3c96.EmailAccountLoginExceptionReason? reason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod_auth_idp.EmailAccountLoginException',
      'reason': reason.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'serverpod_auth_idp.EmailAccountLoginException',
      'reason': reason.toJson(),
    };
  }

  @override
  String toString() {
    return 'EmailAccountLoginException(reason: $reason)';
  }
}

class _EmailAccountLoginExceptionImpl extends EmailAccountLoginException {
  _EmailAccountLoginExceptionImpl({
    required _icxb3c96.EmailAccountLoginExceptionReason reason,
  }) : super._(reason: reason);

  /// Returns a shallow copy of this [EmailAccountLoginException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  EmailAccountLoginException copyWith({
    _icxb3c96.EmailAccountLoginExceptionReason? reason,
  }) {
    return EmailAccountLoginException(reason: reason ?? this.reason);
  }
}
