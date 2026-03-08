import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';

/// Horizontal 5-step progress indicator for the review wizard.
///
/// Each circle shows a step number (1-5) with connecting lines between.
/// States: completed (filled warm amber + check), current (warm amber outline),
/// upcoming (muted border + number). Step titles shown when space allows.
class ReviewStepIndicator extends StatelessWidget {
  const ReviewStepIndicator({
    required this.currentStep,
    required this.completedSteps,
    this.onStepTapped,
    this.stepTitles = const [
      'Inbox',
      'Next Actions',
      'Projects',
      'Waiting For',
      'Someday',
    ],
    super.key,
  });

  /// The currently active step index (0-4).
  final int currentStep;

  /// Set of step indices that have been completed.
  final Set<int> completedSteps;

  /// Callback when a completed, current, or next step circle is tapped.
  final ValueChanged<int>? onStepTapped;

  /// Short titles for each step.
  final List<String> stepTitles;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.xl,
        vertical: Spacing.md,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showTitles = constraints.maxWidth > 500;

          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(9, (i) {
              // Even indices are circles, odd indices are connecting lines
              if (i.isEven) {
                final stepIndex = i ~/ 2;
                return _StepCircle(
                  stepIndex: stepIndex,
                  isCompleted: completedSteps.contains(stepIndex),
                  isCurrent: stepIndex == currentStep,
                  showTitle: showTitles,
                  title: stepTitles[stepIndex],
                  isDark: isDark,
                  onTap: onStepTapped != null &&
                          (completedSteps.contains(stepIndex) ||
                              stepIndex <= currentStep + 1)
                      ? () => onStepTapped!(stepIndex)
                      : null,
                );
              } else {
                final lineIndex = i ~/ 2;
                final isCompleted = completedSteps.contains(lineIndex);
                return Expanded(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.symmetric(horizontal: Spacing.xs),
                    color: isCompleted
                        ? AppColors.warmAmber.withValues(alpha: 0.8)
                        : (isDark
                            ? AppColors.darkDivider
                            : AppColors.divider),
                  ),
                );
              }
            }),
          );
        },
      ),
    );
  }
}

/// Individual step circle with number/check icon and optional title.
class _StepCircle extends StatelessWidget {
  const _StepCircle({
    required this.stepIndex,
    required this.isCompleted,
    required this.isCurrent,
    required this.showTitle,
    required this.title,
    required this.isDark,
    this.onTap,
  });

  final int stepIndex;
  final bool isCompleted;
  final bool isCurrent;
  final bool showTitle;
  final String title;
  final bool isDark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final circleColor = isCompleted
        ? AppColors.warmAmber
        : isCurrent
            ? AppColors.warmAmber
            : (isDark ? AppColors.darkDivider : AppColors.divider);

    final textColor = isCompleted || isCurrent
        ? AppColors.surface
        : (isDark ? AppColors.darkTextHint : AppColors.textHint);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted ? AppColors.warmAmber : null,
              border: Border.all(
                color: circleColor,
                width: isCurrent && !isCompleted ? 2 : 1.5,
              ),
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: AppColors.surface,
                    )
                  : Text(
                      '${stepIndex + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isCurrent ? FontWeight.w700 : FontWeight.w500,
                        color: isCurrent
                            ? AppColors.warmAmber
                            : textColor,
                      ),
                    ),
            ),
          ),
          if (showTitle) ...[
            const SizedBox(height: Spacing.xs),
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                color: isCompleted || isCurrent
                    ? (isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary)
                    : (isDark
                        ? AppColors.darkTextHint
                        : AppColors.textHint),
                fontWeight:
                    isCurrent ? FontWeight.w600 : FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
