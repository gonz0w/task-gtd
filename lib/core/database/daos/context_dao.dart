import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/database/tables/contexts_table.dart';

part 'context_dao.g.dart';

/// Data access object for GTD context CRUD operations.
///
/// All reads filter out `isDeleted = true` (CRDT tombstones).
/// All deletes are soft-deletes — never `DELETE FROM`.
@DriftAccessor(tables: [Contexts])
class ContextDao extends DatabaseAccessor<TasksDatabase>
    with _$ContextDaoMixin {
  ContextDao(super.db);

  /// Watches all non-deleted contexts, ordered by sortOrder.
  Stream<List<Context>> watchAllContexts() {
    return (select(contexts)
          ..where((c) => c.isDeleted.equals(false))
          ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
        .watch();
  }

  /// Inserts a new context.
  Future<void> insertContext(ContextsCompanion companion) {
    return into(contexts).insert(companion);
  }

  /// Updates a context by its [id].
  Future<void> updateContext(String id, ContextsCompanion companion) {
    return (update(contexts)..where((c) => c.id.equals(id)))
        .write(companion);
  }

  /// Soft-deletes a context by setting isDeleted = true (CRDT tombstone).
  Future<void> softDeleteContext(String id) {
    return (update(contexts)..where((c) => c.id.equals(id))).write(
      const ContextsCompanion(isDeleted: Value(true)),
    );
  }
}
