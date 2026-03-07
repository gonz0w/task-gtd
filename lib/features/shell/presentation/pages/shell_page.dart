import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/features/shell/presentation/widgets/sidebar.dart';

/// Main shell layout with sidebar and content area.
///
/// Provides the app's primary navigation structure:
/// [Sidebar] | [VerticalDivider] | [Content Area]
///
/// The sidebar collapse state is managed here and passed down.
/// Navigation is handled via [StatefulNavigationShell.goBranch].
class ShellPage extends StatefulWidget {
  const ShellPage({required this.navigationShell, super.key});

  /// The navigation shell from go_router's [StatefulShellRoute].
  final StatefulNavigationShell navigationShell;

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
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
    return Scaffold(
      body: Row(
        children: [
          // ── Sidebar ──────────────────────────────────────
          Sidebar(
            selectedIndex: widget.navigationShell.currentIndex,
            onItemSelected: _onItemSelected,
            isCollapsed: _isCollapsed,
            onToggleCollapse: _onToggleCollapse,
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
