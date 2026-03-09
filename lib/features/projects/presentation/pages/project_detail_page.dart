import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/theme/warmth_theme_extension.dart';
import 'package:task_gtd/core/widgets/celebration_overlay.dart';
import 'package:task_gtd/core/widgets/empty_state.dart';
import 'package:task_gtd/features/capture/domain/token_applicator.dart';
import 'package:task_gtd/features/projects/presentation/providers/project_providers.dart';
import 'package:task_gtd/features/review/presentation/providers/project_health_providers.dart';
import 'package:task_gtd/features/shell/presentation/pages/shell_page.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:task_gtd/features/tasks/presentation/providers/selection_provider.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/inline_add_task.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/task_row.dart';

/// Project detail page showing tasks, progress, and Next Action.
///
/// Route: `/projects/:projectId`
///
/// Layout:
///   - Header: project name (editable), area badge, progress bar
///   - Next Action: highlighted task card at top with ⚡ icon
///   - Task list: ReorderableListView of project tasks
///   - InlineAddTask at bottom with projectId pre-set
///   - Empty state when no tasks
class ProjectDetailPage extends ConsumerStatefulWidget {
  const ProjectDetailPage({required this.projectId, super.key});

  final String projectId;

  @override
  ConsumerState<ProjectDetailPage> createState() =>
      _ProjectDetailPageState();
}

class _ProjectDetailPageState extends ConsumerState<ProjectDetailPage> {
  bool _isEditingName = false;
  bool _hasAnimated = false;
  late TextEditingController _nameController;

  /// Whether to show the project-complete celebration overlay (tier 2).
  /// Only triggers on the transition from <100% to 100%, NOT on page load
  /// when the project was already 100% complete.
  bool _showCelebration = false;

