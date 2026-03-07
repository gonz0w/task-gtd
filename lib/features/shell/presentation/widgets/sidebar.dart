import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/features/areas/domain/area_model.dart';
import 'package:task_gtd/features/areas/presentation/providers/area_providers.dart';
import 'package:task_gtd/features/clarify/presentation/providers/clarify_providers.dart';
import 'package:task_gtd/features/contexts/domain/context_model.dart';
import 'package:task_gtd/features/contexts/presentation/providers/context_providers.dart';
import 'package:task_gtd/features/engage/presentation/providers/engage_providers.dart';
import 'package:task_gtd/features/projects/domain/project_model.dart';
import 'package:task_gtd/features/projects/presentation/providers/project_providers.dart';
import 'package:task_gtd/features/shell/presentation/widgets/sidebar_group.dart';
import 'package:task_gtd/features/shell/presentation/widgets/sidebar_item.dart';
import 'package:task_gtd/features/shell/presentation/widgets/sync_status_indicator.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';

/// Full GTD sidebar with grouped sections and collapse toggle.
///
/// Three groups per CONTEXT.md locked decision:
/// 1. Top group (no header): Inbox, Today, Upcoming, Next Actions, Someday,
///    Waiting For, Logbook, Contexts, Tags, Clarify
/// 2. "Projects" group: dynamic project list from database
/// 3. "Areas" group: collapsible area groups with their projects
///
/// Branch index mapping:
///   0: Inbox, 1: Today, 2: Upcoming, 3: Next Actions,
///   4: Someday, 5: WaitingFor, 6: Logbook, 7: Contexts, 8: Tags,
///   9: Clarify, 10+: dynamic projects (unassigned first, then area-grouped)
///
/// Supports drag-and-drop: tasks can be dragged from the list to
/// sidebar project items (moves task to that project) or to
/// Someday/Waiting For items (changes task status).
///
/// Collapses to an icon-only rail (~64px) and expands to ~260px
/// with smooth animation via [AnimatedContainer].
class Sidebar extends ConsumerWidget {
  const Sidebar({
    required this.selectedIndex,
    required this.onItemSelected,
    required this.isCollapsed,
    required this.onToggleCollapse,
    this.currentLocation = '',
    this.inboxCount = 0,
    this.somedayCount = 0,
    this.waitingForCount = 0,
    this.onAddProject,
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

  /// The current router location path (e.g., '/contexts/abc123').
  /// Used to highlight context sub-items in the sidebar.
  final String currentLocation;

  /// Task count for the Inbox badge.
  final int inboxCount;

  /// Task count for the Someday badge.
  final int somedayCount;

  /// Task count for the Waiting For badge.
  final int waitingForCount;

  /// Callback to add a new project (triggered by "+" button in Projects header).
  final VoidCallback? onAddProject;

  /// Expanded sidebar width.
  static const double expandedWidth = 260;

  /// Collapsed sidebar width (icon-only rail).
  static const double collapsedWidth = 64;

  /// Top group static item count (Inbox through Clarify).
  /// Inbox=0, Today=1, Upcoming=2, NextActions=3, Someday=4,
  /// WaitingFor=5, Logbook=6, Contexts=7, Tags=8, Clarify=9
  static const int _topGroupCount = 10;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch projects and areas for dynamic sidebar
    final projectsAsync = ref.watch(projectListProvider);
    final areasAsync = ref.watch(areaListProvider);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      width: isCollapsed ? collapsedWidth : expandedWidth,
      color: AppColors.sidebarBg(context),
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
                      icon: Icons.playlist_play_rounded,
                      label: 'Next Actions',
                    ),
                    // Someday — accepts task drops (sets status to 'someday')
                    _SidebarDropTarget(
                      onAcceptTask: (taskId) {
                        ref
                            .read(taskMutationsProvider.notifier)
                            .updateTaskStatus(taskId, 'someday');
                      },
                      tooltipLabel: 'Move to Someday',
                      child: _buildItem(
                        index: 4,
                        icon: Icons.lightbulb_outline_rounded,
                        label: 'Someday',
                        count: somedayCount,
                      ),
                    ),
                    // Waiting For — accepts task drops (sets status to 'waiting_for')
                    _SidebarDropTarget(
                      onAcceptTask: (taskId) {
                        ref
                            .read(taskMutationsProvider.notifier)
                            .updateTaskStatus(taskId, 'waiting_for');
                      },
                      tooltipLabel: 'Move to Waiting For',
                      child: _buildItem(
                        index: 5,
                        icon: Icons.hourglass_empty_rounded,
                        label: 'Waiting For',
                        count: waitingForCount,
                      ),
                    ),
                    _buildItem(
                      index: 6,
                      icon: Icons.menu_book_rounded,
                      label: 'Logbook',
                    ),
                    _buildItem(
                      index: 7,
                      icon: Icons.place_rounded,
                      label: 'Contexts',
                    ),
                    _buildItem(
                      index: 8,
                      icon: Icons.label_outline_rounded,
                      label: 'Tags',
                    ),
                    _buildItem(
                      index: 9,
                      icon: Icons.bolt_rounded,
                      label: 'Clarify',
                      count: inboxCount,
                    ),
                  ],
                ),

                // ── Context Sub-items ───────────────────────
                if (!isCollapsed)
                  _ContextsSubgroup(
                    currentLocation: currentLocation,
                  ),

                // ── Projects & Areas Group ─────────────────
                _ProjectsGroup(
                  projectsAsync: projectsAsync,
                  areasAsync: areasAsync,
                  selectedIndex: selectedIndex,
                  isCollapsed: isCollapsed,
                  onItemSelected: onItemSelected,
                  onAddProject: onAddProject,
                  topGroupCount: _topGroupCount,
                ),
              ],
            ),
          ),

          // ── Settings & Sync ────────────────────────────
          const Divider(height: 1),
          _buildItem(
            index: 12,
            icon: Icons.settings_rounded,
            label: 'Settings',
          ),
          SyncStatusIndicator(isCollapsed: isCollapsed),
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

