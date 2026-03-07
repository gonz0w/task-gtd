import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/database/daos/project_dao.dart';
import 'package:task_gtd/core/database/daos/task_dao.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/providers/database_provider.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:uuid/uuid.dart';

part 'task_repository.g.dart';

/// Provides the [TaskRepository] singleton via Riverpod.
@riverpod
TaskRepository taskRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  return TaskRepository(db.taskDao, db.projectDao);
}

/// Repository bridging [TaskModel] domain objects and the Drift [TaskDao].
///
/// All mutations use UUIDv7 for IDs and CRDT-safe operations.
class TaskRepository {
  TaskRepository(this._taskDao, this._projectDao);

  final TaskDao _taskDao;
  final ProjectDao _projectDao;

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

  /// Watches project progress (total and completed task counts).
  Stream<ProjectProgress> watchProjectProgress(String projectId) {
    return _projectDao.watchProjectProgress(projectId);
  }

  /// Creates a new task with the given [title] and optional fields.
  ///
  /// Generates a UUIDv7 ID and fills CRDT metadata.
  Future<String> createTask({
    required String title,
    String? notes,
    DateTime? dueDate,
    DateTime? deferDate,
    String? projectId,
    String? contextId,
    String status = 'inbox',
  }) {
    final id = _uuid.v7();
    final now = DateTime.now();
    final hlcValue = now.toIso8601String();

    return _taskDao
        .insertTask(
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
            hlc: hlcValue,
            nodeId: 'local',
            modified: hlcValue,
          ),
        )
        .then((_) => id);
  }

  /// Updates a task from a [TaskModel].
  Future<void> updateTask(TaskModel task) {
    final now = DateTime.now();
    final hlcValue = now.toIso8601String();

    return _taskDao.updateTask(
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
        modified: Value(hlcValue),
      ),
    );
  }

  /// Updates just the status of a task.
  Future<void> updateTaskStatus(String id, String status) {
    return _taskDao.updateTaskStatus(id, status);
  }

  /// Marks a task as completed.
  Future<void> completeTask(String id) => _taskDao.completeTask(id);

  /// Marks a task as not completed.
  Future<void> uncompleteTask(String id) => _taskDao.uncompleteTask(id);

  /// Soft-deletes a task (CRDT tombstone — never hard delete).
  Future<void> deleteTask(String id) => _taskDao.softDeleteTask(id);

  /// Watches the count of active tasks (for sidebar badge).
  Stream<int> watchTaskCount() => _taskDao.watchTaskCount();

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
    );
  }
}
