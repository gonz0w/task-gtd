import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/database/daos/subtask_dao.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/providers/database_provider.dart';
import 'package:task_gtd/core/providers/sync_providers.dart';
import 'package:task_gtd/core/sync/crdt_metadata.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';
import 'package:task_gtd/features/tasks/domain/subtask_model.dart';
import 'package:uuid/uuid.dart';

part 'subtask_repository.g.dart';

/// Provides the [SubtaskRepository] singleton via Riverpod.
@riverpod
SubtaskRepository subtaskRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  final hlcService = ref.watch(hlcServiceProvider);
  return SubtaskRepository(db.subtaskDao, hlcService);
}

/// Repository bridging [SubtaskModel] domain objects and the Drift
/// [SubtaskDao].
///
/// All mutations use UUIDv7 for IDs and CRDT-safe operations.
class SubtaskRepository {
  SubtaskRepository(this._subtaskDao, this._hlcService);

  final SubtaskDao _subtaskDao;
  final HlcService _hlcService;

  static const _uuid = Uuid();

  /// Watches all non-deleted subtasks for a given [taskId],
  /// mapped to [SubtaskModel].
  Stream<List<SubtaskModel>> watchSubtasks(String taskId) {
    return _subtaskDao.watchSubtasksByTaskId(taskId).map(
          (rows) => rows.map(_toModel).toList(),
        );
  }

  /// Creates a new subtask with the given [title] and optional [dueDate].
  ///
  /// Generates a UUIDv7 ID and fills CRDT metadata via [HlcService].
  Future<String> addSubtask({
    required String taskId,
    required String title,
    DateTime? dueDate,
    int sortOrder = 0,
  }) {
    final id = _uuid.v7();
    final meta = CrdtMetadata.stamp(_hlcService);

    return _subtaskDao
        .insertSubtask(
          SubtasksCompanion.insert(
            id: id,
            taskId: taskId,
            title: title,
            dueDate: dueDate != null ? Value(dueDate) : const Value.absent(),
            sortOrder: Value(sortOrder),
            hlc: meta.hlc,
            nodeId: meta.nodeId,
            modified: meta.modified,
          ),
        )
        .then((_) => id);
  }

  /// Updates a subtask from a [SubtaskModel].
  Future<void> updateSubtask(SubtaskModel subtask) {
    final meta = CrdtMetadata.stamp(_hlcService);

    return _subtaskDao.updateSubtask(
      subtask.id,
      SubtasksCompanion(
        title: Value(subtask.title),
        dueDate: Value(subtask.dueDate),
        isCompleted: Value(subtask.isCompleted),
        sortOrder: Value(subtask.sortOrder),
        modified: Value(meta.modified),
      ),
    );
  }

  /// Marks a subtask as completed.
  Future<void> completeSubtask(String id) =>
      _subtaskDao.completeSubtask(id);

  /// Marks a subtask as not completed.
  Future<void> uncompleteSubtask(String id) =>
      _subtaskDao.uncompleteSubtask(id);

  /// Soft-deletes a subtask (CRDT tombstone — never hard delete).
  Future<void> deleteSubtask(String id) =>
      _subtaskDao.softDeleteSubtask(id);

  /// Reorders subtasks based on [orderedIds].
  Future<void> reorderSubtasks(String taskId, List<String> orderedIds) =>
      _subtaskDao.reorderSubtasks(orderedIds);

  /// Maps a Drift [Subtask] row to a [SubtaskModel].
  SubtaskModel _toModel(Subtask row) {
    return SubtaskModel(
      id: row.id,
      taskId: row.taskId,
      title: row.title,
      dueDate: row.dueDate,
      isCompleted: row.isCompleted,
      sortOrder: row.sortOrder,
      createdAt: row.createdAt,
    );
  }
}
