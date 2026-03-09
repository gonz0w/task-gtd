import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/habits/domain/habit_model.dart';
import 'package:task_gtd/features/habits/presentation/providers/habit_providers.dart';

/// Weekly review habit summary widget.
///
/// Two sections per CONTEXT.md:
/// 1. **This week's completion grid:** 7 columns (Mon–Sun) × N rows.
///    Each cell: filled circle (completed), empty circle (missed),
///    dimmed circle (skipped). Habit names as row labels.
/// 2. **Streak health summary:** Per-habit streak status with
///    growing/broken/at-risk indicators.
///
/// Overall completion rate for the week at the top.
/// Compact layout suitable for embedding in the review wizard.
class HabitReviewWidget extends ConsumerWidget {
  const HabitReviewWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final habitsAsync = ref.watch(habitListProvider);
    final habits = habitsAsync.asData?.value ?? [];

    if (habits.isEmpty) return const SizedBox.shrink();

    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
      title: Text(
        'Habit Streak Health',
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: textPrimary,
              fontWeight: FontWeight.w600,
            ),
      ),
      subtitle: Text(
        '${habits.length} habits tracked',
        style: TextStyle(fontSize: 12, color: textSecondary),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.lg,
            0,
            Spacing.lg,
            Spacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Section 1: Completion Grid ──────────────
              _WeekCompletionGrid(habits: habits, isDark: isDark),
              const SizedBox(height: Spacing.lg),

              // ── Section 2: Streak Health ───────────────
              _StreakHealthSummary(habits: habits, isDark: isDark),
            ],
          ),
        ),
      ],
    );
  }
}

/// 7-column completion grid: Mon–Sun × habits.
class _WeekCompletionGrid extends ConsumerWidget {
  const _WeekCompletionGrid({
    required this.habits,
    required this.isDark,
  });

  final List<HabitModel> habits;
  final bool isDark;

  /// Returns the Monday of the current ISO week.
  DateTime _weekStart() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // weekday: 1=Mon, 7=Sun
    return today.subtract(Duration(days: today.weekday - 1));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekStart = _weekStart();
    final dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final textHint = isDark ? AppColors.darkTextHint : AppColors.textHint;

    // Track overall stats
    var totalHabitDays = 0;
    var completedHabitDays = 0;

    // Build grid data per habit
    final gridRows = <_GridRow>[];
    for (final habit in habits) {
      final completionsAsync =
          ref.watch(habitCompletionsProvider(habit.id));
      final completions = completionsAsync.asData?.value ?? [];
      final completionDates = <DateTime, String>{};
      for (final c in completions) {
        completionDates[c.dateOnly] = c.type;
      }

      final cells = <_CellStatus>[];
      for (var i = 0; i < 7; i++) {
        final day = weekStart.add(Duration(days: i));
        final dayOnly = DateTime(day.year, day.month, day.day);
        final today = DateTime.now();
        final todayOnly =
            DateTime(today.year, today.month, today.day);

        if (dayOnly.isAfter(todayOnly)) {
          cells.add(_CellStatus.future);
        } else {
          final type = completionDates[dayOnly];
          if (type == 'completed') {
            cells.add(_CellStatus.completed);
            completedHabitDays++;
          } else if (type == 'skipped') {
            cells.add(_CellStatus.skipped);
            // Skipped days excluded from denominator
          } else {
            cells.add(_CellStatus.missed);
          }
          if (type != 'skipped') totalHabitDays++;
        }
      }

      gridRows.add(_GridRow(
        emoji: habit.emoji,
        title: habit.title,
        cells: cells,
      ));
    }

    final rate = totalHabitDays > 0
        ? (completedHabitDays / totalHabitDays * 100).round()
        : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Overall rate
        Text(
          'This week: $rate% ($completedHabitDays/$totalHabitDays habit-days)',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: Spacing.md),

        // Day labels header
        Row(
          children: [
            const SizedBox(width: 100), // Label column width
            ...dayLabels.map(
              (label) => Expanded(
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: textHint,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.xs),

        // Habit rows
        ...gridRows.map((row) => _GridRowWidget(
              row: row,
              isDark: isDark,
            )),
      ],
    );
  }
}

