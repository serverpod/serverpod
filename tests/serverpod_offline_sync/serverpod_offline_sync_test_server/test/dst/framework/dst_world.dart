import 'dart:async';
import 'dart:collection';

import 'package:clock/clock.dart';
// Imported with `show` because the barrel below re-exports overlapping names.
import 'package:serverpod_database/serverpod_database.dart'
    show DatabaseSession, TableRow, Transaction;
import 'package:serverpod_offline_sync/src/sync/schema_history.dart';
import 'package:serverpod_offline_sync/src/sync/space_state.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart';
import 'package:serverpod_offline_sync_test_client/serverpod_offline_sync_test_client.dart';

import '../../integration/test_tools/client_session.dart';
import '../../integration/test_tools/older_version.dart';
import '../../integration/test_tools/outbound_capture_database.dart';
import 'dst_authored.dart';
import 'dst_coverage.dart';
import 'dst_random.dart';
import 'dst_rejection.dart';
import 'dst_schema.dart';
import 'dst_snapshot.dart';

export 'dst_schema.dart';

/// The well-known `company.townId` default from `company.spy.yaml`.
///
/// Set-default repair rewrites a company onto this town. Row ids are globally
/// unique, so the simulation inserts this town in a single space; other spaces
/// exercise the path where the default target is missing.
const dstDefaultTownId = UuidValue.raw('550e8400-e29b-41d4-a716-446655440000');

/// One replica in the simulation: an isolated database with its own node
/// identity, clock skew, and set of spaces the adversary delivers to it.
class DstReplica {
  DstReplica._({
    required this.name,
    required this.rawSession,
    required this._opened,
    required this._version,
    required this._current,
    required this.spaceUuids,
    required this.nodeUuid,
    required this.clock,
  });

  /// Builds a replica on its own SQLite file.
  ///
  /// [spaceUuids] is the set of spaces this replica participates in. At this
  /// tier "participates in" is a harness concept - it decides which spaces the
  /// adversary collects from and delivers to - which is exactly the subscription
  /// set the observer-independence property varies.
  ///
  /// [nodeUuid] seeds the replica's user clock nodes rather than leaving them to
  /// the engine, which mints wall-clock v7 UUIDs. `Hlc.compareTo` breaks ties on
  /// the node UUID, so unseeded nodes would make merge winners nondeterministic
  /// and seeds would not replay.
  ///
  /// [version] makes it run an older version of the application, until [update]
  /// installs [current].
  static Future<DstReplica> create({
    required String name,
    required List<UuidValue> spaceUuids,
    required UuidValue nodeUuid,
    required Clock clock,
    OlderVersion? version,
    OlderVersion? current,
  }) async {
    final rawSession = await createAdditionalTestSession();
    final opened = await _open(rawSession, version ?? current);

    // The engine adopts the node a user already owns, so seed one per space user.
    for (final spaceUuid in spaceUuids) {
      final userNodeUuid = _userNodeUuid(nodeUuid, spaceUuid);
      await CrdtNode.db.insertRow(
        rawSession,
        CrdtNode(
          uuidNodeId: userNodeUuid,
          localUserUuid: spaceUuid,
          lastHlc: Hlc.zero(userNodeUuid),
        ),
      );
    }

    final replica = DstReplica._(
      name: name,
      rawSession: rawSession,
      opened: opened,
      version: version,
      current: current,
      spaceUuids: spaceUuids,
      nodeUuid: nodeUuid,
      clock: clock,
    );

    // Materialize space state through the engine so collection has a space to
    // key by before the replica has authored anything into it.
    await withClock(clock, () async {
      for (final spaceUuid in spaceUuids) {
        await opened.session.db.transactionForUser(spaceUuid, (_) async {});
      }
    });
    await replica._assertSeededNodeIdentity();

    return replica;
  }

  static Future<_OpenedDatabase> _open(
    DatabaseSession rawSession,
    OlderVersion? version,
  ) async {
    final tables = version?.tables ?? syncTables;
    final context = OfflineSyncDatabaseContext(
      syncTables: tables,
      serializationManager: version ?? rawSession.db.serializationManager,
    );
    final session = OfflineSyncDatabaseSession.wraps(
      rawSession,
      syncTables: tables,
      context: context,
    );
    await session.db.initialize();
    final captureDatabase = OutboundCaptureDatabase(
      rawSession.db,
      syncTables: tables,
      context: context,
    );
    return (
      session: session,
      sync: OfflineSyncEngine(
        syncTables: tables,
        serializationManager: version ?? rawSession.db.serializationManager,
        databaseContext: context,
      ),
      captureDatabase: captureDatabase,
      captureSession: OfflineSyncDatabaseSession(captureDatabase, syncTables: tables),
    );
  }

