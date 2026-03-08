import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/widgets/empty_state.dart';
import 'package:task_gtd/features/review/presentation/providers/review_providers.dart';
import 'package:task_gtd/features/tasks/presentation/providers/section_providers.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';

/// Step 5: Review Someday/Maybe — promote or remove stale items.
///
/// Watches `somedayTasksProvider` for live someday list.
/// Actions: promote to next action or delete.
/// Calls reviewSession.notifier.recordTaskMoved() on promotions.
class ReviewSomedayStep extends ConsumerWidget {
  const ReviewSomedayStep({
    required this.sessionId,
    super.key,
  });

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final somedayAsync = ref.watch(somedayTasksProvider);
    final isDark = AppColors.isDark(context);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: somedayAsync.when(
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
              icon: Icons.lightbulb_outline_rounded,
              title: 'No someday items',
              subtitle: 'Capture ideas for things you might do later.',
            );
          }

          return Column(
            key: ValueKey('someday-${tasks.length}'),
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
                  '${tasks.length} someday/maybe item${tasks.length == 1 ? '' : 's'}',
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
                'Promote items that are now relevant. '
                'Remove items that no longer interest you.',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: Spacing.lg),

              // -- Someday list with actions
              Expanded(
                child: ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return _SomedayRow(
                      title: task.title,
                      notes: task.notes,
                      isDark: isDark,
                      onPromote: () {
                        ref
                            .read(taskMutationsProvider.notifier)
                            .updateTaskStatus(task.id, 'next_action');
                        ref
                            .read(reviewSessionProvider.notifier)
                            .recordTaskMoved(sessionId);
                      },
                      onDelete: () {
                        ref
                            .read(taskMutationsProvider.notifier)
                            .deleteTask(task.id);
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
}

/// A row displaying a someday item with promote and delete actions.
class _SomedayRow extends StatelessWidget {
  const _SomedayRow({
    required this.title,
    required this.notes,
    required this.isDark,
    required this.onPromote,
    required this.onDelete,
  });

  final String title;
  final String notes;
  final bool isDark;
  final VoidCallback onPromote;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final textHint = isDark ? AppColors.darkTextHint : AppColors.textHint;
    final dividerColor = isDark ? AppColors.darkDivider : AppColors.divider;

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
          // Lightbulb icon
          Icon(
            Icons.lightbulb_outline_rounded,
            size: 18,
            color: textHint.withValues(alpha: 0.7),
          ),
          const SizedBox(width: Spacing.sm),

          // Title + notes preview
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (notes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      notes,
                      style: TextStyle(
                        fontSize: 12,
                        color: textHint,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),

          // Promote to next action
          Tooltip(
            message: 'Promote to Next Action',
            child: IconButton(
              icon: Icon(
                Icons.arrow_upward_rounded,
                size: 18,
                color: textSecondary,
              ),
              onPressed: onPromote,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: Spacing.xxl,
                minHeight: Spacing.xxl,
              ),
            ),
          ),

          // Delete
          Tooltip(
            message: 'Remove',
            child: IconButton(
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: textHint,
              ),
              onPressed: onDelete,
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
