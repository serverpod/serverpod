import 'dart:async';

import 'package:serverpod_serialization/serverpod_serialization.dart';

import '../server.dart';
import '../session.dart';
import 'future_call_retry_policy.dart';

/// Superclass for future calls. Extend this class and declare public
/// `Future<void>` methods that take a [Session] as their first parameter to
/// create custom future calls. Type-safe methods for scheduling the calls are
/// generated when running `serverpod generate`.
abstract class FutureCall<T extends SerializableModel> {
  late String _name;

  /// The name of the call.
  String get name => _name;

  /// The type of the data provided when the call is invoked.
  Type get dataType => T;

  late Server _server;

  /// The [Server] where the call is registered.
  Server get server => _server;

  /// Initializes the [FutureCall]. This is typically called from the [Server]
  /// when the call is being registered and should not be called directly.
  void initialize(Server server, String name) {
    _server = server;
    _name = name;
  }

  /// Decides whether a failed run of this future call may be retried.
  ///
  /// Only called for calls scheduled with a [FutureCallRetryPolicy], before
  /// the policy is asked for a delay. Return `false` for errors that will
  /// never go away, so the call is not retried whatever the policy says.
  ///
  /// [session] is the session of the run that failed. [context] describes the
  /// failure. Returns `true` by default.
  ///
  /// Must complete within 30 seconds. If it takes longer or throws, the error
  /// is reported and the call is not retried. Keep it fast and avoid I/O where
  /// possible, since a temporary outage could otherwise prevent the retry.
  ///
  /// For future calls generated from the methods of a class, this is called on
  /// a different instance of the class than the one that ran the method, so it
  /// can't read state set on the instance during the run. Decide from the
  /// [FutureCallRetryContext.error] instead. To pass details of the run, throw
  /// an exception that carries them.
  FutureOr<bool> shouldRetry(Session session, FutureCallRetryContext context) {
    return true;
  }
}

/// A [FutureCall] that can be invoked by the server when its scheduled time
/// arrives. Implemented by the future call wrappers generated when running
/// `serverpod generate`; not intended to be implemented directly by users.
abstract interface class InvokableFutureCall<T extends SerializableModel>
    implements FutureCall<T> {
  /// Called by the server when the scheduled time of the call arrives.
  Future<void> invoke(Session session, T? object);
}
