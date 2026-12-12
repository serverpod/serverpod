import 'package:serverpod_database/serverpod_database.dart' as database;
import 'package:serverpod_offline_sync/serverpod_offline_sync.dart';

/// Pauses real collection after a bounds or metadata query has completed.
/// No query results or transaction behavior are replaced.
class OutboundCaptureDatabase extends OfflineSyncDatabase {
  OutboundCaptureDatabase(super.delegate, {required super.syncTables});

  Future<void> Function()? afterInsertMetadata;
  Future<void> Function()? afterSpaceBounds;

  /// Runs after the bounds, row metadata and field metadata reads, in the
  /// capture's transaction, so a test can observe what the real reads did on
  /// their connection.
  Future<void> Function(Type model, database.Transaction? transaction)?
  afterMetadataRead;

  @override
  Future<List<T>> find<T extends database.TableRow>({
    database.Expression? where,
    int? limit,
    int? offset,
    database.Column? orderBy,
    List<database.Column>? orderByList,
    bool orderDescending = false,
    database.Transaction? transaction,
    database.Include? include,
    database.LockMode? lockMode,
    database.LockBehavior? lockBehavior,
  }) async {
    final rows = await super.find<T>(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy,
      orderByList: orderByList,
      orderDescending: orderDescending,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );

    if (T == OfflineSyncSpace || T == CrdtDataRow || T == CrdtDataField) {
      await afterMetadataRead?.call(T, transaction);
    }

    if (T == OfflineSyncSpace) {
      final afterBounds = afterSpaceBounds;
      afterSpaceBounds = null;
      await afterBounds?.call();
    }

    if (T == CrdtDataRow) {
      final afterMetadata = afterInsertMetadata;
      afterInsertMetadata = null;
      await afterMetadata?.call();
    }

    return rows;
  }
}