  /// Installs the current version of the application over the same database.
  Future<void> update() async {
    for (final column in _current?.randomDefaults ?? const <String>{}) {
      final [table, name] = column.split('.');
      // Derived from the row, so that a seed always gives the same values.
      if (_version!.has(table) && !_version!.has(table, name)) {
        await rawSession.db.unsafeExecute(
          'UPDATE "$table" SET "$name" = ${_generatedValueSql(column)}',
        );
      }
    }
    _version = null;
    await withReplicaClock(
      () async => _opened = await _open(rawSession, _current),
    );
  }

  /// A value for [column] that differs by row and replica.
  String _generatedValueSql(String column) {
    final digit = name.substring(1);
    final hex =
        "substr(hex(\"id\"), 1, 12) || '4' || substr(hex(\"id\"), 14, 18) || '$digit'";
    return column == 'types.optionalUuid' ? 'unhex($hex)' : hex;
  }

  /// Inserts [dstDefaultTownId] into [spaceUuid] so set-default repair has a
  /// legal target in that space.
  ///
  /// Call this once, for one replica and one space. A second insert of the
  /// same id is an ownership collision, not a second default town.
  Future<void> seedDefaultTown(UuidValue spaceUuid) {
    return withReplicaClock(
      () => session.db.transactionForUser(
        spaceUuid,
        (tx) => Town.db.insertRow(
          session,
          Town(id: dstDefaultTownId, name: 'default-town'),
          transaction: tx,
        ),
      ),
    );
  }

  /// A short label used in failure messages.
  final String name;

  /// The unwrapped session, which collection reads from.
  final DatabaseSession rawSession;

  /// The CRDT-wrapped session the simulation writes and reads through.
  OfflineSyncDatabaseSession get session => _opened.session;

  /// This replica's sync engine, used to collect outbound changes.
  OfflineSyncEngine get sync => _opened.sync;

  _OpenedDatabase _opened;

  /// The older version this replica runs, or null for the current one.
  OlderVersion? get version => _version;
  OlderVersion? _version;
  final OlderVersion? _current;

  /// Whether this replica has [table], and [column] of it.
  bool has(DstTable table, [String? column]) =>
      _version?.has(table.tableName, column) ?? true;

  /// The spaces the adversary exchanges for this replica.
  final List<UuidValue> spaceUuids;

  /// Seeds this replica's node identities, which break HLC ties.
  final UuidValue nodeUuid;

  /// The node that clocks this replica's writes in [spaceUuid].
  UuidValue nodeUuidFor(UuidValue spaceUuid) => _userNodeUuid(nodeUuid, spaceUuid);

  /// Every node this replica authors with.
  Set<UuidValue> get ownNodeUuids => {
    for (final spaceUuid in spaceUuids) nodeUuidFor(spaceUuid),
  };

  static UuidValue _userNodeUuid(UuidValue nodeUuid, UuidValue spaceUuid) =>
      UuidValue.withValidation(const Uuid().v5(nodeUuid.uuid, spaceUuid.uuid));

  /// This replica's view of time, skewed from the shared simulation clock.
  final Clock clock;

  /// Runs [body] with this replica's clock installed.
  Future<T> withReplicaClock<T>(Future<T> Function() body) => withClock(clock, body);

  /// Fails loudly if the engine did not adopt the seeded node identities.
  ///
  /// Seeding relies on how `OfflineSyncSpaceManager` resolves a user clock,
  /// which is an internal detail. If that strategy changes, the simulation
  /// would silently lose determinism and seeds would stop replaying; this
  /// turns that into an immediate, explanatory failure instead.
  Future<void> _assertSeededNodeIdentity() async {
    final nodes = await CrdtNode.db.find(rawSession);
    final adopted = nodes.map((node) => node.uuidNodeId).toSet();
    if (adopted.length == spaceUuids.length && adopted.containsAll(ownNodeUuids)) {
      return;
    }
    throw StateError(
      'Replica $name did not adopt its seeded node identities $ownNodeUuids '
      '(found $adopted). OfflineSyncSpaceManager likely changed how it resolves '
      'user clocks, so the simulation can no longer pin node identity and '
      'seeds will not replay. Give the engine an injectable node id instead.',
    );
  }

