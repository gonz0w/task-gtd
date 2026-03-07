import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/database/tables/subtasks_table.dart';
import 'package:task_gtd/core/database/tables/tasks_table.dart';

part 'task_dao.g.dart';

/// Data access object for task CRUD operations.
///
/// All reads filter out `isDeleted = true` (CRDT tombstones).
/// All deletes are soft-deletes — never `DELETE FROM`.
/// Defer-date filtering hides tasks with future defer dates.
@DriftAccessor(tables: [Tasks, Subtasks])
class TaskDao extends DatabaseAccessor<TasksDatabase> with _$TaskDaoMixin {
  TaskDao(super.db);

  /// Watches all non-deleted, non-deferred tasks.
  ///
  /// Left-joins subtasks to compute subtask count and completed count.
  /// Filters out tasks where `isDeleted` is true.
  /// Filters out tasks where `deferDate` is in the future.
  /// Optionally filters by [section] (currently only 'inbox' is used).
  Stream<List<TaskWithSubtaskCounts>> watchAllTasks({String? section}) {
    final now = DateTime.now();

    final query = select(tasks).join([
      leftOuterJoin(
        subtasks,
        subtasks.taskId.equalsExp(tasks.id) &
            subtasks.isDeleted.equals(false),
      ),
    ])
      ..where(tasks.isDeleted.equals(false))
      ..where(tasks.isCompleted.equals(false))
      // Filter out future-deferred tasks (TSK-03)
      ..where(
        tasks.deferDate.isNull() |
            tasks.deferDate.isSmallerOrEqualValue(now),
      )
      ..groupBy([tasks.id])
      ..orderBy([OrderingTerm.asc(tasks.sortOrder)]);

    return query.watch().map((rows) {
      // Group rows by task since the join may produce multiple rows per task
      final taskMap = <String, TaskWithSubtaskCounts>{};

      for (final row in rows) {
        final task = row.readTable(tasks);
        final subtask = row.readTableOrNull(subtasks);

        if (!taskMap.containsKey(task.id)) {
          taskMap[task.id] = TaskWithSubtaskCounts(
            task: task,
            subtaskCount: 0,
            subtaskCompleted: 0,
          );
        }

        if (subtask != null) {
          final existing = taskMap[task.id]!;
          taskMap[task.id] = TaskWithSubtaskCounts(
            task: task,
            subtaskCount: existing.subtaskCount + 1,
            subtaskCompleted: existing.subtaskCompleted +
                (subtask.isCompleted ? 1 : 0),
          );
        }
      }

      return taskMap.values.toList();
    });
  }

  /// Watches a single task by its `id`.
  Stream<Task?> watchTaskById(String id) {
    return (select(tasks)
          ..where(
            (t) => t.id.equals(id) & t.isDeleted.equals(false),
          ))
        .watchSingleOrNull();
  }

  /// Inserts a new task.
  ///
  /// The caller must provide the UUIDv7 id and CRDT metadata.
  Future<void> insertTask(TasksCompanion companion) {
    return into(tasks).insert(companion);
  }

  /// Updates a task by its [id].
  Future<void> updateTask(String id, TasksCompanion companion) {
    return (update(tasks)..where((t) => t.id.equals(id))).write(companion);
  }

  /// Soft-deletes a task by setting isDeleted = true (CRDT tombstone).
  ///
  /// NEVER use DELETE FROM — always soft-delete.
  Future<void> softDeleteTask(String id) {
    return (update(tasks)..where((t) => t.id.equals(id))).write(
      const TasksCompanion(isDeleted: Value(true)),
    );
  }

  /// Marks a task as completed.
  Future<void> completeTask(String id) {
    return (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        isCompleted: const Value(true),
        completedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Marks a task as not completed.
  Future<void> uncompleteTask(String id) {
    return (update(tasks)..where((t) => t.id.equals(id))).write(
      const TasksCompanion(
        isCompleted: Value(false),
        completedAt: Value(null),
      ),
    );
  }

  /// Watches the count of non-deleted, non-completed tasks.
  ///
  /// Used for sidebar count badges.
  Stream<int> watchTaskCount() {
    final now = DateTime.now();
    final countExpr = tasks.id.count();

    final query = selectOnly(tasks)
      ..addColumns([countExpr])
      ..where(tasks.isDeleted.equals(false))
      ..where(tasks.isCompleted.equals(false))
      ..where(
        tasks.deferDate.isNull() |
            tasks.deferDate.isSmallerOrEqualValue(now),
      );

    return query.watchSingle().map((row) => row.read(countExpr) ?? 0);
  }
}

/// Holds a [Task] row with computed subtask counts.
class TaskWithSubtaskCounts {
  TaskWithSubtaskCounts({
    required this.task,
    required this.subtaskCount,
    required this.subtaskCompleted,
  });

  final Task task;
  final int subtaskCount;
  final int subtaskCompleted;
}
