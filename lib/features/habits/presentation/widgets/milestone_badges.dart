import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/habits/domain/streak_engine.dart';

/// Displays earned and locked milestone badges for streak achievements.
///
/// Milestones are defined in [StreakEngine.milestoneThresholds]:
/// 7, 30, 60, 100, 365 days.
class MilestoneBadges extends StatelessWidget {
  const MilestoneBadges({
    required this.currentStreak,
    required this.bestStreak,
    super.key,
  });

  /// Current active streak count.
  final int currentStreak;

  /// Best-ever streak count (used to determine earned badges).
  final int bestStreak;

  /// Human-readable label for each milestone threshold.
  static const Map<int, String> _milestoneLabels = {
    7: '1 Week',
    30: '1 Month',
    60: '2 Months',
    100: '100 Days',
    365: '1 Year',
  };

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Milestones',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        Wrap(
          spacing: Spacing.md,
          runSpacing: Spacing.sm,
          children: StreakEngine.milestoneThresholds
              .map((threshold) => _MilestoneBadge(
                    threshold: threshold,
                    label: _milestoneLabels[threshold] ?? '$threshold Days',
                    earned: threshold <= bestStreak,
                    isDark: isDark,
                  ))
              .toList(),
        ),
      ],
    );
  }
}

class _MilestoneBadge extends StatelessWidget {
  const _MilestoneBadge({
    required this.threshold,
    required this.label,
    required this.earned,
    required this.isDark,
  });

  final int threshold;
  final String label;
  final bool earned;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    const earnedGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.warmAmber, AppColors.warmCoral],
    );

    final lockedColor = isDark
        ? AppColors.darkBorder
        : AppColors.border;

    final lockedTextColor = isDark
        ? AppColors.darkTextHint
        : AppColors.textHint;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: earned ? earnedGradient : null,
            color: earned ? null : lockedColor,
            border: earned
                ? null
                : Border.all(
                    color: lockedColor,
                    width: 1.5,
                  ),
          ),
          child: Center(
            child: Text(
              '$threshold',
              style: TextStyle(
                fontSize: threshold >= 100 ? 10 : 12,
                fontWeight: FontWeight.w700,
                color: earned
                    ? Colors.white
                    : lockedTextColor,
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: earned
                ? (isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary)
                : lockedTextColor,
          ),
        ),
      ],
    );
  }
}
