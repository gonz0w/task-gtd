import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/motion.dart';

/// Wraps content with a cross-fade transition keyed by [filterKey].
///
/// When [filterKey] changes (e.g., energy/time filter state changes),
/// the old content fades out and new content fades in over 200ms.
/// Respects [shouldReduceMotion] — skips animation when accessibility
/// reduce-motion is enabled.
class FilterTransitionWrapper extends StatelessWidget {
  const FilterTransitionWrapper({
    required this.filterKey,
    required this.child,
    super.key,
  });

  /// Composite string that changes when any filter changes.
  /// Built from energy selection + time threshold + include-unset toggles.
  final String filterKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (shouldReduceMotion(context)) {
      return child;
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: KeyedSubtree(
        key: ValueKey(filterKey),
        child: child,
      ),
    );
  }
}
