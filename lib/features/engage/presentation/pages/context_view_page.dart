import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/widgets/empty_state.dart';
import 'package:task_gtd/features/contexts/presentation/providers/context_providers.dart';
import 'package:task_gtd/features/engage/presentation/providers/engage_providers.dart';
import 'package:task_gtd/features/engage/presentation/widgets/engage_filter_bar.dart';
import 'package:task_gtd/features/engage/presentation/widgets/filter_transition_wrapper.dart';
import 'package:task_gtd/features/engage/presentation/widgets/filtered_empty_state.dart';
import 'package:task_gtd/features/projects/presentation/providers/project_providers.dart';
import 'package:task_gtd/features/shell/presentation/pages/shell_page.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:task_gtd/features/tasks/presentation/providers/selection_provider.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/task_row.dart';

/// Context-filtered task list page with Eisenhower sorting.
///
/// Displays all active tasks assigned to a specific context, sorted by
/// Eisenhower quadrant (Do First -> Schedule -> Delegate -> Drop), then
/// by sortOrder within each quadrant.
///
/// Each task row shows the project name as a subtle badge below the
/// task title, helping the user orient where each task lives.
///
/// Per CONTEXT.md locked decisions:
///   - NO context chips at top of context view (sidebar provides navigation)
///   - NO multi-context filter on this view (appears only on Next Actions)
///
/// Supports 3-column layout: when a task is selected, the TaskDetailPanel
/// opens on the right via the SelectedTaskId provider (handled by ShellPage).
class ContextViewPage extends ConsumerStatefulWidget {
  const ContextViewPage({required this.contextId, super.key});

  /// The ID of the context to filter tasks by.
  final String contextId;

  @override
  ConsumerState<ContextViewPage> createState() => _ContextViewPageState();
}

class _ContextViewPageState extends ConsumerState<ContextViewPage> {
  bool _hasAnimated = false;
  String? _previousEnergyFilter;
  int? _previousTimeFilter;

  @override
  void didUpdateWidget(ContextViewPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.contextId != widget.contextId) {
      _hasAnimated = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch energy/time filters and reset animation on change.
    final currentEnergy = ref.watch(selectedEnergyFilterProvider);
    final currentTime = ref.watch(selectedTimeFilterProvider);
    if (currentEnergy != _previousEnergyFilter || currentTime != _previousTimeFilter) {
      _hasAnimated = false;
      _previousEnergyFilter = currentEnergy;
      _previousTimeFilter = currentTime;
    }

    // Composite filter key for cross-fade transition wrapper.
    final filterKey = '${currentEnergy ?? "all"}_${currentTime ?? "any"}';

    final tasksAsync = ref.watch(filteredContextTasksProvider(widget.contextId));
    final contextsAsync = ref.watch(contextListProvider);
    final projectsAsync = ref.watch(projectListProvider);

    // Watch unfiltered tasks for FilteredEmptyState smart suggestions.
    final unfilteredTasksAsync = ref.watch(contextTasksProvider(widget.contextId));
    final unfilteredTasks = unfilteredTasksAsync.asData?.value ?? [];

    // Resolve context name for the page title
    final contextName = contextsAsync.when(
      data: (contexts) {
        final match = contexts.where((c) => c.id == widget.contextId);
        if (match.isNotEmpty) return '@${match.first.name}';
        return '@context';
      },
      loading: () => '@...',
      error: (_, __) => '@context',
    );

    // Compute total/filtered counts for "X of Y shown" counter.
    final unfilteredCountAsync = ref.watch(unfilteredContextTaskCountProvider(widget.contextId));
    final totalCount = unfilteredCountAsync.asData?.value ?? 0;
    final filteredCount = tasksAsync.asData?.value.length ?? 0;

    // Build a project name lookup map
    final projectNames = projectsAsync.when(
      data: (projects) {
        final map = <String, String>{};
        for (final p in projects) {
          map[p.id] = p.name;
        }
        return map;
      },
      loading: () => <String, String>{},
      error: (_, __) => <String, String>{},
    );

    return Column(
      children: [
        // -- Section Header -------------------------------------------
        Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.xl, Spacing.xl, Spacing.xl, Spacing.sm),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              contextName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),

        // -- Filter Bar -----------------------------------------------
        EngageFilterBar(
          totalTaskCount: totalCount,
          filteredTaskCount: filteredCount,
        ),

        // -- Task List ------------------------------------------------
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: tasksAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(Spacing.xl),
                  child: Text(
                    'Something went wrong.\n$error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ),
              data: (tasks) {
                if (tasks.isEmpty) {
                  // If unfiltered has tasks, filters are hiding everything.
                  if (unfilteredTasks.isNotEmpty) {
                    return FilteredEmptyState(
                      unfilteredTasks: unfilteredTasks,
                      selectedEnergy: currentEnergy,
                      timeThreshold: currentTime,
                      onShowAll: () {
                        ref.read(selectedEnergyFilterProvider.notifier).clear();
                        ref.read(selectedTimeFilterProvider.notifier).clear();
                      },
                    );
                  }
                  return const EmptyStateView(
                    icon: Icons.label_outline_rounded,
                    title: 'No tasks in this context',
                    subtitle: 'Tasks with this context will appear here.',
                  );
                }

                final shouldAnimate = !_hasAnimated;
                if (shouldAnimate) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _hasAnimated = true;
                  });
                }

