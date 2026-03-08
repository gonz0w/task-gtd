import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/habits/data/habit_repository.dart';
import 'package:task_gtd/features/habits/domain/habit_completion_model.dart';
import 'package:task_gtd/features/habits/domain/habit_model.dart';
import 'package:task_gtd/features/habits/domain/streak_engine.dart';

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

  /// Marks a habit as completed for a given date.
  Future<void> complete(String habitId, DateTime date, {String? note}) {
    return _repo.completeForDate(
      habitId: habitId,
      date: date,
      note: note,
    );
  }

  /// Records a skip for a habit on a given date.
  Future<void> skip(String habitId, DateTime date) {
    return _repo.skipForDate(habitId: habitId, date: date);
  }

  /// Removes a completion (undo).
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
