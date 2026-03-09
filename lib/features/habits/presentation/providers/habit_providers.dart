import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/providers/undo_providers.dart';
import 'package:task_gtd/features/habits/data/habit_repository.dart';
import 'package:task_gtd/features/habits/domain/habit_completion_model.dart';
import 'package:task_gtd/features/habits/domain/habit_model.dart';
import 'package:task_gtd/features/habits/domain/streak_engine.dart';
import 'package:task_gtd/features/tasks/data/task_repository.dart';

part 'habit_providers.g.dart';

/// Watches all non-archived habits.
@riverpod
Stream<List<HabitModel>> habitList(Ref ref) {
  final repo = ref.watch(habitRepositoryProvider);
  return repo.watchAllHabits();
}

/// Watches a single habit by ID.
@riverpod
Stream<HabitModel?> habitDetail(Ref ref, String habitId) {
  final repo = ref.watch(habitRepositoryProvider);
  return repo.watchHabitById(habitId);
}

/// Watches all completions for a specific habit.
@riverpod
Stream<List<HabitCompletionModel>> habitCompletions(
    Ref ref, String habitId) {
  final repo = ref.watch(habitRepositoryProvider);
  return repo.watchCompletionsForHabit(habitId);
}

/// Watches today's completions across all habits.
@riverpod
Stream<List<HabitCompletionModel>> todayHabitCompletions(Ref ref) {
  final repo = ref.watch(habitRepositoryProvider);
  return repo.watchTodayCompletions();
}

/// Computes current and best streak for a habit from its completions.
///
/// Watches the habit detail (for frequency/grace config) and completions
/// stream, recomputing on every change. Streaks are never stored.
@riverpod
Future<({int current, int best})> habitStreak(
    Ref ref, String habitId) async {
  final habit = await ref.watch(habitDetailProvider(habitId).future);
  final completions =
      await ref.watch(habitCompletionsProvider(habitId).future);

  if (habit == null) return (current: 0, best: 0);

  return StreakEngine.compute(
    completions: completions,
    frequency: habit.frequencyEnum,
    graceDays: habit.graceDays,
    weeklyTarget: habit.weeklyTarget,
  );
}

/// Notifier for habit mutation operations.
///
/// Each mutation calls the repository and lets stream providers auto-update.
/// Includes bidirectional task-habit completion bridge.
@riverpod
class HabitMutations extends _$HabitMutations {
  @override
  FutureOr<void> build() {
    // No state — mutations are fire-and-forget.
  }

  HabitRepository get _repo => ref.read(habitRepositoryProvider);

  /// Creates a new habit.
  Future<String> create({
    required String title,
    String emoji = '',
    String frequency = 'daily',
    int weeklyTarget = 1,
    int graceDays = 1,
    int maxSkipsPerWeek = 1,
    String timeOfDay = 'anytime',
    String? linkedTaskId,
  }) {
    return _repo.createHabit(
      title: title,
      emoji: emoji,
      frequency: frequency,
      weeklyTarget: weeklyTarget,
      graceDays: graceDays,
      maxSkipsPerWeek: maxSkipsPerWeek,
      timeOfDay: timeOfDay,
      linkedTaskId: linkedTaskId,
    );
  }

  /// Marks a habit as completed for today, with bidirectional task bridge.
  ///
  /// If the habit has a linkedTaskId:
  /// 1. Auto-completes the linked recurring task
  /// 2. Updates linkedTaskId to point to the new task instance
  /// 3. Shows cross-completion snackbar
  Future<void> completeForToday(String habitId, {String? note}) async {
    final habit = await ref.read(habitDetailProvider(habitId).future);
    if (habit == null) return;

    // 1. Insert completion record
    await _repo.completeForDate(
      habitId: habitId,
      date: DateTime.now(),
      note: note,
    );

    // 2. Bidirectional: habit → task completion
    if (habit.linkedTaskId != null) {
      await _crossCompleteLinkedTask(habitId, habit);
    }
  }

  /// Marks a habit as completed for a specific date (backfill).
  ///
  /// Validates date is within 3 days back per CONTEXT.md.
  /// Does NOT trigger bidirectional task completion for backfilled dates —
  /// only today triggers task sync.
  Future<void> completeForDate(String habitId, DateTime date,
      {String? note}) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final normalizedDate = DateTime(date.year, date.month, date.day);

