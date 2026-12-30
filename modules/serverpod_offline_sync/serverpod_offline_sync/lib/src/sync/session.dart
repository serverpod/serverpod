part of 'engine.dart';

/// One independent sender, one serial merger, and an always-reading control
/// path. No database transaction spans a peer acknowledgement or stream wait.
class _SyncSession {
  _SyncSession(
    this.engine,
    this.session, {
    required this.userId,
    required Stream<OfflineSyncStreamEvent> inbound,
    required OfflineSyncPeerMode mode,
    required this.once,
    required this.onMergeSuccess,
  }) : spaces = OfflineSyncSpaceState(
         session,
         userId: userId,
         mode: mode,
         projectionSchemaHash: engine.currentSyncTablesHash,
       ),
       input = StreamIterator(inbound) {
    output = StreamController<OfflineSyncStreamEvent>(
      onListen: () => unawaited(_run()),
      onCancel: _cancel,
    );
  }

  final OfflineSyncEngine engine;
  final DatabaseSession session;
  final UuidValue userId;
  final bool once;
  final OfflineSyncOnMergeSuccess? onMergeSuccess;
  final OfflineSyncSpaceState spaces;
  final StreamIterator<OfflineSyncStreamEvent> input;
  late final StreamController<OfflineSyncStreamEvent> output;
  final cancellation = OfflineSyncCancellation();
  late OfflineSyncPeer peer;

  /// The version of the schema that the peer announced. Null on a follower,
  /// which only syncs with its own version.
  OfflineSyncSchemaVersion? peerSchema;

  /// Spaces that the peer holds through another version than [peerSchema], with
  /// that version, or null if it's unknown. Every batch for them carries what
  /// that version left out, until the peer commits one.
  final leftOut = <UuidValue, OfflineSyncSchemaVersion?>{};
  final subscriptions = <UuidValue, void Function()>{};
  final completion = Completer<void>();
  final settled = Completer<void>();

  Future<void> spaceWork = Future.value();
  Future<void> reports = Future.value();
  bool reportFailed = false;
  Future<void>? sending;
  Future<void>? merging;
  Future<void>? handling;
  OfflineSyncRecoverySubscription? recovery;
  Object? failure;
  StackTrace? failureStack;
  _SentBatch? inFlight;
  List<CrdtMergeChange> incoming = [];
  int nextIncomingId = 1;
  int nextOutgoingId = 1;
  bool inboundBusy = false;
  bool connected = false;
  bool ready = false;
  bool peerReady = false;
  bool dirty = true;
  bool stopped = false;
  bool uploadSent = false;
  bool uploadCommitted = false;
  bool finalRequested = false;
  bool finalApplied = false;
  int pass = 0;
  DateTime? lastCapture;

  Stream<OfflineSyncStreamEvent> get stream => output.stream;

  void _stage(String phase) => OfflineSyncDiagnostics.event('sync.stage', {
    'phase': phase,
  });

  void _emit(OfflineSyncStreamEvent event) {
    if (!stopped && !output.isClosed) output.add(event);
  }

  void _fail(Object error, StackTrace stack) {
    if (completion.isCompleted) return;
    failure = error;
    failureStack = stack;
    completion.complete();
  }

  void _finish() {
    if (!completion.isCompleted) completion.complete();
  }

  Future<void> _cancel() async {
    if (settled.isCompleted) return;
    stopped = true;
    cancellation.cancel();
    _finish();
    // Signal the transaction before joining any pending SQL or protocol work.
    await input.cancel().timeout(const Duration(milliseconds: 200), onTimeout: () {});
    await settled.future;
  }