/// Status for a single cell in the completion grid.
enum _CellStatus { completed, skipped, missed, future }

/// Data for one row in the completion grid.
class _GridRow {
  const _GridRow({
    required this.emoji,
    required this.title,
    required this.cells,
  });

  final String emoji;
  final String title;
  final List<_CellStatus> cells;
}

/// Renders one habit row in the completion grid.
class _GridRowWidget extends StatelessWidget {
  const _GridRowWidget({
    required this.row,
    required this.isDark,
  });

  final _GridRow row;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          // Habit label
          SizedBox(
            width: 100,
            child: Row(
              children: [
                if (row.emoji.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Text(row.emoji, style: const TextStyle(fontSize: 12)),
                  ),
                Expanded(
                  child: Text(
                    row.title,
                    style: TextStyle(fontSize: 12, color: textSecondary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          // Day cells
          ...row.cells.map((cell) => Expanded(
                child: Center(child: _CellDot(status: cell, isDark: isDark)),
              )),
        ],
      ),
    );
  }
}

/// A single dot cell in the completion grid.
class _CellDot extends StatelessWidget {
  const _CellDot({
    required this.status,
    required this.isDark,
  });

  final _CellStatus status;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color color;
    final double opacity;

    switch (status) {
      case _CellStatus.completed:
        color = AppColors.success;
        opacity = 1.0;
      case _CellStatus.skipped:
        color = AppColors.warmAmber;
        opacity = 0.3;
      case _CellStatus.missed:
        color = isDark ? AppColors.darkTextHint : AppColors.textHint;
        opacity = 0.3;
      case _CellStatus.future:
        color = isDark ? AppColors.darkTextHint : AppColors.textHint;
        opacity = 0.1;
    }

    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: opacity),
      ),
    );
  }
}

/// Streak health summary listing per-habit streak status.
class _StreakHealthSummary extends ConsumerWidget {
  const _StreakHealthSummary({
    required this.habits,
    required this.isDark,
  });

  final List<HabitModel> habits;
  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Streak Health',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        ...habits.map(
          (habit) => _StreakHealthRow(habit: habit, isDark: isDark),
        ),
      ],
    );
  }
}

/// Single row showing a habit's streak health.
class _StreakHealthRow extends ConsumerWidget {
  const _StreakHealthRow({
    required this.habit,
    required this.isDark,
  });

  final HabitModel habit;
  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakAsync = ref.watch(habitStreakProvider(habit.id));
    final streak = streakAsync.asData?.value;

    if (streak == null) {
      return const SizedBox(height: 20);
    }

    final todayCompletionsAsync = ref.watch(todayHabitCompletionsProvider);
    final todayCompletions = todayCompletionsAsync.asData?.value ?? [];
    final isDoneToday = todayCompletions.any((c) => c.habitId == habit.id);

    // Determine streak status
    final _StreakStatus status;
    if (streak.current > 0 && !isDoneToday) {
      status = _StreakStatus.atRisk;
    } else if (streak.current > 0) {
      status = _StreakStatus.growing;
    } else if (streak.best > 0) {
      status = _StreakStatus.broken;
    } else {
      status = _StreakStatus.newHabit;
    }

    final String label;
    final Color color;
    final String icon;

    switch (status) {
      case _StreakStatus.growing:
        icon = '\u{1F4AA}'; // 💪
        label = '${habit.title} — ${streak.current} days';
        color = AppColors.success;
      case _StreakStatus.broken:
        icon = '\u{1F504}'; // 🔄
        label = '${habit.title} — New start (was ${streak.best} days)';
        color = isDark
            ? AppColors.darkTextSecondary
            : AppColors.textSecondary;
      case _StreakStatus.atRisk:
        icon = '\u{26A0}\u{FE0F}'; // ⚠️
        label = '${habit.title} — ${streak.current} days (at risk)';
        color = AppColors.warning;
      case _StreakStatus.newHabit:
        icon = '\u{2728}'; // ✨
        label = '${habit.title} — Just started';
        color = isDark
            ? AppColors.darkTextSecondary
            : AppColors.textSecondary;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: color),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Streak status categories for display.
enum _StreakStatus { growing, broken, atRisk, newHabit }
