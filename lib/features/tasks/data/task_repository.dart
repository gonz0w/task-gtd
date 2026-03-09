import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/database/daos/project_dao.dart';
import 'package:task_gtd/core/database/daos/subtask_dao.dart';
import 'package:task_gtd/core/database/daos/task_dao.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/providers/database_provider.dart';
import 'package:task_gtd/core/providers/sync_providers.dart';
import 'package:task_gtd/core/sync/crdt_metadata.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';
import 'package:task_gtd/features/tasks/domain/recurrence_engine.dart';
import 'package:task_gtd/features/tasks/domain/recurrence_model.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:uuid/uuid.dart';

part 'task_repository.g.dart';

/// Provides the [TaskRepository] singleton via Riverpod.
@riverpod
TaskRepository taskRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  final hlcService = ref.watch(hlcServiceProvider);
  final syncHook = ref.watch(syncHookProvider);
  return TaskRepository(db.taskDao, db.subtaskDao, db.projectDao, hlcService,
      onMutation: syncHook);
}

/// Repository bridging [TaskModel] domain objects and the Drift [TaskDao].
///
/// All mutations use UUIDv7 for IDs and CRDT-safe operations.
class TaskRepository {
  TaskRepository(
    this._taskDao,
    this._subtaskDao,
    this._projectDao,
    this._hlcService, {
    this.onMutation,
  });

  final TaskDao _taskDao;
  final SubtaskDao _subtaskDao;
  final ProjectDao _projectDao;
  final HlcService _hlcService;

  /// Called after every write operation to trigger sync export.
  final VoidCallback? onMutation;

  static const _uuid = Uuid();

  /// Watches all visible tasks (non-deleted, non-deferred), mapped to
  /// [TaskModel] including computed subtask counts.
  Stream<List<TaskModel>> watchTasks({String? section}) {
    return _taskDao.watchAllTasks(section: section).map(
      (rows) => rows.map(_toModel).toList(),
    );
  }

  /// Watches a single task by [id].
  Stream<TaskModel?> watchTaskById(String id) {
    return _taskDao.watchTaskById(id).map((task) {
      if (task == null) return null;
      return _toModelFromTask(task);
    });
  }

  /// Watches inbox tasks (status='inbox').
  Stream<List<TaskModel>> watchInboxTasks() {
    return _taskDao.watchInboxTasks().map(
      (rows) => rows.map(_toModel).toList(),
    );
  }

  /// Watches completed tasks for the Logbook.
  Stream<List<TaskModel>> watchCompletedTasks() {
    return _taskDao.watchCompletedTasks().map(
      (rows) => rows.map(_toModel).toList(),
    );
  }

  /// Watches someday/maybe tasks.
  Stream<List<TaskModel>> watchSomedayTasks() {
    return _taskDao.watchSomedayTasks().map(
      (rows) => rows.map(_toModel).toList(),
    );
  }

  /// Watches waiting-for tasks.
  Stream<List<TaskModel>> watchWaitingForTasks() {
    return _taskDao.watchWaitingForTasks().map(
      (rows) => rows.map(_toModel).toList(),
    );
  }

  /// Watches tasks belonging to a specific project.
  Stream<List<TaskModel>> watchTasksByProject(String projectId) {
    return _taskDao.watchTasksByProject(projectId).map(
      (rows) => rows.map(_toModel).toList(),
    );
  }

  /// Watches tasks with a given contextId.
  Stream<List<TaskModel>> watchTasksByContext(String contextId) {
    return _taskDao.watchTasksByContext(contextId).map(
      (rows) => rows.map(_toModel).toList(),
    );
  }

  /// Watches next-action tasks for the unified Next Actions view.
  ///
  /// Ordered by Eisenhower quadrant then due date.
  Stream<List<TaskModel>> watchNextActionTasks() {
    return _taskDao.watchNextActionTasks().map(
      (rows) => rows.map(_toModel).toList(),
    );
  }

  /// Watches tasks that became available within the last 24 hours.
  ///
  /// Returns tasks whose defer date arrived in the last 24 hours
  /// (the "Became available today" set).
  Stream<List<TaskModel>> watchNewlyAvailableTasks() {
    return _taskDao.watchNewlyAvailableTasks().map(
      (rows) => rows.map(_toModel).toList(),
    );
  }

