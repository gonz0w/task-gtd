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

/// Provides a reactive stream of all next-action tasks.
///
/// Returns all tasks with status='next_action', not completed, not deleted,
/// not deferred. Sorted by Eisenhower quadrant ASC then due date ASC.
@riverpod
Stream<List<TaskModel>> nextActionTasks(Ref ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchNextActionTasks();
}

/// Provides a filtered stream of next-action tasks by context IDs.
///
/// Watches the repository's next-action stream and filters to only tasks
/// whose contextId is in the provided [contextIds] set. If contextIds is
/// empty, returns all tasks (no filtering). Powers the multi-context
/// filter with OR logic.
@riverpod
Stream<List<TaskModel>> filteredNextActionTasks(
  Ref ref,
  Set<String> contextIds,
) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchNextActionTasks().map((tasks) {
    if (contextIds.isEmpty) return tasks;
    return tasks
        .where((t) => t.contextId != null && contextIds.contains(t.contextId))
        .toList();
  });
}

/// Provides a reactive stream of newly available tasks.
///
/// Returns tasks whose defer date arrived within the last 24 hours —
/// the "Became available today" set.
@riverpod
Stream<List<TaskModel>> newlyAvailableTasks(Ref ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchNewlyAvailableTasks();
}

/// State notifier holding the selected context IDs for the
/// multi-context filter on the Next Actions view.
///
/// Default state: empty set (show all contexts / no filter active).
/// Uses OR logic: shows tasks matching ANY selected context.
@riverpod
class SelectedContextFilter extends _$SelectedContextFilter {
  @override
  Set<String> build() => {};

  /// Toggles a context ID in/out of the selection.
  void toggle(String contextId) {
    if (state.contains(contextId)) {
      state = {...state}..remove(contextId);
    } else {
      state = {...state, contextId};
    }
  }

  /// Clears all selected contexts (resets to show all).
  void clear() {
    state = {};
  }

  /// Selects all provided context IDs.
  void selectAll(List<String> contextIds) {
    state = contextIds.toSet();
  }
}
