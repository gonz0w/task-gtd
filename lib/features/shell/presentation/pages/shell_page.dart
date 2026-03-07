import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/features/capture/presentation/widgets/floating_capture_window.dart';
import 'package:task_gtd/features/capture/presentation/widgets/quick_capture_dialog.dart';
import 'package:task_gtd/features/projects/presentation/providers/project_providers.dart';
import 'package:task_gtd/features/shell/presentation/widgets/sidebar.dart';
import 'package:task_gtd/features/tasks/presentation/providers/section_providers.dart';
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
///
/// Global hotkey (Ctrl+N) triggers quick capture from anywhere.
/// In-app shortcut (Ctrl+Shift+N) works as backup.
class ShellPage extends ConsumerStatefulWidget {
  const ShellPage({required this.navigationShell, super.key});

  /// The navigation shell from go_router's [StatefulShellRoute].
  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends ConsumerState<ShellPage> {
  bool _isCollapsed = false;
  bool _hotkeysRegistered = false;

  /// System-wide hotkey: Ctrl+N for quick capture.
  /// Linux requires keybinder-3.0 (apt-get install keybinder-3.0).
  final _systemHotKey = HotKey(
    key: PhysicalKeyboardKey.keyN,
    modifiers: [HotKeyModifier.control],
  );

  @override
  void initState() {
    super.initState();
    _registerHotkeys();
  }

  @override
  void dispose() {
    _unregisterHotkeys();
    super.dispose();
  }

  Future<void> _registerHotkeys() async {
    try {
      await hotKeyManager.register(
        _systemHotKey,
        keyDownHandler: (_) => _showQuickCaptureFromHotkey(),
      );
      _hotkeysRegistered = true;
    } on Exception catch (e) {
      // On Linux, system-wide hotkey requires keybinder-3.0.
      // Fall back to in-app only if registration fails.
      log(
        'Global hotkey registration failed (in-app shortcut still works): $e',
      );
    }
  }

  Future<void> _unregisterHotkeys() async {
    if (_hotkeysRegistered) {
      try {
        await hotKeyManager.unregisterAll();
      } on Exception catch (e) {
        log('Failed to unregister hotkeys: $e');
      }
    }
  }

  /// Called when the system-wide hotkey fires.
  ///
  /// Brings the app to front if minimized, shows capture dialog,
  /// then restores window state after capture.
  Future<void> _showQuickCaptureFromHotkey() async {
    await FloatingCaptureManager.bringToFront();
    if (mounted) {
      final captured = await showQuickCaptureDialog(context);
      if (captured != null) {
        await FloatingCaptureManager.restorePreviousState();
      }
    }
  }

  /// Shows the quick capture dialog (for in-app triggers).
  void _showQuickCapture() {
    showQuickCaptureDialog(context);
  }

  void _onToggleCollapse() {
    setState(() {
      _isCollapsed = !_isCollapsed;
    });
  }

  void _onItemSelected(int index) {
    // Clamp to valid branch count to prevent index out of range
    // for dynamic project items (index >= branch count).
    final branchCount = widget.navigationShell.route.branches.length;
    if (index < branchCount) {
      widget.navigationShell.goBranch(
        index,
        initialLocation: index == widget.navigationShell.currentIndex,
      );
    }
  }

  /// Shows a dialog to create a new project.
  void _showAddProjectDialog() {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('New Project'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Project name',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) {
              final name = value.trim();
              if (name.isNotEmpty) {
                ref
                    .read(projectMutationsProvider.notifier)
                    .addProject(name);
                Navigator.of(dialogContext).pop();
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  ref
                      .read(projectMutationsProvider.notifier)
                      .addProject(name);
                  Navigator.of(dialogContext).pop();
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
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

    // Watch section counts for sidebar badges
    final somedayCount = ref.watch(somedayCountProvider).when(
          data: (count) => count,
          loading: () => 0,
          error: (_, __) => 0,
        );

    final waitingForCount = ref.watch(waitingForCountProvider).when(
          data: (count) => count,
          loading: () => 0,
          error: (_, __) => 0,
        );

    // Watch selected task ID for detail panel
    final selectedTaskId = ref.watch(selectedTaskIdProvider);

    return CallbackShortcuts(
      // In-app shortcut: Ctrl+Shift+N as backup for quick capture.
      bindings: {
        const SingleActivator(
          LogicalKeyboardKey.keyN,
          control: true,
          shift: true,
        ): _showQuickCapture,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: Row(
            children: [
              // ── Sidebar ──────────────────────────────────────
              Sidebar(
                selectedIndex: widget.navigationShell.currentIndex,
                onItemSelected: _onItemSelected,
                isCollapsed: _isCollapsed,
                onToggleCollapse: _onToggleCollapse,
                inboxCount: inboxCount,
                somedayCount: somedayCount,
                waitingForCount: waitingForCount,
                onAddProject: _showAddProjectDialog,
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

          // ── FAB: visual affordance for capture ──────────────
          floatingActionButton: FloatingActionButton(
            onPressed: _showQuickCapture,
            tooltip: 'Quick capture (Ctrl+N)',
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.add_rounded, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
