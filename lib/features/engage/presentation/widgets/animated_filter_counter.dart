import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';

/// Animated "X of Y shown" counter for filtered task views.
///
/// Cross-fades between old and new text when [shown] or [total] changes.
/// Auto-hides (renders SizedBox.shrink) when shown >= total (no filter active).
/// Shows optional [hiddenHint] parenthetical (e.g., "5 unestimated hidden").
class AnimatedFilterCounter extends StatelessWidget {
  const AnimatedFilterCounter({
    required this.shown,
    required this.total,
    this.hiddenHint,
    super.key,
  });

  final int shown;
  final int total;
  final String? hiddenHint;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    if (shown >= total) return const SizedBox.shrink();

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Row(
        key: ValueKey('$shown-$total-$hiddenHint'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$shown of $total shown',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
          if (hiddenHint != null) ...[
            const SizedBox(width: Spacing.xs),
            Text(
              '($hiddenHint)',
              style: TextStyle(
                fontSize: 11,
                color: isDark ? AppColors.darkTextHint : AppColors.textHint,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