  /// Reads the receiver's durable replica receipts under its seeded clock.
  Future<DstCheckpoint> checkpoints(UuidValue spaceUuid) => withReplicaClock(
    () async => DstCheckpoint(
      nodeUuidFor(spaceUuid),
      (await sync.createSyncSinceRevision(
        rawSession,
        userId: spaceUuid,
        spaceId: spaceUuid,
      )).nodeCheckpoints,
    ),
  );

  /// Collects a complete batch after the receiver's committed [checkpoints].
  ///
  /// Omitting receipts preserves the full-history convergence experiment. Delta
  /// callers pass the receiver's production handshake receipts, including one
  /// entry per known sender epoch in this space, never progress from queued batches.
  /// [onChange] lets the scheduler commit an application operation at a real
  /// collector yield, before requesting the next change from the same stream.
  /// [onCapture] starts an independent writer after insert metadata is read.
  /// It finishes before collection returns, even when SQLite queues it behind
  /// capture, so later scheduling never overlaps its random or clock state.
  /// [peerSchema] and [leftOut] are what a server knows about the versions of
  /// the receiver.
  Future<DstBatch> collect(
    UuidValue spaceUuid, {
    DstCheckpoint? checkpoints,
    Future<void> Function(CrdtMergeChange)? onChange,
    Future<void> Function()? onCapture,
    OfflineSyncSchemaVersion? peerSchema,
    Map<UuidValue, OfflineSyncSchemaVersion?> leftOut = const {},
  }) async {
    return withReplicaClock(
      () async {
        Future<void>? captureWrite;
        if (onCapture != null) {
          final writerZone = Zone.current;
          _opened.captureDatabase.afterInsertMetadata = () async {
            captureWrite = writerZone.run(onCapture);
            // An unprotected writer can finish before payload reads resume.
            // A snapshot queues it until capture releases the write lock.
            await Future.any([
              captureWrite!,
              Future<void>.delayed(const Duration(milliseconds: 500)),
            ]);
          };
        }

        late OfflineSyncCapture capture;
        try {
          final peer = checkpoints == null
              ? null
              : await sync.resolvePeer(
                  rawSession,
                  spaceUuid,
                  checkpoints.replicaUuid,
                );
          final revision = OfflineSyncSpaceState.receiptFor(
            checkpoints ?? const [],
            nodeUuidFor(spaceUuid),
          );
          capture = await sync.captureChanges(
            onCapture == null ? rawSession : _opened.captureSession,
            checkpointsBySpaceUuid: {spaceUuid: revision},
            peerId: peer?.id,
            peerSchema: peerSchema,
            leftOut: leftOut,
          );
          for (final change in capture.changes) {
            await onChange?.call(change);
          }
        } finally {
          if (onCapture != null) {
            _opened.captureDatabase.afterInsertMetadata = null;
            await captureWrite;
          }
        }
        return DstBatch(
          nodeUuidFor(spaceUuid),
          capture.checkpoints.single.revision,
          capture.changes,
        );
      },
    );
  }

  /// Merges a complete capture and its durable receipt atomically.
  ///
  /// [sender] is the older version that sent it, if any.
  Future<void> merge(
    CrdtMergeSet changes,
    UuidValue spaceUuid, {
    OlderVersion? sender,
  }) async {
    final batch = changes is DstBatch ? changes : null;
    if (changes.isEmpty && batch == null) return;
    final peer = batch == null
        ? null
        : await sync.resolvePeer(
            rawSession,
            spaceUuid,
            batch.replicaUuid,
          );
    await withReplicaClock(
      () => sync.mergeInboundBatch(
        rawSession,
        userId: spaceUuid,
        spaceId: spaceUuid,
        mergeSet: changes,
        sourcePeerId: peer?.id,
        receivedRevision: batch?.revision,
        columnsUnknownToSender: sender == null
            ? null
            : (table) => sender.schema.columnsAddedBy(currentDstSchema, table),
      ),
    );
  }

  @override
  String toString() => name;
}

typedef _OpenedDatabase = ({
  OfflineSyncDatabaseSession session,
  OfflineSyncEngine sync,
  OutboundCaptureDatabase captureDatabase,
  OfflineSyncDatabaseSession captureSession,
});

