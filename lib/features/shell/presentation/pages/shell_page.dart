import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/features/shell/presentation/widgets/sidebar.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';

/// Main shell layout with sidebar and content area.
///
/// Provides the app's primary navigation structure:
/// [Sidebar] | [VerticalDivider] | [Content Area]
///
/// The sidebar collapse state is managed here and passed down.
/// Navigation is handled via [StatefulNavigationShell.goBranch].
/// Task counts are watched via Riverpod for sidebar badges.
class ShellPage extends ConsumerStatefulWidget {
  const ShellPage({required this.navigationShell, super.key});

  /// The navigation shell from go_router's [StatefulShellRoute].
  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends ConsumerState<ShellPage> {
  bool _isCollapsed = false;

  void _onToggleCollapse() {
    setState(() {
      _isCollapsed = !_isCollapsed;
    });
  }

  void _onItemSelected(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Watch task count for sidebar Inbox badge
    final inboxCount = ref.watch(taskCountProvider).when(
          data: (count) => count,
          loading: () => 0,
          error: (_, __) => 0,
        );

    return Scaffold(
      body: Row(
        children: [
          // ── Sidebar ──────────────────────────────────────
          Sidebar(
            selectedIndex: widget.navigationShell.currentIndex,
            onItemSelected: _onItemSelected,
            isCollapsed: _isCollapsed,
            onToggleCollapse: _onToggleCollapse,
            inboxCount: inboxCount,
          ),

          // ── Divider ──────────────────────────────────────
          Container(
            width: 1,
            color: AppColors.divider,
          ),

          // ── Content Area ─────────────────────────────────
          Expanded(
            child: widget.navigationShell,
          ),
        ],
      ),
    );
  }
}
