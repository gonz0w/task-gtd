import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/projects/presentation/providers/project_providers.dart';
import 'package:task_gtd/features/review/domain/project_health.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';

part 'project_health_providers.g.dart';

/// Computes [ProjectHealth] for a single project by combining
/// existing Riverpod providers (no new DB queries).
///
/// Watches project detail, next action, and project tasks to derive
/// health status, stalled days, and progress.
@riverpod
Stream<ProjectHealth> projectHealth(Ref ref, String projectId) async* {
  final project = await ref.watch(projectDetailProvider(projectId).future);
  if (project == null) return;

  final nextAction =
      await ref.watch(projectNextActionProvider(projectId).future);
  final tasks = await ref.watch(projectTasksProvider(projectId).future);

  final now = DateTime.now();
  final stalledDays = _computeStalledDays(tasks, now);
  final isRecentlyActive = stalledDays <= 7;
  final completedCount = tasks.where((t) => t.isCompleted).length;

  yield ProjectHealth(
    projectId: projectId,
    projectName: project.name,
    hasNextAction: nextAction != null,
    totalTasks: tasks.length,
    completedTasks: completedCount,
    stalledDays: stalledDays,
    isRecentlyActive: isRecentlyActive,
  );
}

/// Computes health for all projects, sorted by severity
/// (needs_action first, then stalled, then healthy).
///
/// Watches [projectListProvider] and computes health for each project.
@riverpod
Future<List<ProjectHealth>> allProjectsHealth(Ref ref) async {
  final projects = await ref.watch(projectListProvider.future);

  final healthList = <ProjectHealth>[];
  final now = DateTime.now();

  for (final project in projects) {
    final nextAction =
        await ref.watch(projectNextActionProvider(project.id).future);
    final tasks = await ref.watch(projectTasksProvider(project.id).future);

    final stalledDays = _computeStalledDays(tasks, now);
    final completedCount = tasks.where((t) => t.isCompleted).length;

    healthList.add(ProjectHealth(
      projectId: project.id,
      projectName: project.name,
      hasNextAction: nextAction != null,
      totalTasks: tasks.length,
      completedTasks: completedCount,
      stalledDays: stalledDays,
      isRecentlyActive: stalledDays <= 7,
    ));
  }

  // Sort by severity: needs_action > stalled > healthy
  healthList.sort((a, b) {
    const order = {'needs_action': 0, 'stalled': 1, 'healthy': 2};
    return (order[a.healthStatus] ?? 2)
        .compareTo(order[b.healthStatus] ?? 2);
  });

  return healthList;
}

/// Computes the number of days since the most recent task activity
/// in the project. Activity = completedAt or createdAt.
///
/// Returns 0 if any task was modified today.
int _computeStalledDays(List<TaskModel> tasks, DateTime now) {
  if (tasks.isEmpty) return 0;

  DateTime? mostRecent;
  for (final task in tasks) {
    final taskDate = task.completedAt ?? task.createdAt;
    if (mostRecent == null || taskDate.isAfter(mostRecent)) {
      mostRecent = taskDate;
    }
  }

  if (mostRecent == null) return 0;
  return now.difference(mostRecent).inDays;
}