  /// Watches tasks due today.
  Stream<List<TaskModel>> watchTodayTasks() {
    return _taskDao.watchTodayTasks().map(
      (rows) => rows.map(_toModel).toList(),
    );
  }

  /// Watches tasks with future due dates (upcoming).
  Stream<List<TaskModel>> watchUpcomingTasks() {
    return _taskDao.watchUpcomingTasks().map(
      (rows) => rows.map(_toModel).toList(),
    );
  }

  /// Watches project progress (total and completed task counts).
  Stream<ProjectProgress> watchProjectProgress(String projectId) {
    return _projectDao.watchProjectProgress(projectId);
  }

  /// Creates a new task with the given [title] and optional fields.
  ///
  /// Generates a UUIDv7 ID and fills CRDT metadata via [HlcService].
  Future<String> createTask({
    required String title,
    String? notes,
    DateTime? dueDate,
    DateTime? deferDate,
    String? projectId,
    String? contextId,
    String status = 'inbox',
    String? energyLevel,
    int? estimatedMinutes,
  }) async {
    final id = _uuid.v7();
    final meta = CrdtMetadata.stamp(_hlcService);

    await _taskDao.insertTask(
      TasksCompanion.insert(
        id: id,
        title: title,
        notes: notes != null ? Value(notes) : const Value.absent(),
        dueDate: dueDate != null ? Value(dueDate) : const Value.absent(),
        deferDate:
            deferDate != null ? Value(deferDate) : const Value.absent(),
        projectId:
            projectId != null ? Value(projectId) : const Value.absent(),
        contextId:
            contextId != null ? Value(contextId) : const Value.absent(),
        status: Value(status),
        energyLevel:
            energyLevel != null ? Value(energyLevel) : const Value.absent(),
        estimatedMinutes: estimatedMinutes != null
            ? Value(estimatedMinutes)
            : const Value.absent(),
        hlc: meta.hlc,
        nodeId: meta.nodeId,
        modified: meta.modified,
      ),
    );
    onMutation?.call();
    return id;
  }

  /// Updates a task from a [TaskModel].
  Future<void> updateTask(TaskModel task) async {
    final meta = CrdtMetadata.stamp(_hlcService);

    await _taskDao.updateTask(
      task.id,
      TasksCompanion(
        title: Value(task.title),
        notes: Value(task.notes),
        notesFormat: Value(task.notesFormat),
        dueDate: Value(task.dueDate),
        deferDate: Value(task.deferDate),
        sortOrder: Value(task.sortOrder),
        isCompleted: Value(task.isCompleted),
        completedAt: Value(task.completedAt),
        projectId: Value(task.projectId),
        contextId: Value(task.contextId),
        status: Value(task.status),
        waitingForPerson: Value(task.waitingForPerson),
        waitingForDate: Value(task.waitingForDate),
        recurrenceRule: Value(task.recurrenceRule),
        recurrenceType: Value(task.recurrenceType),
        eisenhowerQuadrant: Value(task.eisenhowerQuadrant),
        energyLevel: Value(task.energyLevel),
        estimatedMinutes: Value(task.estimatedMinutes),
        modified: Value(meta.modified),
      ),
    );
    onMutation?.call();
  }

  /// Updates just the status of a task.
  Future<void> updateTaskStatus(String id, String status) async {
    await _taskDao.updateTaskStatus(id, status, _hlcService);
    onMutation?.call();
  }

  /// Updates just the context of a task.
  Future<void> updateTaskContext(String id, String contextId) async {
    final meta = CrdtMetadata.stamp(_hlcService);
    await _taskDao.updateTask(
      id,
      TasksCompanion(
        contextId: Value(contextId),
        modified: Value(meta.modified),
      ),
    );
    onMutation?.call();
  }

  /// Marks a task as completed.
  ///
  /// For non-recurring tasks, just marks complete.
  /// For recurring tasks, use [completeRecurringTask] instead.
  Future<void> completeTask(String id) async {
    await _taskDao.completeTask(id, _hlcService);
    onMutation?.call();
  }

