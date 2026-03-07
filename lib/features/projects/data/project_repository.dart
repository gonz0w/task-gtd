import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/database/daos/project_dao.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/providers/database_provider.dart';
import 'package:task_gtd/features/projects/domain/project_model.dart';
import 'package:uuid/uuid.dart';

part 'project_repository.g.dart';

/// Provides the [ProjectRepository] singleton via Riverpod.
@riverpod
ProjectRepository projectRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  return ProjectRepository(db.projectDao);
}

/// Repository bridging [ProjectModel] domain objects and the Drift [ProjectDao].
///
/// All mutations use UUIDv7 for IDs and CRDT-safe operations.
class ProjectRepository {
  ProjectRepository(this._projectDao);

  final ProjectDao _projectDao;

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
      );
    });
  }

  /// Creates a new project with the given [name] and optional [areaId].
  ///
  /// Generates a UUIDv7 ID and fills CRDT metadata.
  Future<String> create({
    required String name,
    String? notes,
    String? areaId,
  }) {
    final id = _uuid.v7();
    final now = DateTime.now();
    final hlcValue = now.toIso8601String();

    return _projectDao
        .insertProject(
          ProjectsCompanion.insert(
            id: id,
            name: name,
            notes: notes != null ? Value(notes) : const Value.absent(),
            areaId: areaId != null ? Value(areaId) : const Value.absent(),
            hlc: hlcValue,
            nodeId: 'local',
            modified: hlcValue,
          ),
        )
        .then((_) => id);
  }

  /// Updates a project from a [ProjectModel].
  Future<void> update(ProjectModel project) {
    final now = DateTime.now();
    final hlcValue = now.toIso8601String();

    return _projectDao.updateProject(
      project.id,
      ProjectsCompanion(
        name: Value(project.name),
        notes: Value(project.notes),
        areaId: Value(project.areaId),
        sortOrder: Value(project.sortOrder),
        modified: Value(hlcValue),
      ),
    );
  }

  /// Soft-deletes a project (CRDT tombstone — never hard delete).
  Future<void> delete(String id) => _projectDao.softDeleteProject(id);

  /// Watches project progress (total and completed task counts).
  Stream<ProjectProgress> watchProgress(String projectId) {
    return _projectDao.watchProjectProgress(projectId);
  }

  /// Watches the auto Next Action task for a project.
  Stream<Task?> watchNextAction(String projectId) {
    return _projectDao.watchNextAction(projectId);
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
      taskCount: row.taskCount,
      completedCount: row.taskCompleted,
    );
  }
}
