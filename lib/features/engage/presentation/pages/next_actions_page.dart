import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/widgets/empty_state.dart';
import 'package:task_gtd/features/contexts/presentation/providers/context_providers.dart';
import 'package:task_gtd/features/engage/domain/eisenhower.dart';
import 'package:task_gtd/features/engage/presentation/providers/engage_providers.dart';
import 'package:task_gtd/features/engage/presentation/widgets/context_filter_popover.dart';
import 'package:task_gtd/features/engage/presentation/widgets/engage_filter_bar.dart';
import 'package:task_gtd/features/engage/presentation/widgets/filter_transition_wrapper.dart';
import 'package:task_gtd/features/engage/presentation/widgets/filtered_empty_state.dart';
import 'package:task_gtd/features/engage/presentation/widgets/newly_available_section.dart';
import 'package:task_gtd/features/projects/presentation/providers/project_providers.dart';
import 'package:task_gtd/features/shell/presentation/pages/shell_page.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/task_row.dart';

/// Unified Next Actions page — the primary "Engage" view.
///
/// Shows all actionable tasks grouped by Eisenhower quadrant (Do First,
/// Schedule, Delegate, Drop) as a flat list with section headers.
/// NOT a 2x2 grid matrix — progressive disclosure via sort order.
///
/// Layout:
///   1. "Became available today" collapsible section (newly un-deferred)
///   2. Four quadrant sections with headers, task counts, and sorted tasks
///
/// Features:
///   - Multi-context popover filter (OR logic)
///   - Each task row shows project + context metadata
///   - Supports 3-column layout with TaskDetailPanel
///   - Empty state guides user to process inbox
class NextActionsPage extends ConsumerStatefulWidget {
  const NextActionsPage({super.key});

  @override
  ConsumerState<NextActionsPage> createState() => _NextActionsPageState();
}

class _NextActionsPageState extends ConsumerState<NextActionsPage> {
  bool _hasAnimated = false;
  Set<String> _previousFilterIds = {};
  String? _previousEnergyFilter;
  int? _previousTimeFilter;

  @override
  Widget build(BuildContext context) {
    final selectedContextIds = ref.watch(selectedContextFilterProvider);

    // Reset stagger when context filter changes.
    if (!setEquals(selectedContextIds, _previousFilterIds)) {
      _hasAnimated = false;
      _previousFilterIds = Set.of(selectedContextIds);
    }

    // Reset stagger when energy/time filter changes.
    final currentEnergy = ref.watch(selectedEnergyFilterProvider);
    final currentTime = ref.watch(selectedTimeFilterProvider);
    final inclNoEnergy = ref.watch(includeNoEnergyProvider);
    final inclUnestimated = ref.watch(includeUnestimatedProvider);

    if (currentEnergy != _previousEnergyFilter) {
      _hasAnimated = false;
      _previousEnergyFilter = currentEnergy;
    }
    if (currentTime != _previousTimeFilter) {
      _hasAnimated = false;
      _previousTimeFilter = currentTime;
    }

    // Composite filter key for cross-fade transition wrapper.
    final filterKey = '${currentEnergy ?? "all"}_${currentTime ?? "any"}_${inclNoEnergy}_$inclUnestimated';

    final projectsAsync = ref.watch(projectListProvider);
    final contextsAsync = ref.watch(contextListProvider);

    // Always use filtered provider — it handles context, energy, and time.
    // When selectedContextIds is empty, context filter is a no-op inside
    // the provider (passes all contexts through).
    final tasksAsync = ref.watch(
      filteredNextActionTasksProvider(selectedContextIds),
    );

    // Compute total/filtered counts for "X of Y shown" counter.
    final unfilteredCountAsync = ref.watch(unfilteredNextActionTaskCountProvider);
    final totalCount = unfilteredCountAsync.asData?.value ?? 0;
    final filteredCount = tasksAsync.asData?.value.length ?? 0;

    // Watch unfiltered tasks for FilteredEmptyState smart suggestions.
    final unfilteredTasksAsync = ref.watch(nextActionTasksProvider);
    final unfilteredTasks = unfilteredTasksAsync.asData?.value ?? [];

    // Build lookup maps for project/context names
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

    final contextNames = contextsAsync.when(
      data: (contexts) {
        final map = <String, String>{};
        for (final c in contexts) {
          map[c.id] = c.name;
        }
        return map;
      },
      loading: () => <String, String>{},
      error: (_, __) => <String, String>{},
    );

    return Column(
      children: [
        // ── Header: title + filter button ─────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.xl, Spacing.xl, Spacing.lg, Spacing.sm),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Next Actions',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.isDark(context)
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              const ContextFilterPopover(),
            ],
          ),
        ),

        // ── Filter Bar ────────────────────────────────────
        EngageFilterBar(
          totalTaskCount: totalCount,
          filteredTaskCount: filteredCount,
        ),