/// The current version of the synchronized schema.
final OfflineSyncSchemaVersion currentDstSchema = OlderVersion(const {}).schema;

/// A receiver identity and its durable incoming positions, as on the wire.
class DstCheckpoint extends ListBase<OfflineSyncNodeCheckpoint> {
  DstCheckpoint(this.replicaUuid, Iterable<OfflineSyncNodeCheckpoint> entries)
    : _entries = List.unmodifiable(entries);

  final UuidValue replicaUuid;
  final List<OfflineSyncNodeCheckpoint> _entries;

  @override
  int get length => _entries.length;

  @override
  set length(int value) => throw UnsupportedError('Immutable receipt');

  @override
  OfflineSyncNodeCheckpoint operator [](int index) => _entries[index];

  @override
  void operator []=(int index, OfflineSyncNodeCheckpoint value) =>
      throw UnsupportedError('Immutable receipt');
}

/// Captured facts carry their sender identity and complete local revision bound.
class DstBatch extends ListBase<CrdtMergeChange> {
  DstBatch(this.replicaUuid, this.revision, Iterable<CrdtMergeChange> changes)
    : _changes = List.unmodifiable(changes);

  final UuidValue replicaUuid;
  final int revision;
  final List<CrdtMergeChange> _changes;

  @override
  int get length => _changes.length;

  @override
  set length(int value) => throw UnsupportedError('Immutable capture');

  @override
  CrdtMergeChange operator [](int index) => _changes[index];

  @override
  void operator []=(int index, CrdtMergeChange value) =>
      throw UnsupportedError('Immutable capture');
}

/// The identity of a merge change, used to deduplicate delivery.
///
/// The HLC string carries datetime, counter, and node, so it identifies the
/// authoring event; the remaining parts distinguish the several changes one
/// event can produce for the same row.
String dstChangeKey(CrdtMergeChange change) {
  final base =
      '${change.uuidSpaceId}|${change.tableName}|${change.uuidRowId}'
      '|${change.hlc}';
  return switch (change) {
    CrdtMergeUpdate(:final columnName) => 'U|$base|$columnName',
    CrdtMergeDelete(:final clFlag) => 'D|$base|$clFlag',
    CrdtMergeInsert() => 'I|$base',
  };
}

/// The outcome of applying one generated operation.
enum DstOperationOutcome {
  /// The operation committed.
  applied,

  /// The engine refused the operation by design - a no-action violation or a
  /// restored reference unavailable in space.
  rejected,

  /// There was nothing to act on (for example a delete with no rows yet).
  skipped,
}

/// Generates and applies random operations against a replica.
class DstOperations {
  /// Creates an operation generator bound to [random] and [ids].
  DstOperations(this.random, this.ids);

  /// The simulation's randomness.
  final DstRandom random;

  /// The simulation's seeded identifier source.
  final DstIds ids;

  /// Rejections the engine is expected to produce, recorded per run so a test
  /// can assert the simulation actually exercised the constrained paths.
  final List<String> rejections = [];

  /// Tables that half of the operations go to, such as the ones that differ
  /// between two versions of the application.
  final Set<DstTable> focus = {};

  final DstAuthoredOracle oracle = DstAuthoredOracle();
  final DstCoverage coverage = DstCoverage();
  final DstCausalLength _causalLength = DstCausalLength();
  final Map<DstReplica, DstSnapshot> _observed = {};

  /// Shared observation boundary for every local commit and delivered merge.
  List<DstViolation> observe(
    DstReplica replica,
    DstSnapshot snapshot, {
    DstSnapshot? before,
  }) {
    coverage.observe(snapshot, before: before ?? _observed[replica]);
    _observed[replica] = snapshot;
    return [
      ...DstOracle.invariants(snapshot),
      ..._causalLength.observe(replica.name, snapshot),
    ];
  }

  final Map<String, int> skippedPaths = {};
  final Map<String, int> unexpectedPaths = {};
  int validationFailures = 0;
  int get unexpected => unexpectedPaths.values.fold(0, (sum, value) => sum + value);
  int get attempted => attemptedPaths.values.fold(0, (sum, value) => sum + value);
  int get committed => appliedPaths.values.fold(0, (sum, value) => sum + value);
  int get skipped => skippedPaths.values.fold(0, (sum, value) => sum + value);

  /// Committed paths, retaining table and action so a sweep exposes omissions.
  final Map<String, int> appliedPaths = {};
  final Map<String, int> attemptedPaths = {};

