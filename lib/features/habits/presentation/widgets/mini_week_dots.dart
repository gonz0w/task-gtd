import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/features/habits/domain/habit_completion_model.dart';

/// Row of 7 small dots showing habit completion for the last 7 days.
///
/// Each dot is an 8×8 circle with three visual states:
/// - Filled: completed (warm primary color)
/// - Dimmed: skipped (primary at 30% opacity)
/// - Empty: missed (outlined border only)
///
/// Today's dot has a subtle ring/border highlight.
/// Dots are ordered left-to-right: 6 days ago → today.
class MiniWeekDots extends StatelessWidget {
  const MiniWeekDots({
    required this.completions,
    super.key,
  });

  /// Completions for the last 7 days.
  final List<HabitCompletionModel> completions;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Build a map of date → completion for quick lookup
    final completionMap = <DateTime, HabitCompletionModel>{};
    for (final c in completions) {
      completionMap[c.dateOnly] = c;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(7, (index) {
        // index 0 = 6 days ago, index 6 = today
        final date = today.subtract(Duration(days: 6 - index));
        final completion = completionMap[date];
        final isToday = date == today;

        return Padding(
          padding: EdgeInsets.only(left: index > 0 ? 3 : 0),
          child: _Dot(
            completion: completion,
            isToday: isToday,
            isDark: isDark,
          ),
        );
      }),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({
    required this.completion,
    required this.isToday,
    required this.isDark,
  });

  final HabitCompletionModel? completion;
  final bool isToday;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final isCompleted =
        completion != null && completion!.type == 'completed';
    final isSkipped = completion != null && completion!.isSkip;

    final Color fillColor;
    final Color borderColor;

    if (isCompleted) {
      // Filled dot — warm amber
      fillColor = AppColors.warmAmber;
      borderColor = AppColors.warmAmber;
    } else if (isSkipped) {
      // Dimmed dot — warm amber at 30% opacity
      fillColor = AppColors.warmAmber.withValues(alpha: 0.3);
      borderColor = AppColors.warmAmber.withValues(alpha: 0.3);
    } else {
      // Empty dot — border only
      fillColor = Colors.transparent;
      borderColor = isDark
          ? AppColors.darkTextHint.withValues(alpha: 0.4)
          : AppColors.textHint.withValues(alpha: 0.4);
    }

    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fillColor,
        border: Border.all(
          color: isToday
              ? AppColors.warmAmber
              : borderColor,
          width: isToday ? 1.5 : 1,
        ),
      ),
    );
  }
}
