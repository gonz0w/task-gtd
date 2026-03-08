import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/review/domain/review_step.dart';

/// Wrapper widget providing consistent layout for each review step's content.
///
/// Layout: Step title (titleLarge), step description (bodyMedium, muted),
/// then the child content (Expanded), then a bottom bar with "Mark Complete"
/// button and step N of 5 text.
class ReviewStepContent extends StatelessWidget {
  const ReviewStepContent({
    required this.step,
    required this.isComplete,
    required this.onMarkComplete,
    required this.child,
    this.headerBadge,
    super.key,
  });

  /// The review step this content belongs to.
  final ReviewStep step;

  /// Whether this step has been marked complete.
  final bool isComplete;

  /// Callback to mark this step as complete.
  final VoidCallback onMarkComplete;

  /// The step's actual content widget.
  final Widget child;

  /// Optional badge widget shown right-aligned in the header row (e.g. count pill).
  final Widget? headerBadge;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: Spacing.lg),

          // -- Step title + optional badge
          Row(
            children: [
              Icon(
                step.icon,
                size: 24,
                color: AppColors.warmAmber,
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Text(
                  step.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              if (headerBadge != null) headerBadge!,
            ],
          ),

          const SizedBox(height: Spacing.xs),

          // -- Step description
          Text(
            step.description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: textSecondary,
                ),
          ),

          const SizedBox(height: Spacing.lg),

          // -- Step content
          Expanded(child: child),

          // -- Bottom bar
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Spacing.md),
            child: Row(
              children: [
                // Step counter
                Text(
                  'Step ${step.index + 1} of ${ReviewStep.values.length}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.darkTextHint
                            : AppColors.textHint,
                      ),
                ),

                const Spacer(),

                // Complete button or completed chip
                if (isComplete)
                  _CompletedChip(isDark: isDark)
                else
                  _CompleteButton(onPressed: onMarkComplete),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Completed" chip shown when a step is already done.
class _CompletedChip extends StatelessWidget {
  const _CompletedChip({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 16,
            color: AppColors.success,
          ),
          SizedBox(width: Spacing.xs),
          Text(
            'Completed',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }
}

/// Warm "Mark Complete" button with brief check animation.
class _CompleteButton extends StatefulWidget {
  const _CompleteButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_CompleteButton> createState() => _CompleteButtonState();
}

class _CompleteButtonState extends State<_CompleteButton> {
  bool _justCompleted = false;

  void _handlePress() {
    setState(() => _justCompleted = true);
    widget.onPressed();
    // Reset after animation so the button reappears if the step is revisited.
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _justCompleted = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_justCompleted) {
      return const Icon(
        Icons.check_circle_rounded,
        color: AppColors.success,
        size: 28,
      )
          .animate()
          .fadeIn(duration: 200.ms, curve: Curves.easeOut)
          .scale(
            begin: const Offset(0.6, 0.6),
            end: const Offset(1, 1),
            duration: 200.ms,
            curve: Curves.easeOut,
          );
    }

    return ElevatedButton.icon(
      onPressed: _handlePress,
      icon: const Icon(Icons.check_rounded, size: 18),
      label: const Text('Mark Complete'),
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
    );
  }
}
