import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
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
  return TaskRepository(db.taskDao);
}

/// Repository bridging [TaskModel] domain objects and the Drift [TaskDao].
///
/// All mutations use UUIDv7 for IDs and CRDT-safe operations.
class TaskRepository {
  TaskRepository(this._taskDao);

  final TaskDao _taskDao;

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

  /// Creates a new task with the given [title] and optional fields.
  ///
  /// Generates a UUIDv7 ID and fills CRDT metadata.
  Future<String> createTask({
    required String title,
    String? notes,
    DateTime? dueDate,
    DateTime? deferDate,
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
        modified: Value(hlcValue),
      ),
    );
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
    );
  }
}
