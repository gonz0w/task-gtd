import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/widgets/empty_state.dart';
import 'package:task_gtd/features/capture/domain/token_applicator.dart';
import 'package:task_gtd/features/shell/presentation/pages/shell_page.dart';
import 'package:task_gtd/features/tasks/presentation/providers/selection_provider.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/inline_add_task.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/task_row.dart';

/// Task list page that displays tasks for a given GTD [section].
///
/// Watches the [taskListProvider] stream for reactive updates.
/// Shows loading spinner, error message, or task list with empty state.
/// Includes [InlineAddTask] at the bottom for quick task creation.
///
/// Uses [ReorderableListView] for drag-and-drop reordering within
/// the list. Sort order is persisted via [TaskRepository.reorderTasks].
///
/// Tapping a task opens the TaskDetailPanel via [selectedTaskIdProvider].
class TaskListPage extends ConsumerStatefulWidget {
  const TaskListPage({
    required this.section,
    this.projectId,
    this.areaId,
    super.key,
  });

  /// The GTD section this page represents (e.g., 'Inbox', 'Today').
  final String section;

  /// Optional project ID for project-filtered views.
  final String? projectId;

  /// Optional area ID for area-filtered views.
  final String? areaId;

  @override
  ConsumerState<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends ConsumerState<TaskListPage> {
  /// Tracks whether the stagger entrance animation has played.
  /// Set to true after first data build to avoid replaying on stream updates.
  bool _hasAnimated = false;

  /// Tracks task IDs from the previous build to detect newly inserted tasks.
  Set<String> _previousTaskIds = {};

  /// Set of task IDs that were just inserted and need entrance animation.
  Set<String> _newlyInsertedIds = {};

  @override
  void didUpdateWidget(TaskListPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset animation flag when navigating to a different section
    if (oldWidget.section != widget.section) {
      _hasAnimated = false;
      _previousTaskIds = {};
      _newlyInsertedIds = {};
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskListAsync = ref.watch(
      taskListProvider(section: widget.section.toLowerCase()),
    );

    return Stack(
      children: [
        Column(
          children: [
            // ── Section Header ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Spacing.xl,
                Spacing.xl,
                Spacing.xl,
                Spacing.sm,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.section,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.isDark(context)
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),

            // ── Task List ───────────────────────────────────────
            Expanded(
              child: taskListAsync.when(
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
                    _previousTaskIds = {};
                    return _emptyStateForSection(widget.section);
                  }

                  // Mark stagger as played after first data build
                  final shouldAnimate = !_hasAnimated;
                  if (shouldAnimate) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) _hasAnimated = true;
                    });
                  }

                  // Detect newly inserted tasks (only after initial load)
                  final currentIds = tasks.map((t) => t.id).toSet();
                  if (_hasAnimated && _previousTaskIds.isNotEmpty) {
                    _newlyInsertedIds = currentIds.difference(_previousTaskIds);
                  }
                  _previousTaskIds = currentIds;

                  return ReorderableListView.builder(
                    padding: EdgeInsets.only(bottom: Spacing.xxxl + Spacing.xl),
                    itemCount: tasks.length,
                    buildDefaultDragHandles: false,
                    onReorder: (oldIndex, newIndex) {
                      // ReorderableListView passes newIndex adjusted for
                      // removal of the old item, so we need to adjust.
                      final adjustedNewIndex =
                          newIndex > oldIndex ? newIndex - 1 : newIndex;

                      final taskIds =
                          tasks.map((t) => t.id).toList();
                      final movedId = taskIds.removeAt(oldIndex);
                      taskIds.insert(adjustedNewIndex, movedId);

                      ref
                          .read(taskMutationsProvider.notifier)
                          .reorderTasks(taskIds);
                    },
                    proxyDecorator: (child, index, animation) {
                      return AnimatedBuilder(
                        animation: animation,
                        builder: (context, child) {
                          final elevation = Tween<double>(
                            begin: 0,
                            end: 4,
                          ).evaluate(animation);
                          return Material(
                            elevation: elevation,
                            color: AppColors.isDark(context)
                                ? AppColors.darkSurface
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(Spacing.sm),
                            child: child,
                          );
                        },
                        child: child,
                      );
                    },
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      final row = TaskRow(
                        key: ValueKey(task.id),
                        task: task,
                        dragIndex: index,
                        rowIndex: index,
                        visibleIndex: index,
                        onRangeSelect: (start, end) {
                          final rangeIds = tasks
                              .sublist(start, end + 1)
                              .map((t) => t.id)
                              .toList();
                          ref.read(selectedTaskIdsProvider.notifier).addRange(rangeIds);
                        },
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
                          // Open detail panel with the selected task
                          ref
                              .read(selectedTaskIdProvider.notifier)
                              .select(task.id);
                        },
                      );

                      // Apply stagger entrance animation only on first build,
                      // capped at 10 items to avoid frame drops.
                      if (shouldAnimate && index < 10) {
                        return KeyedSubtree(
                          key: ValueKey(task.id),
                          child: row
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
                              ),
                        );
                      }

                      // Animate newly inserted tasks (added via inline-add)
                      if (_newlyInsertedIds.contains(task.id)) {
                        // Clear this ID so it only animates once
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _newlyInsertedIds.remove(task.id);
                        });
                        return KeyedSubtree(
                          key: ValueKey(task.id),
                          child: row
                              .animate()
                              .fadeIn(
                                duration: 200.ms,
                                curve: Curves.easeOut,
                              )
                              .slideY(
                                begin: -0.15,
                                end: 0,
                                duration: 200.ms,
                                curve: Curves.easeOut,
                              ),
                        );
                      }

                      return row;
                    },
                  );
                },
              ),
            ),

            // ── Inline Quick-Add ────────────────────────────────
            Divider(
              height: 1,
              color: AppColors.isDark(context)
                  ? AppColors.darkDivider
                  : AppColors.divider,
            ),
            InlineAddTask(
              onAdd: (title, tokens) async {
                final taskId = await ref
                    .read(taskMutationsProvider.notifier)
                    .addTask(
                      title,
                      energyLevel: tokens.energyLevel,
                      estimatedMinutes: tokens.estimatedMinutes,
                    );
                await applyTokensToTask(
                  ref,
                  taskId: taskId,
                  tokens: tokens,
                );
                return taskId;
              },
            ),
          ],
        ),


      ],
    );
  }
}

/// Returns the appropriate [EmptyStateView] for the given task list [section].
///
/// Inbox gets its own warm copy per CONTEXT.md; other sections get a generic
/// empty state with contextually appropriate icon and text.
EmptyStateView _emptyStateForSection(String section) {
  switch (section.toLowerCase()) {
    case 'inbox':
      return const EmptyStateView(
        icon: Icons.inbox_rounded,
        title: 'All clear!',
        subtitle: 'Your inbox is empty.',
      );
    default:
      return const EmptyStateView(
        icon: Icons.check_circle_outline_rounded,
        title: 'No tasks yet',
        subtitle: 'Add a task below to get started.',
      );
  }
}
