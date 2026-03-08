import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/database/tables/subtasks_table.dart';
import 'package:task_gtd/core/database/tables/tasks_table.dart';
import 'package:task_gtd/core/sync/crdt_metadata.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';

part 'task_dao.g.dart';

/// Data access object for task CRUD operations.
///
/// All reads filter out `isDeleted = true` (CRDT tombstones).
/// All deletes are soft-deletes — never `DELETE FROM`.
/// Defer-date filtering hides tasks with future defer dates.
@DriftAccessor(tables: [Tasks, Subtasks])
class TaskDao extends DatabaseAccessor<TasksDatabase> with _$TaskDaoMixin {
  TaskDao(super.db);

  /// Watches all non-deleted, non-deferred, non-completed tasks.
  ///
  /// Left-joins subtasks to compute subtask count and completed count.
  /// Filters out tasks where `isDeleted` is true.
  /// Filters out tasks where `deferDate` is in the future.
  /// Optionally filters by [section] (status value).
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
      ..orderBy([OrderingTerm.asc(tasks.sortOrder)]);

    if (section != null) {
      query.where(tasks.status.equals(section));
    }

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

  /// Watches inbox tasks (status='inbox', not completed, not deleted).
  Stream<List<TaskWithSubtaskCounts>> watchInboxTasks() {
    return watchAllTasks(section: 'inbox');
  }

