import 'package:meta/meta.dart';
import 'package:serverpod_database/serverpod_database.dart';

import '../crdt/extensions.dart';
import '../generated/protocol.dart';
import 'merge_utils/database_helpers.dart';

/// Resolves the local [CrdtSchemaTable] id for a domain table name. Returns
/// null when the table is not registered for CRDT synchronization.
typedef CrdtTableIdResolver = int? Function(String tableName);

/// Resolves the [OfflineSyncSpace] ids scoping the current query. Returns null when no
/// space is available (e.g. server-side reads outside `transactionForUser`
/// without a persistent user), in which case the query is an admin read: rows
/// are not isolated and a row is hidden only when its owning space hides it.
typedef OfflineSyncSpaceIdsResolver = List<int>? Function();

/// Private sentinel class used to signal that the CRDT visibility filter
/// should be bypassed. Detected via `is` type check instead of string
/// comparison.
///
/// It renders as the inert SQL literal `TRUE`, so it is always valid wherever
/// it appears in a `where` clause and never needs to be stripped out before the
/// query reaches the database.
final class _IncludeHiddenSentinel extends Expression<String> {
  const _IncludeHiddenSentinel() : super('TRUE');
}

/// Extension on [Table] that exposes [includeHiddenRows] for use in `where`
/// clauses to bypass the CRDT tombstone/visibility filter.
extension IncludeTombstonedRows on Table {
  /// Expression that bypasses the CRDT tombstone/visibility filter.
  ///
  /// When included in a `where` clause, hidden rows — including those that are
  /// tombstoned (soft-deleted) — are returned along with visible ones. The
  /// query still reads only its spaces: those of the persistent user or of the
  /// `transactionForUser` user. Admin reads, without a user, return the rows of
  /// every space.
  ///
  /// Example:
  /// ```dart
  /// // Returns all persons, including tombstoned ones.
  /// final allPersons = await Person.db.find(
  ///   session,
  ///   where: (t) => t.includeHiddenRows,
  /// );
  ///
  /// // Returns all persons named 'Alice', including tombstoned ones.
  /// final alicePersons = await Person.db.find(
  ///   session,
  ///   where: (t) => t.name.equals('Alice') & t.includeHiddenRows,
  /// );
  /// ```
  Expression get includeHiddenRows => const _IncludeHiddenSentinel();
}

/// Merges [where] with CRDT visibility predicates and mutates [include] in place.
///
/// This method ensures that no rows with a hidden [CrdtDataRow.visibility] are
/// returned for queries with [where] clauses or [include] graphs. If [include]
/// is null, only the root table and [where] are merged.
///
/// Each predicate only considers [CrdtDataRow]s recorded for the queried table
/// ([tableIdForName]) and, when spaces are available ([spaceIds]), isolates the
/// query to those spaces' rows. This prevents a tombstone recorded for another
/// table or space from masking an unrelated row that reuses the same UUID.
/// Without a space (admin reads), rows are not isolated and a row stays
/// visible as long as its owning space still sees it.
///
/// Both resolvers are only invoked when a predicate is actually built (i.e.
/// for synced tables with UUID primary keys), so queries on CRDT-internal
/// tables never touch the recorder state.
///
/// We do **not** add a root predicate for keys whose nested include is an
/// [IncludeList] - visibility filtering for that path is already handled via the
/// list subquery [where] (and many-relations are not the same join shape as a
/// single [IncludeObject]).
///
/// If [where] contains the [IncludeTombstonedRows.includeHiddenRows] sentinel
/// anywhere in the expression tree, the root table keeps only the space filter
/// and skips the visibility filter. The sentinel itself renders as the inert
/// SQL literal `TRUE`, so it is left in place without producing invalid SQL.
@internal
Expression? mergeWhereWithTombstone<T extends TableRow>(
  DatabaseSerializationManager serializationManager,
  Expression? where,
  Include? include, {
  required CrdtTableIdResolver tableIdForName,
  required OfflineSyncSpaceIdsResolver spaceIds,
}) {
  return mergeWhereWithVisibility<T>(
    serializationManager,
    where,
    include,
    whereReadable: (table, {required includeHidden}) => table.whereReadableOnCrdtRow(
      tableIdForName,
      spaceIds,
      includeHidden: includeHidden,
    ),
  );
}

/// Builds the predicate a query adds for [table]: rows outside the query's
/// spaces are always left out, and hidden rows too unless [includeHidden].
/// Returns null when [table] needs no predicate.
@internal
typedef ReadablePredicate = Expression? Function(
  Table table, {
  required bool includeHidden,
});

/// Adds visibility predicates to a query-owned include graph and root filter.
///
/// The [IncludeTombstonedRows.includeHiddenRows] sentinel in [where], or in an
/// [IncludeList]'s where, asks [whereReadable] for that table's space filter
/// only.
@internal
Expression? mergeWhereWithVisibility<T extends TableRow>(
  DatabaseSerializationManager serializationManager,
  Expression? where,
  Include? include, {
  required ReadablePredicate whereReadable,
}) {
  final includeObjectPredicates = _walkIncludeGraphForTombstone(
    include,
    whereReadable: whereReadable,
  );
  final rootTable = serializationManager.getTableForType(T);
  final rootPredicate = rootTable == null
      ? null
      : whereReadable(rootTable, includeHidden: _includesHiddenSentinel(where));

  return _mergeWhereOptional(
    _mergeWhereOptional(where, rootPredicate),
    includeObjectPredicates,
  );
}