    // Only allow up to 3 days back
    if (today.difference(normalizedDate).inDays > 3) return;

    await _repo.completeForDate(
      habitId: habitId,
      date: date,
      note: note,
    );
  }

  /// Marks a habit as completed for a given date.
  ///
  /// Legacy complete method — delegates to [completeForToday] for today,
  /// [completeForDate] for other dates.
  Future<void> complete(String habitId, DateTime date, {String? note}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final normalizedDate = DateTime(date.year, date.month, date.day);

    if (normalizedDate == today) {
      return completeForToday(habitId, note: note);
    }
    return completeForDate(habitId, date, note: note);
  }

  /// Cross-completes the linked task when a habit is completed.
  Future<void> _crossCompleteLinkedTask(
    String habitId,
    HabitModel habit,
  ) async {
    final taskRepo = ref.read(taskRepositoryProvider);
    try {
      final task =
          await taskRepo.watchTaskById(habit.linkedTaskId!).first;
      if (task == null || task.isCompleted) return;

      if (task.recurrenceRule != null && task.recurrenceRule!.isNotEmpty) {
        // Complete recurring task — returns new task ID for next occurrence
        final newTaskId = await taskRepo.completeRecurringTask(task.id);
        // Update habit's linkedTaskId to the new instance (Pitfall 3)
        if (newTaskId != null) {
          await _repo.updateHabit(habitId, linkedTaskId: newTaskId);
        }
      } else {
        await taskRepo.completeTask(task.id);
      }

      // Show info-only cross-completion toast
      _showCrossCompletionToast("Also marked '${task.title}' as done");
    } on Exception {
      // Task may have been deleted or unavailable — silently ignore
    }
  }

  /// Called when a recurring task is completed from the task list.
  ///
  /// Finds the linked habit and auto-marks it as done for today.
  /// Shows cross-completion snackbar.
  Future<void> checkAndCompleteLinkedHabit(String completedTaskId) async {
    final habit =
        await _repo.findHabitByLinkedTaskId(completedTaskId);
    if (habit == null) return;

    // Check if already completed today
    final todayCompletions =
        await ref.read(todayHabitCompletionsProvider.future);
    final alreadyDone =
        todayCompletions.any((c) => c.habitId == habit.id);
    if (alreadyDone) return;

    // Mark habit as done for today (no bidirectional — would cause loop)
    await _repo.completeForDate(
      habitId: habit.id,
      date: DateTime.now(),
    );

    _showCrossCompletionToast("Also marked habit '${habit.title}' as done");
  }

  /// Shows an info-only snackbar for cross-completion notifications.
  void _showCrossCompletionToast(String message) {
    final messenger = rootScaffoldMessengerKey.currentState;
    if (messenger == null) return;

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 2,
        margin:
            const EdgeInsets.symmetric(horizontal: 16).copyWith(bottom: 64),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        dismissDirection: DismissDirection.horizontal,
      ),
    );
  }

  /// Records a skip for a habit on a given date.
  Future<void> skip(String habitId, DateTime date) {
    return _repo.skipForDate(habitId: habitId, date: date);
  }

  /// Removes a completion (undo).
  ///
  /// Does NOT auto-undo the linked task side for recurring tasks
  /// (too complex — completeRecurringTask already created a new instance).
  Future<void> removeCompletion(String completionId) {
    return _repo.removeCompletion(completionId);
  }

  /// Archives a habit.
  Future<void> archive(String habitId) {
    return _repo.archiveHabit(habitId);
  }

  /// Deletes a habit (soft-delete via CRDT tombstone).
  Future<void> delete(String habitId) {
    return _repo.deleteHabit(habitId);
  }

  /// Updates one or more habit fields.
  Future<void> updateHabit(
    String habitId, {
    String? title,
    String? emoji,
    String? frequency,
    int? weeklyTarget,
    int? graceDays,
    int? maxSkipsPerWeek,
    String? timeOfDay,
    String? linkedTaskId,
    int? sortOrder,
  }) {
    return _repo.updateHabit(
      habitId,
      title: title,
      emoji: emoji,
      frequency: frequency,
      weeklyTarget: weeklyTarget,
      graceDays: graceDays,
      maxSkipsPerWeek: maxSkipsPerWeek,
      timeOfDay: timeOfDay,
      linkedTaskId: linkedTaskId,
      sortOrder: sortOrder,
    );
  }
}