  Future<void> _run() async {
    try {
      await engine.wrapDatabase(session.db).ensureInitialized();
      if (stopped) return;
      _stage('handshake.localNode');
      final localNode = await OfflineSyncSpaceManager(
        session,
      ).getOrCreateUserNode(userId);
      if (stopped) return;

      spaces.localNodeId = localNode.uuidNodeId;

      _stage('handshake.reconcileSpaces');
      await spaces.reconcile();
      // The authoritative side answers in the version of the schema that the
      // follower announces, so it waits for the follower's Connect.
      if (!spaces.isAuthoritative) {
        _connect(engine.currentSyncTablesHash);

        // Resume vectors can travel with initialization, before the peer's
        // hello arrives. Cache entries never grant access on the server.
        final cachedGrants = await OfflineSyncSpaceMembership.memberGrants(
          session,
          userId,
        );
        for (final grant in cachedGrants) {
          await _sendCursor(grant.uuidSpaceId);
        }
      }
      if (stopped) return;

      _stage('handshake.waitForPeerConnect');
      unawaited(_read());
      await completion.future;
    } on Object catch (error, stack) {
      _fail(error, stack);
    } finally {
      stopped = true;
      cancellation.cancel();
      if (failure != null) {
        await input.cancel().timeout(
          const Duration(milliseconds: 200),
          onTimeout: () {},
        );
      }
      // All callbacks and SQL settle before the caller releases its session.
      _stage('cleanup.join');
      await sending;
      await merging;
      await spaceWork;
      // Join callbacks for the current frame, without waiting for peer EOF.
      await handling;
      await recovery?.close();
      for (final unsubscribe in subscriptions.values) {
        unsubscribe();
      }
      subscriptions.clear();
      incoming.clear();
      inFlight = null;
      _stage('cleanup');
      if (failure != null && !output.isClosed) {
        output.addError(failure!, failureStack);
      }
      _stage('finished');
      unawaited(output.close());
      settled.complete();
    }
  }

  Future<void> _withSpaces(Future<void> Function() action) {
    final work = spaceWork.then<void>((_) async {
      if (!stopped) await action();
    });
    spaceWork = work.catchError(_fail);
    return work;
  }

  void _connect(String syncTablesHash) {
    _emit(
      OfflineSyncConnect(
        localNodeId: spaces.localNodeId,
        syncTablesHash: syncTablesHash,
        spaces: spaces.localGrants,
      ),
    );
    spaces.markAnnounced();
  }

  /// Answers a follower with the hash it sent if its version can still sync.
  ///
  /// A follower compares the hash it receives with its own. One that can't sync
  /// gets the current hash first, so both sides report the mismatch.
  Future<void> _acceptFollower(String syncTablesHash) async {
    final schema = await engine._schemaHistory.findSyncable(syncTablesHash);
    _connect(schema?.hash ?? engine.currentSyncTablesHash);
    if (schema == null) engine._validateSyncTablesHash(syncTablesHash);
    peerSchema = schema;
  }

  Future<void> _sendCursor(UuidValue id) async {
    if (!spaces.markHandshakeSent(id)) return;
    final progress = await engine._readPeerCheckpoints(
      session,
      userId: userId,
      spaceId: id,
    );
    if (peerSchema case final schema?) {
      final checkpoint = progress.where((entry) => entry.peerId == peer.id).firstOrNull;
      final heldHash = checkpoint?.syncTablesHash ?? peer.syncTablesHash;
      leftOut.remove(id);
      if (heldHash != schema.hash) {
        final held = heldHash == null
            ? await engine._schemaHistory.findUnrecorded()
            : await engine._schemaHistory.find(heldHash);
        if (held != null && held.includes(schema)) {
          // From here on, the peer misses what its version doesn't have.
          await _recordCaughtUp({id});
        } else {
          leftOut[id] = held;
        }
      }
    }
    _emit(engine._sinceRevision(id, progress));
  }

  /// Remembers that the peer has everything of [ids] that its version has.
  Future<void> _recordCaughtUp(Set<UuidValue> ids) async {
    if (ids.isEmpty) return;
    await engine._recordPeerSchema(
      session,
      peer: peer,
      spaceIds: ids,
      syncTablesHash: peerSchema!.hash,
    );
    ids.forEach(leftOut.remove);
  }

