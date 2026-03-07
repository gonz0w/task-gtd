import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/tasks/data/task_repository.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';

part 'section_providers.g.dart';

/// Watches completed tasks for the Logbook view.
///
/// Returns tasks ordered by completedAt DESC (most recent first).
@riverpod
Stream<List<TaskModel>> completedTasks(Ref ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchCompletedTasks();
}

/// Watches someday/maybe tasks.
@riverpod
Stream<List<TaskModel>> somedayTasks(Ref ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchSomedayTasks();
}

/// Watches waiting-for (delegated) tasks.
@riverpod
Stream<List<TaskModel>> waitingForTasks(Ref ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchWaitingForTasks();
}

/// Count provider for someday tasks — used for sidebar badge.
@riverpod
Stream<int> somedayCount(Ref ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchSomedayTasks().map((tasks) => tasks.length);
}

/// Count provider for waiting-for tasks — used for sidebar badge.
@riverpod
Stream<int> waitingForCount(Ref ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchWaitingForTasks().map((tasks) => tasks.length);
}