  /// Watches completed tasks for the Logbook view.
  ///
  /// Ordered by completedAt DESC (most recent first).
  Stream<List<TaskWithSubtaskCounts>> watchCompletedTasks() {
    final query = select(tasks).join([
      leftOuterJoin(
        subtasks,
        subtasks.taskId.equalsExp(tasks.id) &
            subtasks.isDeleted.equals(false),
      ),
    ])
      ..where(tasks.isDeleted.equals(false))
      ..where(tasks.isCompleted.equals(true))
      ..orderBy([OrderingTerm.desc(tasks.completedAt)]);

    return query.watch().map((rows) {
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

  /// Watches someday/maybe tasks (status='someday', not completed, not
  /// deleted).
  Stream<List<TaskWithSubtaskCounts>> watchSomedayTasks() {
    return watchAllTasks(section: 'someday');
  }

  /// Watches waiting-for tasks (status='waiting_for', not completed, not
  /// deleted).
  Stream<List<TaskWithSubtaskCounts>> watchWaitingForTasks() {
    return watchAllTasks(section: 'waiting_for');
  }

  /// Watches tasks belonging to a specific project, ordered by sortOrder.
  Stream<List<TaskWithSubtaskCounts>> watchTasksByProject(String projectId) {
    final query = select(tasks).join([
      leftOuterJoin(
        subtasks,
        subtasks.taskId.equalsExp(tasks.id) &
            subtasks.isDeleted.equals(false),
      ),
    ])
      ..where(tasks.isDeleted.equals(false))
      ..where(tasks.isCompleted.equals(false))
      ..where(tasks.projectId.equals(projectId))
      ..orderBy([OrderingTerm.asc(tasks.sortOrder)]);

    return query.watch().map((rows) {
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

  /// Watches tasks with a given contextId (for context-filtered views).
  ///
  /// Ordered by Eisenhower quadrant ASC (q1 first) then sortOrder ASC.
  Stream<List<TaskWithSubtaskCounts>> watchTasksByContext(String contextId) {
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
      ..where(tasks.contextId.equals(contextId))
      ..where(
        tasks.deferDate.isNull() |
            tasks.deferDate.isSmallerOrEqualValue(now),
      )
      ..orderBy([
        OrderingTerm.asc(tasks.eisenhowerQuadrant),
        OrderingTerm.asc(tasks.sortOrder),
      ]);

    return query.watch().map(_mapRowsToTaskWithSubtaskCounts);
  }

  /// Watches all next-action tasks for the unified Next Actions view.
  ///
  /// Returns tasks with status='next_action', not completed, not deleted,
  /// not deferred, ordered by eisenhowerQuadrant ASC then dueDate ASC
  /// (NULLS LAST).
  Stream<List<TaskWithSubtaskCounts>> watchNextActionTasks() {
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
      ..where(tasks.status.equals('next_action'))
      ..where(
        tasks.deferDate.isNull() |
            tasks.deferDate.isSmallerOrEqualValue(now),
      )
      ..orderBy([
        OrderingTerm.asc(tasks.eisenhowerQuadrant),
        OrderingTerm.asc(tasks.dueDate),
      ]);

    return query.watch().map(_mapRowsToTaskWithSubtaskCounts);
  }

  /// Maps joined query rows to [TaskWithSubtaskCounts], grouping
  /// by task ID and aggregating subtask counts.
  List<TaskWithSubtaskCounts> _mapRowsToTaskWithSubtaskCounts(
    List<TypedResult> rows,
  ) {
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
  }

  /// Watches tasks due today (dueDate is today).
  ///
  /// Returns non-deleted, non-completed tasks where dueDate falls within
  /// today's date range, not deferred (deferDate is null or <= now).
  /// Ordered by eisenhowerQuadrant ASC, sortOrder ASC.
  ///
  /// Note: Date boundaries are captured when the stream is created. If the
  /// app stays open past midnight, boundaries become stale until any table
  /// write triggers a re-query (which reuses the same boundaries). The
  /// provider layer should invalidate on app resume to handle this edge case.
  Stream<List<TaskWithSubtaskCounts>> watchTodayTasks() {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final startOfTomorrow = startOfToday.add(const Duration(days: 1));

    final query = select(tasks).join([
      leftOuterJoin(
        subtasks,
        subtasks.taskId.equalsExp(tasks.id) &
            subtasks.isDeleted.equals(false),
      ),
    ])
      ..where(tasks.isDeleted.equals(false))
      ..where(tasks.isCompleted.equals(false))
      ..where(tasks.dueDate.isBiggerOrEqualValue(startOfToday))
      ..where(tasks.dueDate.isSmallerThanValue(startOfTomorrow))
      ..where(
        tasks.deferDate.isNull() |
            tasks.deferDate.isSmallerOrEqualValue(now),
      )
      ..orderBy([
        OrderingTerm.asc(tasks.eisenhowerQuadrant),
        OrderingTerm.asc(tasks.sortOrder),
      ]);

    return query.watch().map(_mapRowsToTaskWithSubtaskCounts);
  }

  /// Watches tasks with future due dates (upcoming).
  ///
  /// Returns non-deleted, non-completed tasks where dueDate is after today,
  /// not deferred (deferDate is null or <= now).
  /// Ordered by dueDate ASC (soonest first), then eisenhowerQuadrant ASC.
  Stream<List<TaskWithSubtaskCounts>> watchUpcomingTasks() {
    final now = DateTime.now();
    final startOfTomorrow = DateTime(now.year, now.month, now.day)
        .add(const Duration(days: 1));

    final query = select(tasks).join([
      leftOuterJoin(
        subtasks,
        subtasks.taskId.equalsExp(tasks.id) &
            subtasks.isDeleted.equals(false),
      ),
    ])
      ..where(tasks.isDeleted.equals(false))
      ..where(tasks.isCompleted.equals(false))
      ..where(tasks.dueDate.isNotNull())
      ..where(tasks.dueDate.isBiggerOrEqualValue(startOfTomorrow))
      ..where(
        tasks.deferDate.isNull() |
            tasks.deferDate.isSmallerOrEqualValue(now),
      )
      ..orderBy([
        OrderingTerm.asc(tasks.dueDate),
        OrderingTerm.asc(tasks.eisenhowerQuadrant),
      ]);

    return query.watch().map(_mapRowsToTaskWithSubtaskCounts);
  }

  /// Watches tasks that became available within the last 24 hours.
  ///
  /// Returns tasks where deferDate is NOT null, deferDate <= now,
  /// deferDate > now - 24 hours, not completed, not deleted.
  /// These are tasks whose defer date arrived within the last 24 hours —
  /// the "Became available today" set.
  Stream<List<TaskWithSubtaskCounts>> watchNewlyAvailableTasks() {
    final now = DateTime.now();
    final twentyFourHoursAgo = now.subtract(const Duration(hours: 24));

    final query = select(tasks).join([
      leftOuterJoin(
        subtasks,
        subtasks.taskId.equalsExp(tasks.id) &
            subtasks.isDeleted.equals(false),
      ),
    ])
      ..where(tasks.isDeleted.equals(false))
      ..where(tasks.isCompleted.equals(false))
      ..where(tasks.deferDate.isNotNull())
      ..where(tasks.deferDate.isSmallerOrEqualValue(now))
      ..where(tasks.deferDate.isBiggerThanValue(twentyFourHoursAgo))
      ..orderBy([
        OrderingTerm.asc(tasks.eisenhowerQuadrant),
        OrderingTerm.asc(tasks.dueDate),
      ]);

    return query.watch().map(_mapRowsToTaskWithSubtaskCounts);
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

  /// Updates just the status field of a task + HLC metadata.
  Future<void> updateTaskStatus(String id, String status, HlcService hlcService) {
    final meta = CrdtMetadata.stamp(hlcService);

    return (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        status: Value(status),
        modified: Value(meta.modified),
      ),
    );
  }

  /// Soft-deletes a task by setting isDeleted = true (CRDT tombstone).
  ///
  /// NEVER use DELETE FROM — always soft-delete.
  Future<void> softDeleteTask(String id, HlcService hlcService) {
    final meta = CrdtMetadata.stamp(hlcService);

    return (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        isDeleted: const Value(true),
        modified: Value(meta.modified),
      ),
    );
  }

  /// Marks a task as completed.
  Future<void> completeTask(String id, HlcService hlcService) {
    final meta = CrdtMetadata.stamp(hlcService);

    return (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        isCompleted: const Value(true),
        completedAt: Value(DateTime.now()),
        modified: Value(meta.modified),
      ),
    );
  }

  /// Un-deletes a task by clearing the isDeleted tombstone.
  ///
  /// Used by undo operations to reverse soft-deletes.
  Future<void> undeleteTask(String id, HlcService hlcService) {
    final meta = CrdtMetadata.stamp(hlcService);

    return (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        isDeleted: const Value(false),
        modified: Value(meta.modified),
      ),
    );
  }

  /// Marks a task as not completed.
  Future<void> uncompleteTask(String id, HlcService hlcService) {
    final meta = CrdtMetadata.stamp(hlcService);

    return (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        isCompleted: const Value(false),
        completedAt: const Value(null),
        modified: Value(meta.modified),
      ),
    );
  }

  /// Restores a task's routing state (status, projectId, contextId, waitingForPerson).
  ///
  /// Used by undo operations to reverse routing/move operations.
  /// Pass null for fields that should be cleared.
  Future<void> restoreTaskState(
    String id,
    HlcService hlcService, {
    String? status,
    String? projectId,
    String? contextId,
    String? waitingForPerson,
  }) {
    final meta = CrdtMetadata.stamp(hlcService);

    return (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        status: status != null ? Value(status) : const Value.absent(),
        projectId: Value(projectId),
        contextId: Value(contextId),
        waitingForPerson: Value(waitingForPerson),
        modified: Value(meta.modified),
      ),
    );
  }

  /// Updates sort order for a batch of task IDs.
  ///
  /// Assigns sequential sort orders (0, 1, 2, ...) to the given task IDs
  /// in a single transaction for atomicity.
  Future<void> reorderTasks(List<String> taskIds, HlcService hlcService) {
    return transaction(() async {
      final meta = CrdtMetadata.stamp(hlcService);

      for (var i = 0; i < taskIds.length; i++) {
        await (update(tasks)..where((t) => t.id.equals(taskIds[i]))).write(
          TasksCompanion(
            sortOrder: Value(i),
            modified: Value(meta.modified),
          ),
        );
      }
    });
  }

  /// Updates the projectId of a task (for drag-to-project).
  ///
  /// Also updates status to 'next_action' if currently 'inbox'.
  Future<void> moveTaskToProject(String taskId, String projectId, HlcService hlcService) {
    final meta = CrdtMetadata.stamp(hlcService);

    return transaction(() async {
      final taskRow = await (select(tasks)
            ..where((t) => t.id.equals(taskId)))
          .getSingle();

      final newStatus =
          taskRow.status == 'inbox' ? 'next_action' : taskRow.status;

      await (update(tasks)..where((t) => t.id.equals(taskId))).write(
        TasksCompanion(
          projectId: Value(projectId),
          status: Value(newStatus),
          modified: Value(meta.modified),
        ),
      );
    });
  }

  /// Watches the count of inbox tasks only — used for Inbox sidebar badge.
  ///
  /// Counts tasks where status='inbox', not deleted, not completed.
  Stream<int> watchInboxCount() {
    final countExpr = tasks.id.count();

    final query = selectOnly(tasks)
      ..addColumns([countExpr])
      ..where(tasks.isDeleted.equals(false))
      ..where(tasks.isCompleted.equals(false))
      ..where(tasks.status.equals('inbox'));

    return query.watchSingle().map((row) => row.read(countExpr) ?? 0);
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
