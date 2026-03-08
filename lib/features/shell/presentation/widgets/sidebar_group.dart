import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';

/// Header-grouped section in the GTD sidebar.
///
/// Displays a group header label (e.g., "Projects", "Areas") in
/// small uppercase styling. When the sidebar is collapsed, the
/// header is hidden and only the child items' icons are shown.
class SidebarGroup extends StatelessWidget {
  const SidebarGroup({
    required this.children,
    this.header,
    this.showDivider = true,
    this.isCollapsed = false,
    super.key,
  });

  /// Optional header text displayed above the group items.
  /// If null, no header is shown (used for the top group).
  final String? header;

  /// The sidebar items within this group.
  final List<Widget> children;

  /// Whether to show a divider above this group.
  final bool showDivider;

  /// Whether the sidebar is in collapsed (icon-only) mode.
  final bool isCollapsed;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showDivider)
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Spacing.md,
              vertical: Spacing.xs,
            ),
            child: Divider(
              color: (isDark ? AppColors.darkDivider : AppColors.divider)
                  .withValues(alpha: 0.6),
              height: 1,
            ),
          ),
        if (header != null && !isCollapsed)
          Padding(
            padding: EdgeInsets.only(
              left: Spacing.lg,
              right: Spacing.lg,
              top: Spacing.md,
              bottom: Spacing.xs,
            ),
            child: Text(
              header!.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
                color: isDark ? AppColors.darkTextHint : AppColors.textHint,
              ),
            ),
          ),
        if (header != null && isCollapsed)
          const SizedBox(height: Spacing.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
          child: Column(children: children),
        ),
      ],
    );
  }
}