        // ── Content ───────────────────────────────────────
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: tasksAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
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
                      includeNoEnergy: inclNoEnergy,
                      includeUnestimated: inclUnestimated,
                      onShowAll: () {
                        ref.read(selectedEnergyFilterProvider.notifier).clear();
                        ref.read(selectedTimeFilterProvider.notifier).clear();
                        ref.read(includeNoEnergyProvider.notifier).set(value: true);
                        ref.read(includeUnestimatedProvider.notifier).set(value: true);
                      },
                    );
                  }
                  return const EmptyStateView(
                    icon: Icons.playlist_play_rounded,
                    title: 'No next actions',
                    subtitle: 'Time to review your projects.',
                  );
                }

                final shouldAnimate = !_hasAnimated;
                if (shouldAnimate) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _hasAnimated = true;
                  });
                }

                // Group tasks by Eisenhower quadrant
                final grouped = <Eisenhower, List<TaskModel>>{};
                for (final q in Eisenhower.values) {
                  grouped[q] = [];
                }
                for (final task in tasks) {
                  final q = Eisenhower.fromString(task.eisenhowerQuadrant);
                  grouped[q]!.add(task);
                }

                // Sort within each quadrant by due date (soonest first,
                // null due date at bottom)
                for (final entry in grouped.entries) {
                  entry.value.sort((a, b) {
                    if (a.dueDate == null && b.dueDate == null) return 0;
                    if (a.dueDate == null) return 1;
                    if (b.dueDate == null) return -1;
                    return a.dueDate!.compareTo(b.dueDate!);
                  });
                }

                // Build children with stagger animation
                var staggerIndex = 0;
                final children = <Widget>[
                  const NewlyAvailableSection(),
                ];
                for (final q in Eisenhower.values) {
                  if (grouped[q]!.isNotEmpty) {
                    final section = _QuadrantSection(
                      quadrant: q,
                      tasks: grouped[q]!,
                      projectNames: projectNames,
                      contextNames: contextNames,
                    );

                    if (shouldAnimate && staggerIndex < 10) {
                      children.add(
                        section
                            .animate()
                            .fadeIn(
                              duration: 250.ms,
                              curve: Curves.easeOut,
                              delay: (staggerIndex * 55).ms,
                            )
                            .slideY(
                              begin: 0.15,
                              end: 0,
                              duration: 250.ms,
                              curve: Curves.easeOut,
                              delay: (staggerIndex * 55).ms,
                            ),
                      );
                    } else {
                      children.add(section);
                    }
                    staggerIndex++;
                  }
                }

                return FilterTransitionWrapper(
                  filterKey: filterKey,
                  child: ListView(
                    key: ValueKey('next-actions-${selectedContextIds.join(',')}'),
                    padding: const EdgeInsets.only(bottom: 72),
                    children: children,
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

/// A single Eisenhower quadrant section with header and task rows.
class _QuadrantSection extends ConsumerWidget {
  const _QuadrantSection({
    required this.quadrant,
    required this.tasks,
    required this.projectNames,
    required this.contextNames,
  });

  final Eisenhower quadrant;
  final List<TaskModel> tasks;
  final Map<String, String> projectNames;
  final Map<String, String> contextNames;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Section header ────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.xl, Spacing.lg, Spacing.xl, Spacing.sm),
          child: Row(
            children: [
              Icon(
                quadrant.icon,
                size: 18,
                color: quadrant.color,
              ),
              const SizedBox(width: Spacing.sm),
              Text(
                quadrant.label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.isDark(context)
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(width: Spacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: quadrant.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${tasks.length}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: quadrant.color,
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Task rows with metadata ──────────────────────
        ...tasks.map((task) {
          final projectName = task.projectId != null
              ? projectNames[task.projectId!]
              : null;
          final contextName = task.contextId != null
              ? contextNames[task.contextId!]
              : null;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TaskRow(
                task: task,
                onToggleComplete: (isCompleted) {
                  final notifier =
                      ref.read(taskMutationsProvider.notifier);
                  if (isCompleted) {
                    notifier.completeTask(task.id);
                  } else {
                    notifier.uncompleteTask(task.id);
                  }
                },
                onDismissed: () {
                  ref
                      .read(taskMutationsProvider.notifier)
                      .deleteTask(task.id);
                },
                onTap: () {
                  ref
                      .read(selectedTaskIdProvider.notifier)
                      .select(task.id);
                },
              ),
              // ── Project + context metadata ─────────────
              if (projectName != null || contextName != null)
                Padding(
                  padding: const EdgeInsets.only(
                    left: 68,
                    bottom: Spacing.xs,
                  ),
                  child: Row(
                    children: [
                      if (projectName != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: (AppColors.isDark(context)
                                    ? AppColors.darkDivider
                                    : AppColors.divider)
                                .withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            projectName,
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.isDark(context)
                                  ? AppColors.darkTextHint
                                  : AppColors.textHint,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      if (contextName != null)
                        Text(
                          '@$contextName',
                          style: TextStyle(
                            fontSize: 10,
                            color: (AppColors.isDark(context)
                                    ? AppColors.darkTextHint
                                    : AppColors.textHint)
                                .withValues(alpha: 0.8),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          );
        }),

        // ── Section divider ──────────────────────────────
        Divider(
          height: 1,
          color: AppColors.isDark(context)
              ? AppColors.darkDivider
              : AppColors.divider,
          indent: 24,
          endIndent: 24,
        ),
      ],
    );
  }
}


