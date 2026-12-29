import 'dart:async';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_shared/log.dart' show LogConvenience, log;

import '../generated/protocol.dart';
import 'commit_hints.dart';

/// Commit hints through Serverpod's [MessageCentral], the default transport.
///
/// With Redis enabled, hints reach every server process subscribed to the
/// channel. Without Redis, the message central delivers within this process
/// only, where the transport drops its own messages: same-process streams
/// already wake when the commit happens. Either way, the same code runs.
///
/// Delivery is best-effort. Durable recovery polling still finds commits whose
/// hint was lost, for example while Redis is unavailable.
class MessageCentralSyncCommitHints implements OfflineSyncCommitHints {
  /// Listens on [channel] through a session of [serverpod] that lasts until
  /// [close].
  MessageCentralSyncCommitHints(
    Serverpod serverpod, {
    this.channel = 'serverpod_offline_sync.commitHints',
  }) : _session = InternalSession(server: serverpod.server, enableLogging: false) {
    _messages.addListener(_session, channel, _receive);
  }

  final Session _session;

  /// The message central channel shared by every process of the deployment.
  final String channel;

  final _origin = const Uuid().v4();
  final _changes = StreamController<Map<UuidValue, int>>.broadcast();
  bool _closed = false;
  bool _failing = false;

  MessageCentral get _messages => _session.server.messageCentral;

  @override
  Stream<Map<UuidValue, int>> get changes => _changes.stream;

  @override
  void publish(Map<UuidValue, int> revisions) {
    if (_closed || revisions.isEmpty) return;
    final hint = OfflineSyncCommitHint(origin: _origin, revisions: Map.of(revisions));
    // Detached from the committing request, so its zone and lifetime cannot
    // affect delivery and a failure cannot reach the committed write.
    unawaited(Zone.root.run(() => _post(hint)));
  }

  Future<void> _post(OfflineSyncCommitHint hint) async {
    bool posted;
    try {
      posted = await _messages.postMessage(channel, hint);
    } on Object catch (error) {
      _report('$error');
      return;
    }
    if (posted) {
      _failing = false;
    } else {
      _report('the message central did not accept it');
    }
  }

  /// Logs the first failure of a run; durable recovery covers lost hints.
  void _report(String reason) {
    if (_failing) return;
    _failing = true;
    log.warning(
      'Offline sync could not publish a commit hint: $reason. Other '
      'processes still see the changes at their next recovery scan.',
    );
  }

  void _receive(SerializableModel message) {
    if (_closed ||
        message is! OfflineSyncCommitHint ||
        message.origin == _origin ||
        message.revisions.isEmpty ||
        message.revisions.values.any((revision) => revision < 0)) {
      return;
    }
    _changes.add(Map.unmodifiable(message.revisions));
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    // Closing the session also removes its message central listener.
    await _session.close();
    await _changes.close();
  }
}