/// DragTarget wrapper for sidebar items that accept task drops.
///
/// Shows visual feedback (warm blue border + background tint) when
/// a task is being dragged over. Displays a tooltip with the target name.
class _SidebarDropTarget extends StatefulWidget {
  const _SidebarDropTarget({
    required this.onAcceptTask,
    required this.tooltipLabel,
    required this.child,
  });

  final ValueChanged<String> onAcceptTask;
  final String tooltipLabel;
  final Widget child;

  @override
  State<_SidebarDropTarget> createState() => _SidebarDropTargetState();
}

class _SidebarDropTargetState extends State<_SidebarDropTarget> {
  bool _isDragOver = false;

  @override
  Widget build(BuildContext context) {
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) {
        setState(() => _isDragOver = true);
        return true;
      },
      onLeave: (_) {
        setState(() => _isDragOver = false);
      },
      onAcceptWithDetails: (details) {
        setState(() => _isDragOver = false);
        widget.onAcceptTask(details.data);
      },
      builder: (context, candidateData, rejectedData) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            border: _isDragOver
                ? Border.all(color: AppColors.primary, width: 2)
                : null,
            color: _isDragOver
                ? AppColors.primary.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              widget.child,
              if (_isDragOver)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    widget.tooltipLabel,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Collapsible subgroup listing individual contexts with count badges.
///
/// Each context item shows "@{name}" and a task count badge. Tapping
/// navigates to the context-filtered task view at `/contexts/:contextId`.
/// Hidden when the sidebar is collapsed (icon-only rail).
class _ContextsSubgroup extends ConsumerStatefulWidget {
  const _ContextsSubgroup({required this.currentLocation});

  final String currentLocation;

  @override
  ConsumerState<_ContextsSubgroup> createState() =>
      _ContextsSubgroupState();
}

class _ContextsSubgroupState extends ConsumerState<_ContextsSubgroup> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final contextsAsync = ref.watch(contextListProvider);

