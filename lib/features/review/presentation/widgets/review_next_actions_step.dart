import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/widgets/empty_state.dart';
import 'package:task_gtd/features/engage/domain/eisenhower.dart';
import 'package:task_gtd/features/habits/presentation/widgets/habit_review_widget.dart';
import 'package:task_gtd/features/review/presentation/providers/review_providers.dart';
import 'package:task_gtd/features/shell/presentation/pages/shell_page.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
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

          // Group tasks by Eisenhower quadrant
          final grouped = <Eisenhower, List<TaskModel>>{};
          for (final task in tasks) {
            final q = Eisenhower.fromString(task.eisenhowerQuadrant);
            (grouped[q] ??= []).add(task);
          }

          // Display order: Q1 (Do First) → Q2 (Schedule) → Q3 (Delegate) → Q4 (Drop)
          final orderedQuadrants = Eisenhower.values
              .where((q) => grouped.containsKey(q))
              .toList();

          return Column(
            key: ValueKey('next-${tasks.length}'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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

              // -- Task list grouped by Eisenhower quadrant
              Expanded(
                child: ListView(
                  children: [
                    // Habit streak health section (collapsible)
                    const HabitReviewWidget(),
                    const SizedBox(height: Spacing.sm),
                    for (final quadrant in orderedQuadrants) ...[
                      _EisenhowerGroupHeader(
                        quadrant: quadrant,
                        count: grouped[quadrant]!.length,
                        isDark: isDark,
                      ),
                      for (final task in grouped[quadrant]!)
                        _NextActionRow(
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
                        ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Section header for Eisenhower quadrant grouping.
class _EisenhowerGroupHeader extends StatelessWidget {
  const _EisenhowerGroupHeader({
    required this.quadrant,
    required this.count,
    required this.isDark,
  });

  final Eisenhower quadrant;
  final int count;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: Spacing.md,
        bottom: Spacing.xs,
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: quadrant.color,
            ),
          ),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: Text(
              quadrant.label.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.sm,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: quadrant.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: quadrant.color,
              ),
            ),
          ),
        ],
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
