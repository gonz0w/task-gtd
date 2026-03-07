import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/database/tables/subtasks_table.dart';

part 'subtask_dao.g.dart';

/// Data access object for subtask CRUD operations.
///
/// All reads filter out `isDeleted = true` (CRDT tombstones).
/// All deletes are soft-deletes — never `DELETE FROM`.
@DriftAccessor(tables: [Subtasks])
class SubtaskDao extends DatabaseAccessor<TasksDatabase>
    with _$SubtaskDaoMixin {
  SubtaskDao(super.db);

  /// Watches all non-deleted subtasks for a given [taskId],
  /// ordered by [sortOrder].
  Stream<List<Subtask>> watchSubtasksByTaskId(String taskId) {
    return (select(subtasks)
          ..where(
            (s) =>
                s.taskId.equals(taskId) & s.isDeleted.equals(false),
          )
          ..orderBy([(s) => OrderingTerm.asc(s.sortOrder)]))
        .watch();
  }

  /// Inserts a new subtask.
  ///
  /// The caller must provide the UUIDv7 id and CRDT metadata.
  Future<void> insertSubtask(SubtasksCompanion companion) {
    return into(subtasks).insert(companion);
  }

  /// Updates a subtask by its [id].
  Future<void> updateSubtask(String id, SubtasksCompanion companion) {
    return (update(subtasks)..where((s) => s.id.equals(id)))
        .write(companion);
  }

  /// Soft-deletes a subtask by setting isDeleted = true (CRDT tombstone).
  ///
  /// NEVER use DELETE FROM — always soft-delete.
  Future<void> softDeleteSubtask(String id) {
    return (update(subtasks)..where((s) => s.id.equals(id))).write(
      const SubtasksCompanion(isDeleted: Value(true)),
    );
  }

  /// Marks a subtask as completed.
  Future<void> completeSubtask(String id) {
    return (update(subtasks)..where((s) => s.id.equals(id))).write(
      const SubtasksCompanion(isCompleted: Value(true)),
    );
  }

  /// Marks a subtask as not completed.
  Future<void> uncompleteSubtask(String id) {
    return (update(subtasks)..where((s) => s.id.equals(id))).write(
      const SubtasksCompanion(isCompleted: Value(false)),
    );
  }

  /// Batch-updates sortOrder for subtasks based on new positions.
  ///
  /// The [orderedIds] list should contain all subtask IDs in the
  /// desired order. Each subtask's sortOrder is set to its index
  /// in the list.
  Future<void> reorderSubtasks(List<String> orderedIds) {
    return transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        await (update(subtasks)
              ..where((s) => s.id.equals(orderedIds[i])))
            .write(SubtasksCompanion(sortOrder: Value(i)));
      }
    });
  }
}
