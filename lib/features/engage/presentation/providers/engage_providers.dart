import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart'
    as settings;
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

/// Provides a filtered stream of next-action tasks by context, energy, and time.
///
/// Watches the repository's next-action stream and applies three filter layers:
/// 1. Context: if [contextIds] is non-empty, filter to matching contexts (OR logic)
/// 2. Energy: if energy filter is active, filter by energy level
/// 3. Time: if time filter is active, filter by estimated minutes
/// Filters 2 + 3 use AND logic. Null task values pass through when include-unset is ON.
@riverpod
Stream<List<TaskModel>> filteredNextActionTasks(
  Ref ref,
  Set<String> contextIds,
) {
  final repo = ref.watch(taskRepositoryProvider);
  final energyFilter = ref.watch(selectedEnergyFilterProvider);
  final timeFilter = ref.watch(selectedTimeFilterProvider);
  final inclNoEnergy = ref.watch(includeNoEnergyProvider);
  final inclUnestimated = ref.watch(includeUnestimatedProvider);

  return repo.watchNextActionTasks().map((tasks) {
    // Step 1: Context filter (existing behavior).
    var filtered = tasks;
    if (contextIds.isNotEmpty) {
      filtered = filtered
          .where((t) => t.contextId != null && contextIds.contains(t.contextId))
          .toList();
    }

    // Step 2 + 3: Energy + time filters.
    return applyEngageFilters(
      tasks: filtered,
      energyFilter: energyFilter,
      timeFilter: timeFilter,
      includeNoEnergy: inclNoEnergy,
      includeUnestimated: inclUnestimated,
    );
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

/// State notifier holding the selected energy level filter.
///
/// Default: `null` (no energy filter — show all energy levels).
/// Values: 'high', 'medium', 'low', or null.
/// Persists to device-local settings via EnergyFilterMutations.
@riverpod
class SelectedEnergyFilter extends _$SelectedEnergyFilter {
  @override
  String? build() {
    // Read initial value from persisted settings.
    final asyncValue = ref.watch(settings.energyFilterProvider);
    return asyncValue.asData?.value;
  }

  /// Selects an energy level filter, or clears it if already selected.
  void select(String? energyLevel) {
    if (state == energyLevel) {
      // Tapping active chip deselects it (per CONTEXT.md).
      state = null;
    } else {
      state = energyLevel;
    }
    // Persist to settings for cross-restart recall.
    ref.read(settings.energyFilterMutationsProvider.notifier).setEnergyFilter(state);
  }

  /// Clears the energy filter (shows all energy levels).
  void clear() {
    state = null;
    ref.read(settings.energyFilterMutationsProvider.notifier).setEnergyFilter(null);
  }
}

/// State notifier holding the selected time filter threshold in minutes.
///
/// Default: `null` (no time filter — "Any", show all durations).
/// Values: 5, 15, 30, 60, 120, or null.
/// Persists to device-local settings via TimeFilterMutations.
@riverpod
class SelectedTimeFilter extends _$SelectedTimeFilter {
  @override
  int? build() {
    // Read initial value from persisted settings.
    final asyncValue = ref.watch(settings.timeFilterMinutesProvider);
    return asyncValue.asData?.value;
  }

  /// Selects a time threshold, or clears it if the same value is selected.
  void select(int? minutes) {
    if (state == minutes) {
      state = null;
    } else {
      state = minutes;
    }
    ref.read(settings.timeFilterMutationsProvider.notifier).setTimeFilterMinutes(state);
  }

  /// Clears the time filter (shows all durations / "Any").
  void clear() {
    state = null;
    ref.read(settings.timeFilterMutationsProvider.notifier).setTimeFilterMinutes(null);
  }
}

/// State notifier for the "include tasks with no energy level" toggle.
///
/// Default: `true` — null-energy tasks pass through the energy filter.
/// Persists to device-local settings.
@riverpod
class IncludeNoEnergy extends _$IncludeNoEnergy {
  @override
  bool build() {
    final asyncValue = ref.watch(settings.includeNoEnergyProvider);
    return asyncValue.asData?.value ?? true;
  }

  /// Toggles the include-no-energy setting.
  void toggle() {
    state = !state;
    ref
        .read(settings.includeNoEnergyMutationsProvider.notifier)
        .setIncludeNoEnergy(include: state);
  }

  /// Sets the value directly (used by "Show all" reset).
  void set({required bool value}) {
    state = value;
    ref
        .read(settings.includeNoEnergyMutationsProvider.notifier)
        .setIncludeNoEnergy(include: value);
  }
}

/// State notifier for the "include tasks with no time estimate" toggle.
///
/// Default: `true` — unestimated tasks pass through the time filter.
/// Persists to device-local settings.
@riverpod
class IncludeUnestimated extends _$IncludeUnestimated {
  @override
  bool build() {
    final asyncValue = ref.watch(settings.includeUnestimatedProvider);
    return asyncValue.asData?.value ?? true;
  }

  /// Toggles the include-unestimated setting.
  void toggle() {
    state = !state;
    ref
        .read(settings.includeUnestimatedMutationsProvider.notifier)
        .setIncludeUnestimated(include: state);
  }

  /// Sets the value directly (used by "Show all" reset).
  void set({required bool value}) {
    state = value;
    ref
        .read(settings.includeUnestimatedMutationsProvider.notifier)
        .setIncludeUnestimated(include: value);
  }
}

/// Applies energy + time + include-unset filters to a task list.
///
/// Filter logic (AND semantics — task must pass both):
/// - Energy: if [energyFilter] is null → all pass; if set → task.energyLevel
///   must match, OR (task.energyLevel is null AND [includeNoEnergy] is true)
/// - Time: if [timeFilter] is null → all pass; if set → task.estimatedMinutes
///   must be <= threshold, OR (task.estimatedMinutes is null AND
///   [includeUnestimated] is true)
List<TaskModel> applyEngageFilters({
  required List<TaskModel> tasks,
  required String? energyFilter,
  required int? timeFilter,
  required bool includeNoEnergy,
  required bool includeUnestimated,
}) {
  // Short-circuit: no filters active → return all tasks unchanged.
  if (energyFilter == null && timeFilter == null) return tasks;

  return tasks.where((task) {
    // Energy check.
    if (energyFilter != null) {
      if (task.energyLevel == null) {
        if (!includeNoEnergy) return false;
      } else if (task.energyLevel != energyFilter) {
        return false;
      }
    }

    // Time check.
    if (timeFilter != null) {
      if (task.estimatedMinutes == null) {
        if (!includeUnestimated) return false;
      } else if (task.estimatedMinutes! > timeFilter) {
        return false;
      }
    }

    return true;
  }).toList();
}

/// Whether any energy/time engage filter is currently active.
///
/// Used by UI to show/hide "X of Y shown" counter and "Show all" button.
@riverpod
bool hasActiveEngageFilters(Ref ref) {
  final energy = ref.watch(selectedEnergyFilterProvider);
  final time = ref.watch(selectedTimeFilterProvider);
  return energy != null || time != null;
}

/// Provides a filtered stream of tasks for a specific context,
/// with energy + time filtering applied client-side.
///
/// Watches `contextTasks(contextId)` and applies the active engage filters.
/// Context is already determined by [contextId] — only energy + time applied.
@riverpod
Stream<List<TaskModel>> filteredContextTasks(Ref ref, String contextId) {
  final repo = ref.watch(taskRepositoryProvider);
  final energyFilter = ref.watch(selectedEnergyFilterProvider);
  final timeFilter = ref.watch(selectedTimeFilterProvider);
  final inclNoEnergy = ref.watch(includeNoEnergyProvider);
  final inclUnestimated = ref.watch(includeUnestimatedProvider);

  return repo.watchTasksByContext(contextId).map((tasks) {
    return applyEngageFilters(
      tasks: tasks,
      energyFilter: energyFilter,
      timeFilter: timeFilter,
      includeNoEnergy: inclNoEnergy,
      includeUnestimated: inclUnestimated,
    );
  });
}

/// Provides the unfiltered count of tasks in a context.
///
/// Used alongside `filteredContextTasks` to display "X of Y shown".
/// This watches the raw (unfiltered) context task stream.
@riverpod
Stream<int> unfilteredContextTaskCount(Ref ref, String contextId) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchTasksByContext(contextId).map((tasks) => tasks.length);
}

/// Provides the unfiltered count of all next-action tasks.
///
/// Used alongside `filteredNextActionTasks` to display "X of Y shown".
@riverpod
Stream<int> unfilteredNextActionTaskCount(Ref ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchNextActionTasks().map((tasks) => tasks.length);
}
