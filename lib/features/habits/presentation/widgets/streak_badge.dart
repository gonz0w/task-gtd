import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';

/// Displays a chain link icon with streak count text.
///
/// When streak is 0, shows "New start!" in muted color.
/// When streak is at risk (grace period), uses warm amber
/// to indicate the at-risk state.
class StreakBadge extends StatelessWidget {
  const StreakBadge({
    required this.streak,
    this.isAtRisk = false,
    super.key,
  });

  /// Current streak count.
  final int streak;

  /// Whether the streak is in grace period (at-risk of breaking).
  final bool isAtRisk;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    // Determine color based on state
    final Color color;
    if (streak == 0) {
      color = isDark ? AppColors.darkTextHint : AppColors.textHint;
    } else if (isAtRisk) {
      color = AppColors.warmAmber;
    } else {
      color = isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.link_rounded,
          size: 16,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          streak == 0 ? 'New start!' : '$streak',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: color,
                fontWeight: streak > 0 ? FontWeight.w600 : FontWeight.w400,
              ),
        ),
      ],
    );
  }
}
