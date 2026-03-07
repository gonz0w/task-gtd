import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/tasks/data/task_repository.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';

part 'engage_providers.g.dart';

/// Provides a reactive stream of tasks filtered by context ID.
///
/// Tasks come pre-sorted by Eisenhower quadrant (Do First -> Schedule ->
/// Delegate -> Drop) then by sortOrder within each quadrant, as defined
/// by the DAO's `watchTasksByContext` query.
@riverpod
Stream<List<TaskModel>> contextTasks(Ref ref, String contextId) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchTasksByContext(contextId);
}

/// Provides a reactive count of active tasks in a given context.
///
/// Used for sidebar count badges (e.g., "@computer (12)").
/// Watches the same underlying stream as contextTasks and maps to length.
@riverpod
Stream<int> contextTaskCount(Ref ref, String contextId) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchTasksByContext(contextId).map(
    (tasks) => tasks.length,
  );
}
