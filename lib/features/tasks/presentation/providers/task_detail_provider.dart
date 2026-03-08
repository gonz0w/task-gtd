import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/tasks/data/task_repository.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';

part 'task_detail_provider.g.dart';

/// Provides a reactive stream of a single task by its [taskId].
///
/// Used by the detail panel to watch the currently selected task
/// and update the UI when any field changes.
///
/// Uses [keepAlive] with a short timer to prevent disposal during
/// loading state when the detail panel is quickly opened and closed
/// (e.g., during AnimatedSize transitions).
@riverpod
Stream<TaskModel?> taskDetail(Ref ref, String taskId) {
  final link = ref.keepAlive();
  final timer = Timer(const Duration(seconds: 5), link.close);
  ref.onDispose(timer.cancel);

  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchTaskById(taskId);
}

/// Notifier for task detail mutations (update fields, delete).
///
/// Named [TaskDetailMutations] to avoid Riverpod codegen name collision
/// with the [taskDetail] stream provider (both would generate
/// `taskDetailProvider`).
@riverpod
class TaskDetailMutations extends _$TaskDetailMutations {
  @override
  FutureOr<void> build(String taskId) {
    // No state to maintain — mutations are fire-and-forget.
    // The taskDetail stream provider handles reactive updates.
  }

  /// Updates the task title.
  Future<void> updateTitle(String title) async {
    final repo = ref.read(taskRepositoryProvider);
    final task = await ref.read(taskDetailProvider(taskId).future);
    if (task == null) return;
    await repo.updateTask(task.copyWith(title: title));
  }

  /// Updates the task due date.
  Future<void> updateDueDate(DateTime? date) async {
    final repo = ref.read(taskRepositoryProvider);
    final task = await ref.read(taskDetailProvider(taskId).future);
    if (task == null) return;
    await repo.updateTask(task.copyWith(dueDate: date));
  }

  /// Updates the task defer date.
  Future<void> updateDeferDate(DateTime? date) async {
    final repo = ref.read(taskRepositoryProvider);
    final task = await ref.read(taskDetailProvider(taskId).future);
    if (task == null) return;
    await repo.updateTask(task.copyWith(deferDate: date));
  }

  /// Updates the task notes (markdown content).
  Future<void> updateNotes(String markdownContent) async {
    final repo = ref.read(taskRepositoryProvider);
    final task = await ref.read(taskDetailProvider(taskId).future);
    if (task == null) return;
    await repo.updateTask(task.copyWith(notes: markdownContent));
  }

  /// Updates the Eisenhower quadrant assignment.
  Future<void> updateEisenhowerQuadrant(String quadrant) async {
    final repo = ref.read(taskRepositoryProvider);
    final task = await ref.read(taskDetailProvider(taskId).future);
    if (task == null) return;
    await repo.updateTask(task.copyWith(eisenhowerQuadrant: quadrant));
  }

  /// Updates the energy level assignment.
  ///
  /// Pass null to clear the energy level.
  Future<void> updateEnergyLevel(String? energyLevel) async {
    final repo = ref.read(taskRepositoryProvider);
    final task = await ref.read(taskDetailProvider(taskId).future);
    if (task == null) return;
    await repo.updateTask(task.copyWith(energyLevel: energyLevel));
  }

  /// Updates the estimated time in minutes.
  ///
  /// Pass null to clear the time estimate.
  Future<void> updateEstimatedMinutes(int? minutes) async {
    final repo = ref.read(taskRepositoryProvider);
    final task = await ref.read(taskDetailProvider(taskId).future);
    if (task == null) return;
    await repo.updateTask(task.copyWith(estimatedMinutes: minutes));
  }

  /// Updates the recurrence rule and type.
  Future<void> updateRecurrence(String? rrule, String? type) async {
    final repo = ref.read(taskRepositoryProvider);
    final task = await ref.read(taskDetailProvider(taskId).future);
    if (task == null) return;
    await repo.updateTask(
      task.copyWith(recurrenceRule: rrule, recurrenceType: type),
    );
  }

  /// Soft-deletes the task (CRDT tombstone).
  Future<void> deleteTask() async {
    final repo = ref.read(taskRepositoryProvider);
    await repo.deleteTask(taskId);
  }
}