  /// Tracks whether initial progress data has been received.
  /// Prevents celebrating on first load when project is already complete.
  bool _hasReceivedInitialProgress = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void didUpdateWidget(ProjectDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.projectId != widget.projectId) {
      _hasAnimated = false;
      _showCelebration = false;
      _hasReceivedInitialProgress = false;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _startEditingName(String currentName) {
    _nameController.text = currentName;
    setState(() => _isEditingName = true);
  }

  void _saveName() {
    final newName = _nameController.text.trim();
    if (newName.isNotEmpty) {
      final project =
          ref.read(projectDetailProvider(widget.projectId)).value;
      if (project != null) {
        ref
            .read(projectMutationsProvider.notifier)
            .updateProject(project.copyWith(name: newName));
      }
    }
    setState(() => _isEditingName = false);
  }

  /// Builds the health status indicator below the progress bar.
  ///
  /// Shows a colored dot + descriptive text for stalled or needs_action
  /// projects. Omits indicator entirely for healthy projects (clean look).
  Widget _buildHealthIndicator(WidgetRef ref, ThemeData theme) {
    final healthAsync =
        ref.watch(projectHealthProvider(widget.projectId));

    return healthAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (health) {
        final status = health.healthStatus;

        // Healthy projects: don't show anything (clean look)
        if (status == 'healthy') return const SizedBox.shrink();

        final Color dotColor;
        final String label;

        if (status == 'needs_action') {
          dotColor = AppColors.warmCoral;
          label = 'Needs next action';
        } else {
          // stalled
          dotColor = AppColors.warning;
          label = 'Stalled (${health.stalledDays}d)';
        }

        return Padding(
          padding: const EdgeInsets.only(top: Spacing.sm),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: Spacing.xs),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: dotColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final projectAsync =
        ref.watch(projectDetailProvider(widget.projectId));
    final tasksAsync =
        ref.watch(projectTasksProvider(widget.projectId));
    final nextActionAsync =
        ref.watch(projectNextActionProvider(widget.projectId));
    final progressAsync =
        ref.watch(projectProgressProvider(widget.projectId));
    final theme = Theme.of(context);

    // Listen for progress transitions to detect project completion.
    // Only triggers celebration on the moment progress hits 100%,
    // NOT when page loads with an already-complete project.
    ref.listen(
      projectProgressProvider(widget.projectId),
      (previous, next) {
        final prevData = previous?.asData?.value;
        final nextData = next.asData?.value;

        if (nextData == null || nextData.total == 0) return;

        // Mark that we've received progress data
        if (!_hasReceivedInitialProgress) {
          _hasReceivedInitialProgress = true;
          return; // Skip first emission — don't celebrate on page load
        }

        final wasComplete = prevData != null &&
            prevData.total > 0 &&
            prevData.completed == prevData.total;
        final isNowComplete = nextData.completed == nextData.total;

        if (!wasComplete && isNowComplete) {
          setState(() => _showCelebration = true);
        }
      },
    );

    return projectAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text('Error: $e',
            style: const TextStyle(color: AppColors.textSecondary)),
      ),
      data: (project) {
        if (project == null) {
          return const Center(
            child: Text('Project not found',
                style: TextStyle(color: AppColors.textSecondary)),
          );
        }

        Widget content = Column(
          children: [
            // ── Header Section ──────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.xl, Spacing.xl, Spacing.xl, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Project name (editable inline)
                  if (_isEditingName)
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _nameController,
                            autofocus: true,
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              isDense: true,
                            ),
                            onSubmitted: (_) => _saveName(),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.check_rounded,
                              color: AppColors.primary),
                          onPressed: _saveName,
                          iconSize: 20,
                        ),
                      ],
                    )
                  else
                    GestureDetector(
                      onTap: () => _startEditingName(project.name),
                      child: Text(
                        project.name,
                        style:
                            theme.textTheme.headlineSmall?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                  const SizedBox(height: Spacing.sm),

                  // Progress bar
                  progressAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (progress) {
                      final ratio = progress.total > 0
                          ? progress.completed / progress.total
                          : 0.0;

                      return Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius:
                                BorderRadius.circular(2),
                            child: LinearProgressIndicator(
                              value: ratio,
                              backgroundColor: AppColors.divider
                                  .withValues(alpha: 0.5),
                              valueColor:
                                  const AlwaysStoppedAnimation<
                                      Color>(
                                AppColors.success,
                              ),
                              minHeight: 4,
                            ),
                          ),
                          const SizedBox(height: Spacing.xs),
                          Text(
                            '${progress.completed} of ${progress.total} tasks complete',
                            style: theme.textTheme.bodySmall
                                ?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  // ── Health Indicator ───────────────────
                  _buildHealthIndicator(ref, theme),

                  const SizedBox(height: Spacing.lg),

                  // ── Next Action Card ─────────────────────
                  nextActionAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (nextAction) {
                      if (nextAction == null) {
                        return const SizedBox.shrink();
                      }

                      final isPinned =
                          project.pinnedNextActionId != null &&
                              project.pinnedNextActionId ==
                                  nextAction.id;

                      final isDark = AppColors.isDark(context);
                      final warmth = Theme.of(context).extension<WarmthTheme>()!;
                      final cardBg = isDark ? AppColors.darkSurface : AppColors.surface;

                      return Container(
                        margin: const EdgeInsets.only(bottom: Spacing.lg),
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spacing.lg,
                          vertical: Spacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: cardBg,
                          border: const Border(
                            left: BorderSide(
                              color: AppColors.warmAmber,
                              width: 4,
                            ),
                          ),
                          borderRadius: BorderRadius.circular(warmth.cardRadius),
                          boxShadow: warmth.cardShadow,
                        ),
                        child: Row(
                          children: [
                            const Text(
                              '⚡',
                              style: TextStyle(fontSize: 18),
                            ),
                            const SizedBox(width: Spacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Next Action',
                                    style: theme
                                        .textTheme.labelSmall
                                        ?.copyWith(
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: Spacing.xs),
                                  Text(
                                    nextAction.title,
                                    style: theme
                                        .textTheme.bodyMedium
                                        ?.copyWith(
                                      color: isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.textPrimary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow:
                                        TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            // Pin/unpin button
                            IconButton(
                              icon: Icon(
                                isPinned
                                    ? Icons.push_pin_rounded
                                    : Icons
                                        .push_pin_outlined,
                                size: 18,
                                color: isPinned
                                    ? AppColors.warmAmber
                                    : isDark
                                        ? AppColors.darkTextHint
                                        : AppColors.textHint,
                              ),
                              tooltip: isPinned
                                  ? 'Unpin (auto-detect)'
                                  : 'Pin as Next Action',
                              onPressed: () {
                                if (isPinned) {
                                  ref
                                      .read(
                                          projectMutationsProvider
                                              .notifier)
                                      .unpinNextAction(
                                          widget.projectId);
                                }
                                // Pinning is done from task rows
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: AppColors.divider),

            // ── Task List ──────────────────────────────────
            Expanded(
              child: tasksAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
                error: (e, _) => Center(
                  child: Text('Error: $e',
                      style: const TextStyle(
                          color: AppColors.textSecondary)),
                ),
                data: (tasks) {
                  if (tasks.isEmpty) {
                    return const EmptyStateView(
                      icon: Icons.folder_open_rounded,
                      title: 'No tasks in this project',
                      subtitle: 'Add tasks to get started.',
                    );
                  }

                  final shouldAnimate = !_hasAnimated;
                  if (shouldAnimate) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) _hasAnimated = true;
                    });
                  }

                  return ReorderableListView.builder(
                    padding: const EdgeInsets.only(bottom: Spacing.xxxl),
                    itemCount: tasks.length,
                    buildDefaultDragHandles: false,
                    onReorder: (oldIndex, newIndex) {
                      final adjustedNewIndex =
                          newIndex > oldIndex
                              ? newIndex - 1
                              : newIndex;

                      final taskIds =
                          tasks.map((t) => t.id).toList();
                      final movedId =
                          taskIds.removeAt(oldIndex);
                      taskIds.insert(adjustedNewIndex, movedId);

                      ref
                          .read(taskMutationsProvider.notifier)
                          .reorderTasks(taskIds);
                    },
                    proxyDecorator: (child, index, animation) {
                      return AnimatedBuilder(
                        animation: animation,
                        builder: (context, child) {
                          final elevation =
                              Tween<double>(begin: 0, end: 4)
                                  .evaluate(animation);
                          return Material(
                            elevation: elevation,
                            color: AppColors.surface,
                            borderRadius:
                                BorderRadius.circular(8),
                            child: child,
                          );
                        },
                        child: child,
                      );
                    },
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      final row = _ProjectTaskRow(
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
                        projectId: widget.projectId,
                        pinnedNextActionId:
                            project.pinnedNextActionId,
                      );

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
                      return row;
                    },
                  );
                },
              ),
            ),

            // ── Inline Quick-Add ──────────────────────────
            const Divider(height: 1, color: AppColors.divider),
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
        );

        // Wrap with celebration overlay when project just completed
        if (_showCelebration) {
          content = CelebrationOverlay(
            tier: CelebrationTier.medium,
            onComplete: () {
              if (mounted) {
                setState(() => _showCelebration = false);
              }
            },
            child: content,
          );
        }

        return content;
      },
    );
  }
}