    return contextsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (contexts) {
        if (contexts.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Collapsible header
            InkWell(
              onTap: () {
                setState(() => _isExpanded = !_isExpanded);
              },
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 20,
                  right: 16,
                  top: 4,
                  bottom: 4,
                ),
                child: Row(
                  children: [
                    Icon(
                      _isExpanded
                          ? Icons.expand_more_rounded
                          : Icons.chevron_right_rounded,
                      size: 14,
                      color: AppColors.isDark(context)
                          ? AppColors.darkTextHint
                          : AppColors.textHint,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'CONTEXTS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.0,
                        color: (AppColors.isDark(context)
                                ? AppColors.darkTextHint
                                : AppColors.textHint)
                            .withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Context items
            if (_isExpanded)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: contexts.map((ctx) {
                    return _ContextSubItem(
                      contextModel: ctx,
                      isSelected: widget.currentLocation ==
                          '/contexts/${ctx.id}',
                    );
                  }).toList(),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Individual context item in the sidebar subgroup.
///
/// Shows "@{name}" with a task count badge from [contextTaskCountProvider].
/// Navigates to `/contexts/:contextId` on tap.
class _ContextSubItem extends ConsumerWidget {
  const _ContextSubItem({
    required this.contextModel,
    required this.isSelected,
  });

  final ContextModel contextModel;
  final bool isSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countAsync =
        ref.watch(contextTaskCountProvider(contextModel.id));
    final count = countAsync.when(
      data: (c) => c,
      loading: () => 0,
      error: (_, __) => 0,
    );

    return SidebarItem(
      icon: Icons.place_rounded,
      label: '@${contextModel.name}',
      isSelected: isSelected,
      isCollapsed: false,
      count: count,
      onTap: () {
        context.go('/contexts/${contextModel.id}');
      },
    );
  }
}

/// Dynamic projects and areas sidebar section.
///
/// Shows unassigned projects in a "Projects" group, then each area
/// as a collapsible group with its projects underneath.
/// Each project item is a [DragTarget] that accepts task drops.
class _ProjectsGroup extends ConsumerWidget {
  const _ProjectsGroup({
    required this.projectsAsync,
    required this.areasAsync,
    required this.selectedIndex,
    required this.isCollapsed,
    required this.onItemSelected,
    required this.topGroupCount,
    this.onAddProject,
  });

  final AsyncValue<List<ProjectModel>> projectsAsync;
  final AsyncValue<List<AreaModel>> areasAsync;
  final int selectedIndex;
  final bool isCollapsed;
  final ValueChanged<int> onItemSelected;
  final VoidCallback? onAddProject;
  final int topGroupCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return projectsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (projects) {
        // Separate unassigned projects from area-assigned projects
        final unassigned =
            projects.where((p) => p.areaId == null).toList();
        final byArea = <String, List<ProjectModel>>{};
        for (final p in projects.where((p) => p.areaId != null)) {
          byArea.putIfAbsent(p.areaId!, () => []).add(p);
        }

        // Build project items starting after top group count
        var currentIndex = topGroupCount;
        final projectItems = <Widget>[];

        // Unassigned projects — each wrapped in DragTarget
        for (final project in unassigned) {
          final idx = currentIndex++;
          projectItems.add(
            _ProjectDropTarget(
              project: project,
              isSelected: selectedIndex == idx,
              isCollapsed: isCollapsed,
              onTap: () => onItemSelected(idx),
            ),
          );
        }

        // Area groups with their projects
        return areasAsync.when(
          loading: () => SidebarGroup(
            header: 'Projects',
            isCollapsed: isCollapsed,
            children: [
              if (projectItems.isNotEmpty) ...projectItems,
              if (projectItems.isEmpty && !isCollapsed)
                _AddProjectHint(onAdd: onAddProject),
            ],
          ),
          error: (_, __) => SidebarGroup(
            header: 'Projects',
            isCollapsed: isCollapsed,
            children: projectItems.isEmpty
                ? [_AddProjectHint(onAdd: onAddProject)]
                : projectItems,
          ),
          data: (areas) {
            final areaWidgets = <Widget>[];

            for (final area in areas) {
              final areaProjects = byArea[area.id] ?? [];
              final areaProjectItems = <Widget>[];

              for (final project in areaProjects) {
                final idx = currentIndex++;
                areaProjectItems.add(
                  _ProjectDropTarget(
                    project: project,
                    isSelected: selectedIndex == idx,
                    isCollapsed: isCollapsed,
                    onTap: () => onItemSelected(idx),
                    indented: true,
                  ),
                );
              }

              if (areaProjectItems.isNotEmpty || !isCollapsed) {
                areaWidgets.add(
                  _AreaGroupWidget(
                    areaName: area.name,
                    isCollapsed: isCollapsed,
                    children: areaProjectItems,
                  ),
                );
              }
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SidebarGroup(
                  header: 'Projects',
                  isCollapsed: isCollapsed,
                  children: [
                    if (projectItems.isNotEmpty) ...projectItems,
                    if (projectItems.isEmpty &&
                        areaWidgets.isEmpty &&
                        !isCollapsed)
                      _AddProjectHint(onAdd: onAddProject),
                  ],
                ),
                if (areaWidgets.isNotEmpty) ...areaWidgets,
              ],
            );
          },
        );
      },
    );
  }
}

/// A sidebar project item wrapped in a [DragTarget] for task routing.
///
/// Shows visual feedback when a task is dragged over: highlighted border
/// and tooltip "Move to [Project Name]". On drop, prompts for context
/// selection then routes the task to the project.
class _ProjectDropTarget extends ConsumerStatefulWidget {
  const _ProjectDropTarget({
    required this.project,
    required this.isSelected,
    required this.isCollapsed,
    required this.onTap,
    this.indented = false,
  });

  final ProjectModel project;
  final bool isSelected;
  final bool isCollapsed;
  final VoidCallback onTap;
  final bool indented;

  @override
  ConsumerState<_ProjectDropTarget> createState() =>
      _ProjectDropTargetState();
}

class _ProjectDropTargetState extends ConsumerState<_ProjectDropTarget> {
  bool _isDragHovering = false;

  @override
  Widget build(BuildContext context) {
    final progress = widget.project.taskCount > 0
        ? widget.project.completedCount / widget.project.taskCount
        : 0.0;

    return DragTarget<String>(
      onWillAcceptWithDetails: (_) {
        setState(() => _isDragHovering = true);
        return true;
      },
      onLeave: (_) {
        setState(() => _isDragHovering = false);
      },
      onAcceptWithDetails: (details) {
        setState(() => _isDragHovering = false);
        _showContextPickerForDrop(details.data);
      },
      builder: (context, candidateData, rejectedData) {
        return Padding(
          padding: EdgeInsets.only(
            left: widget.indented && !widget.isCollapsed ? 12 : 0,
          ),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  border: _isDragHovering
                      ? Border.all(color: AppColors.primary, width: 2)
                      : null,
                  borderRadius: BorderRadius.circular(8),
                  color: _isDragHovering
                      ? AppColors.primary.withValues(alpha: 0.08)
                      : null,
                ),
                child: Tooltip(
                  message: _isDragHovering
                      ? 'Move to ${widget.project.name}'
                      : '',
                  child: SidebarItem(
                    icon: Icons.folder_rounded,
                    label: widget.project.name,
                    isSelected: widget.isSelected,
                    isCollapsed: widget.isCollapsed,
                    count: widget.project.taskCount,
                    onTap: widget.onTap,
                  ),
                ),
              ),
              // Subtle progress bar under the project name
              if (!widget.isCollapsed && widget.project.taskCount > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(1),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor:
                          AppColors.divider.withValues(alpha: 0.5),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                      minHeight: 2,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Shows context picker dialog when a task is dropped on this project.
  void _showContextPickerForDrop(String taskId) {
    final contexts = ref.read(contextListProvider).asData?.value ?? <ContextModel>[];

    if (contexts.isEmpty) {
      // No contexts — route directly without context
      ref
          .read(clarifyMutationsProvider.notifier)
          .routeToProject(taskId, widget.project.id, '');
      return;
    }

    showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: Text('Move to ${widget.project.name}'),
          children: contexts.map((ContextModel ctx) {
            return SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(ctx.id),
              child: Row(
                children: [
                  const Icon(
                    Icons.place_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text('@${ctx.name}'),
                ],
              ),
            );
          }).toList(),
        );
      },
    ).then((contextId) {
      if (contextId != null) {
        ref
            .read(clarifyMutationsProvider.notifier)
            .routeToProject(taskId, widget.project.id, contextId);
      }
    });
  }
}

/// Collapsible area group header in the sidebar.
class _AreaGroupWidget extends StatefulWidget {
  const _AreaGroupWidget({
    required this.areaName,
    required this.isCollapsed,
    required this.children,
  });

  final String areaName;
  final bool isCollapsed;
  final List<Widget> children;

  @override
  State<_AreaGroupWidget> createState() => _AreaGroupWidgetState();
}

class _AreaGroupWidgetState extends State<_AreaGroupWidget> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    if (widget.isCollapsed) {
      return Column(children: widget.children);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Area header (collapsible)
        InkWell(
          onTap: () {
            setState(() => _isExpanded = !_isExpanded);
          },
          child: Padding(
            padding: const EdgeInsets.only(
              left: 16,
              right: 16,
              top: 8,
              bottom: 4,
            ),
            child: Row(
              children: [
                Icon(
                  _isExpanded
                      ? Icons.expand_more_rounded
                      : Icons.chevron_right_rounded,
                  size: 16,
                  color: AppColors.isDark(context)
                      ? AppColors.darkTextHint
                      : AppColors.textHint,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    widget.areaName.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                      color: AppColors.isDark(context)
                          ? AppColors.darkTextHint
                          : AppColors.textHint,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Children (projects under area)
        if (_isExpanded)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(children: widget.children),
          ),
      ],
    );
  }
}

/// Hint to add a project when the projects group is empty.
class _AddProjectHint extends StatelessWidget {
  const _AddProjectHint({this.onAdd});

  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final hintColor = AppColors.isDark(context)
        ? AppColors.darkTextHint
        : AppColors.textHint;

    return InkWell(
      onTap: onAdd,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(
              Icons.add_rounded,
              size: 20,
              color: hintColor.withValues(alpha: 0.7),
            ),
            const SizedBox(width: 12),
            Text(
              'Add a project',
              style: TextStyle(
                fontSize: 13,
                color: hintColor.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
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
            color: AppColors.isDark(context)
                ? AppColors.darkTextSecondary
                : AppColors.textSecondary,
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
