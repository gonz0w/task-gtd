import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/theme/warmth_theme_extension.dart';

/// Horizontal scrollable row of stat cards for a habit's detail page.
///
/// Displays current streak, best streak, completion rate, total
/// completions, and skip days used in warm-styled cards.
class HabitStatsCards extends StatelessWidget {
  const HabitStatsCards({
    required this.currentStreak,
    required this.bestStreak,
    required this.completionRate,
    required this.totalCompletions,
    required this.totalSkips,
    super.key,
    this.isAtRisk = false,
  });

  /// Active streak count (days or weeks).
  final int currentStreak;

  /// Best-ever streak count.
  final int bestStreak;

  /// Completion rate as a fraction 0.0–1.0.
  final double completionRate;

  /// Total number of completed entries.
  final int totalCompletions;

  /// Total number of intentional skip days used.
  final int totalSkips;

  /// Whether the current streak is at risk (today not yet completed).
  final bool isAtRisk;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final warmth = Theme.of(context).extension<WarmthTheme>()!;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
      child: Row(
        children: [
          _StatCard(
            icon: Icons.link,
            value: '$currentStreak',
            label: 'Current streak',
            valueColor: isAtRisk ? AppColors.warning : null,
            isDark: isDark,
            warmth: warmth,
          ),
          const SizedBox(width: Spacing.sm),
          _StatCard(
            icon: Icons.emoji_events_outlined,
            value: '$bestStreak',
            label: 'Best streak',
            isDark: isDark,
            warmth: warmth,
          ),
          const SizedBox(width: Spacing.sm),
          _StatCard(
            icon: Icons.pie_chart_outline,
            value: '${(completionRate * 100).round()}%',
            label: 'Completion rate',
            isDark: isDark,
            warmth: warmth,
          ),
          const SizedBox(width: Spacing.sm),
          _StatCard(
            icon: Icons.check_circle_outline,
            value: '$totalCompletions',
            label: 'Total completions',
            isDark: isDark,
            warmth: warmth,
          ),
          const SizedBox(width: Spacing.sm),
          _StatCard(
            icon: Icons.pause_circle_outline,
            value: '$totalSkips',
            label: 'Skip days used',
            isDark: isDark,
            warmth: warmth,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.isDark,
    required this.warmth,
    this.valueColor,
  });

  final IconData icon;
  final String value;
  final String label;
  final bool isDark;
  final WarmthTheme warmth;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final subtitleColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.sm,
        vertical: Spacing.md,
      ),
      decoration: BoxDecoration(
        color: warmth.cardSurface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: warmth.cardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: AppColors.warmAmber),
          const SizedBox(height: Spacing.xs),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: valueColor ?? textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: subtitleColor,
            ),
          ),
        ],
      ),
    );
  }
}