  /// Applies one randomly chosen operation on [replica] in [spaceUuid].
  Future<DstOperationOutcome> step(
    DstReplica replica,
    UuidValue spaceUuid,
  ) async {
    final focused = focus.where(replica.has).toList();
    final table = focused.isNotEmpty && random.chance(0.5)
        ? random.pick(focused)
        : random.pick(DstTable.values.where(replica.has).toList());
    // Between versions, whole rows are what can overwrite an unknown field.
    final betweenVersions = focus.isNotEmpty;
    final action = random.weighted({
      DstAction.insert: 5,
      DstAction.update: 3,
      DstAction.delete: betweenVersions ? 4 : 2,
      DstAction.restore: betweenVersions ? 5 : 2,
      DstAction.fullRowUpdate: betweenVersions ? 4 : 2,
      DstAction.upsert: 2,
      DstAction.insertBatch: 2,
      DstAction.updateBatch: 2,
      DstAction.deleteBatch: 1,
      DstAction.swapUnique: 2,
      DstAction.updateWhere: 1,
      DstAction.deleteWhere: 1,
    });
    return apply(replica, spaceUuid, table: table, action: action);
  }

  /// Applies a scripted operation through the same path used by random runs.
  /// This also lets regressions pin a graph transition independently of the
  /// scheduling seed.
  Future<DstOperationOutcome> apply(
    DstReplica replica,
    UuidValue spaceUuid, {
    required DstTable table,
    required DstAction action,
  }) async {
    return perform(
      replica,
      spaceUuid,
      table: table,
      action: action,
      body: (tx, evidence, refusal) =>
          _apply(replica, spaceUuid, table, action, tx, evidence, refusal),
    );
  }

  /// Runs a concrete populated-workload operation through the same authoring,
  /// refusal and rollback boundary as random operations.
  Future<DstOperationOutcome> perform(
    DstReplica replica,
    UuidValue spaceUuid, {
    required DstTable table,
    required DstAction action,
    required Future<DstOperationOutcome> Function(
      Transaction,
      DstWriteEvidence,
      DstRejection,
    )
    body,
  }) async {
    final path = '${table.tableName}.${action.name}';
    attemptedPaths.update(path, (count) => count + 1, ifAbsent: () => 1);
    final before = await DstSnapshot.capture(replica);
    final evidence = DstWriteEvidence(before);
    final refusal = DstRejection(before, spaceUuid);
    final progressBefore = await _spaceProgress(replica);
    var recorded = false;
    var committed = false;
    var checked = false;
    try {
      final outcome = await replica.withReplicaClock(
        () => replica.session.db.transactionForUser(
          spaceUuid,
          (tx) => body(tx, evidence, refusal),
        ),
      );
      if (outcome == DstOperationOutcome.applied) {
        appliedPaths.update(path, (count) => count + 1, ifAbsent: () => 1);
        recorded = true;
        committed = true;
        final after = await DstSnapshot.capture(replica);
        final blockers = [
          ...refusal.deleteReasons(definiteOnly: true),
          ...refusal.reservedValueReasons(evidence),
          ...refusal.uniqueReasons(evidence),
        ];
        if (blockers.isNotEmpty) {
          throw StateError(
            'Blocked $path unexpectedly committed: $blockers\n'
            'Before:\n${before.renderSpace(spaceUuid)}\n'
            'Inputs: ${evidence.domainValues}\nAfter:\n${after.renderSpace(spaceUuid)}',
          );
        }
        final violations = [
          ...evidence.validate(after),
          ...observe(replica, after, before: before),
        ];
        if (violations.isNotEmpty) {
          throw StateError(
            '$path: $violations\nBefore:\n${before.renderSpace(spaceUuid)}\nInputs: ${evidence.values}\nAfter:\n${after.renderSpace(spaceUuid)}',
          );
        }
        oracle.accept(after, before: before);
        if (action == DstAction.swapUnique) {
          coverage.observeSwap(table, before, after, evidence.values.keys.toSet());
        }
        checked = true;
      }
      if (outcome == DstOperationOutcome.skipped) {
        skippedPaths.update(path, (count) => count + 1, ifAbsent: () => 1);
        recorded = true;
      }
      return outcome;
    } on Exception catch (exception) {
      final message = exception.toString();
      if (refusal.accepts(message, evidence)) {
        final after = await DstSnapshot.capture(replica);
        final progressAfter = await _spaceProgress(replica);
        if (_rollbackState(before, replica) != _rollbackState(after, replica) ||
            progressBefore != progressAfter) {
          throw StateError(
            'Rejected $path left domain or authored progress: $message\n'
            'Before: ${_rollbackState(before, replica)}\n'
            'After: ${_rollbackState(after, replica)}\n'
            'Scope progress before: $progressBefore\nAfter: $progressAfter',
          );
        }
        rejections.add(message);
        recorded = true;
        coverage.event('constrainedRejection', '$path/${rejections.length}');
        return DstOperationOutcome.rejected;
      }
      // Errors from the database cross an isolate boundary and arrive with no
      // engine frames, so the phase and target are attached here or they are
      // lost.
      throw StateError(
        'Local ${action.name} on ${table.tableName} at ${replica.name} '
        'failed: $exception; inputs: ${evidence.values}',
      );
    } finally {
      if (!recorded) {
        unexpectedPaths.update(path, (count) => count + 1, ifAbsent: () => 1);
      }
      if (committed && !checked) validationFailures++;
    }
  }

