import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';

/// Reusable empty state widget with a warm-colored icon, title, and subtitle.
///
/// Per CONTEXT.md: "Warm icon + text — a large warm-colored icon (40-60px) with
/// a short message below. Minimal, clean, consistent with the app's warm
/// aesthetic. No illustrations, emojis, or Lottie animations."
///
/// Layout: Center > Column(mainAxisSize: min) > warm Icon (48px) > title
/// (titleMedium) > subtitle (bodySmall). All colors are isDark-aware.
///
/// Usage:
/// ```dart
/// EmptyStateView(
///   icon: Icons.inbox_rounded,
///   title: 'All clear!',
///   subtitle: 'Your inbox is empty.',
/// )
/// ```
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    required this.icon,
    required this.title,
    required this.subtitle,
    super.key,
  });

  /// The icon to display at the top of the empty state.
  final IconData icon;

  /// The primary title text (e.g., "All clear!").
  final String title;

  /// The secondary subtitle text (e.g., "Your inbox is empty.").
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Warm-colored icon ──────────────────────────────
          Icon(
            icon,
            size: 48,
            color: AppColors.warmAmber.withValues(
              alpha: isDark ? 0.7 : 0.6,
            ),
          ),

          const SizedBox(height: Spacing.lg),

          // ── Title ─────────────────────────────────────────
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
          ),

          const SizedBox(height: Spacing.xs),

          // ── Subtitle ──────────────────────────────────────
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.darkTextHint
                      : AppColors.textHint,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
