import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';

/// A card-style row for a single setting.
///
/// Displays a label (and optional subtitle) on the left with a control
/// widget on the right. Uses subtle background fill, rounded corners,
/// and spacing — no divider lines between cards.
///
/// Per CONTEXT.md: "Card-style rows with subtle background and padding",
/// "Toggle controls on the right side of the row — row itself is not tappable".
class SettingCard extends StatelessWidget {
  const SettingCard({
    super.key,
    required this.label,
    this.subtitle,
    required this.control,
  });

  /// Primary label displayed in bodyMedium w500.
  final String label;

  /// Optional secondary description below the label.
  final String? subtitle;

  /// The control widget (Switch, SegmentedButton, Slider, etc.)
  /// displayed on the right side.
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.lg,
        vertical: Spacing.md,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: Spacing.xs),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color
                          ?.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: Spacing.md),
          control,
        ],
      ),
    );
  }
}
