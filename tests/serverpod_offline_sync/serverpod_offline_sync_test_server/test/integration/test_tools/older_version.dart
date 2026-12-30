import 'dart:async';
import 'dart:convert';

import 'package:serverpod_database/serverpod_database.dart' hide Protocol;
import 'package:serverpod_offline_sync/src/sync/schema_history.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart'
    hide Protocol;
import 'package:serverpod_offline_sync_test_client/serverpod_offline_sync_test_client.dart';

import 'client_session.dart';
import 'sync_topology.dart';

/// An earlier version of the test application: the current one without some
/// synced tables and columns.
///
/// The generated models and the physical tables stay those of the current
/// version. The engine only works with what the version declares, so on such a
/// replica the omitted columns keep the value that adding them would give.
/// [strip] removes them from what the replica exchanges, as its own models
/// would.
class OlderVersion extends DatabaseSerializationManager {
  /// Creates the version without [omits], which holds table names and
  /// `table.column` names.
  OlderVersion(this.omits, {this.randomDefaults = const {}});

  /// Names of the tables and `table.column` names that the version lacks.
  final Set<String> omits;

  /// The `table.column` names with the default `random`, for which every
  /// database generates its own values when it adds the column.
  final Set<String> randomDefaults;

  final _protocol = Protocol();

  /// Whether the version has [table], and [column] of it.
  bool has(String table, [String? column]) =>
      !omits.contains(table) && (column == null || !omits.contains('$table.$column'));

  /// The synchronized tables of the version.
  late final List<Table> tables = [
    for (final table in syncTables)
      if (has(table.tableName)) _OlderTable(table, this),
  ];

  /// The version as a server looks it up in its migrations.
  late final OfflineSyncSchemaVersion schema = OfflineSyncSchemaVersion(
    hash: OfflineSyncEngine.computeSyncTablesHash(
      tables,
      tableDefinitions: getTargetTableDefinitions(),
    ),
    tables: syncDefinitions,
  );

  /// The definitions of [tables].
  late final List<TableDefinition> syncDefinitions = findSyncTableDefinitions(
    getTargetTableDefinitions(),
    notSynced: const {'unique_no_release'},
  );

  @override
  T deserialize<T>(dynamic data, [Type? t]) => _protocol.deserialize<T>(data, t);

  @override
  Table? getTableForType(Type type) => _protocol.getTableForType(type);

  @override
  List<TableDefinition> getTargetTableDefinitions() => [
    for (final table in _protocol.getTargetTableDefinitions())
      if (has(table.name))
        table.copyWith(
          columns: [
            for (final column in table.columns)
              if (randomDefaults.contains('${table.name}.${column.name}'))
                column.copyWith(columnDefault: 'random')
              else if (has(table.name, column.name))
                column,
          ],
          foreignKeys: [
            for (final key in table.foreignKeys)
              if (key.columns.every((column) => has(table.name, column))) key,
          ],
          indexes: [
            for (final index in table.indexes)
              if (index.elements.every((e) => has(table.name, e.definition))) index,
          ],
        ),
  ];

  /// [event] as this version sends or reads it, after a trip over the wire to
  /// [receiver].
  OfflineSyncStreamEvent strip(OfflineSyncStreamEvent event, DatabaseSession receiver) {
    final json = jsonDecode(jsonEncode(event)) as Map<String, dynamic>;
    for (final change in (json['changes'] as List?) ?? const <Object>[]) {
      stripChange(change as Map<String, dynamic>);
    }
    return receiver.db.serializationManager.deserialize<OfflineSyncStreamEvent>(json);
  }

  /// Removes what this version doesn't have from the row a change inserts.
  void stripChange(Map<String, dynamic> json) =>
      _strip(json['data'], json['tableName'] as String?);

  void _strip(Object? json, String? table) {
    if (json is! Map) return;
    json.removeWhere((key, _) => omits.contains('$table.$key'));
    _strip(json['data'], table);
  }
}

class _OlderTable extends Table<UuidValue?> {
  _OlderTable(this._current, this._version) : super(tableName: _current.tableName);

  final Table _current;
  final OlderVersion _version;