  /// Completes a recurring task and creates the next instance.
  ///
  /// 1. Completes the current task (isCompleted=true, completedAt=now)
  /// 2. Calculates the next occurrence via [RecurrenceEngine]
  /// 3. If next occurrence exists: creates a new task with same fields,
  ///    new ID (UUIDv7), new dueDate, isCompleted=false, same recurrence
  /// 4. Copies subtasks from completed task to new task (all unchecked)
  ///
  /// Returns the new task ID, or null if no more occurrences.
  Future<String?> completeRecurringTask(String taskId) async {
    // 1. Get the current task before completing it
    final taskStream = _taskDao.watchTaskById(taskId);
    final task = await taskStream.first;
    if (task == null) return null;

    // 2. Complete the current task
    await _taskDao.completeTask(taskId, _hlcService);

    // 3. Calculate next occurrence
    final rruleString = task.recurrenceRule;
    final typeString = task.recurrenceType;
    if (rruleString == null) return null;

    final type = RecurrenceType.fromString(typeString) ?? RecurrenceType.fixed;
    final fromDate = type == RecurrenceType.fixed
        ? (task.dueDate ?? DateTime.now())
        : DateTime.now();

    final nextDate = RecurrenceEngine.calculateNextOccurrence(
      rruleString,
      type,
      fromDate: fromDate,
    );

    // No more occurrences (finite recurrence exhausted)
    if (nextDate == null) return null;

    // 4. Create new task with same fields but new ID and due date
    final newId = _uuid.v7();
    final meta = CrdtMetadata.stamp(_hlcService);

    await _taskDao.insertTask(
      TasksCompanion.insert(
        id: newId,
        title: task.title,
        notes: Value(task.notes),
        notesFormat: Value(task.notesFormat),
        dueDate: Value(nextDate),
        projectId: task.projectId != null
            ? Value(task.projectId)
            : const Value.absent(),
        contextId: task.contextId != null
            ? Value(task.contextId)
            : const Value.absent(),
        status: Value(task.status),
        eisenhowerQuadrant: Value(task.eisenhowerQuadrant),
        energyLevel: task.energyLevel != null
            ? Value(task.energyLevel)
            : const Value.absent(),
        estimatedMinutes: task.estimatedMinutes != null
            ? Value(task.estimatedMinutes)
            : const Value.absent(),
        recurrenceRule: Value(rruleString),
        recurrenceType: Value(typeString),
        hlc: meta.hlc,
        nodeId: meta.nodeId,
        modified: meta.modified,
      ),
    );

    // 5. Copy subtasks from completed task to new task (all unchecked)
    final subtaskStream = _subtaskDao.watchSubtasksByTaskId(taskId);
    final subtasks = await subtaskStream.first;
    for (final subtask in subtasks) {
      final subtaskId = _uuid.v7();
      final subtaskMeta = CrdtMetadata.stamp(_hlcService);
      await _subtaskDao.insertSubtask(
        SubtasksCompanion.insert(
          id: subtaskId,
          taskId: newId,
          title: subtask.title,
          sortOrder: Value(subtask.sortOrder),
          hlc: subtaskMeta.hlc,
          nodeId: subtaskMeta.nodeId,
          modified: subtaskMeta.modified,
        ),
      );
    }

    onMutation?.call();
    return newId;
  }

  /// Marks a task as not completed.
  Future<void> uncompleteTask(String id) async {
    await _taskDao.uncompleteTask(id, _hlcService);
    onMutation?.call();
  }

  /// Soft-deletes a task (CRDT tombstone — never hard delete).
  Future<void> deleteTask(String id) async {
    await _taskDao.softDeleteTask(id, _hlcService);
    onMutation?.call();
  }

  /// Reorders tasks by updating sortOrder for each task ID in the new order.
  ///
  /// Accepts a list of task IDs in their new order.
  /// Updates sortOrder: taskIds[0] -> 0, taskIds[1] -> 1, etc.
  Future<void> reorderTasks(List<String> taskIds) async {
    await _taskDao.reorderTasks(taskIds, _hlcService);
    onMutation?.call();
  }

  /// Moves a task to a different project.
  ///
  /// Also updates status from 'inbox' to 'next_action' if applicable.
  Future<void> moveTaskToProject(String taskId, String projectId) async {
    await _taskDao.moveTaskToProject(taskId, projectId, _hlcService);
    onMutation?.call();
  }

  /// Un-deletes a task by clearing the isDeleted tombstone.
  ///
  /// Used by [DeleteTaskUndo] to reverse soft-deletes.
  Future<void> undeleteTask(String id) async {
    await _taskDao.undeleteTask(id, _hlcService);
    onMutation?.call();
  }