  void _subscribe() {
    if (once || stopped) return;
    final active = spaces.activeSpaceIds.toSet();
    recovery ??= engine._databaseContext.watchCommittedState(
      session: session,
      userId: userId,
      spaces: active,
      onChanged: _wake,
    );
    recovery!.updateSpaces(active);
    for (final id in subscriptions.keys.toList()) {
      if (!active.contains(id)) subscriptions.remove(id)!();
    }
    for (final id in active) {
      subscriptions.putIfAbsent(
        id,
        () => engine._databaseContext.onSpaceChanged(id, _wake),
      );
    }
  }

  Future<void> _read() async {
    try {
      while (await input.moveNext()) {
        // On successful finite completion, drain the transport to EOF. Waiting
        // for that EOF before closing output would deadlock the two peers.
        if (completion.isCompleted || stopped) continue;
        handling = _handle(input.current).catchError(_fail);
        await handling;
        handling = null;
      }
      if (completion.isCompleted) return;
      if (once || incoming.isNotEmpty) {
        throw const OfflineSyncStreamClosedException(phase: 'committed sync boundary');
      }
      // A callback still running for a committed batch can fail the session.
      await merging;
      _finish();
    } on Object catch (error, stack) {
      if (!stopped) _fail(error, stack);
    }
  }

  Never _unexpected(OfflineSyncStreamEvent event, String expected) {
    throw OfflineSyncUnexpectedEventException(expected: expected, received: event);
  }

  Future<void> _handle(OfflineSyncStreamEvent event) async {
    if (!connected && event is! OfflineSyncConnect) {
      _unexpected(event, 'OfflineSyncConnect');
    }
    switch (event) {
      case OfflineSyncConnect():
        if (connected) _unexpected(event, 'one initial Connect');
        if (spaces.isAuthoritative) {
          await _acceptFollower(event.syncTablesHash);
        } else {
          engine._validateSyncTablesHash(event.syncTablesHash);
        }
        peer = await engine.resolvePeer(
          session,
          userId,
          event.localNodeId,
          syncTablesHash: peerSchema?.hash,
        );
        connected = true;
        OfflineSyncDiagnostics.event('sync.peer', {
          'peerNodeId': event.localNodeId.toString(),
        });
        await _withSpaces(() async {
          await spaces.adoptPeerGrants(event.spaces);
          for (final id in spaces.activeSpaceIds) {
            await _sendCursor(id);
          }
          _subscribe();
        });
        if (stopped) return;
        if (!ready) {
          ready = true;
          if (!once || spaces.isAuthoritative) _emit(OfflineSyncReady());
        }
        _stage('active');
      case OfflineSyncReady():
        if (peerReady || spaces.hasIncompleteActiveHandshake) {
          _unexpected(event, 'complete initial resume vectors followed by one Ready');
        }
        peerReady = true;
        _wake();
      case OfflineSyncSpaceSet():
        await _withSpaces(() async {
          await spaces.adoptPeerGrants(event.spaces);
          for (final id in spaces.activeSpaceIds) {
            await _sendCursor(id);
          }
          _subscribe();
        });
        _wake();
      case OfflineSyncSinceRevision():
        if (spaces.accepts(event.uuidSpaceId)) {
          spaces.recordPeerHandshake(event.uuidSpaceId, event);
          _wake();
        }
      case OfflineSyncMergeChunk():
        _checkIncoming(event, event.batchId);
        incoming.addAll(event.changes);
      case OfflineSyncEndOfBatch():
        _checkIncoming(event, event.batchId);
        if (event.finalForOnce != once) {
          // A server may send ordinary snapshots before the final once boundary.
          if (event.finalForOnce || spaces.isAuthoritative) {
            _unexpected(event, 'a batch boundary matching this session mode');
          }
        }
        final changes = incoming;
        incoming = [];
        inboundBusy = true;
        merging = _merge(event, changes).catchError(_fail);
      case OfflineSyncCommitted():
        final batch = inFlight;
        if (!peerReady || batch == null || batch.id != event.batchId) {
          _unexpected(event, 'the acknowledgement for the outstanding batch');
        }
        // The peer commits only the spaces it still accepts and names the rest.
        final skipped = {...?event.skippedSpaces};
        for (final checkpoint in batch.checkpoints) {
          if (skipped.contains(checkpoint.uuidSpaceId)) continue;
          spaces.advanceCheckpoint(checkpoint.uuidSpaceId, checkpoint.revision);
        }
        for (final entry in batch.reportedHlcs.entries) {
          if (skipped.contains(entry.key)) continue;
          spaces.recordReportedHlc(entry.key, entry.value);
        }
        await _recordCaughtUp(batch.leftOut.difference(skipped));
        inFlight = null;
        lastCapture = clock.now();
        OfflineSyncDiagnostics.event('sync.batchCommitted', {'batchId': event.batchId});
        // Queue every space's event before awaiting any, so an inbound commit
        // can't come between the events of one acknowledgement.
        await Future.wait([
          for (final id in batch.sentSpaces)
            if (!skipped.contains(id))
              _report(id, received: false, batchHlc: batch.reportedHlcs[id]),
        ]);
        if (batch.finalForOnce) {
          if (spaces.isAuthoritative) {
            _finish();
          } else {
            uploadCommitted = true;
            if (finalApplied) _finish();
          }
        }
        _scheduleSend();
      case OfflineSyncClose():
        if (once) _unexpected(event, 'a committed finite batch boundary');
        incoming.clear();
        await merging;
        _finish();
    }
  }

