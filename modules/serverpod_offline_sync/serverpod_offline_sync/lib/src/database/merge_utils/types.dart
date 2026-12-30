import 'package:meta/meta.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';

import '../../generated/protocol.dart';
import '../../hlc/hlc.dart';
import '../../sync/engine.dart';

/// Identifies a domain row during merges: `(tableName, rowId)`.
@internal
typedef MergeRowKey = (String, UuidValue);

/// Identifies a domain field during merges: `(tableName, rowId, columnName)`.
@internal
typedef MergeFieldKey = (String, UuidValue, String);

/// Preloaded CRDT metadata shared while applying a merge set.
@internal
typedef MergeContext = ({
  Map<MergeRowKey, CrdtDataRow> rows,
  Map<MergeFieldKey, CrdtDataField> fields,
  Map<MergeFieldKey, Hlc> incomingFieldHlcs,
  Map<MergeRowKey, CrdtDataDeleted> tombstones,
  Map<MergeRowKey, DomainRowOwner> domainOwners,
  Set<String> Function(String tableName) columnsUnknownToSender,
  Set<MergeFieldKey> unwrittenByInsertion,
});

/// Fields that nobody has written, with the id of their record and a value.
typedef UnwrittenFields = Map<MergeFieldKey, ({int id, Object? value})>;

/// The merge context's field cache, with the node authoring the batch.
///
/// The two are one parameter because they are only meaningful together: a
/// cached field is read back through `CrdtDataField.hlc`, which resolves the
/// node's uuid and throws without it. Separate optional parameters would allow
/// a cache with no node, whose entries throw when read.
@internal
typedef MergeFieldCache = ({
  Map<MergeFieldKey, CrdtDataField> fields,
  CrdtNode node,
});

/// Remote nodes and space-node rows loaded for a merge.
@internal
typedef MergeNodes = ({
  Map<UuidValue, CrdtNode> nodesByUuid,
  Map<UuidValue, OfflineSyncSpaceNode> spaceNodesByUuid,
});

/// A row that will be written after projection, included in unique/FK planning.
@internal
typedef PendingProjectionRow = ({
  String tableName,
  UuidValue rowId,
  Map<String, Object?> authoredValues,
  Hlc rowHlc,
  CrdtNode node,
  bool hidden,
});

/// The outcome of one projection pass.
///
/// `domain` holds the final materialized value per row and column; `reasons`
/// holds the terminal projector that selected a value that differs from the
/// authored one, so callers that persist attempted values after their own
/// write record the real cause instead of guessing.
@internal
typedef ProjectionPlan = ({
  Map<MergeRowKey, Map<String, Object?>> domain,
  Map<MergeFieldKey, CrdtProjectionReason> reasons,
});