  /// Restores a task's routing state (status, projectId, contextId, waitingForPerson).
  ///
  /// Used by [MoveTaskUndo] and [ClarifyRouteUndo] to reverse routing operations.
  Future<void> restoreTaskState(
    String id, {
    String? status,
    String? projectId,
    String? contextId,
    String? waitingForPerson,
  }) async {
    await _taskDao.restoreTaskState(
      id,
      _hlcService,
      status: status,
      projectId: projectId,
      contextId: contextId,
      waitingForPerson: waitingForPerson,
    );
    onMutation?.call();
  }

  /// Duplicates a task, creating a copy with all fields preserved.
  ///
  /// The new task gets a fresh UUIDv7 ID and " (copy)" appended to the title.
  /// Recurrence is intentionally NOT copied — duplicated tasks are one-off copies.
  /// Subtasks are not copied either (user can add manually).
  Future<String> duplicateTask(String sourceTaskId) async {
    final sourceStream = _taskDao.watchTaskById(sourceTaskId);
    final source = await sourceStream.first;
    if (source == null) throw StateError('Task not found: $sourceTaskId');

    final newId = _uuid.v7();
    final meta = CrdtMetadata.stamp(_hlcService);

    await _taskDao.insertTask(TasksCompanion.insert(
      id: newId,
      title: '${source.title} (copy)',
      notes: Value(source.notes),
      dueDate: Value(source.dueDate),
      deferDate: Value(source.deferDate),
      projectId: source.projectId != null
          ? Value(source.projectId)
          : const Value.absent(),
      contextId: source.contextId != null
          ? Value(source.contextId)
          : const Value.absent(),
      status: Value(source.status),
      eisenhowerQuadrant: Value(source.eisenhowerQuadrant),
      energyLevel: source.energyLevel != null
          ? Value(source.energyLevel)
          : const Value.absent(),
      estimatedMinutes: source.estimatedMinutes != null
          ? Value(source.estimatedMinutes)
          : const Value.absent(),
      hlc: meta.hlc,
      nodeId: meta.nodeId,
      modified: meta.modified,
    ));

    onMutation?.call();
    return newId;
  }

  /// Watches the count of active tasks (for sidebar badge).
  Stream<int> watchTaskCount() => _taskDao.watchTaskCount();

  /// Watches the count of inbox-only tasks (for sidebar Inbox badge).
  Stream<int> watchInboxCount() => _taskDao.watchInboxCount();

  /// Maps a [TaskWithSubtaskCounts] to a [TaskModel].
  TaskModel _toModel(TaskWithSubtaskCounts row) {
    return TaskModel(
      id: row.task.id,
      title: row.task.title,
      notes: row.task.notes,
      notesFormat: row.task.notesFormat,
      dueDate: row.task.dueDate,
      deferDate: row.task.deferDate,
      sortOrder: row.task.sortOrder,
      isCompleted: row.task.isCompleted,
      completedAt: row.task.completedAt,
      createdAt: row.task.createdAt,
      projectId: row.task.projectId,
      contextId: row.task.contextId,
      status: row.task.status,
      waitingForPerson: row.task.waitingForPerson,
      waitingForDate: row.task.waitingForDate,
      recurrenceRule: row.task.recurrenceRule,
      recurrenceType: row.task.recurrenceType,
      eisenhowerQuadrant: row.task.eisenhowerQuadrant ?? 'q2',
      energyLevel: row.task.energyLevel,
      estimatedMinutes: row.task.estimatedMinutes,
      subtaskCount: row.subtaskCount,
      subtaskCompleted: row.subtaskCompleted,
    );
  }

  /// Maps a raw Drift [Task] to a [TaskModel] (without subtask counts).
  TaskModel _toModelFromTask(Task task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      notes: task.notes,
      notesFormat: task.notesFormat,
      dueDate: task.dueDate,
      deferDate: task.deferDate,
      sortOrder: task.sortOrder,
      isCompleted: task.isCompleted,
      completedAt: task.completedAt,
      createdAt: task.createdAt,
      projectId: task.projectId,
      contextId: task.contextId,
      status: task.status,
      waitingForPerson: task.waitingForPerson,
      waitingForDate: task.waitingForDate,
      recurrenceRule: task.recurrenceRule,
      recurrenceType: task.recurrenceType,
      eisenhowerQuadrant: task.eisenhowerQuadrant ?? 'q2',
      energyLevel: task.energyLevel,
      estimatedMinutes: task.estimatedMinutes,
    );
  }
}
