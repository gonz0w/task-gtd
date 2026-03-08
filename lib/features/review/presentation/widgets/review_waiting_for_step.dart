import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/widgets/empty_state.dart';
import 'package:task_gtd/features/review/presentation/providers/review_providers.dart';
import 'package:task_gtd/features/tasks/data/task_repository.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:task_gtd/features/tasks/presentation/providers/section_providers.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';

/// Step 4: Review Waiting For — shows delegated items with age highlighting.
///
/// Watches `waitingForTasksProvider` for live waiting-for list.
/// Actions: "Follow Up" creates inbox task, "Resolve" marks complete.
/// Age highlights: >14 days amber, >30 days coral.
class ReviewWaitingForStep extends ConsumerWidget {
  const ReviewWaitingForStep({
    required this.sessionId,
    super.key,
  });

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waitingAsync = ref.watch(waitingForTasksProvider);
    final isDark = AppColors.isDark(context);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: waitingAsync.when(
        loading: () => const Center(
          key: ValueKey('loading'),
          child: CircularProgressIndicator(),
        ),
        error: (error, _) => Center(
          key: const ValueKey('error'),
          child: Text(
            'Error: $error',
            style: const TextStyle(color: AppColors.overdue),
          ),
        ),
        data: (tasks) {
          if (tasks.isEmpty) {
            return const EmptyStateView(
              key: ValueKey('empty'),
              icon: Icons.hourglass_empty_rounded,
              title: 'Nothing waiting',
              subtitle: "Everything's in your hands.",
            );
          }

          return Column(
            key: ValueKey('waiting-${tasks.length}'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // -- Count badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.md,
                  vertical: Spacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warmAmber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${tasks.length} item${tasks.length == 1 ? '' : 's'} waiting',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ),

              const SizedBox(height: Spacing.md),

              Text(
                'Follow up on delegated items. Has anyone gotten back to you?',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: Spacing.lg),

              // -- Waiting-for list with age highlights
              Expanded(
                child: ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return _WaitingForRow(
                      task: task,
                      isDark: isDark,
                      onFollowUp: () {
                        _createFollowUpTask(ref, task);
                        ref
                            .read(reviewSessionProvider.notifier)
                            .recordItemProcessed(sessionId);
                      },
                      onResolve: () {
                        ref
                            .read(taskMutationsProvider.notifier)
                            .completeTask(task.id);
                        ref
                            .read(reviewSessionProvider.notifier)
                            .recordItemProcessed(sessionId);
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Creates a follow-up inbox task for a waiting-for item.
  void _createFollowUpTask(WidgetRef ref, TaskModel task) {
    final person = task.waitingForPerson ?? 'someone';
    final title = 'Follow up with $person about ${task.title}';
    ref.read(taskRepositoryProvider).createTask(title: title);
  }
}

/// A row displaying a waiting-for item with person, age, and actions.
class _WaitingForRow extends StatelessWidget {
  const _WaitingForRow({
    required this.task,
    required this.isDark,
    required this.onFollowUp,
    required this.onResolve,
  });

  final TaskModel task;
  final bool isDark;
  final VoidCallback onFollowUp;
  final VoidCallback onResolve;

  @override
  Widget build(BuildContext context) {
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final dividerColor = isDark ? AppColors.darkDivider : AppColors.divider;

    final now = DateTime.now();
    final waitDate = task.waitingForDate ?? task.createdAt;
    final ageDays = now.difference(waitDate).inDays;

    // Age color: >30d coral, >14d amber, else muted
    final ageColor = ageDays > 30
        ? AppColors.warmCoral
        : ageDays > 14
            ? AppColors.warning
            : textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.sm,
        vertical: Spacing.sm,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: dividerColor.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: Row(
        children: [
          // Title + person
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 14,
                    color: textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (task.waitingForPerson != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      'Delegated to ${task.waitingForPerson}',
                      style: TextStyle(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Age badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.sm,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: ageColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '${ageDays}d',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: ageColor,
              ),
            ),
          ),

          const SizedBox(width: Spacing.sm),

          // Follow Up button
          Tooltip(
            message: 'Create follow-up task',
            child: IconButton(
              icon: Icon(
                Icons.reply_rounded,
                size: 18,
                color: textSecondary,
              ),
              onPressed: onFollowUp,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: Spacing.xxl,
                minHeight: Spacing.xxl,
              ),
            ),
          ),

          // Resolve button
          Tooltip(
            message: 'Resolve (mark complete)',
            child: IconButton(
              icon: const Icon(
                Icons.check_circle_outline_rounded,
                size: 18,
                color: AppColors.success,
              ),
              onPressed: onResolve,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: Spacing.xxl,
                minHeight: Spacing.xxl,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
