import 'package:task_gtd/features/habits/domain/habit_completion_model.dart';
import 'package:task_gtd/features/habits/domain/habit_frequency.dart';

/// Pure Dart engine for computing habit streaks from completion history.
///
/// Streaks are always computed (never stored) to avoid CRDT sync drift.
/// Supports grace periods, intentional skip days, and multiple frequencies.
abstract final class StreakEngine {
  /// Milestone streak thresholds for badge awards.
  static const List<int> milestoneThresholds = [7, 30, 60, 100, 365];

  /// Computes current and best streaks from completion history.
  ///
  /// - [completions]: all completions for this habit (any order)
  /// - [frequency]: the habit's frequency setting
  /// - [graceDays]: number of allowed grace days (0, 1, or 2)
  /// - [weeklyTarget]: target completions per week (for weekly frequency)
  ///
  /// Returns a record with `current` (active streak from today backwards)
  /// and `best` (highest streak ever achieved).
  static ({int current, int best}) compute({
    required List<HabitCompletionModel> completions,
    required HabitFrequency frequency,
    required int graceDays,
    int weeklyTarget = 1,
  }) {
    if (completions.isEmpty) return (current: 0, best: 0);

    return switch (frequency) {
      HabitFrequency.daily => _computeDaily(completions, graceDays),
      HabitFrequency.weekdays => _computeWeekdays(completions, graceDays),
      HabitFrequency.weekly =>
        _computeWeekly(completions, graceDays, weeklyTarget),
    };
  }

  /// Computes completion rate as a fraction.
  ///
  /// Skip days are excluded from the denominator:
  /// rate = completed / (totalDays - skipCount)
  static double completionRate({
    required List<HabitCompletionModel> completions,
    required int totalDays,
  }) {
    if (totalDays <= 0) return 0;

    final skipCount = completions.where((c) => c.isSkip).length;
    final completedCount = completions.where((c) => !c.isSkip).length;
    final effectiveDays = totalDays - skipCount;

    if (effectiveDays <= 0) return 0;
    return (completedCount / effectiveDays).clamp(0, 1);
  }

  /// Returns milestone thresholds that have been earned.
  static List<int> earnedMilestones(int currentStreak) {
    return milestoneThresholds.where((t) => t <= currentStreak).toList();
  }

  // ─── Private: Daily frequency ───

  static ({int current, int best}) _computeDaily(
    List<HabitCompletionModel> completions,
    int graceDays,
  ) {
    final completedDates = <DateTime>{};
    final skipDates = <DateTime>{};

    for (final c in completions) {
      final d = c.dateOnly;
      if (c.isSkip) {
        skipDates.add(d);
      } else {
        completedDates.add(d);
      }
    }

    return _walkDays(
      completedDates: completedDates,
      skipDates: skipDates,
      graceDays: graceDays,
      skipWeekends: false,
    );
  }

  // ─── Private: Weekdays frequency ───

  static ({int current, int best}) _computeWeekdays(
    List<HabitCompletionModel> completions,
    int graceDays,
  ) {
    final completedDates = <DateTime>{};
    final skipDates = <DateTime>{};

    for (final c in completions) {
      final d = c.dateOnly;
      if (c.isSkip) {
        skipDates.add(d);
      } else {
        completedDates.add(d);
      }
    }

    return _walkDays(
      completedDates: completedDates,
      skipDates: skipDates,
      graceDays: graceDays,
      skipWeekends: true,
    );
  }

  /// Walks backwards day-by-day from today computing streak runs.
  static ({int current, int best}) _walkDays({
    required Set<DateTime> completedDates,
    required Set<DateTime> skipDates,
    required int graceDays,
    required bool skipWeekends,
  }) {
    final today = _today();
    var currentRun = 0;
    var bestRun = 0;
    var graceUsed = 0;
    var isFirstRun = true;

    // Walk backwards from today up to a reasonable limit
    var date = today;
    const limit = 400; // ~13 months
    for (var i = 0; i < limit; i++) {
      // Skip weekends for weekday-only frequency
      if (skipWeekends && _isWeekend(date)) {
        date = date.subtract(const Duration(days: 1));
        continue;
      }

      if (completedDates.contains(date)) {
        currentRun++;
        graceUsed = 0; // Reset grace counter on completion
      } else if (skipDates.contains(date)) {
        currentRun++; // Skip days don't break the streak
      } else {
        // Missed day
        graceUsed++;
        if (graceUsed > graceDays) {
          // Streak broken
          bestRun = currentRun > bestRun ? currentRun : bestRun;
          if (isFirstRun) {
            isFirstRun = false;
          }
          currentRun = 0;
          graceUsed = 0;
        }
      }

      date = date.subtract(const Duration(days: 1));
    }

    bestRun = currentRun > bestRun ? currentRun : bestRun;

    // The "current" streak is only the first run (from today backwards).
    // If the first run was broken, walk from today again to find just
    // the current active streak.
    final current = _currentStreakFromToday(
      completedDates: completedDates,
      skipDates: skipDates,
      graceDays: graceDays,
      skipWeekends: skipWeekends,
    );

    return (current: current, best: bestRun);
  }

