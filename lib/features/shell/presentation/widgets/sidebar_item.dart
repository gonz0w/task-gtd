import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';

/// Individual navigation item in the GTD sidebar.
///
/// Shows icon + label when expanded, icon only when collapsed.
/// Displays a right-aligned subtle count badge when count > 0.
/// Uses warm gray text with the primary color for selected state.
class SidebarItem extends StatelessWidget {
  const SidebarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.count = 0,
    this.isCollapsed = false,
    this.isDisabled = false,
    super.key,
  });

  /// The icon displayed for this navigation item.
  final IconData icon;

  /// The text label shown when the sidebar is expanded.
  final String label;

  /// Whether this item is currently selected/active.
  final bool isSelected;

  /// Callback when the item is tapped.
  final VoidCallback onTap;

  /// The task count badge value. Hidden when 0.
  final int count;

  /// Whether the sidebar is in collapsed (icon-only) mode.
  final bool isCollapsed;

  /// Whether this item is disabled (e.g., Projects/Areas placeholders).
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    final opacity = isDisabled ? 0.4 : 1.0;

    return Opacity(
      opacity: opacity,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isDisabled ? null : onTap,
          borderRadius: BorderRadius.circular(8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // During the first layout frame on some window managers,
              // the sidebar may receive a tight constraint before the
              // window reaches its configured size. Fall back to icon-only
              // rendering when the available width is too small.
              final tooNarrow = constraints.maxWidth < 80;
              final showExpanded = !isCollapsed && !tooNarrow;

              final isDark = AppColors.isDark(context);

              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                padding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.sidebarSel(context)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      icon,
                      size: 20,
                      color: isSelected
                          ? AppColors.primary
                          : isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                    ),
                if (showExpanded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: isSelected
                            ? AppColors.primary
                            : isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (count > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 12,
                          color: (isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.textSecondary)
                              .withValues(alpha: 0.7),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          );
            },
          ),
        ),
      ),
    );
  }
}