  void _checkIncoming(OfflineSyncStreamEvent event, int id) {
    if (!peerReady ||
        inboundBusy ||
        id != nextIncomingId ||
        finalApplied ||
        finalRequested) {
      _unexpected(event, 'batch $nextIncomingId with no uncommitted predecessor');
    }
  }

  Future<void> _merge(
    OfflineSyncEndOfBatch boundary,
    List<CrdtMergeChange> changes,
  ) async {
    final skipped = <UuidValue>[];
    await OfflineSyncDiagnostics.measure('sync.inboundBatch', () async {
      final groups = <UuidValue, List<CrdtMergeChange>>{};
      for (final change in changes) {
        groups.putIfAbsent(change.uuidSpaceId, () => []).add(change);
      }
      final revisions = <UuidValue, int>{};
      for (final checkpoint in boundary.checkpoints) {
        if (checkpoint.revision < 0 || revisions.containsKey(checkpoint.uuidSpaceId)) {
          throw StateError('Invalid or duplicate batch checkpoint.');
        }
        revisions[checkpoint.uuidSpaceId] = checkpoint.revision;
      }
      if (groups.keys.any((id) => !revisions.containsKey(id))) {
        throw StateError('A batch must cover every changed space.');
      }
      for (final entry in revisions.entries) {
        cancellation.throwIfCancelled();
        if (!spaces.accepts(entry.key)) {
          skipped.add(entry.key);
          continue;
        }
        final mergeSet = groups[entry.key] ?? const <CrdtMergeChange>[];
        final outcome = await engine.mergeInboundBatch(
          session,
          userId: userId,
          spaceId: entry.key,
          mergeSet: mergeSet,
          sourcePeerId: peer.id,
          receivedRevision: entry.value,
          cancellation: cancellation,
          requireWriteAccess: spaces.isAuthoritative,
          columnsUnknownToSender: switch (peerSchema) {
            null => null,
            final schema => (table) => schema.columnsAddedBy(
              engine._schemaHistory.current,
              table,
            ),
          },
        );
        if (mergeSet.isNotEmpty) {
          await _report(
            entry.key,
            received: true,
            batchHlc: outcome.syncedHlc,
            affectedTables: outcome.affectedTables,
          );
        }
      }
    }, data: {'batchId': boundary.batchId, 'changes': changes.length});
    cancellation.throwIfCancelled();
    nextIncomingId++;
    inboundBusy = false;
    if (boundary.finalForOnce) {
      if (spaces.isAuthoritative) {
        finalRequested = true;
      } else {
        finalApplied = true;
      }
    }
    _emit(
      OfflineSyncCommitted(
        batchId: boundary.batchId,
        skippedSpaces: skipped.isEmpty ? null : skipped,
      ),
    );
    // The follower has proof of the upload commit and has itself committed the
    // final download. Flush its acknowledgement and close its sending half;
    // another server confirmation cannot add durability to either boundary.
    if (once && !spaces.isAuthoritative && finalApplied && uploadCommitted) {
      _finish();
    }
    OfflineSyncDiagnostics.event('sync.batchApplied', {
      'batchId': boundary.batchId,
      'changes': changes.length,
    });
    _wake();
  }

