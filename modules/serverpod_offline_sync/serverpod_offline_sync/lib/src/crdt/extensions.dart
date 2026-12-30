import '../generated/protocol.dart';
import '../hlc/hlc.dart';

/// Last serialized index that still represents a visible CRDT row.
///
/// The [CrdtDataRowVisibility] is ordered by visibility, so the index is used
/// to compare the visibility states. The last visible state in the enum is
/// [CrdtDataRowVisibility.foreignKeyRestrictRestore].
final crdtRowLastVisibleVisibilityIndex =
    CrdtDataRowVisibility.foreignKeyRestrictRestore.index;

/// Extensions for the [CrdtDataRowVisibility] enum.
extension CrdtDataRowVisibilityExtension on CrdtDataRowVisibility {
  /// Whether this visibility state hides the row from domain queries.
  ///
  bool get isHidden => index > crdtRowLastVisibleVisibilityIndex;
}

/// The datetime of a field record that marks a column nobody has written.
///
/// A column that is added to a table has no value from anyone in the rows this
/// database already has. Without the mark, it would take the clock of its row,
/// and that clock can be newer than a value written by someone else.
final crdtUnwrittenDatetime = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

/// Extensions for the [CrdtDataField] class.
extension CrdtDataFieldExtension on CrdtDataField {
  /// Whether this record says that nobody has written the column in its row.
  bool get isUnwritten => hlcDatetime.isAtSameMomentAs(crdtUnwrittenDatetime);

  /// The HLC represented by this field.
  Hlc get hlc => node == null
      ? (throw StateError(
          'Fetch the CRDT field with the node included to get the HLC.',
        ))
      : toHlcForNode(node!.uuidNodeId);
}

/// Extensions for the [CrdtDataRow] class.
extension CrdtDataRowExtension on CrdtDataRow {
  /// Whether this row is currently hidden from domain queries.
  bool get isHidden => visibility.isHidden;

  /// The HLC represented by this row.
  Hlc get hlc => node == null
      ? (throw StateError(
          'Fetch the CRDT row with the node included to get the HLC.',
        ))
      : toHlcForNode(node!.uuidNodeId);
}

/// The columns that the insertion of a row says nothing about.
extension CrdtDataRowUnwrittenColumns on CrdtDataRow {
  /// Names of the columns whose record among the loaded [fields] is older than
  /// the row, or null when there are none.
  ///
  /// Inserting a row writes all its columns. A record can only stay behind when
  /// the version that restored the row didn't have the column, or left it as it
  /// was before receiving its value.
  List<String>? get unwrittenColumns {
    final names = [
      for (final field in fields ?? const <CrdtDataField>[])
        if (field.hlc < hlc) field.column!.name,
    ];
    return names.isEmpty ? null : names;
  }
}

/// Extensions for the [CrdtDataDeleted] class.
extension CrdtDataDeletedExtension on CrdtDataDeleted {
  /// Whether this visibility generation hides the row.
  bool get isDeleted => clFlag.isEven;

  /// The HLC represented by this visibility generation.
  Hlc get hlc => node == null
      ? (throw StateError(
          'Fetch the CRDT visibility generation with the node included to get the HLC.',
        ))
      : toHlcForNode(node!.uuidNodeId);
}

/// Extensions for the [CrdtDataDeletedReason] enum.
extension CrdtDataDeletedReasonExtension on CrdtDataDeletedReason {
  /// Whether this tombstone reason is synced across replicas. All reasons that
  /// start with 'user' are synced.
  bool get isSynced => name.startsWith('user');

  /// The row visibility that corresponds to this tombstone reason.
  CrdtDataRowVisibility toVisibility({required bool isDeleted}) {
    if (!isDeleted) {
      return switch (this) {
        CrdtDataDeletedReason.userReinsert => CrdtDataRowVisibility.userReinsert,
        _ => CrdtDataRowVisibility.userInsert,
      };
    }

    return switch (this) {
      CrdtDataDeletedReason.userDelete => CrdtDataRowVisibility.userDelete,
      CrdtDataDeletedReason.userCascadeDelete =>
        CrdtDataRowVisibility.userCascadeDelete,
      _ => CrdtDataRowVisibility.userDelete,
    };
  }
}

/// CRDT write capability for a space role.
///
/// The implicit personal space resolves to [OfflineSyncSpaceRole.readWrite]. A missing
/// role means no shared membership row was found and does not grant writes.
extension OfflineSyncSpaceRoleWriteAccess on OfflineSyncSpaceRole? {
  /// Whether this role may write CRDT rows in the space.
  bool get canWrite => this == OfflineSyncSpaceRole.readWrite;
}
