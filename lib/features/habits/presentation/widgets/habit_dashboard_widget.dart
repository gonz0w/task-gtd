import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/theme/warmth_theme_extension.dart';
import 'package:task_gtd/features/habits/domain/habit_model.dart';
import 'package:task_gtd/features/habits/presentation/providers/habit_providers.dart';

/// Dashboard progress ring widget for habit overview.
///
/// Shows "X/Y done today" with a circular progress indicator and
/// an expandable section listing habits with today's status.
/// Tapping navigates to /habits. At-risk habits show a nudge line.
///
/// Compact design — fits in a dashboard card alongside existing
/// system health metrics on the review dashboard page.
class HabitDashboardWidget extends ConsumerStatefulWidget {
  const HabitDashboardWidget({super.key});

  @override
  ConsumerState<HabitDashboardWidget> createState() =>
      _HabitDashboardWidgetState();
}

class _HabitDashboardWidgetState extends ConsumerState<HabitDashboardWidget> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final warmth = Theme.of(context).extension<WarmthTheme>()!;
    final habitsAsync = ref.watch(habitListProvider);
    final todayCompletionsAsync = ref.watch(todayHabitCompletionsProvider);

    final habits = habitsAsync.asData?.value ?? [];
    final todayCompletions = todayCompletionsAsync.asData?.value ?? [];

    if (habits.isEmpty) return const SizedBox.shrink();

    final completedHabitIds =
        todayCompletions.map((c) => c.habitId).toSet();
    final doneCount =
        habits.where((h) => completedHabitIds.contains(h.id)).length;
    final totalCount = habits.length;
    final progress = totalCount > 0 ? doneCount / totalCount : 0.0;

    // Count at-risk habits (have active streak, not yet completed today)
    final atRiskCount = _countAtRisk(habits, completedHabitIds);

    final cardBg = isDark ? AppColors.darkSurface : AppColors.surface;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return GestureDetector(
      onTap: () => context.go('/habits'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Spacing.lg),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(warmth.cardRadius),
          boxShadow: warmth.cardShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Progress Ring + Count ──────────────────────
            Row(
              children: [
                // Progress ring
                SizedBox(
                  width: 56,
                  height: 56,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 56,
                        height: 56,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 5,
                          backgroundColor: isDark
                              ? AppColors.darkTextHint
                                  .withValues(alpha: 0.2)
                              : AppColors.textHint.withValues(alpha: 0.15),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            doneCount == totalCount
                                ? AppColors.success
                                : AppColors.warmAmber,
                          ),
                          strokeCap: StrokeCap.round,
                        ),
                      ),
                      Text(
                        '$doneCount/$totalCount',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Spacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Habits today',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(
                              color: textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      if (atRiskCount > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: Spacing.xs),
                          child: Text(
                            '$atRiskCount habit${atRiskCount > 1 ? 's' : ''} at risk of breaking streak',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.warning,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Expand/collapse toggle
                IconButton(
                  onPressed: () => setState(() => _expanded = !_expanded),
                  icon: Icon(
                    _expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: textSecondary,
                    size: 20,
                  ),
                  splashRadius: 18,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ],
            ),

            // ── Expandable habit list ─────────────────────
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: _HabitStatusList(
                habits: habits,
                completedHabitIds: completedHabitIds,
                isDark: isDark,
              ),
              crossFadeState: _expanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 200),
            ),
          ],
        ),
      ),
    );
  }

  /// Counts habits that have an active streak but are not completed today.
  ///
  /// A habit is "at risk" if created more than 1 day ago and not done today.
  /// This is a lightweight heuristic — full streak data requires async calls.
  int _countAtRisk(
    List<HabitModel> habits,
    Set<String> completedHabitIds,
  ) {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 1));

    return habits.where((h) {
      if (completedHabitIds.contains(h.id)) return false;
      // Habit exists for more than 1 day
      return h.createdAt.isBefore(yesterday);
    }).length;
  }
}

/// Expandable list showing each habit's completion status for today.
class _HabitStatusList extends StatelessWidget {
  const _HabitStatusList({
    required this.habits,
    required this.completedHabitIds,
    required this.isDark,
  });

  final List<HabitModel> habits;
  final Set<String> completedHabitIds;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.md),
      child: Column(
        children: habits.map((habit) {
          final isDone = completedHabitIds.contains(habit.id);
          final textColor = isDone
              ? (isDark ? AppColors.darkTextHint : AppColors.textHint)
              : (isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary);

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Icon(
                  isDone
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 16,
                  color: isDone ? AppColors.success : AppColors.textHint,
                ),
                const SizedBox(width: Spacing.sm),
                if (habit.emoji.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: Spacing.xs),
                    child: Text(
                      habit.emoji,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                Expanded(
                  child: Text(
                    habit.title,
                    style: TextStyle(
                      fontSize: 13,
                      color: textColor,
                      decoration:
                          isDone ? TextDecoration.lineThrough : null,
                      decorationColor: textColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