  Future<DstOperationOutcome> _apply(
    DstReplica replica,
    UuidValue spaceUuid,
    DstTable table,
    DstAction action,
    Transaction tx,
    DstWriteEvidence evidence,
    DstRejection refusal,
  ) async {
    final session = replica.session;
    void intend(
      TableRow<UuidValue?> row, {
      Set<String>? columns,
      bool insertDefaults = false,
    }) => evidence.write(
      table.tableName,
      row.toJson() as Map<String, dynamic>,
      columns: columns,
      insertDefaults: insertDefaults,
    );
    final model = table.model;
    final visible = await model.find(session, transaction: tx, spaceUuid: spaceUuid);

    if (action == DstAction.restore) {
      final all = await model.find(
        session,
        transaction: tx,
        includeHidden: true,
        spaceUuid: spaceUuid,
      );
      final visibleIds = visible.map((row) => row.id).toSet();
      final hidden = all.where((row) => !visibleIds.contains(row.id)).toList();
      final row = random.pickOrNull(hidden);
      if (row == null) return DstOperationOutcome.skipped;
      // Reuse the identity and pass the materialized row through. The engine
      // must recover any authored unique/FK claim retained behind projection.
      intend(row);
      evidence.visibility(table.tableName, [row.id!], deleted: false);
      await model.insert(session, row, tx);
      return DstOperationOutcome.applied;
    }

    if (action == DstAction.insert || action == DstAction.insertBatch) {
      final rows = <TableRow<UuidValue?>>[];
      final count = action == DstAction.insertBatch ? 2 : 1;
      for (var index = 0; index < count; index++) {
        final row = await _generatedRow(
          replica,
          table,
          tx,
          spaceUuid,
          insertDefaults: true,
        );
        if (row == null) return DstOperationOutcome.skipped;
        rows.add(row);
      }
      for (final row in rows) {
        intend(row, insertDefaults: true);
      }
      if (action == DstAction.insertBatch) {
        await model.insertBatch(session, rows, tx);
      } else {
        await model.insert(session, rows.single, tx);
      }
      return DstOperationOutcome.applied;
    }

    if (action == DstAction.upsert) {
      final all = await model.find(
        session,
        transaction: tx,
        includeHidden: true,
        spaceUuid: spaceUuid,
      );
      final existing = random.pickOrNull(all);
      final row = await _generatedRow(
        replica,
        table,
        tx,
        spaceUuid,
        existing: existing,
        insertDefaults:
            existing == null ||
            evidence.before.rows[table.tableName]![existing.id]!.visible,
      );
      if (row == null) return DstOperationOutcome.skipped;
      intend(
        row,
        insertDefaults:
            existing == null ||
            evidence.before.rows[table.tableName]![existing.id]!.visible,
      );
      if (existing != null &&
          !evidence.before.rows[table.tableName]![existing.id]!.visible) {
        evidence.visibility(table.tableName, [row.id!], deleted: false);
      }
      await model.upsert(session, row, tx);
      return DstOperationOutcome.applied;
    }

    if (visible.isEmpty) return DstOperationOutcome.skipped;
    final first = random.pick(visible);
    if (action == DstAction.delete) {
      refusal.delete(table, [first.id!]);
      evidence.visibility(table.tableName, [first.id!], deleted: true);
      await model.delete(session, first, tx);
      return DstOperationOutcome.applied;
    }

    final rest = visible.where((row) => row.id != first.id).toList();
    final second = random.pickOrNull(rest);
    final selected = [first, ?second];
    if (action == DstAction.deleteBatch) {
      refusal.delete(table, selected.map((row) => row.id!));
      evidence.visibility(
        table.tableName,
        selected.map((row) => row.id!),
        deleted: true,
      );
      await model.deleteBatch(session, selected, tx);
      return DstOperationOutcome.applied;
    }
    if (action == DstAction.deleteWhere) {
      refusal.delete(table, selected.map((row) => row.id!));
      evidence.visibility(
        table.tableName,
        selected.map((row) => row.id!),
        deleted: true,
      );
      await model.deleteWhere(session, selected.map((row) => row.id!).toSet(), tx);
      return DstOperationOutcome.applied;
    }

    if (action == DstAction.swapUnique) {
      if (second == null) return DstOperationOutcome.skipped;
      final indexes = [
        for (final index in dstUniqueIndexes)
          if (index.table == table &&
              index.columns.every((column) => replica.has(table, column)))
            index,
      ];
      final index = random.pickOrNull(indexes);
      if (index == null) return DstOperationOutcome.skipped;
      final columns = index.columns.where((column) => column != 'spaceId').toSet();
      final left = first.toJson() as Map<String, dynamic>;
      final right = second.toJson() as Map<String, dynamic>;
      final swappedLeft = {
        ...left,
        for (final column in columns) column: right[column],
      };
      final swappedRight = {
        ...right,
        for (final column in columns) column: left[column],
      };
      intend(model.fromJson(swappedLeft), columns: columns);
      intend(model.fromJson(swappedRight), columns: columns);
      await model.updateBatch(
        session,
        [model.fromJson(swappedLeft), model.fromJson(swappedRight)],
        columns,
        tx,
      );
      return DstOperationOutcome.applied;
    }

    final columns = _columns(replica, table);
    if (action == DstAction.fullRowUpdate) {
      // A full model from a read often passes repaired fields back unchanged.
      // Change an unrelated value where possible, but omit the column filter:
      // this intentionally touches fields even when their values stay the same.
      final unrelated = columns
          .where(
            (column) =>
                !dstForeignKeys.any(
                  (edge) => edge.child == table && edge.column == column,
                ) &&
                !dstUniqueIndexes.any(
                  (index) => index.table == table && index.columns.contains(column),
                ),
          )
          .toList();
      final changed = unrelated.isEmpty ? <String>{} : {random.pick(unrelated)};
      final row = await _generatedRow(
        replica,
        table,
        tx,
        spaceUuid,
        existing: first,
        columns: changed,
      );
      if (row == null) return DstOperationOutcome.skipped;
      intend(row);
      await model.update(session, row, null, tx);
      return DstOperationOutcome.applied;
    }

    final changed = {random.pick(columns)};
    final updatedFirst = await _generatedRow(
      replica,
      table,
      tx,
      spaceUuid,
      existing: first,
      columns: changed,
    );
    if (updatedFirst == null) return DstOperationOutcome.skipped;
    if (action == DstAction.updateWhere) {
      final data = updatedFirst.toJson() as Map<String, dynamic>;
      for (final row in selected) {
        evidence.write(table.tableName, {
          ...row.toJson() as Map<String, dynamic>,
          for (final column in changed) column: data[column],
        }, columns: changed);
      }
      await model.updateWhere(session, selected.map((row) => row.id!).toSet(), {
        for (final column in changed) column: data[column],
      }, tx);
    } else if (action == DstAction.updateBatch) {
      final updated = [updatedFirst];
      if (second != null) {
        final row = await _generatedRow(
          replica,
          table,
          tx,
          spaceUuid,
          existing: second,
          columns: changed,
        );
        if (row == null) return DstOperationOutcome.skipped;
        updated.add(row);
      }
      for (final row in updated) {
        intend(row, columns: changed);
      }
      await model.updateBatch(session, updated, changed, tx);
    } else {
      intend(updatedFirst, columns: changed);
      await model.update(session, updatedFirst, changed, tx);
    }
    return DstOperationOutcome.applied;
  }