                return FilterTransitionWrapper(
                  filterKey: filterKey,
                  child: ListView.builder(
                    key: ValueKey('context-${widget.contextId}'),
                    padding: const EdgeInsets.only(bottom: 72),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      final row = _ContextTaskRow(
                        task: task,
                        rowIndex: index,
                        visibleIndex: index,
                        onRangeSelect: (start, end) {
                          final rangeIds = tasks
                              .sublist(start, end + 1)
                              .map((t) => t.id)
                              .toList();
                          ref.read(selectedTaskIdsProvider.notifier).addRange(rangeIds);
                        },
                        projectName: task.projectId != null
                            ? projectNames[task.projectId!]
                            : null,
                        ref: ref,
                      );

                      if (shouldAnimate && index < 10) {
                        return row
                            .animate()
                            .fadeIn(
                              duration: 250.ms,
                              curve: Curves.easeOut,
                              delay: (index * 55).ms,
                            )
                            .slideY(
                              begin: 0.15,
                              end: 0,
                              duration: 250.ms,
                              curve: Curves.easeOut,
                              delay: (index * 55).ms,
                            );
                      }
                      return row;
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Task row within the context view, including project name badge.
///
/// Wraps the existing [TaskRow] widget and adds a subtle "in Project Name"
/// badge below the task when a project is assigned.
class _ContextTaskRow extends StatelessWidget {
  const _ContextTaskRow({
    required this.task,
    required this.ref,
    this.projectName,
    this.rowIndex = 0,
    this.visibleIndex,
    this.onRangeSelect,
  });

  final TaskModel task;
  final String? projectName;
  final WidgetRef ref;
  final int rowIndex;
  final int? visibleIndex;
  final void Function(int start, int end)? onRangeSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TaskRow(
          task: task,
          rowIndex: rowIndex,
          visibleIndex: visibleIndex,
          onRangeSelect: onRangeSelect,
          onToggleComplete: (isCompleted) {
            final notifier = ref.read(taskMutationsProvider.notifier);
            if (isCompleted) {
              notifier.completeTask(task.id);
            } else {
              notifier.uncompleteTask(task.id);
            }
          },
          onDismissed: () {
            ref.read(taskMutationsProvider.notifier).deleteTask(task.id);
          },
          onTap: () {
            ref.read(selectedTaskIdProvider.notifier).select(task.id);
          },
        ),
        // Project name badge
        if (projectName != null)
          Padding(
            padding: const EdgeInsets.only(left: 68, bottom: Spacing.xs),
            child: Text(
              'in $projectName',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textHint.withValues(alpha: 0.8),
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
      ],
    );
  }
}


