import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/widgets/empty_state.dart';
import 'package:task_gtd/features/review/presentation/providers/review_providers.dart';
import 'package:task_gtd/features/shell/presentation/pages/shell_page.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';

/// Step 2: Review Next Actions — shows next action tasks for review.
///
/// Watches `taskListProvider(section: 'next_action')` for live data.
/// Users review each action: is it still relevant? Still the right next step?
/// Actions: complete, defer to someday, or delete via existing TaskRow actions.
class ReviewNextActionsStep extends ConsumerWidget {
  const ReviewNextActionsStep({
    required this.sessionId,
    super.key,
  });

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nextActionsAsync = ref.watch(
      taskListProvider(section: 'next_action'),
    );
    final isDark = AppColors.isDark(context);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: nextActionsAsync.when(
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
              icon: Icons.playlist_play_rounded,
              title: 'No next actions',
              subtitle: 'Add actions from your projects.',
            );
          }

          return Column(
            key: ValueKey('next-${tasks.length}'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // -- Count + instruction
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
                  '${tasks.length} next action${tasks.length == 1 ? '' : 's'}',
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
                'Review each next action. Is it still relevant? '
                'Still the right next step?',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: Spacing.lg),

              // -- Task list with actions
              Expanded(
                child: ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return _NextActionRow(
                      title: task.title,
                      isDark: isDark,
                      onComplete: () {
                        ref
                            .read(taskMutationsProvider.notifier)
                            .completeTask(task.id);
                        ref
                            .read(reviewSessionProvider.notifier)
                            .recordItemProcessed(sessionId);
                      },
                      onDefer: () {
                        ref
                            .read(taskMutationsProvider.notifier)
                            .updateTaskStatus(task.id, 'someday');
                        ref
                            .read(reviewSessionProvider.notifier)
                            .recordTaskMoved(sessionId);
                      },
                      onTap: () {
                        ref
                            .read(selectedTaskIdProvider.notifier)
                            .select(task.id);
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
}

/// A row displaying a next action with complete and defer buttons.
class _NextActionRow extends StatelessWidget {
  const _NextActionRow({
    required this.title,
    required this.isDark,
    required this.onComplete,
    required this.onDefer,
    required this.onTap,
  });

  final String title;
  final bool isDark;
  final VoidCallback onComplete;
  final VoidCallback onDefer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final dividerColor = isDark ? AppColors.darkDivider : AppColors.divider;

    return InkWell(
      onTap: onTap,
      child: Container(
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
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Complete button
            Tooltip(
              message: 'Mark complete',
              child: IconButton(
                icon: const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 18,
                  color: AppColors.success,
                ),
                onPressed: onComplete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: Spacing.xxl,
                  minHeight: Spacing.xxl,
                ),
              ),
            ),
            // Defer to someday button
            Tooltip(
              message: 'Defer to Someday',
              child: IconButton(
                icon: Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 18,
                  color: textSecondary,
                ),
                onPressed: onDefer,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: Spacing.xxl,
                  minHeight: Spacing.xxl,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
