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
}
