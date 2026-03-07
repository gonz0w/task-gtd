import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/shell/presentation/pages/shell_page.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:task_gtd/features/tasks/presentation/providers/section_providers.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';

/// Logbook page showing completed tasks grouped by completion date.
///
/// Date groups: Today, Yesterday, This Week, Last Week, then monthly headers
/// (e.g., "February 2026", "January 2026"). Most recent first.
///
/// Tapping the checkbox uncompletes a task — it returns to its original list
/// (status and projectId are preserved).
class LogbookPage extends ConsumerStatefulWidget {
  const LogbookPage({super.key});

  @override
  ConsumerState<LogbookPage> createState() => _LogbookPageState();
}

class _LogbookPageState extends ConsumerState<LogbookPage> {
  bool _hasAnimated = false;

  @override
  Widget build(BuildContext context) {
    final completedAsync = ref.watch(completedTasksProvider);

    return Column(
      children: [
        // ── Section Header ──────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.xl, Spacing.xl, Spacing.xl, Spacing.sm),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Logbook',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),

        // ── Task List ───────────────────────────────────────
        Expanded(
          child: completedAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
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
                return _EmptyState();
              }

              final shouldAnimate = !_hasAnimated;
              if (shouldAnimate) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _hasAnimated = true;
                });
              }

              final groups = _groupByDate(tasks);
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: Spacing.xl),
                itemCount: groups.length,
                itemBuilder: (context, index) {
                  final group = groups[index];
                  final dateGroup = _DateGroup(
                    label: group.label,
                    tasks: group.tasks,
                    onUncomplete: (taskId) {
                      ref
                          .read(taskMutationsProvider.notifier)
                          .uncompleteTask(taskId);
                    },
                    onTap: (taskId) {
                      ref
                          .read(selectedTaskIdProvider.notifier)
                          .select(taskId);
                    },
                  );

                  if (shouldAnimate && index < 10) {
                    return dateGroup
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
                  return dateGroup;
                },
              );
            },
          ),
        ),
      ],
    );
  }

  /// Groups tasks by completion date into labeled sections.
  List<_TaskDateGroup> _groupByDate(List<TaskModel> tasks) {
    final groups = <String, List<TaskModel>>{};
    final groupOrder = <String>[];

    for (final task in tasks) {
      final label = _dateGroupLabel(task.completedAt ?? task.createdAt);
      if (!groups.containsKey(label)) {
        groups[label] = [];
        groupOrder.add(label);
      }
      groups[label]!.add(task);
    }

    return groupOrder
        .map((label) => _TaskDateGroup(label: label, tasks: groups[label]!))
        .toList();
  }

  /// Computes a human-readable date group label for a given date.
  static String _dateGroupLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(dateDay).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';

    // This Week: Monday through today (if diff < 7 and same ISO week)
    final todayWeekday = today.weekday; // Monday=1, Sunday=7
    final weekStart = today.subtract(Duration(days: todayWeekday - 1));
    if (!dateDay.isBefore(weekStart) && diff > 1) {
      return 'This Week';
    }

    // Last Week
    final lastWeekStart = weekStart.subtract(const Duration(days: 7));
    if (!dateDay.isBefore(lastWeekStart) && dateDay.isBefore(weekStart)) {
      return 'Last Week';
    }

    // Monthly headers for older dates
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}

/// A group of tasks under a date label header.
class _TaskDateGroup {
  const _TaskDateGroup({required this.label, required this.tasks});
  final String label;
  final List<TaskModel> tasks;
}

/// A date group section with sticky header and task rows.
class _DateGroup extends StatelessWidget {
  const _DateGroup({
    required this.label,
    required this.tasks,
    required this.onUncomplete,
    required this.onTap,
  });

  final String label;
  final List<TaskModel> tasks;
  final ValueChanged<String> onUncomplete;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Date header ─────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.xl, Spacing.lg, Spacing.xl, Spacing.sm),
          child: Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.isDark(context)
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),

        // ── Task rows ───────────────────────────────────────
        ...tasks.map(
          (task) => _LogbookTaskRow(
            task: task,
            onUncomplete: () => onUncomplete(task.id),
            onTap: () => onTap(task.id),
          ),
        ),

        // ── Divider ─────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.xl),
          child: Divider(
            color: (AppColors.isDark(context)
                    ? AppColors.darkDivider
                    : AppColors.divider)
                .withValues(alpha: 0.5),
            height: 1,
          ),
        ),
      ],
    );
  }
}

/// A task row in the Logbook view.
///
/// Shows: checked checkbox (strikethrough title) | project chip | completion date.
/// Tapping checkbox uncompletes the task, restoring it to its original list.
class _LogbookTaskRow extends StatelessWidget {
  const _LogbookTaskRow({
    required this.task,
    required this.onUncomplete,
    required this.onTap,
  });

  final TaskModel task;
  final VoidCallback onUncomplete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: Spacing.sm),
        child: Row(
          children: [
            // ── Checkbox (checked) ────────────────────────────
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: true,
                onChanged: (_) => onUncomplete(),
              ),
            ),
            const SizedBox(width: Spacing.md),

            // ── Title (strikethrough) + project chip ──────────
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      task.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.isDark(context)
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                        decoration: TextDecoration.lineThrough,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (task.projectId != null) ...[
                    const SizedBox(width: Spacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.sm,
                        vertical: Spacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sidebarBg(context),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Project',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.isDark(context)
                              ? AppColors.darkTextHint
                              : AppColors.textHint,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // ── Completion date ───────────────────────────────
            if (task.completedAt != null)
              Padding(
                padding: const EdgeInsets.only(left: Spacing.sm),
                child: Text(
                  _formatCompletionDate(task.completedAt!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.isDark(context)
                        ? AppColors.darkTextHint
                        : AppColors.textHint,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _formatCompletionDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(dateDay).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}

/// Empty state for the Logbook.
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.menu_book_rounded,
            size: 48,
            color: AppColors.textHint.withValues(alpha: 0.5),
          ),
          const SizedBox(height: Spacing.lg),
          Text(
            'No completed tasks yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: Spacing.xs),
          Text(
            "Complete some tasks and they'll appear here.",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textHint,
                ),
          ),
        ],
      ),
    );
  }
}
