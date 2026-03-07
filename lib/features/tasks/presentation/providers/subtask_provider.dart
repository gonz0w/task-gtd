import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/tasks/data/subtask_repository.dart';
import 'package:task_gtd/features/tasks/domain/subtask_model.dart';

part 'subtask_provider.g.dart';

/// Provides a reactive stream of subtasks for a given [taskId].
///
/// Watches the subtask repository stream and automatically updates
/// the UI when subtasks change in the database.
@riverpod
Stream<List<SubtaskModel>> subtaskList(Ref ref, String taskId) {
  final repo = ref.watch(subtaskRepositoryProvider);
  return repo.watchSubtasks(taskId);
}

/// Notifier for subtask mutations (add, complete, delete, reorder).
///
/// Named [SubtaskMutations] to generate `subtaskMutationsProvider`
/// (distinct from [subtaskListProvider]).
@riverpod
class SubtaskMutations extends _$SubtaskMutations {
  @override
  FutureOr<void> build(String taskId) {
    // No state to maintain — mutations are fire-and-forget.
    // The subtaskList stream provider handles reactive updates.
  }

  /// Creates a new subtask with the given [title] and optional [dueDate].
  Future<void> addSubtask(String title, {DateTime? dueDate}) async {
    final repo = ref.read(subtaskRepositoryProvider);
    // Get current count to set sortOrder at the end
    final subtasks =
        await ref.read(subtaskListProvider(taskId).future);
    await repo.addSubtask(
      taskId: taskId,
      title: title,
      dueDate: dueDate,
      sortOrder: subtasks.length,
    );
  }

  /// Marks a subtask as completed.
  Future<void> completeSubtask(String id) async {
    final repo = ref.read(subtaskRepositoryProvider);
    await repo.completeSubtask(id);
  }

  /// Marks a subtask as not completed.
  Future<void> uncompleteSubtask(String id) async {
    final repo = ref.read(subtaskRepositoryProvider);
    await repo.uncompleteSubtask(id);
  }

  /// Soft-deletes a subtask (CRDT tombstone).
  Future<void> deleteSubtask(String id) async {
    final repo = ref.read(subtaskRepositoryProvider);
    await repo.deleteSubtask(id);
  }

  /// Reorders subtasks based on the [orderedIds] list.
  Future<void> reorder(List<String> orderedIds) async {
    final repo = ref.read(subtaskRepositoryProvider);
    await repo.reorderSubtasks(taskId, orderedIds);
  }
}
