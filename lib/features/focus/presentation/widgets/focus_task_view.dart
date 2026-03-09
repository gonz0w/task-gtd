import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/engage/domain/eisenhower.dart';
import 'package:task_gtd/features/focus/domain/focus_session_model.dart';
import 'package:task_gtd/features/focus/presentation/providers/focus_session_providers.dart';
import 'package:task_gtd/features/focus/presentation/widgets/focus_suggestion_card.dart';
import 'package:task_gtd/features/projects/presentation/providers/project_providers.dart';
import 'package:task_gtd/features/tasks/domain/subtask_model.dart';
import 'package:task_gtd/features/tasks/presentation/providers/subtask_provider.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_detail_provider.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/subtask_list.dart';

/// Single-task focused view for the active focus session.
///
/// Displays:
/// - Task title (large, prominent — this is the focus)
/// - Project name if projectId is non-null
/// - Eisenhower priority badge (small colored dot + label)
/// - Subtask checklist (reuses [SubtaskList] widget)
/// - Collapsible notes section
/// - "Swap task" button to switch to a different task
/// - Session progress counter ("Task N of M")
///
/// Distinct visual: slightly calmer surface background.
class FocusTaskView extends ConsumerWidget {
  const FocusTaskView({
    required this.taskId,
    required this.session,
    super.key,
  });

  final String taskId;
  final FocusSessionState session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final taskAsync = ref.watch(taskDetailProvider(taskId));
    final subtasksAsync = ref.watch(subtaskListProvider(taskId));

    return taskAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (task) {
        if (task == null) {
          return const Center(child: Text('Task not found'));
        }

        final quadrant = Eisenhower.fromString(task.eisenhowerQuadrant);

        // Look up project name
        final projectName = task.projectId != null
            ? ref
                .watch(projectDetailProvider(task.projectId!))
                .asData
                ?.value
                ?.name
            : null;

        // Task history count for progress display
        final taskCount = session.taskHistory.length;

        return Container(
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkBackground
                : AppColors.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Spacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Session progress
                Row(
                  children: [
                    Text(
                      'Task $taskCount',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextHint
                            : AppColors.textHint,
                      ),
                    ),
                    const Spacer(),
                    // Swap task button
                    TextButton.icon(
                      onPressed: () =>
                          _showTaskSwapPicker(context, ref),
                      icon: Icon(
                        Icons.swap_horiz_rounded,
                        size: 16,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                      ),
                      label: Text(
                        'Swap task',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spacing.sm,
                          vertical: Spacing.xs,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Spacing.md),

                // Task title (large, prominent)
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: Spacing.sm),

                // Project name + priority badge row
                Row(
                  children: [
                    // Eisenhower badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.eisenhower(
                          context,
                          Eisenhower.values.indexOf(quadrant) + 1,
                        ).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: AppColors.eisenhower(
                                context,
                                Eisenhower.values.indexOf(quadrant) + 1,
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: Spacing.xs),
                          Text(
                            quadrant.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.eisenhower(
                                context,
                                Eisenhower.values.indexOf(quadrant) + 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (projectName != null) ...[
                      const SizedBox(width: Spacing.md),
                      Icon(
                        Icons.folder_outlined,
                        size: 14,
                        color: isDark
                            ? AppColors.darkTextHint
                            : AppColors.textHint,
                      ),
                      const SizedBox(width: Spacing.xs),
                      Flexible(
                        child: Text(
                          projectName,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.textSecondary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: Spacing.xl),

                // Subtask checklist
                subtasksAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (subtasks) {
                    if (subtasks.isEmpty) return const SizedBox.shrink();
                    return _FocusSubtaskList(
                      taskId: taskId,
                      subtasks: subtasks,
                      onSubtaskChecked: () {
                        ref
                            .read(focusSessionProvider.notifier)
                            .incrementSubtaskCount();
                      },
                    );
                  },
                ),

                // Collapsible notes section
                if (task.notes.isNotEmpty) ...[
                  const SizedBox(height: Spacing.lg),
                  ExpansionTile(
                    title: Text(
                      'Notes',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                      ),
                    ),
                    tilePadding: EdgeInsets.zero,
                    childrenPadding:
                        const EdgeInsets.only(bottom: Spacing.md),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          task.notes,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _showTaskSwapPicker(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final suggestions = ref.read(focusSuggestionsProvider);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor:
          isDark ? AppColors.darkSurface : AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Switch to a different task',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: Spacing.md),
              if (suggestions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: Spacing.xl,
                  ),
                  child: Center(
                    child: Text(
                      'No other tasks available',
                      style: TextStyle(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                )
              else
                ...suggestions.take(5).map((suggestion) {
                  return FocusSuggestionCard(
                    suggestion: suggestion,
                    onSelect: () {
                      Navigator.of(ctx).pop();
                      ref
                          .read(focusSessionProvider.notifier)
                          .selectTask(
                            suggestion.task.id,
                            suggestion.task.title,
                            estimatedMinutes:
                                suggestion.task.estimatedMinutes,
                          );
                    },
                    onSkip: () {}, // No skip in swap picker
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

/// Wraps the standard [SubtaskList] widget with focus-mode subtask
/// check-off tracking.
class _FocusSubtaskList extends ConsumerWidget {
  const _FocusSubtaskList({
    required this.taskId,
    required this.subtasks,
    required this.onSubtaskChecked,
  });

  final String taskId;
  final List<SubtaskModel> subtasks;
  final VoidCallback onSubtaskChecked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch for changes to detect newly checked subtasks
    ref.listen<AsyncValue<List<SubtaskModel>>>(
      subtaskListProvider(taskId),
      (prev, next) {
        final prevCompleted = prev?.asData?.value
                .where((s) => s.isCompleted)
                .length ??
            0;
        final nextCompleted = next.asData?.value
                .where((s) => s.isCompleted)
                .length ??
            0;
        if (nextCompleted > prevCompleted) {
          onSubtaskChecked();
        }
      },
    );

    return SubtaskList(
      taskId: taskId,
      subtasks: subtasks,
    );
  }
}
