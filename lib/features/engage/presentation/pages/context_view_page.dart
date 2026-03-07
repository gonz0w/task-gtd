import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/contexts/presentation/providers/context_providers.dart';
import 'package:task_gtd/features/engage/presentation/providers/engage_providers.dart';
import 'package:task_gtd/features/projects/presentation/providers/project_providers.dart';
import 'package:task_gtd/features/shell/presentation/pages/shell_page.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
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
class ContextViewPage extends ConsumerWidget {
  const ContextViewPage({required this.contextId, super.key});

  /// The ID of the context to filter tasks by.
  final String contextId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(contextTasksProvider(contextId));
    final contextsAsync = ref.watch(contextListProvider);
    final projectsAsync = ref.watch(projectListProvider);

    // Resolve context name for the page title
    final contextName = contextsAsync.when(
      data: (contexts) {
        final match = contexts.where((c) => c.id == contextId);
        if (match.isNotEmpty) return '@${match.first.name}';
        return '@context';
      },
      loading: () => '@...',
      error: (_, __) => '@context',
    );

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

        // -- Task List ------------------------------------------------
        Expanded(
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
                return _ContextEmptyState(contextName: contextName);
              }

              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 72),
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return _ContextTaskRow(
                    task: task,
                    rowIndex: index,
                    projectName: task.projectId != null
                        ? projectNames[task.projectId!]
                        : null,
                    ref: ref,
                  );
                },
              );
            },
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
  });

  final TaskModel task;
  final String? projectName;
  final WidgetRef ref;
  final int rowIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TaskRow(
          task: task,
          rowIndex: rowIndex,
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

/// Empty state for the context view when no tasks match the context.
class _ContextEmptyState extends StatelessWidget {
  const _ContextEmptyState({required this.contextName});

  final String contextName;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.place_rounded,
            size: 48,
            color: AppColors.textHint.withValues(alpha: 0.5),
          ),
          const SizedBox(height: Spacing.lg),
          Text(
            'No tasks in this context',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: Spacing.xs),
          Text(
            'Assign tasks to $contextName to see them here',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textHint,
                ),
          ),
        ],
      ),
    );
  }
}
