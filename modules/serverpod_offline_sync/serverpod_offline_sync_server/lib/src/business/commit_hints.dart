import 'package:serverpod/serverpod.dart' show UuidValue;

/// Best-effort delivery of committed space revisions between server processes.
///
/// A transport belongs to the Serverpod instance that initializes it. Delivery
/// may be lost, duplicated or reordered: durable recovery remains required.
/// Payloads contain revision identities, never row data or checkpoint authority.
abstract interface class OfflineSyncCommitHints {
  /// Turns hints between processes off. Streams on other processes then find
  /// commits through durable recovery polling only.
  static const OfflineSyncCommitHints none = _NoCommitHints();

  /// Committed revisions received from other processes, keyed by space UUID.
  Stream<Map<UuidValue, int>> get changes;

  /// Enqueues revisions without awaiting network work or throwing on failure.
  void publish(Map<UuidValue, int> revisions);

  /// Stops delivery and releases all transport resources.
  Future<void> close();
}

class _NoCommitHints implements OfflineSyncCommitHints {
  const _NoCommitHints();

  @override
  Stream<Map<UuidValue, int>> get changes => const Stream.empty();

  @override
  void publish(Map<UuidValue, int> revisions) {}

  @override
  Future<void> close() async {}
}