/// A task row within the project detail page.
///
/// Includes a pin button to mark the task as the project's Next Action.
class _ProjectTaskRow extends ConsumerWidget {
  const _ProjectTaskRow({
    required this.task,
    required this.dragIndex,
    required this.projectId,
    this.pinnedNextActionId,
    this.rowIndex = 0,
    this.visibleIndex,
    this.onRangeSelect,
    super.key,
  });

  final TaskModel task;
  final int dragIndex;
  final String projectId;
  final String? pinnedNextActionId;
  final int rowIndex;
  final int? visibleIndex;
  final void Function(int start, int end)? onRangeSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPinned = pinnedNextActionId == task.id;

    return Row(
      children: [
        Expanded(
          child: TaskRow(
            task: task,
            dragIndex: dragIndex,
            rowIndex: rowIndex,
            visibleIndex: visibleIndex,
            onRangeSelect: onRangeSelect,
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
        ),
        // Pin as Next Action button
        IconButton(
          icon: Icon(
            isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
            size: 16,
            color: isPinned ? AppColors.primary : AppColors.textHint,
          ),
          tooltip: isPinned
              ? 'Unpin Next Action'
              : 'Pin as Next Action',
          onPressed: () {
            if (isPinned) {
              ref
                  .read(projectMutationsProvider.notifier)
                  .unpinNextAction(projectId);
            } else {
              ref
                  .read(projectMutationsProvider.notifier)
                  .pinNextAction(projectId, task.id);
            }
          },
          iconSize: 16,
          padding: const EdgeInsets.all(Spacing.sm),
          constraints: const BoxConstraints(
            minWidth: Spacing.xxl,
            minHeight: Spacing.xxl,
          ),
        ),
      ],
    );
  }
}


