import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/database/daos/project_dao.dart';
import 'package:task_gtd/features/projects/data/project_repository.dart';
import 'package:task_gtd/features/projects/domain/project_model.dart';
import 'package:task_gtd/features/tasks/data/task_repository.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';

part 'project_providers.g.dart';

/// Provides a reactive stream of all projects with task counts.
///
/// Watches the project repository stream and automatically updates
/// the UI when projects change in the database.
@riverpod
Stream<List<ProjectModel>> projectList(Ref ref) {
  final repo = ref.watch(projectRepositoryProvider);
  return repo.watchAll();
}

/// Notifier for project mutations (create, update, delete).
///
/// Named [ProjectMutations] to avoid Riverpod codegen name collision
/// with the [projectList] stream provider.
@riverpod
class ProjectMutations extends _$ProjectMutations {
  @override
  FutureOr<void> build() {
    // No state to maintain — mutations are fire-and-forget.
    // The projectList stream provider handles reactive updates.
  }

  /// Creates a new project with the given [name] and optional [areaId].
  Future<void> addProject(String name, {String? areaId}) async {
    final repo = ref.read(projectRepositoryProvider);
    await repo.create(name: name, areaId: areaId);
  }

  /// Updates a project from a [ProjectModel].
  Future<void> updateProject(ProjectModel project) async {
    final repo = ref.read(projectRepositoryProvider);
    await repo.update(project);
  }

  /// Soft-deletes a project.
  Future<void> deleteProject(String id) async {
    final repo = ref.read(projectRepositoryProvider);
    await repo.delete(id);
  }

  /// Pins a task as the Next Action for a project.
  Future<void> pinNextAction(String projectId, String taskId) async {
    final repo = ref.read(projectRepositoryProvider);
    await repo.pinNextAction(projectId, taskId);
  }

  /// Clears the pinned Next Action (resumes auto-detection).
  Future<void> unpinNextAction(String projectId) async {
    final repo = ref.read(projectRepositoryProvider);
    await repo.unpinNextAction(projectId);
  }
}

/// Provides a reactive stream of a single project by [projectId].
@riverpod
Stream<ProjectModel?> projectDetail(Ref ref, String projectId) {
  final repo = ref.watch(projectRepositoryProvider);
  return repo.watchById(projectId);
}

/// Provides a reactive stream of project progress (total/completed counts).
@riverpod
Stream<ProjectProgress> projectProgress(Ref ref, String projectId) {
  final repo = ref.watch(projectRepositoryProvider);
  return repo.watchProgress(projectId);
}

/// Provides a reactive stream of the Next Action task for a project.
@riverpod
Stream<TaskModel?> projectNextAction(Ref ref, String projectId) {
  final repo = ref.watch(projectRepositoryProvider);
  return repo.watchNextAction(projectId);
}

/// Provides a reactive stream of tasks belonging to a project.
@riverpod
Stream<List<TaskModel>> projectTasks(Ref ref, String projectId) {
  final taskRepo = ref.watch(taskRepositoryProvider);
  return taskRepo.watchTasksByProject(projectId);
}
