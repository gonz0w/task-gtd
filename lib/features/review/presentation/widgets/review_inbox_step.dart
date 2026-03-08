import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/widgets/empty_state.dart';
import 'package:task_gtd/features/review/presentation/providers/review_providers.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';

/// Step 1: Empty Inbox — shows inbox task count and links to Clarify.
///
/// Watches `taskListProvider(section: 'inbox')` for live inbox count.
/// When inbox is empty, shows "Inbox Zero" celebration message.
/// When items remain, shows count and a "Go to Clarify" button.
class ReviewInboxStep extends ConsumerWidget {
  const ReviewInboxStep({
    required this.sessionId,
    super.key,
  });

  /// The active review session ID for recording actions.
  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inboxAsync = ref.watch(taskListProvider());
    final isDark = AppColors.isDark(context);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: inboxAsync.when(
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
              icon: Icons.inbox_rounded,
              title: 'Inbox Zero!',
              subtitle: 'All items have been processed.',
            );
          }

          return Column(
            key: ValueKey('inbox-${tasks.length}'),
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
                  '${tasks.length} item${tasks.length == 1 ? '' : 's'} in inbox',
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

              // -- Instruction text
              Text(
                'Process each inbox item through the Clarify flow. '
                'Ask: "Is it actionable?" then route accordingly.',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: Spacing.lg),

              // -- Go to Clarify button
              ElevatedButton.icon(
                onPressed: () {
                  ref
                      .read(reviewSessionProvider.notifier)
                      .recordItemProcessed(sessionId);
                  context.go('/clarify');
                },
                icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
                label: const Text('Go to Clarify'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.warmAmber,
                  foregroundColor: AppColors.surface,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: Spacing.lg,
                    vertical: Spacing.sm,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: Spacing.lg),

              // -- Task list preview
              Expanded(
                child: ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: Spacing.xs,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.circle,
                            size: 6,
                            color: isDark
                                ? AppColors.darkTextHint
                                : AppColors.textHint,
                          ),
                          const SizedBox(width: Spacing.sm),
                          Expanded(
                            child: Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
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