  List<Column> _known(List<Column> columns) => [
    for (final column in columns)
      if (_version.has(tableName, column.columnName)) column,
  ];

  @override
  List<Column> get columns => _known(_current.columns);

  @override
  List<Column> get managedColumns => _known(_current.managedColumns);
}

/// Opens [raw] as a replica on [version], or on the current one if null.
///
/// Opening a database that an older version used is what updating the
/// application does. A replica with [olderDefinitions] is a server.
Future<SyncNode> openVersion(
  DatabaseSession raw, {
  OlderVersion? version,
  List<Table>? currentTables,
  OfflineSyncOlderDefinitions? olderDefinitions,
}) async {
  final tables = version?.tables ?? currentTables ?? syncTables;
  final serializationManager = version ?? raw.db.serializationManager;
  final context = OfflineSyncDatabaseContext(
    syncTables: tables,
    serializationManager: serializationManager,
    marksUnwrittenColumns: olderDefinitions == null,
  );
  final offlineSync = OfflineSyncDatabaseSession.wraps(
    raw,
    syncTables: tables,
    context: context,
  );
  await offlineSync.db.initialize();
  return (
    raw: raw,
    offlineSync: offlineSync,
    sync: OfflineSyncEngine(
      syncTables: tables,
      serializationManager: serializationManager,
      databaseContext: context,
      olderDefinitions: olderDefinitions,
    ),
  );
}

/// The definitions of [versions], newest first, as a server's migrations hold
/// them.
OfflineSyncOlderDefinitions definitionsOf(List<OlderVersion> versions) =>
    () => Stream.fromIterable([
      for (final version in versions) version.getTargetTableDefinitions(),
    ]);

/// What a finite session exchanged.
typedef VersionedSync = ({
  List<CrdtMergeChange> toApp,
  List<CrdtMergeChange> toServer,
  Object? appError,
  Object? serverError,
});

/// Runs one finite session between [app], on [version], and [server].
///
/// With [loseAcknowledgement], the connection ends when the app acknowledges
/// the server's first batch, before the server reads it.
Future<VersionedSync> syncVersions(
  SyncNode app,
  SyncNode server, {
  OlderVersion? version,
  bool loseAcknowledgement = false,
}) async {
  final wire = version ?? OlderVersion(const {});
  final toServer = StreamController<OfflineSyncStreamEvent>();
  final toApp = StreamController<OfflineSyncStreamEvent>();
  final appChanges = <CrdtMergeChange>[];
  final serverChanges = <CrdtMergeChange>[];
  var lost = false;

  Future<Object?> run(
    SyncNode node,
    Stream<OfflineSyncStreamEvent> inbound,
    OfflineSyncPeerMode mode,
    void Function(OfflineSyncStreamEvent) send,
    StreamController<OfflineSyncStreamEvent> outbound,
  ) async {
    Object? failure;
    try {
      await node.sync
          .sync(
            node.raw,
            userId: testCrdtUserId,
            inbound: inbound,
            mode: mode,
            once: true,
          )
          .forEach(send);
    } on Object catch (error) {
      failure = error;
    }
    if (!outbound.isClosed) unawaited(outbound.close());
    return failure;
  }

  final [appError, serverError] = await Future.wait([
    run(app, toApp.stream, OfflineSyncPeerMode.follower, (event) {
      if (loseAcknowledgement && event is OfflineSyncCommitted) {
        lost = true;
        unawaited(toServer.close());
      }
      if (lost) return;
      final sent = wire.strip(event, server.raw);
      if (sent is OfflineSyncMergeChunk) serverChanges.addAll(sent.changes);
      toServer.add(sent);
    }, toServer),
    run(server, toServer.stream, OfflineSyncPeerMode.authoritative, (event) {
      if (toApp.isClosed) return;
      final sent = wire.strip(event, app.raw);
      if (sent is OfflineSyncMergeChunk) appChanges.addAll(sent.changes);
      toApp.add(sent);
    }, toApp),
  ]).timeout(const Duration(seconds: 30));

  return (
    toApp: appChanges,
    toServer: serverChanges,
    appError: appError,
    serverError: serverError,
  );
}