  /// Computes just the current active streak from today backwards.
  static int _currentStreakFromToday({
    required Set<DateTime> completedDates,
    required Set<DateTime> skipDates,
    required int graceDays,
    required bool skipWeekends,
  }) {
    final today = _today();
    var streak = 0;
    var graceUsed = 0;

    var date = today;
    const limit = 400;
    for (var i = 0; i < limit; i++) {
      if (skipWeekends && _isWeekend(date)) {
        date = date.subtract(const Duration(days: 1));
        continue;
      }

      if (completedDates.contains(date)) {
        streak++;
        graceUsed = 0;
      } else if (skipDates.contains(date)) {
        streak++;
      } else {
        graceUsed++;
        if (graceUsed > graceDays) {
          break;
        }
      }

      date = date.subtract(const Duration(days: 1));
    }

    return streak;
  }

  // ─── Private: Weekly frequency ───

  static ({int current, int best}) _computeWeekly(
    List<HabitCompletionModel> completions,
    int graceDays,
    int weeklyTarget,
  ) {
    if (completions.isEmpty) return (current: 0, best: 0);

    // Group completions by ISO week
    final weekMap = <String, int>{};
    final skipWeekMap = <String, int>{};

    for (final c in completions) {
      final key = _isoWeekKey(c.dateOnly);
      if (c.isSkip) {
        skipWeekMap[key] = (skipWeekMap[key] ?? 0) + 1;
      } else {
        weekMap[key] = (weekMap[key] ?? 0) + 1;
      }
    }

    // Walk backwards week by week from the current week
    final today = _today();
    var currentStreak = 0;
    var bestStreak = 0;
    var graceUsed = 0;
    var isFirstRun = true;

    var weekStart = _startOfIsoWeek(today);
    const limit = 60; // ~14 months of weeks
    for (var i = 0; i < limit; i++) {
      final key = _isoWeekKey(weekStart);
      final count = weekMap[key] ?? 0;

      if (count >= weeklyTarget) {
        currentStreak++;
        graceUsed = 0;
      } else {
        // Week didn't meet target — check grace
        graceUsed++;
        if (graceUsed > graceDays) {
          bestStreak = currentStreak > bestStreak ? currentStreak : bestStreak;
          if (isFirstRun) {
            isFirstRun = false;
          }
          currentStreak = 0;
          graceUsed = 0;
        }
      }

      weekStart = weekStart.subtract(const Duration(days: 7));
    }

    bestStreak = currentStreak > bestStreak ? currentStreak : bestStreak;

    // Compute current streak (just from this week backwards until break)
    final current = _currentWeeklyStreak(
      weekMap: weekMap,
      weeklyTarget: weeklyTarget,
      graceDays: graceDays,
      today: today,
    );

    return (current: current, best: bestStreak);
  }

  /// Computes current weekly streak from this week backwards.
  static int _currentWeeklyStreak({
    required Map<String, int> weekMap,
    required int weeklyTarget,
    required int graceDays,
    required DateTime today,
  }) {
    var streak = 0;
    var graceUsed = 0;
    var weekStart = _startOfIsoWeek(today);

    for (var i = 0; i < 60; i++) {
      final key = _isoWeekKey(weekStart);
      final count = weekMap[key] ?? 0;

      if (count >= weeklyTarget) {
        streak++;
        graceUsed = 0;
      } else {
        graceUsed++;
        if (graceUsed > graceDays) {
          break;
        }
      }

      weekStart = weekStart.subtract(const Duration(days: 7));
    }

    return streak;
  }

  // ─── Helpers ───

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static bool _isWeekend(DateTime date) {
    return date.weekday == DateTime.saturday ||
        date.weekday == DateTime.sunday;
  }

  /// Returns ISO week key as 'yyyy-Www' for grouping.
  static String _isoWeekKey(DateTime date) {
    final monday = _startOfIsoWeek(date);
    final weekNumber = _isoWeekNumber(monday);
    return '${monday.year}-W${weekNumber.toString().padLeft(2, '0')}';
  }

  /// Returns the Monday of the ISO week containing [date].
  static DateTime _startOfIsoWeek(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    // Monday = 1, so subtract (weekday - 1) days
    return d.subtract(Duration(days: d.weekday - 1));
  }

  /// Computes ISO 8601 week number for a date.
  static int _isoWeekNumber(DateTime date) {
    // Jan 4 is always in week 1
    final jan4 = DateTime(date.year, 1, 4);
    final jan4Monday = jan4.subtract(Duration(days: jan4.weekday - 1));
    final diff = date.difference(jan4Monday).inDays;
    return (diff / 7).floor() + 1;
  }
}
