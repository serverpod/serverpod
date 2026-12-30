import 'package:serverpod_database/serverpod_database.dart'
    show findBreakingSyncChanges;
import 'package:serverpod_offline_sync/src/sync/schema_history.dart';
import 'package:serverpod_offline_sync_test_client/serverpod_offline_sync_test_client.dart';

import '../../integration/test_tools/older_version.dart';
import 'dst_random.dart';
import 'dst_world.dart';

/// Picks an older version that the server still accepts.
///
/// It leaves out tables and columns at random, and keeps each omission that
/// the production rule calls additive. A rule that accepts too much shows up
/// as replicas that disagree. Columns for which [current] generates values are
/// always left out, because these values have to be replaced after an update.
OlderVersion pickOlderVersion(DstRandom random, OlderVersion current) {
  var version = OlderVersion(current.randomDefaults);
  // A table can only go once nothing refers to it, so later passes reach
  // tables that earlier ones could not.
  for (var pass = 0; pass < 4; pass++) {
    for (final table in DstTable.values) {
      for (final candidate in [
        table.tableName,
        for (final column in table.definition.columns)
          if (column.name != 'id' && column.name != 'spaceId')
            '${table.tableName}.${column.name}',
      ]) {
        if (!version.has(table.tableName) || !random.chance(0.15)) continue;
        final next = OlderVersion({...version.omits, candidate});
        if (_isValid(next, table) &&
            findBreakingSyncChanges(
              older: next.syncDefinitions,
              newer: current.syncDefinitions,
            ).isEmpty) {
          version = next;
        }
      }
    }
  }
  return version.omits.isEmpty ? pickOlderVersion(random, current) : version;
}

/// The current version of a simulation. In half of them, some columns have a
/// default for which every database generates its own values.
OlderVersion pickCurrentVersion(DstRandom random) => OlderVersion(
  const {},
  randomDefaults: random.chance(0.5)
      ? const {'person.surname', 'types.optionalUuid'}
      : const {},
);

/// Whether [version] could have existed: its relations refer to tables it has,
/// and [table] keeps a field to write.
bool _isValid(OlderVersion version, DstTable table) =>
    dstForeignKeys.every(
      (key) =>
          !version.has(key.child.tableName, key.column) ||
          version.has(key.parent.tableName),
    ) &&
    (!version.has(table.tableName) ||
        table.definition.columns.any(
          (column) =>
              column.name != 'id' &&
              column.name != 'spaceId' &&
              version.has(table.tableName, column.name),
        ));

/// The tables that [version] lacks, or has without some columns, and the ones
/// that new tables refer to.
Set<DstTable> tablesChangedSince(OlderVersion version) {
  final changed = {
    for (final table in DstTable.values)
      if (!version.has(table.tableName) ||
          version.omits.any((name) => name.startsWith('${table.tableName}.')))
        table,
  };
  return {
    ...changed,
    for (final key in dstForeignKeys)
      if (!version.has(key.child.tableName)) key.parent,
  };
}

/// What the server needs to know to capture changes for one app.
typedef DstVersionedCapture = ({
  OfflineSyncSchemaVersion peerSchema,
  Map<UuidValue, OfflineSyncSchemaVersion?> leftOut,
  bool catchUp,
});

/// Keeps what a sync session of [server] stores about the versions of the apps
/// it talks to.
class DstVersionedApps {
  /// Creates the state of a [server] that every app syncs with.
  DstVersionedApps(this.server);

  /// The replica that all apps sync with.
  final DstReplica server;

  final _held = <(String, UuidValue), OfflineSyncSchemaVersion>{};

  /// Whether [source] and [target] talk to each other.
  bool connects(DstReplica source, DstReplica target) =>
      identical(source, server) || identical(target, server);

  /// How the server captures [space] for [target]. Null when [source] is an
  /// app, which only knows its own version.
  DstVersionedCapture? capture(DstReplica source, DstReplica target, UuidValue space) {
    if (!identical(source, server)) return null;
    final held = _held[(target.name, space)];
    return (
      peerSchema: target.version?.schema ?? currentDstSchema,
      leftOut: {space: ?held},
      catchUp: held != null,
    );
  }

  /// Updates [app], which from then on lacks what its version left out.
  Future<void> update(DstReplica app) async {
    final previous = app.version!.schema;
    await app.update();
    for (final space in app.spaceUuids) {
      _held[(app.name, space)] = previous;
    }
  }

  /// Forgets the previous version of [app] once it has everything of [space].
  void caughtUp(DstReplica app, UuidValue space) => _held.remove((app.name, space));
}