  List<String> _columns(DstReplica replica, DstTable table) => table.definition.columns
      .where((column) => column.name != 'id' && column.name != 'spaceId')
      .where((column) => replica.has(table, column.name))
      .map((column) => column.name)
      .toList();

  Future<TableRow<UuidValue?>?> _generatedRow(
    DstReplica replica,
    DstTable table,
    Transaction tx,
    UuidValue spaceUuid, {
    TableRow<UuidValue?>? existing,
    Set<String>? columns,
    bool insertDefaults = false,
  }) async {
    final session = replica.session;
    final data = existing == null
        ? <String, dynamic>{'id': _newId().toJson()}
        : existing.toJson() as Map<String, dynamic>;
    final changed =
        columns ??
        (existing == null
            ? _columns(replica, table).toSet()
            : {random.pick(_columns(replica, table))});
    for (final column in table.definition.columns.where(
      (column) => changed.contains(column.name),
    )) {
      final edges = dstForeignKeys.where(
        (edge) => edge.child == table && edge.column == column.name,
      );
      if (edges.isNotEmpty) {
        final edge = edges.single;
        final parents = await edge.parent.model.find(
          session,
          transaction: tx,
          spaceUuid: spaceUuid,
        );
        final parent = random.pickOrNull(parents);
        if (parent == null && !edge.nullable) return null;
        var value = edge.nullable && random.chance(0.25)
            ? null
            : (parent?.toJson() as Map<String, dynamic>?)?[edge.parentColumn];
        // An omitted persisted default is an actual insert reference. Keep
        // exercising defaults when legal, but do not generate cross-space or
        // missing default targets and call those valid operations.
        if (insertDefaults &&
            value == null &&
            edge.defaultValue != null &&
            !parents.any((row) => row.id == edge.defaultValue)) {
          if (parent == null) return null;
          value = (parent.toJson() as Map<String, dynamic>)[edge.parentColumn];
        }
        data[column.name] = value;
      } else if (column.isNullable && random.chance(0.25)) {
        data[column.name] = null;
      } else if ((column.dartType ?? '').startsWith('String')) {
        final unique = dstUniqueIndexes.any(
          (index) => index.table == table && index.columns.contains(column.name),
        );
        data[column.name] = unique
            ? dstUniqueTextValues[random.nextInt(dstUniqueTextValues.length)]
            : _name(column.name);
      } else if ((column.dartType ?? '').startsWith('UuidValue')) {
        data[column.name] = dstUniqueValues[random.nextInt(dstUniqueValues.length)]
            .toJson();
      } else if ((column.dartType ?? '').startsWith('int')) {
        data[column.name] = random.nextInt(4);
      } else {
        data[column.name] = dstTypedScalarJson(column.dartType, random.nextInt(1000));
      }
    }
    // A visible-row upsert supplies every model field, so persisted defaults
    // also apply to null fields that this operation did not choose to change.
    // Keep those defaults when legal; otherwise supply a real space-local
    // parent, just as for a newly generated FK above.
    if (insertDefaults) {
      for (final edge in dstForeignKeys.where(
        (edge) =>
            edge.child == table &&
            replica.has(table, edge.column) &&
            edge.defaultValue != null &&
            !changed.contains(edge.column) &&
            data[edge.column] == null,
      )) {
        final parents = await edge.parent.model.find(
          session,
          transaction: tx,
          spaceUuid: spaceUuid,
        );
        if (parents.any((row) => row.id == edge.defaultValue)) continue;
        final parent = random.pickOrNull(parents);
        if (parent == null) return null;
        data[edge.column] =
            (parent.toJson() as Map<String, dynamic>)[edge.parentColumn];
      }
    }
    return table.model.fromJson(data);
  }

  UuidValue _newId() => ids.next();

  String _name(String prefix) => '$prefix-${random.nextInt(1000)}';

  static String _rollbackState(DstSnapshot snapshot, DstReplica replica) => [
    for (final space in replica.spaceUuids) snapshot.renderSpace(space),
    snapshot.renderRawMetadata(),
  ].join('\n');

  static Future<String> _spaceProgress(DstReplica replica) async {
    final nodes = await OfflineSyncSpaceNode.db.find(replica.rawSession);
    final values = nodes.map((node) => node.toJson().toString()).toList()..sort();
    return values.join('\n');
  }
}

enum DstAction {
  insert,
  update,
  delete,
  restore,
  fullRowUpdate,
  upsert,
  insertBatch,
  updateBatch,
  deleteBatch,
  swapUnique,
  updateWhere,
  deleteWhere,
}
