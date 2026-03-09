import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/providers/undo_providers.dart';
import 'package:task_gtd/core/undo/undo_action.dart';
import 'package:task_gtd/features/habits/presentation/providers/habit_providers.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart';
import 'package:task_gtd/features/tasks/data/task_repository.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_detail_provider.dart';

part 'task_list_provider.g.dart';

/// Provides a reactive stream of tasks for a given [section].
///
/// Watches the task repository stream and automatically updates
/// the UI when tasks change in the database.
@riverpod
Stream<List<TaskModel>> taskList(Ref ref, {String section = 'inbox'}) {
  final repo = ref.watch(taskRepositoryProvider);
  switch (section) {
    case 'today':
      return repo.watchTodayTasks();
    case 'upcoming':
      return repo.watchUpcomingTasks();
    default:
      return repo.watchTasks(section: section);
  }
}

/// Provides a reactive stream of the task count for sidebar badges.
@riverpod
Stream<int> taskCount(Ref ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchTaskCount();
}

/// Watches the count of inbox tasks only — for sidebar Inbox badge.
///
/// Unlike [taskCount] which counts all active tasks, this only counts
/// tasks with status='inbox'.
@riverpod
Stream<int> inboxCount(Ref ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchInboxCount();
}

/// Notifier for task mutations (add, complete, delete).
///
/// Provides methods for modifying tasks while the [taskList] provider
/// handles reactive reads. Destructive actions record undo actions
/// and show snackbar notifications.
@riverpod
class TaskMutations extends _$TaskMutations {
  @override
  FutureOr<void> build() {
    // No state to maintain — mutations are fire-and-forget.
    // The taskList stream provider handles reactive updates.
  }

  /// Creates a new task with just a title (quick-add).
  ///
  /// Optionally accepts [energyLevel] and [estimatedMinutes] parsed
  /// from NL tokens (e.g., !high, ~30m). Falls back to settings
  /// defaults when the user doesn't specify via tokens.
  ///
  /// Returns the created task ID.
  Future<String> addTask(
    String title, {
    String? energyLevel,
    int? estimatedMinutes,
  }) async {
    final repo = ref.read(taskRepositoryProvider);

    // Fall back to settings defaults when user didn't specify via NL tokens.
    final effectiveEnergy =
        energyLevel ?? ref.read(defaultEnergyLevelProvider).asData?.value;
    final effectiveTime =
        estimatedMinutes ?? ref.read(defaultTimeEstimateProvider).asData?.value;

    return repo.createTask(
      title: title,
      energyLevel: effectiveEnergy,
      estimatedMinutes: effectiveTime,
    );
  }

  /// Creates a new task with all fields (detailed creation form).
  Future<void> addTaskDetailed({
    required String title,
    String? notes,
    DateTime? dueDate,
    DateTime? deferDate,
    String? energyLevel,
    int? estimatedMinutes,
  }) async {
    final repo = ref.read(taskRepositoryProvider);
    await repo.createTask(
      title: title,
      notes: notes,
      dueDate: dueDate,
      deferDate: deferDate,
      energyLevel: energyLevel,
      estimatedMinutes: estimatedMinutes,
    );
  }

  /// Marks a task as completed.
  ///
  /// Records a [CompleteTaskUndo] before completing. Shows undo snackbar.
  /// If the task has a recurrence rule, completes it and auto-creates
  /// the next instance with the correct due date and reset subtasks.
  /// Otherwise just marks it as completed.
  Future<void> completeTask(String id) async {
    final repo = ref.read(taskRepositoryProvider);
    final undoSvc = ref.read(undoServiceProvider);

    // Capture state before mutation for undo
    final task = await ref.read(taskDetailProvider(id).future);
    if (task != null) {
      final undoAction = CompleteTaskUndo(
        taskId: id,
        taskTitle: task.title,
        repository: repo,
      );
      undoSvc.record(undoAction);

      if (task.recurrenceRule != null && task.recurrenceRule!.isNotEmpty) {
        await repo.completeRecurringTask(id);
      } else {
        await repo.completeTask(id);
      }

      showUndoSnackBar(undoAction.description, undoSvc);

      // Bidirectional: task → habit completion bridge
      unawaited(ref
          .read(habitMutationsProvider.notifier)
          .checkAndCompleteLinkedHabit(id));
    }
  }

  /// Marks a task as not completed.
  Future<void> uncompleteTask(String id) async {
    final repo = ref.read(taskRepositoryProvider);
    await repo.uncompleteTask(id);
  }

  /// Updates a task's GTD status (inbox, someday, waiting_for, etc.).
  Future<void> updateTaskStatus(String id, String status) async {
    final repo = ref.read(taskRepositoryProvider);
    await repo.updateTaskStatus(id, status);
  }

  /// Soft-deletes a task (CRDT tombstone).
  ///
  /// Records a [DeleteTaskUndo] before deleting. Shows undo snackbar.
  Future<void> deleteTask(String id) async {
    final repo = ref.read(taskRepositoryProvider);
    final undoSvc = ref.read(undoServiceProvider);

    // Capture state before mutation for undo
    final task = await ref.read(taskDetailProvider(id).future);
    if (task != null) {
      final undoAction = DeleteTaskUndo(
        taskId: id,
        taskTitle: task.title,
        repository: repo,
      );
      undoSvc.record(undoAction);
      await repo.deleteTask(id);
      showUndoSnackBar(undoAction.description, undoSvc);
    } else {
      await repo.deleteTask(id);
    }
  }

