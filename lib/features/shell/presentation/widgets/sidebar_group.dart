import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showDivider)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Divider(
              color: AppColors.divider.withValues(alpha: 0.6),
              height: 1,
            ),
          ),
        if (header != null && !isCollapsed)
          Padding(
            padding: const EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: 4,
            ),
            child: Text(
              header!.toUpperCase(),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
                color: AppColors.textHint,
              ),
            ),
          ),
        if (header != null && isCollapsed)
          const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(children: children),
        ),
      ],
    );
  }
}
