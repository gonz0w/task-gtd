import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'selection_provider.g.dart';

/// Tracks the set of currently selected task IDs for batch operations.
///
/// Used by TaskRow for multi-select (Ctrl+click, Shift+click) and by
/// BatchActionBar for batch delete/complete/move operations.
@riverpod
class SelectedTaskIds extends _$SelectedTaskIds {
  @override
  Set<String> build() => {};

  /// Toggles selection of a single task.
  void toggle(String taskId) {
    state = state.contains(taskId)
        ? ({...state}..remove(taskId))
        : {...state, taskId};
  }

  /// Adds a range of task IDs to the selection (for Shift+click).
  void addRange(List<String> taskIds) {
    state = {...state, ...taskIds};
  }

  /// Selects all provided task IDs (replacing current selection).
  void selectAll(List<String> taskIds) {
    state = taskIds.toSet();
  }

  /// Clears the entire selection.
  void clear() => state = {};

  /// Whether a specific task is currently selected.
  bool isSelected(String taskId) => state.contains(taskId);
}

/// Tracks the last-clicked task index for Shift+click range selection.
///
/// When the user clicks a task, the anchor is set to that index.
/// On Shift+click, all tasks between anchor and clicked index are selected.
@riverpod
class SelectionAnchor extends _$SelectionAnchor {
  @override
  int? build() => null;

  /// Sets the anchor to the given index.
  // ignore: use_setters_to_change_properties
  void set(int index) => state = index;

  /// Clears the anchor.
  void clear() => state = null;
}