  /// Reports one committed batch for [spaceId] in one direction.
  ///
  /// The event is built and queued at once, with the session's committed clock
  /// for the space, and delivered after every event queued before it. An
  /// observer then sees each space's `syncedHlc` grow, even when the other
  /// direction commits while it runs.
  Future<void> _report(
    UuidValue spaceId, {
    required bool received,
    required Hlc? batchHlc,
    Set<String> affectedTables = const {},
  }) {
    if (received && batchHlc != null) spaces.recordReportedHlc(spaceId, batchHlc);
    final syncedHlc = spaces.reportedHlcOf(spaceId);
    if (syncedHlc == null || batchHlc == null) {
      OfflineSyncDiagnostics.event('sync.mergeReportSkipped', {
        'reason': 'noCommittedFact',
        'spaceId': spaceId.toString(),
      });
      return Future.value();
    }
    final callback = onMergeSuccess;
    if (callback == null) return Future.value();
    final event = received
        ? OfflineSyncReceivedMerge(
            syncingUserId: userId,
            spaceUuid: spaceId,
            peerNodeId: peer.peerUuid,
            syncedHlc: syncedHlc,
            batchHlc: batchHlc,
            affectedTables: affectedTables,
          )
        : OfflineSyncSentMerge(
            syncingUserId: userId,
            spaceUuid: spaceId,
            peerNodeId: peer.peerUuid,
            syncedHlc: syncedHlc,
            batchHlc: batchHlc,
          );
    final delivery = reports.then((_) async {
      // The failure ends the session, so later events are not delivered.
      if (reportFailed) return;
      OfflineSyncDiagnostics.event('sync.mergeReportStart');
      try {
        await callback(event);
      } on Object {
        reportFailed = true;
        rethrow;
      }
      OfflineSyncDiagnostics.event('sync.mergeReportEnd');
    });
    // A failed delivery fails the session where it is awaited, not the next one.
    reports = delivery.then((_) {}, onError: (Object _) {});
    return delivery;
  }

  void _wake() {
    dirty = true;
    _scheduleSend();
  }

  bool get _canSend =>
      !stopped &&
      !completion.isCompleted &&
      ready &&
      peerReady &&
      inFlight == null &&
      !(once && !spaces.isAuthoritative && uploadSent);

  void _scheduleSend() {
    if (!_canSend || sending != null || !dirty) return;
    sending = _send().catchError(_fail).whenComplete(() {
      sending = null;
      if (dirty) _scheduleSend();
    });
  }