/// List predicates belong to their own SELECT, including object joins beneath
/// that list. Only object joins in the current SELECT contribute to its WHERE.
Expression? _walkIncludeGraphForTombstone(
  Include? inc, {
  required ReadablePredicate whereReadable,
  Table? joinedTable,
}) {
  if (inc == null) return null;
  if (inc is IncludeList) {
    final readable = whereReadable(
      inc.table,
      includeHidden: _includesHiddenSentinel(inc.where),
    );
    inc.where = _mergeWhereOptional(
      _mergeWhereOptional(inc.where, readable),
      _walkIncludeGraphForTombstone(inc.include, whereReadable: whereReadable),
    );
    return null;
  }

  Expression? predicates;
  for (final entry in inc.includes.entries) {
    final nested = entry.value;
    Table? childTable;
    if (nested is IncludeObject) {
      childTable = (joinedTable ?? inc.table).getRelationTable(entry.key);
      if (childTable != null) {
        predicates = _mergeWhereOptional(
          predicates,
          whereReadable(childTable, includeHidden: false),
        );
      }
    }
    predicates = _mergeWhereOptional(
      predicates,
      _walkIncludeGraphForTombstone(
        nested,
        whereReadable: whereReadable,
        joinedTable: childTable,
      ),
    );
  }
  return predicates;
}

Expression? _mergeWhereOptional(Expression? where, Expression? addition) {
  if (addition == null) return where;
  if (where == null) return addition;
  return where & addition;
}

/// Returns `true` when [where] contains the [_IncludeHiddenSentinel] anywhere
/// in its expression tree.
///
/// Walks the tree via [Expression.depthFirst], which every expression type
/// implements, so the sentinel is detected regardless of how deeply it is
/// nested or which operators (`AND`, `OR`, `NOT`) combine it. The sentinel
/// renders as inert SQL (`TRUE`), so no rewriting of [where] is needed.
bool _includesHiddenSentinel(Expression? where) {
  if (where == null) return false;
  return where.depthFirst.any((e) => e is _IncludeHiddenSentinel);
}

/// Filters a synced table by CRDT visibility, preserving unmatched object joins.
///
/// [tableId] may be a resolved ID or a scalar subquery. [crdtSpaceFilter] scopes
/// the hidden-row lookup; [domainSpaceFilter] optionally restricts domain rows
/// to the caller's spaces. Watches supply SQL subqueries so these filters stay
/// current without rebuilding the subscription.
@internal
Expression crdtRowVisibilityPredicate(
  Table table, {
  required Expression tableId,
  required Expression crdtSpaceFilter,
  Expression? domainSpaceFilter,
}) {
  final crdtRow = CrdtDataRow.t;
  final visible = Expression(
    'NOT EXISTS (SELECT 1 FROM "${crdtRow.tableName}" '
    'WHERE $crdtSpaceFilter '
    'AND ${crdtRow.tblId} = $tableId '
    'AND ${crdtRow.uuidRowId} = ${table.id} '
    'AND ${crdtRow.visibility} > $crdtRowLastVisibleVisibilityIndex)',
  );

  return table.id.equals(null) | _mergeWhereOptional(domainSpaceFilter, visible)!;
}

extension on Table {
  /// Creates a predicate that filters out hidden rows for the given [Table]
  /// using materialized [CrdtDataRow.visibility] metadata.
  ///
  /// Returns null when [Table] does not use a UUID primary key or is not
  /// registered for CRDT synchronization. Keeps rows when the id is null
  /// (unmatched [IncludeObject] joins) or no hidden CRDT row matches.
  ///
  /// With [includeHidden], only the isolation filter is returned, so hidden
  /// rows of other spaces stay out; admin reads then need no predicate.
  ///
  /// With spaces, rows are isolated to them (`spaceId IN (<spaces>)`) and
  /// checked against those spaces' tombstones with a correlated `NOT EXISTS`
  /// probe covered by the (spaceId, tblId, uuidRowId) unique index. Without a
  /// space (admin reads), there is no isolation filter and the probe is
  /// keyed by the row's own `spaceId` column instead — covered by the same
  /// index — so a row stays visible while its owning space sees it.
  Expression? whereReadableOnCrdtRow(
    CrdtTableIdResolver tableIdForName,
    OfflineSyncSpaceIdsResolver spaceIds, {
    required bool includeHidden,
  }) {
    if (id is! ColumnUuid) return null;
    final tableId = tableIdForName(tableName);
    if (tableId == null) return null;

    // Synced tables are validated to carry the column at initialize(); a
    // missing column here must fail closed, never skip the predicate.
    final spaceColumn =
        offlineSyncSpaceIdColumn ??
        (throw StateError(
          'Synced table "$tableName" has no int spaceId column; '
          'CrdtSchemaRegistry validation should have rejected it.',
        ));

    final crdtRow = CrdtDataRow.t;
    final effectiveSpaceIds = spaceIds();
    if (effectiveSpaceIds != null && effectiveSpaceIds.isEmpty) {
      return id.equals(null) | const Expression('FALSE');
    }
    final domainSpaceFilter = effectiveSpaceIds == null
        ? null
        : spaceColumn.inSet(effectiveSpaceIds.toSet());
    if (includeHidden) return domainSpaceFilter;

    return crdtRowVisibilityPredicate(
      this,
      tableId: Expression(tableId.sqlLiteral()),
      crdtSpaceFilter: Expression(
        effectiveSpaceIds == null
            ? '${crdtRow.spaceId} = $spaceColumn'
            : '${crdtRow.spaceId} IN (${effectiveSpaceIds.sqlLiteralList()})',
      ),
      domainSpaceFilter: domainSpaceFilter,
    );
  }
}
