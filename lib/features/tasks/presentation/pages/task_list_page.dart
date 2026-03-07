import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/capture/domain/token_applicator.dart';
import 'package:task_gtd/features/shell/presentation/pages/shell_page.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/inline_add_task.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/task_creation_form.dart';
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
class TaskListPage extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final taskListAsync = ref.watch(
      taskListProvider(section: section.toLowerCase()),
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
                  section,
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
                    return _EmptyState(section: section);
                  }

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
                      return TaskRow(
                        key: ValueKey(task.id),
                        task: task,
                        dragIndex: index,
                        rowIndex: index,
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
                    .addTask(title);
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

/// Empty state shown when there are no tasks in the section.
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.section});

  final String section;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            size: 48,
            color: AppColors.textHint.withValues(alpha: 0.5),
          ),
          const SizedBox(height: Spacing.lg),
          Text(
            'No tasks yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.isDark(context)
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: Spacing.xs),
          Text(
            'Add a task below to get started',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.isDark(context)
                      ? AppColors.darkTextHint
                      : AppColors.textHint,
                ),
          ),
        ],
      ),
    );
  }
}