  Future<void> _send() async {
    while (_canSend && dirty) {
      if (lastCapture != null &&
          !once &&
          engine._continuousSyncInterval > Duration.zero) {
        final delay =
            engine._continuousSyncInterval - clock.now().difference(lastCapture!);
        if (delay > Duration.zero) {
          await Future.any([Future<void>.delayed(delay), completion.future]);
          if (!_canSend) return;
        }
      }
      // Hints received during capture must trigger another pass. ACKs themselves
      // do not mark the database dirty and therefore cause no empty rescans.
      dirty = false;
      await _withSpaces(() async {
        await spaces.reconcile();
        if (spaces.shouldAnnounce) {
          _emit(OfflineSyncSpaceSet(spaces: spaces.localGrants));
          spaces.markAnnounced();
        }
        for (final id in spaces.activeSpaceIds) {
          await _sendCursor(id);
        }
        _subscribe();
      });
      if (!_canSend || (once && spaces.hasIncompleteActiveHandshake)) return;

      // A complete finite upload is already being committed. Its completion
      // wakes the sender with the final boundary, avoiding a snapshot that
      // would immediately need replacing. Partial uploads and continuous
      // sessions still allow both directions to progress independently.
      if (once && spaces.isAuthoritative && inboundBusy) {
        dirty = false;
        OfflineSyncDiagnostics.event('sync.captureDeferredForUpload');
        return;
      }

      // Commits during membership preparation are included by this upcoming
      // snapshot. Only hints received after this point need another capture.
      dirty = false;
      final finalForOnce = once && (!spaces.isAuthoritative || finalRequested);
      lastCapture = clock.now();
      final passId = ++pass;
      final previous = spaces.sendableCheckpoints;
      final toCatchUp = Map.of(leftOut);
      final capture = await OfflineSyncDiagnostics.measure(
        'sync.outboundCapture',
        () => engine.captureChanges(
          session,
          checkpointsBySpaceUuid: previous,
          peerId: peer.id,
          peerSchema: peerSchema,
          leftOut: toCatchUp,
        ),
        data: {'pass': passId},
      );
      if (!_canSend) return;
      final outbound = capture.changes;
      final sentSpaces = outbound.map((change) => change.uuidSpaceId).toSet();
      final receipts = <OfflineSyncSpaceCheckpoint>[];
      for (final checkpoint in capture.checkpoints) {
        if (sentSpaces.contains(checkpoint.uuidSpaceId)) {
          receipts.add(checkpoint);
        } else {
          // This complete range has no unknown facts for this peer. It needs
          // no receiver write, including when another space has outgoing data.
          spaces.advanceCheckpoint(checkpoint.uuidSpaceId, checkpoint.revision);
        }
      }
      // Nothing was left out of the spaces that have nothing to send.
      await _recordCaughtUp({
        for (final checkpoint in capture.checkpoints)
          if (toCatchUp.containsKey(checkpoint.uuidSpaceId) &&
              !sentSpaces.contains(checkpoint.uuidSpaceId))
            checkpoint.uuidSpaceId,
      });
      if (outbound.isNotEmpty || finalForOnce) {
        final id = nextOutgoingId++;
        inFlight = _SentBatch(
          id,
          outbound,
          receipts,
          sentSpaces,
          leftOut: sentSpaces.where(toCatchUp.containsKey).toSet(),
          finalForOnce: finalForOnce,
        );
        if (once && !spaces.isAuthoritative) {
          uploadSent = true;
          // Announce finite readiness with the prepared upload. Otherwise the
          // server may start an obsolete capture while we are still preparing
          // this batch. Its own Ready already permits our local capture.
          _emit(OfflineSyncReady());
        }
        for (var start = 0; start < outbound.length; start += engine._syncBatchSize) {
          final end = (start + engine._syncBatchSize).clamp(0, outbound.length);
          _emit(
            OfflineSyncMergeChunk(batchId: id, changes: outbound.sublist(start, end)),
          );
        }
        _emit(
          OfflineSyncEndOfBatch(
            batchId: id,
            finalForOnce: finalForOnce,
            checkpoints: receipts,
          ),
        );
        OfflineSyncDiagnostics.event('sync.batchSent', {
          'batchId': id,
          'changes': outbound.length,
          'finalForOnce': finalForOnce,
        });
      }
      OfflineSyncDiagnostics.event('sync.outboundIdle', {'pass': passId});
    }
  }
}

class _SentBatch {
  _SentBatch(
    this.id,
    Iterable<CrdtMergeChange> changes,
    this.checkpoints,
    this.sentSpaces, {
    required this.leftOut,
    required this.finalForOnce,
  }) {
    // Keep only snapshot bounds and callback clocks while awaiting the ACK.
    // Neither needs row payloads after their frames have been consumed.
    for (final change in changes) {
      reportedHlcs[change.uuidSpaceId] = change.hlc.maxBetween(
        reportedHlcs[change.uuidSpaceId],
      );
    }
  }

  final int id;
  final reportedHlcs = <UuidValue, Hlc>{};
  final List<OfflineSyncSpaceCheckpoint> checkpoints;
  final Set<UuidValue> sentSpaces;

  /// Spaces for which this batch carries everything the peer's previous version
  /// left out.
  final Set<UuidValue> leftOut;
  final bool finalForOnce;
}
