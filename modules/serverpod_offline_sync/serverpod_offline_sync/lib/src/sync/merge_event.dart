import 'dart:async';

import 'package:uuid/uuid.dart';

import '../hlc/hlc.dart';

/// Called with each [OfflineSyncMergeEvent] of a sync session.
typedef OfflineSyncOnMergeSuccess = FutureOr<void> Function(
  OfflineSyncMergeEvent event,
);

/// Changes a sync session committed for one space.
///
/// Each event reports one batch in one direction, relative to the node that
/// observes it, and its type tells which:
///
/// - [OfflineSyncReceivedMerge] after this node commits a batch from the peer.
/// - [OfflineSyncSentMerge] after the peer acknowledges committing a batch
///   from this node.
///
/// A batch that changes nothing for a space reports nothing for it.
///
/// The event stays at space level. A replayed or stale change can merge without
/// changing any row, and projection can change rows the batch never named, so
/// an observer that needs row details reads the committed state.
///
/// ```dart
/// switch (event) {
///   case OfflineSyncReceivedMerge(:final affectedTables):
///     refresh(event.spaceUuid, affectedTables);
///   case OfflineSyncSentMerge():
///     markUploaded(event.spaceUuid, event.batchHlc);
/// }
/// ```
sealed class OfflineSyncMergeEvent {
  /// Creates the fields every merge event shares.
  const OfflineSyncMergeEvent({
    required this.syncingUserId,
    required this.spaceUuid,
    required this.peerNodeId,
    required this.syncedHlc,
    required this.batchHlc,
  });

  /// User whose sync session is running.
  ///
  /// On the server, this is the authenticated user, never an ID the client
  /// claims. For received changes, it is the user who uploaded them, not
  /// necessarily the author of every change.
  final UuidValue syncingUserId;

  /// Public UUID of the personal or shared space the batch changed.
  final UuidValue spaceUuid;

  /// Node ID the peer announced when the session started.
  ///
  /// It identifies the remote replica, not an authenticated user.
  final UuidValue peerNodeId;

  /// Highest HLC this session has committed for the space in either direction.
  ///
  /// It never decreases within a session, but it is not a unique event ID.
  final Hlc syncedHlc;

  /// Highest HLC of the batch for this space.
  final Hlc batchHlc;

  String get _fields =>
      'syncingUserId: $syncingUserId, spaceUuid: $spaceUuid, '
      'peerNodeId: $peerNodeId, syncedHlc: $syncedHlc, batchHlc: $batchHlc';
}

/// Changes this node received from the peer and committed for one space.
final class OfflineSyncReceivedMerge extends OfflineSyncMergeEvent {
  /// Creates an event for a batch this node received and committed.
  const OfflineSyncReceivedMerge({
    required super.syncingUserId,
    required super.spaceUuid,
    required super.peerNodeId,
    required super.syncedHlc,
    required super.batchHlc,
    this.affectedTables = const {},
  });

  /// Domain tables whose rows or visibility may have changed on this node.
  ///
  /// The set can include tables whose rows did not end up changing. It is empty
  /// when the batch only updates sync metadata.
  final Set<String> affectedTables;

  @override
  String toString() =>
      'OfflineSyncReceivedMerge($_fields, affectedTables: $affectedTables)';
}

/// Changes this node sent for one space, which the peer acknowledged
/// committing.
final class OfflineSyncSentMerge extends OfflineSyncMergeEvent {
  /// Creates an event for a batch the peer acknowledged committing.
  const OfflineSyncSentMerge({
    required super.syncingUserId,
    required super.spaceUuid,
    required super.peerNodeId,
    required super.syncedHlc,
    required super.batchHlc,
  });

  @override
  String toString() => 'OfflineSyncSentMerge($_fields)';
}
