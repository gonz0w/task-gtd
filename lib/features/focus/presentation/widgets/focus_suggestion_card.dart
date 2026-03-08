import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/engage/domain/eisenhower.dart';
import 'package:task_gtd/features/focus/domain/task_suggestion_engine.dart';
import 'package:task_gtd/features/projects/presentation/providers/project_providers.dart';

/// A card displaying a task suggestion with reason tags and start/skip buttons.
///
/// Shows task title, project name (if any), Eisenhower badge, energy indicator,
/// time estimate, and reason tags explaining why the task was suggested.
/// The top/recommended card gets a subtle highlight border.
class FocusSuggestionCard extends ConsumerWidget {
  const FocusSuggestionCard({
    required this.suggestion,
    required this.onSelect,
    required this.onSkip,
    this.isRecommended = false,
    super.key,
  });

  final SuggestedTask suggestion;
  final VoidCallback onSelect;
  final VoidCallback onSkip;
  final bool isRecommended;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final task = suggestion.task;
    final quadrant = Eisenhower.fromString(task.eisenhowerQuadrant);

    // Look up project name if task has a projectId.
    final projectName = task.projectId != null
        ? ref
            .watch(projectDetailProvider(task.projectId!))
            .asData
            ?.value
            ?.name
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.sm),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isRecommended
              ? AppColors.warmAmber.withValues(alpha: 0.5)
              : (isDark ? AppColors.darkBorder : AppColors.border),
          width: isRecommended ? 1.5 : 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Recommended label
            if (isRecommended)
              const Padding(
                padding: EdgeInsets.only(bottom: Spacing.xs),
                child: Text(
                  'Recommended',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.warmAmber,
                  ),
                ),
              ),

            // Title row with Eisenhower badge
            Row(
              children: [
                // Eisenhower dot
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.eisenhower(
                      context,
                      Eisenhower.values.indexOf(quadrant) + 1,
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: Spacing.sm),
                // Task title
                Expanded(
                  child: Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: Spacing.xs),

            // Project name + time estimate row
            Row(
              children: [
                if (projectName != null) ...[
                  Icon(
                    Icons.folder_outlined,
                    size: 13,
                    color: isDark
                        ? AppColors.darkTextHint
                        : AppColors.textHint,
                  ),
                  const SizedBox(width: Spacing.xs),
                  Text(
                    projectName,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: Spacing.md),
                ],
                if (task.estimatedMinutes != null) ...[
                  Icon(
                    Icons.timer_outlined,
                    size: 13,
                    color: isDark
                        ? AppColors.darkTextHint
                        : AppColors.textHint,
                  ),
                  const SizedBox(width: Spacing.xs),
                  Text(
                    '${task.estimatedMinutes}m',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
                if (task.energyLevel != null) ...[
                  const SizedBox(width: Spacing.md),
                  Icon(
                    Icons.bolt_rounded,
                    size: 13,
                    color: isDark
                        ? AppColors.darkTextHint
                        : AppColors.textHint,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    task.energyLevel!,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),

            // Reason tags
            if (suggestion.reasons.isNotEmpty) ...[
              const SizedBox(height: Spacing.sm),
              Wrap(
                spacing: Spacing.xs,
                runSpacing: Spacing.xs,
                children: suggestion.reasons.map((reason) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.sm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warmAmber.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      reason,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.warmAmberLight
                            : AppColors.warmAmberDark,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],

            const SizedBox(height: Spacing.md),

            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    foregroundColor: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.md,
                      vertical: Spacing.sm,
                    ),
                  ),
                  child: const Text('Not now'),
                ),
                const SizedBox(width: Spacing.sm),
                FilledButton(
                  onPressed: onSelect,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.warmAmber,
                    foregroundColor: AppColors.surface,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.lg,
                      vertical: Spacing.sm,
                    ),
                  ),
                  child: const Text('Start with this'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
