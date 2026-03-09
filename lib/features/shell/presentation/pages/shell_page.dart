import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/providers/undo_providers.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/capture/presentation/widgets/floating_capture_window.dart';
import 'package:task_gtd/features/capture/presentation/widgets/quick_capture_dialog.dart';
import 'package:task_gtd/features/clarify/presentation/providers/clarify_providers.dart';
import 'package:task_gtd/features/contexts/domain/context_model.dart';
import 'package:task_gtd/features/contexts/presentation/providers/context_providers.dart';
import 'package:task_gtd/features/focus/presentation/providers/focus_session_providers.dart';
import 'package:task_gtd/features/projects/domain/project_model.dart';
import 'package:task_gtd/features/projects/presentation/providers/project_providers.dart';
import 'package:task_gtd/features/search/presentation/providers/search_providers.dart';
import 'package:task_gtd/features/search/presentation/widgets/search_bar_widget.dart';
import 'package:task_gtd/features/shell/presentation/widgets/keyboard_shortcuts_panel.dart';
import 'package:task_gtd/features/shell/presentation/widgets/sidebar.dart';
import 'package:task_gtd/features/tasks/presentation/providers/section_providers.dart';
import 'package:task_gtd/features/tasks/presentation/providers/selection_provider.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/batch_action_bar.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/task_detail_panel.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:window_manager/window_manager.dart';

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
///
/// Comprehensive keyboard shortcuts:
/// - Navigation: Ctrl+1-6 for view switching
/// - Actions: Ctrl+D (complete), Delete (delete), M (move), Escape (deselect)
/// - Global: Ctrl+K (search), Ctrl+Z (undo), Ctrl+/ (cheat sheet), Ctrl+, (settings)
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
  bool _showShortcutsPanel = false;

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
      // Navigation guard: if leaving focus mode during active session, confirm
      final isOnFocusBranch = widget.navigationShell.currentIndex == 16;
      final isSessionActive = ref.read(isSessionActiveProvider);
      if (isOnFocusBranch && isSessionActive && index != 16) {
        _showFocusNavigationGuard(index);
        return;
      }
      // Close shortcuts panel on navigation
      if (_showShortcutsPanel) {
        setState(() => _showShortcutsPanel = false);
      }
      // Clear multi-selection on navigation
      ref.read(selectedTaskIdsProvider.notifier).clear();
      widget.navigationShell.goBranch(
        index,
        initialLocation: index == widget.navigationShell.currentIndex,
      );
    }
  }

  /// Shows confirmation dialog when navigating away from an active focus session.
  ///
  /// Per CONTEXT.md: "If confirmed navigation away: session ends silently
  /// (no summary shown)."
  Future<void> _showFocusNavigationGuard(int targetIndex) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Active Focus Session'),
          content: const Text(
            'You have an active focus session. End it?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('End Session'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      // End session silently (discard return — no summary for nav-away)
      ref.read(focusSessionProvider.notifier).end();
      // Disable wakelock and restore window title
      await WakelockPlus.disable();
      await windowManager.setTitle('TaskGTD');
      // Proceed with navigation
      widget.navigationShell.goBranch(targetIndex);
    }
  }

  // ── Select all visible tasks ──────────────────────────────────

  /// Selects all visible tasks in the current view.
  ///
  /// Reads the current section from the navigation index and fetches
  /// the appropriate task list. Falls back to inbox if section unknown.
  void _selectAllVisibleTasks() {
    // Determine current section from navigation shell index
    final index = widget.navigationShell.currentIndex;
    final String section;
    switch (index) {
      case 0:
        section = 'inbox';
      case 2:
        section = 'today';
      case 3:
        section = 'upcoming';
      case 4:
        section = 'next_action';
      case 5:
        section = 'someday';
      case 6:
        section = 'waiting_for';
      case 7:
        section = 'logbook';
      default:
        section = 'inbox';
    }

    final tasks = ref.read(taskListProvider(section: section)).asData?.value;
    if (tasks != null && tasks.isNotEmpty) {
      final taskIds = tasks.map((t) => t.id).toList();
      ref.read(selectedTaskIdsProvider.notifier).selectAll(taskIds);
    }
  }

  // ── Undo shortcut ──────────────────────────────────────────────

  /// Undoes the last action from the shared undo stack.
  Future<void> _undoLastAction() async {
    final undoSvc = ref.read(undoServiceProvider);
    await undoSvc.undo();
  }

  // ── Text editing guard ──────────────────────────────────────────

  /// Returns true if primary focus is on an editable text field.
  ///
  /// Prevents destructive keyboard shortcuts (backspace, delete, 'm')
  /// from firing while the user is typing in a TextField.
  bool _isEditingText() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null) return false;
    // Check if the focus is on an EditableText (TextField internals)
    return focus.context?.widget is EditableText ||
        focus.context
                ?.findAncestorWidgetOfExactType<EditableText>() !=
            null;
  }

  // ── Task action shortcuts ──────────────────────────────────────

  /// Completes or uncompletes the currently selected task.
  Future<void> _toggleCompleteSelectedTask() async {
    final selectedId = ref.read(selectedTaskIdProvider);
    if (selectedId == null) return;

    final notifier = ref.read(taskMutationsProvider.notifier);
    await notifier.completeTask(selectedId);
  }

  /// Deletes the currently selected task.
  Future<void> _deleteSelectedTask() async {
    final selectedId = ref.read(selectedTaskIdProvider);
    if (selectedId == null) return;

    final notifier = ref.read(taskMutationsProvider.notifier);
    await notifier.deleteTask(selectedId);
    ref.read(selectedTaskIdProvider.notifier).deselect();
  }

  /// Deselects the currently selected task (closes the detail panel).
  void _deselectTask() {
    ref.read(selectedTaskIdProvider.notifier).deselect();
  }

  // ── Navigation shortcuts ────────────────────────────────────────

  /// Navigates to a specific branch index.
  void _navigateToBranch(int index) {
    final branchCount = widget.navigationShell.route.branches.length;
    if (index < branchCount) {
      widget.navigationShell.goBranch(index);
    }
  }

  // ── Settings shortcut ───────────────────────────────────────────

  /// Navigates to the Settings page (branch index 14).
  void _openSettings() {
    _navigateToBranch(14);
    // Branch index mapping:
    //   0: Inbox, 1: Review, 2: Today, 3: Upcoming, 4: Next Actions,
    //   5: Someday, 6: Waiting For, 7: Logbook,
    //   8: Contexts (hidden), 9: Tags (hidden),
    //   10: Clarify, 11: Dashboard, 12: Projects, 13: Areas,
    //   14: Settings, 15: Habits, 16: Focus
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

  /// Shows a destination picker dialog for the "m" keyboard shortcut.
  ///
  /// Per CONTEXT.md: "select item, press 'm', pick destination"
  void _showMoveDestinationPicker(String taskId) {
    final projects = ref.read(projectListProvider).asData?.value ?? <ProjectModel>[];

    showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text('Move to...'),
          children: [
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop('next_action'),
              child: const Row(
                children: [
                  Icon(Icons.bolt_rounded, size: 18, color: AppColors.textSecondary),
                  SizedBox(width: Spacing.sm),
                  Text('Next Action'),
                ],
              ),
            ),
            ...projects.map((ProjectModel project) => SimpleDialogOption(
                  onPressed: () =>
                      Navigator.of(dialogContext).pop('project:${project.id}'),
                  child: Row(
                    children: [
                      const Icon(Icons.folder_rounded, size: 18, color: AppColors.textSecondary),
                      const SizedBox(width: Spacing.sm),
                      Expanded(
                        child: Text(
                          project.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                )),
            const Divider(),
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop('someday'),
              child: const Row(
                children: [
                  Icon(Icons.lightbulb_outline_rounded, size: 18, color: AppColors.textSecondary),
                  SizedBox(width: Spacing.sm),
                  Text('Someday/Maybe'),
                ],
              ),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop('waiting_for'),
              child: const Row(
                children: [
                  Icon(Icons.hourglass_empty_rounded, size: 18, color: AppColors.textSecondary),
                  SizedBox(width: Spacing.sm),
                  Text('Waiting For'),
                ],
              ),
            ),
            const Divider(),
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop('trash'),
              child: const Row(
                children: [
                  Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.overdue),
                  SizedBox(width: Spacing.sm),
                  Text('Trash', style: TextStyle(color: AppColors.overdue)),
                ],
              ),
            ),
          ],
        );
      },
    ).then((value) async {
      if (!mounted || value == null) return;
      final notifier = ref.read(clarifyMutationsProvider.notifier);

      if (value == 'next_action') {
        _showContextPickerForMove(
          taskId,
          (contextId) => notifier.routeToNextAction(taskId, contextId),
        );
      } else if (value.startsWith('project:')) {
        final projectId = value.substring('project:'.length);
        _showContextPickerForMove(
          taskId,
          (contextId) => notifier.routeToProject(taskId, projectId, contextId),
        );
      } else if (value == 'someday') {
        await notifier.routeToSomeday(taskId);
      } else if (value == 'waiting_for') {
        _showWaitingForDialogForMove(taskId);
      } else if (value == 'trash') {
        await notifier.routeToTrash(taskId);
      }
    });
  }

  /// Shows a context picker dialog for move operations.
  void _showContextPickerForMove(
    String taskId,
    ValueChanged<String> onContextSelected,
  ) {
    final contexts = ref.read(contextListProvider).asData?.value ?? <ContextModel>[];

    if (contexts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No contexts available. Create one in Settings > Contexts.'),
        ),
      );
      return;
    }

    showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text('Select Context'),
          children: contexts.map((ContextModel ctx) {
            return SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(ctx.id),
              child: Row(
                children: [
                  const Icon(Icons.place_rounded, size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: Spacing.sm),
                  Text('@${ctx.name}'),
                ],
              ),
            );
          }).toList(),
        );
      },
    ).then((contextId) {
      if (contextId != null) {
        onContextSelected(contextId);
      }
    });
  }

  /// Shows a dialog to enter the "Waiting For" person name (for move shortcut).
  void _showWaitingForDialogForMove(String taskId) {
    final controller = TextEditingController();

    showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Waiting For'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Who are you waiting for?',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                Navigator.of(dialogContext).pop(value.trim());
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
                  Navigator.of(dialogContext).pop(name);
                }
              },
              child: const Text('Delegate'),
            ),
          ],
        );
      },
    ).then((person) {
      if (person != null && person.isNotEmpty) {
        ref
            .read(clarifyMutationsProvider.notifier)
            .routeToWaitingFor(taskId, person);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Watch inbox-only task count for sidebar Inbox badge
    final inboxCount = ref.watch(inboxCountProvider).when(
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

    // Watch multi-selection state for batch action bar
    final selectedIds = ref.watch(selectedTaskIdsProvider);
    final hasSelection = selectedIds.isNotEmpty;

    // Auto-collapse sidebar when focus session becomes active.
    // ref.listen fires the callback on state changes (not on build).
    ref.listen<bool>(isSessionActiveProvider, (previous, next) {
      if (next && !_isCollapsed) {
        setState(() => _isCollapsed = true);
      }
    });



    return CallbackShortcuts(
      bindings: {
        // ── Quick Capture (in-app backup) ──────────────────────
        const SingleActivator(
          LogicalKeyboardKey.keyN,
          control: true,
          shift: true,
        ): _showQuickCapture,

        // ── Search Focus ─────────────────────────────────────
        const SingleActivator(
          LogicalKeyboardKey.keyK,
          control: true,
        ): () {
          ref.read(searchFocusTriggerProvider.notifier).trigger();
        },
        const SingleActivator(
          LogicalKeyboardKey.keyF,
          control: true,
        ): () {
          ref.read(searchFocusTriggerProvider.notifier).trigger();
        },

        // ── Undo ─────────────────────────────────────────────
        const SingleActivator(
          LogicalKeyboardKey.keyZ,
          control: true,
        ): _undoLastAction,

        // ── Keyboard Shortcuts Panel Toggle ──────────────────
        const SingleActivator(
          LogicalKeyboardKey.slash,
          control: true,
        ): () => setState(() => _showShortcutsPanel = !_showShortcutsPanel),

        // ── Settings ─────────────────────────────────────────
        const SingleActivator(
          LogicalKeyboardKey.comma,
          control: true,
        ): _openSettings,

        // ── Navigation Shortcuts ─────────────────────────────
        const SingleActivator(
          LogicalKeyboardKey.digit1,
          control: true,
        ): () => _navigateToBranch(0), // Inbox
        const SingleActivator(
          LogicalKeyboardKey.digit2,
          control: true,
        ): () => _navigateToBranch(2), // Today
        const SingleActivator(
          LogicalKeyboardKey.digit3,
          control: true,
        ): () => _navigateToBranch(3), // Upcoming
        const SingleActivator(
          LogicalKeyboardKey.digit4,
          control: true,
        ): () => _navigateToBranch(4), // Next Actions
        const SingleActivator(
          LogicalKeyboardKey.digit5,
          control: true,
        ): () => _navigateToBranch(5), // Someday
        const SingleActivator(
          LogicalKeyboardKey.digit6,
          control: true,
        ): () => _navigateToBranch(7), // Logbook

        // ── Task Action Shortcuts ────────────────────────────
        const SingleActivator(
          LogicalKeyboardKey.keyD,
          control: true,
        ): _toggleCompleteSelectedTask,
        const SingleActivator(
          LogicalKeyboardKey.space,
          control: true,
        ): _toggleCompleteSelectedTask,
        const SingleActivator(LogicalKeyboardKey.escape): () {
          final hasSelection = ref.read(selectedTaskIdsProvider).isNotEmpty;
          if (hasSelection) {
            ref.read(selectedTaskIdsProvider.notifier).clear();
          } else if (_showShortcutsPanel) {
            setState(() => _showShortcutsPanel = false);
          } else {
            _deselectTask();
          }
        },

        // ── Select All ──────────────────────────────────────
        const SingleActivator(
          LogicalKeyboardKey.keyA,
          control: true,
        ): () {
          _selectAllVisibleTasks();
        },
      },
      // Bare keys (backspace, delete, m) are handled in Focus.onKeyEvent
      // so they don't get consumed when a TextField has focus.
      child: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          // Only handle KeyDown events (not KeyUp/KeyRepeat)
          if (event is! KeyDownEvent) return KeyEventResult.ignored;
          // Never intercept when editing text
          if (_isEditingText()) return KeyEventResult.ignored;

          final key = event.logicalKey;

          // ── '?' key toggles shortcuts panel ────────────────
          if (key == LogicalKeyboardKey.question ||
              (key == LogicalKeyboardKey.slash &&
                  HardwareKeyboard.instance.isShiftPressed)) {
            setState(() => _showShortcutsPanel = !_showShortcutsPanel);
            return KeyEventResult.handled;
          }

          if (key == LogicalKeyboardKey.backspace ||
              key == LogicalKeyboardKey.delete) {
            if (selectedTaskId != null) {
              _deleteSelectedTask();
              return KeyEventResult.handled;
            }
          }

          if (key == LogicalKeyboardKey.keyM) {
            if (selectedTaskId != null) {
              _showMoveDestinationPicker(selectedTaskId);
              return KeyEventResult.handled;
            }
          }

          return KeyEventResult.ignored;
        },
        child: Scaffold(
          body: Stack(
            children: [
              // ── Main layout ──────────────────────────────────
              Row(
                children: [
                  // ── Sidebar ──────────────────────────────────────
                  Sidebar(
                    selectedIndex: widget.navigationShell.currentIndex,
                    onItemSelected: _onItemSelected,
                    isCollapsed: _isCollapsed,
                    onToggleCollapse: _onToggleCollapse,
                    currentLocation: GoRouterState.of(context).uri.path,
                    inboxCount: inboxCount,
                    somedayCount: somedayCount,
                    waitingForCount: waitingForCount,
                    onAddProject: _showAddProjectDialog,
                  ),

                  // No explicit divider — sidebar background color
                  // creates the visual zone per CONTEXT.md

                  // ── Content Area (Search bar + toolbar + navigation shell) ──
                  Expanded(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Expanded(child: SearchBarWidget()),
                            // Focus mode toolbar button — visible on all pages
                            Padding(
                              padding: const EdgeInsets.only(right: Spacing.md),
                              child: IconButton(
                                icon: const Icon(Icons.center_focus_strong, size: 20),
                                tooltip: 'Start Focus Session',
                                onPressed: () {
                                  widget.navigationShell.goBranch(16);
                                },
                              ),
                            ),
                          ],
                        ),
                        Expanded(child: widget.navigationShell),
                      ],
                    ),
                  ),

                  // ── Detail Panel / Shortcuts Panel ─────────────────
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    alignment: Alignment.centerLeft,
                    child: _showShortcutsPanel
                        ? KeyboardShortcutsPanel(
                            onClose: () =>
                                setState(() => _showShortcutsPanel = false),
                          )
                        : selectedTaskId != null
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

              // ── Batch Action Bar ─────────────────────────────
              Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Center(
                  child: AnimatedSlide(
                    offset: Offset(0, hasSelection ? 0 : 1.5),
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    child: hasSelection
                        ? BatchActionBar(
                            selectedIds: selectedIds,
                            onClearSelection: () =>
                                ref.read(selectedTaskIdsProvider.notifier).clear(),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
            ],
          ),

          // Quick capture: keyboard-only (Ctrl+N system / Ctrl+Shift+N in-app)
          // FAB removed — keyboard shortcut is the primary affordance.
        ),
      ),
    );
  }
}