  /// Duplicates a task, creating a copy with all fields preserved.
  ///
  /// Not a destructive action — no undo needed (user can just delete the copy).
  Future<String> duplicateTask(String id) async {
    final repo = ref.read(taskRepositoryProvider);
    return repo.duplicateTask(id);
  }

  /// Reorders tasks by updating sort order.
  Future<void> reorderTasks(List<String> taskIds) async {
    final repo = ref.read(taskRepositoryProvider);
    await repo.reorderTasks(taskIds);
  }

  /// Moves a task to a different project.
  Future<void> moveTaskToProject(String taskId, String projectId) async {
    final repo = ref.read(taskRepositoryProvider);
    await repo.moveTaskToProject(taskId, projectId);
  }

  // ── Batch operations ──────────────────────────────────────────

  /// Completes multiple tasks as a single batch operation.
  /// Creates one BatchUndoAction wrapping all individual CompleteTasks.
  Future<void> batchCompleteTasks(List<String> taskIds) async {
    final repo = ref.read(taskRepositoryProvider);
    final undoSvc = ref.read(undoServiceProvider);
    final actions = <UndoAction>[];

    for (final id in taskIds) {
      final task = await ref.read(taskDetailProvider(id).future);
      if (task != null) {
        actions.add(CompleteTaskUndo(
          taskId: id,
          taskTitle: task.title,
          repository: repo,
        ));
        if (task.recurrenceRule != null && task.recurrenceRule!.isNotEmpty) {
          await repo.completeRecurringTask(id);
        } else {
          await repo.completeTask(id);
        }
      }
    }

    if (actions.isNotEmpty) {
      final batchAction = BatchUndoAction(
        actions: actions,
        batchDescription: 'Completed ${actions.length} tasks',
      );
      undoSvc.record(batchAction);
      showUndoSnackBar(batchAction.description, undoSvc);
    }
  }

  /// Soft-deletes multiple tasks as a single batch operation.
  Future<void> batchDeleteTasks(List<String> taskIds) async {
    final repo = ref.read(taskRepositoryProvider);
    final undoSvc = ref.read(undoServiceProvider);
    final actions = <UndoAction>[];

    for (final id in taskIds) {
      final task = await ref.read(taskDetailProvider(id).future);
      if (task != null) {
        actions.add(DeleteTaskUndo(
          taskId: id,
          taskTitle: task.title,
          repository: repo,
        ));
      }
      await repo.deleteTask(id);
    }

    if (actions.isNotEmpty) {
      final batchAction = BatchUndoAction(
        actions: actions,
        batchDescription: 'Deleted ${actions.length} tasks',
      );
      undoSvc.record(batchAction);
      showUndoSnackBar(batchAction.description, undoSvc);
    }
  }

  /// Sets priority on multiple tasks as a single batch operation.
  Future<void> batchSetPriority(List<String> taskIds, String quadrant) async {
    final repo = ref.read(taskRepositoryProvider);
    for (final id in taskIds) {
      final task = await ref.read(taskDetailProvider(id).future);
      if (task != null) {
        await repo.updateTask(task.copyWith(eisenhowerQuadrant: quadrant));
      }
    }
    // Priority changes are not destructive — no undo needed
  }

  /// Sets energy level on multiple tasks as a single batch operation.
  Future<void> batchSetEnergy(List<String> taskIds, String? energy) async {
    final repo = ref.read(taskRepositoryProvider);
    for (final id in taskIds) {
      final task = await ref.read(taskDetailProvider(id).future);
      if (task != null) {
        await repo.updateTask(task.copyWith(energyLevel: energy));
      }
    }
  }

  /// Moves multiple tasks to a destination as a single batch operation.
  Future<void> batchMoveTasks(
    List<String> taskIds, {
    String? projectId,
    String? status,
  }) async {
    final repo = ref.read(taskRepositoryProvider);
    final undoSvc = ref.read(undoServiceProvider);
    final actions = <UndoAction>[];

    for (final id in taskIds) {
      final task = await ref.read(taskDetailProvider(id).future);
      if (task != null) {
        actions.add(MoveTaskUndo(
          taskId: id,
          taskTitle: task.title,
          previousStatus: task.status,
          repository: repo,
          previousProjectId: task.projectId,
          previousContextId: task.contextId,
        ));
        if (projectId != null) {
          await repo.moveTaskToProject(id, projectId);
        }
        if (status != null) {
          await repo.updateTaskStatus(id, status);
        }
      }
    }

    if (actions.isNotEmpty) {
      final batchAction = BatchUndoAction(
        actions: actions,
        batchDescription: 'Moved ${actions.length} tasks',
      );
      undoSvc.record(batchAction);
      showUndoSnackBar(batchAction.description, undoSvc);
    }
  }
}
