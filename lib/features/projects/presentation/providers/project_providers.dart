import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/projects/data/project_repository.dart';
import 'package:task_gtd/features/projects/domain/project_model.dart';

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
}
