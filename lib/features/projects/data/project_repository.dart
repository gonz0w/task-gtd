import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/database/daos/project_dao.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/providers/database_provider.dart';
import 'package:task_gtd/core/providers/sync_providers.dart';
import 'package:task_gtd/core/sync/crdt_metadata.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';
import 'package:task_gtd/features/projects/domain/project_model.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:uuid/uuid.dart';

part 'project_repository.g.dart';

/// Provides the [ProjectRepository] singleton via Riverpod.
@riverpod
ProjectRepository projectRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  final hlcService = ref.watch(hlcServiceProvider);
  final syncHook = ref.watch(syncHookProvider);
  return ProjectRepository(db.projectDao, hlcService, onMutation: syncHook);
}

/// Repository bridging [ProjectModel] domain objects and the Drift [ProjectDao].
///
/// All mutations use UUIDv7 for IDs and CRDT-safe operations.
class ProjectRepository {
  ProjectRepository(this._projectDao, this._hlcService, {this.onMutation});

  final ProjectDao _projectDao;
  final HlcService _hlcService;

  /// Called after every write operation to trigger sync export.
  final VoidCallback? onMutation;

  static const _uuid = Uuid();

  /// Watches all non-deleted projects with task counts, mapped to [ProjectModel].
  Stream<List<ProjectModel>> watchAll() {
    return _projectDao.watchAllProjects().map(
      (rows) => rows.map(_toModel).toList(),
    );
  }

  /// Watches a single project by [id].
  Stream<ProjectModel?> watchById(String id) {
    return _projectDao.watchProjectById(id).map((project) {
      if (project == null) return null;
      return ProjectModel(
        id: project.id,
        name: project.name,
        notes: project.notes,
        areaId: project.areaId,
        sortOrder: project.sortOrder,
        createdAt: project.createdAt,
        pinnedNextActionId: project.pinnedNextActionId,
      );
    });
  }

  /// Creates a new project with the given [name] and optional [areaId].
  ///
  /// Generates a UUIDv7 ID and fills CRDT metadata via [HlcService].
  Future<String> create({
    required String name,
    String? notes,
    String? areaId,
  }) async {
    final id = _uuid.v7();
    final meta = CrdtMetadata.stamp(_hlcService);

    await _projectDao.insertProject(
      ProjectsCompanion.insert(
        id: id,
        name: name,
        notes: notes != null ? Value(notes) : const Value.absent(),
        areaId: areaId != null ? Value(areaId) : const Value.absent(),
        hlc: meta.hlc,
        nodeId: meta.nodeId,
        modified: meta.modified,
      ),
    );
    onMutation?.call();
    return id;
  }

  /// Updates a project from a [ProjectModel].
  Future<void> update(ProjectModel project) async {
    final meta = CrdtMetadata.stamp(_hlcService);

    await _projectDao.updateProject(
      project.id,
      ProjectsCompanion(
        name: Value(project.name),
        notes: Value(project.notes),
        areaId: Value(project.areaId),
        sortOrder: Value(project.sortOrder),
        modified: Value(meta.modified),
      ),
    );
    onMutation?.call();
  }

  /// Soft-deletes a project (CRDT tombstone — never hard delete).
  Future<void> delete(String id) async {
    await _projectDao.softDeleteProject(id);
    onMutation?.call();
  }

  /// Watches project progress (total and completed task counts).
  Stream<ProjectProgress> watchProgress(String projectId) {
    return _projectDao.watchProjectProgress(projectId);
  }

  /// Watches the Next Action task for a project (pinned or auto-detected).
  ///
  /// Maps the Drift [Task] to a [TaskModel] for use in the UI layer.
  Stream<TaskModel?> watchNextAction(String projectId) {
    return _projectDao.watchNextAction(projectId).map((task) {
      if (task == null) return null;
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
    });
  }

  /// Pins a task as the Next Action for a project.
  Future<void> pinNextAction(String projectId, String taskId) async {
    await _projectDao.pinNextAction(projectId, taskId);
    onMutation?.call();
  }

  /// Clears the pinned Next Action (resumes auto-detection).
  Future<void> unpinNextAction(String projectId) async {
    await _projectDao.unpinNextAction(projectId);
    onMutation?.call();
  }

  /// Maps a [ProjectWithTaskCounts] to a [ProjectModel].
  ProjectModel _toModel(ProjectWithTaskCounts row) {
    return ProjectModel(
      id: row.project.id,
      name: row.project.name,
      notes: row.project.notes,
      areaId: row.project.areaId,
      sortOrder: row.project.sortOrder,
      createdAt: row.project.createdAt,
      pinnedNextActionId: row.project.pinnedNextActionId,
      taskCount: row.taskCount,
      completedCount: row.taskCompleted,
    );
  }
}
