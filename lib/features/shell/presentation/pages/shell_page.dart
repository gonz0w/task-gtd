import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/features/shell/presentation/widgets/sidebar.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/task_detail_panel.dart';

part 'shell_page.g.dart';

/// Provider for the currently selected task ID.
///
/// When non-null, the detail panel is shown on the right side.
/// When null, only the task list is shown (2-column layout).
@riverpod
class SelectedTaskId extends _$SelectedTaskId {
  @override
  String? build() => null;

  /// Selects a task to show in the detail panel.
  void select(String taskId) {
    state = taskId;
  }

  /// Deselects the current task (closes the detail panel).
  void deselect() {
    state = null;
  }
}

/// Main shell layout with sidebar, content area, and optional detail panel.
///
/// Provides the app's primary navigation structure:
/// [Sidebar] | [Divider] | [Content Area] | [TaskDetailPanel (optional)]
///
/// The sidebar collapse state is managed here and passed down.
/// Navigation is handled via [StatefulNavigationShell.goBranch].
/// Task counts are watched via Riverpod for sidebar badges.
///
/// When a task is selected:
///   Sidebar | Divider | TaskList | TaskDetailPanel (3-column)
/// When no task selected:
///   Sidebar | Divider | TaskList (2-column)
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

    // Watch selected task ID for detail panel
    final selectedTaskId = ref.watch(selectedTaskIdProvider);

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

          // ── Detail Panel (slides in from right) ──────────
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: Alignment.centerLeft,
            child: selectedTaskId != null
                ? TaskDetailPanel(
                    key: ValueKey(selectedTaskId),
                    taskId: selectedTaskId,
                    onClose: () {
                      ref
                          .read(selectedTaskIdProvider.notifier)
                          .deselect();
                    },
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
