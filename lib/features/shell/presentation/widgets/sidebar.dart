import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/features/shell/presentation/widgets/sidebar_group.dart';
import 'package:task_gtd/features/shell/presentation/widgets/sidebar_item.dart';

/// Full GTD sidebar with grouped sections and collapse toggle.
///
/// Three groups per CONTEXT.md locked decision:
/// 1. Top group (no header): Inbox, Today, Upcoming, Anytime, Someday,
///    Waiting For, Logbook
/// 2. "Projects" group: placeholder empty section
/// 3. "Areas" group: placeholder empty section
///
/// Branch index mapping:
///   0: Inbox, 1: Today, 2: Upcoming, 3: Anytime,
///   4: Someday, 5: Waiting For, 6: Logbook,
///   7: Projects, 8: Areas
///
/// Collapses to an icon-only rail (~64px) and expands to ~260px
/// with smooth animation via [AnimatedContainer].
class Sidebar extends StatelessWidget {
  const Sidebar({
    required this.selectedIndex,
    required this.onItemSelected,
    required this.isCollapsed,
    required this.onToggleCollapse,
    this.inboxCount = 0,
    this.somedayCount = 0,
    this.waitingForCount = 0,
    super.key,
  });

  /// The currently selected branch index in the navigation shell.
  final int selectedIndex;

  /// Callback invoked when a sidebar item is selected.
  final ValueChanged<int> onItemSelected;

  /// Whether the sidebar is in collapsed (icon-only) mode.
  final bool isCollapsed;

  /// Callback to toggle the collapsed state.
  final VoidCallback onToggleCollapse;

  /// Task count for the Inbox badge.
  final int inboxCount;

  /// Task count for the Someday badge.
  final int somedayCount;

  /// Task count for the Waiting For badge.
  final int waitingForCount;

  /// Expanded sidebar width.
  static const double expandedWidth = 260;

  /// Collapsed sidebar width (icon-only rail).
  static const double collapsedWidth = 64;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      width: isCollapsed ? collapsedWidth : expandedWidth,
      color: AppColors.sidebarBackground,
      child: Column(
        children: [
          // ── Collapse Toggle ──────────────────────────────
          _CollapseToggle(
            isCollapsed: isCollapsed,
            onToggle: onToggleCollapse,
          ),

          // ── Navigation Items ─────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                // ── Top Group (no header) ──────────────────
                SidebarGroup(
                  showDivider: false,
                  isCollapsed: isCollapsed,
                  children: [
                    _buildItem(
                      index: 0,
                      icon: Icons.inbox_rounded,
                      label: 'Inbox',
                      count: inboxCount,
                    ),
                    _buildItem(
                      index: 1,
                      icon: Icons.star_rounded,
                      label: 'Today',
                    ),
                    _buildItem(
                      index: 2,
                      icon: Icons.calendar_month_rounded,
                      label: 'Upcoming',
                    ),
                    _buildItem(
                      index: 3,
                      icon: Icons.layers_rounded,
                      label: 'Anytime',
                    ),
                    _buildItem(
                      index: 4,
                      icon: Icons.lightbulb_outline_rounded,
                      label: 'Someday',
                      count: somedayCount,
                    ),
                    _buildItem(
                      index: 5,
                      icon: Icons.person_outline_rounded,
                      label: 'Waiting For',
                      count: waitingForCount,
                    ),
                    _buildItem(
                      index: 6,
                      icon: Icons.menu_book_rounded,
                      label: 'Logbook',
                    ),
                  ],
                ),

                // ── Projects Group ─────────────────────────
                SidebarGroup(
                  header: 'Projects',
                  isCollapsed: isCollapsed,
                  children: [
                    _buildItem(
                      index: 7,
                      icon: Icons.folder_rounded,
                      label: 'Projects',
                      isDisabled: true,
                    ),
                  ],
                ),

                // ── Areas Group ────────────────────────────
                SidebarGroup(
                  header: 'Areas',
                  isCollapsed: isCollapsed,
                  children: [
                    _buildItem(
                      index: 8,
                      icon: Icons.grid_view_rounded,
                      label: 'Areas',
                      isDisabled: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  SidebarItem _buildItem({
    required int index,
    required IconData icon,
    required String label,
    int count = 0,
    bool isDisabled = false,
  }) {
    return SidebarItem(
      icon: icon,
      label: label,
      isSelected: selectedIndex == index,
      isCollapsed: isCollapsed,
      isDisabled: isDisabled,
      count: count,
      onTap: () => onItemSelected(index),
    );
  }
}

/// Toggle button for collapsing/expanding the sidebar.
class _CollapseToggle extends StatelessWidget {
  const _CollapseToggle({
    required this.isCollapsed,
    required this.onToggle,
  });

  final bool isCollapsed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Align(
        alignment: isCollapsed ? Alignment.center : Alignment.centerRight,
        child: IconButton(
          icon: Icon(
            isCollapsed
                ? Icons.menu_rounded
                : Icons.menu_open_rounded,
            color: AppColors.textSecondary,
            size: 22,
          ),
          onPressed: onToggle,
          tooltip: isCollapsed ? 'Expand sidebar' : 'Collapse sidebar',
          splashRadius: 20,
        ),
      ),
    );
  }
}
