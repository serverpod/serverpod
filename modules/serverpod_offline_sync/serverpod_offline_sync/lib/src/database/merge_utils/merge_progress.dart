import 'package:meta/meta.dart';
import 'package:serverpod_database/serverpod_database.dart' hide Protocol;

import '../../generated/protocol.dart';

/// The metadata a merge stores in its own transaction once its facts are
/// written. Every row it names already exists, except a peer's first receipt.
@internal
class MergeProgress {
  /// Creates the progress of one merge.
  const MergeProgress({
    this.observedClocks = const [],
    this.clock,
    this.spaces = const [],
    this.receipt,
  });

  /// Authors whose `lastReceivedHlc` moved in their space.
  final List<OfflineSyncSpaceNode> observedClocks;

  /// The applying user's clock, when its `lastHlc` moved.
  final CrdtNode? clock;

  /// Spaces whose `lastHlc` or `syncRevision` moved.
  final List<OfflineSyncSpace> spaces;

  /// The immediate sender's complete receipt.
  final OfflineSyncPeerCheckpoint? receipt;
}

/// Stores a [MergeProgress]. Implementations differ only in round trips: each
/// updates every named row, fails with a [StateError] when one is missing,
/// inserts a first receipt and never moves a stored receipt back.
@internal
abstract interface class MergeProgressWriter {
  /// Stores [progress] in [transaction].
  Future<void> write(MergeProgress progress, Transaction transaction);
}

const _missingMetadata = 'Missing metadata while persisting merge progress.';

/// The reference writer: one ORM write per table. [PostgresMergeProgressWriter]
/// has exactly this effect in a single statement.
@internal
class OrmMergeProgressWriter implements MergeProgressWriter {
  /// Creates a writer issuing its ORM writes through the given session.
  OrmMergeProgressWriter(this._session);

  final DatabaseSession _session;

  @override
  Future<void> write(MergeProgress progress, Transaction transaction) async {
    if (progress.observedClocks.isNotEmpty) {
      final updated = await OfflineSyncSpaceNode.db.update(
        _session,
        progress.observedClocks,
        columns: (t) => [t.lastReceivedHlc],
        transaction: transaction,
      );
      _expectAll(updated, progress.observedClocks.length);
    }
    if (progress.clock case final clock?) {
      final updated = await CrdtNode.db.update(
        _session,
        [clock],
        columns: (t) => [t.lastHlc],
        transaction: transaction,
      );
      _expectAll(updated, 1);
    }
    if (progress.spaces.isNotEmpty) {
      final updated = await OfflineSyncSpace.db.update(
        _session,
        progress.spaces,
        columns: (t) => [t.lastHlc, t.syncRevision],
        transaction: transaction,
      );
      _expectAll(updated, progress.spaces.length);
    }
    if (progress.receipt case final receipt?) {
      final advanced = await OfflineSyncPeerCheckpoint.db.upsert(
        _session,
        [receipt],
        conflictColumns: (t) => [t.spaceId, t.peerId],
        updateColumns: (t) => [t.revision],
        // Merges from one peer can commit out of bound order; never move back.
        updateWhere: (t) => t.revision < receipt.revision,
        transaction: transaction,
      );
      if (advanced.isEmpty) {
        final stored = await OfflineSyncPeerCheckpoint.db.findFirstRow(
          _session,
          where: (t) =>
              t.spaceId.equals(receipt.spaceId) & t.peerId.equals(receipt.peerId),
          transaction: transaction,
        );
        if (stored == null || stored.revision < receipt.revision) {
          throw StateError(_missingMetadata);
        }
      }
    }
  }

  void _expectAll(List<TableRow> updated, int expected) {
    if (updated.length != expected) throw StateError(_missingMetadata);
  }
}

/// Writes the distinct metadata tables in one PostgreSQL round trip. The CTEs
/// do not read one another, so their execution order is deliberately
/// irrelevant. Each returns the rows it touched, and every count is checked.
@internal
class PostgresMergeProgressWriter implements MergeProgressWriter {
  /// Creates a writer running its statement through the given session.
  PostgresMergeProgressWriter(this._session);

  final DatabaseSession _session;

  @override
  Future<void> write(MergeProgress progress, Transaction transaction) async {
    final updates = <String>[];
    final expectedCounts = <int>[];
    if (progress.observedClocks.isNotEmpty) {
      final values = progress.observedClocks
          .map((node) {
            final hlc = ValueEncoder.instance.encodeColumnValue(
              OfflineSyncSpaceNode.t.lastReceivedHlc,
              node.lastReceivedHlc,
            );
            return '(${node.id!}::bigint, $hlc::jsonb)';
          })
          .join(', ');
      updates.add('''UPDATE "offline_sync_space_nodes" AS target
SET "lastReceivedHlc" = incoming.hlc
FROM (VALUES $values) AS incoming(id, hlc)
WHERE target."id" = incoming.id RETURNING target."id"''');
      expectedCounts.add(progress.observedClocks.length);
    }
    if (progress.clock case final clock?) {
      final hlc = ValueEncoder.instance.encodeColumnValue(
        CrdtNode.t.lastHlc,
        clock.lastHlc,
      );
      updates.add('''UPDATE "crdt_nodes" SET "lastHlc" = $hlc
WHERE "id" = ${clock.id!} RETURNING "id"''');
      expectedCounts.add(1);
    }
    if (progress.spaces.isNotEmpty) {
      final values = progress.spaces
          .map((space) {
            final hlc = ValueEncoder.instance.encodeColumnValue(
              OfflineSyncSpace.t.lastHlc,
              space.lastHlc,
            );
            return '(${space.id!}::bigint, $hlc::jsonb, '
                '${space.syncRevision}::bigint)';
          })
          .join(', ');
      updates.add('''UPDATE "offline_sync_spaces" AS target
SET "lastHlc" = incoming.hlc, "syncRevision" = incoming.revision
FROM (VALUES $values) AS incoming(id, hlc, revision)
WHERE target."id" = incoming.id RETURNING target."id"''');
      expectedCounts.add(progress.spaces.length);
    }
    if (progress.receipt case final receipt?) {
      // Unlike the reference's filtered upsert, the `CASE` touches the row even
      // for a lower bound, so its count stays fixed while it never moves back.
      updates.add(
        '''INSERT INTO "offline_sync_peer_checkpoints" ("spaceId", "peerId", "revision")
VALUES (${receipt.spaceId}, ${receipt.peerId}, ${receipt.revision})
ON CONFLICT ("spaceId", "peerId") DO UPDATE SET "revision" =
CASE WHEN excluded."revision" > "offline_sync_peer_checkpoints"."revision"
THEN excluded."revision" ELSE "offline_sync_peer_checkpoints"."revision" END
RETURNING "id"''',
      );
      expectedCounts.add(1);
    }
    if (updates.isEmpty) return;

    final clauses = [
      for (final (index, sql) in updates.indexed) 'u$index AS ($sql)',
    ].join(',\n');
    final counts = [
      for (var index = 0; index < updates.length; index++)
        '(SELECT COUNT(*) FROM u$index)',
    ].join(', ');
    final result = await _session.db.unsafeQuery(
      'WITH $clauses SELECT $counts',
      transaction: transaction,
    );
    for (var index = 0; index < expectedCounts.length; index++) {
      if (result.single[index] != expectedCounts[index]) {
        throw StateError(_missingMetadata);
      }
    }
  }
}
