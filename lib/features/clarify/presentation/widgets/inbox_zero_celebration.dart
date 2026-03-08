import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/widgets/celebration_overlay.dart';

/// Celebration state shown when the inbox is empty.
///
/// Per CONTEXT.md: "Celebration state on Inbox Zero — satisfying visual
/// moment (illustration, checkmark animation), then auto-navigate back
/// to previous view."
///
/// Wraps the celebration content in a [CelebrationOverlay] at tier 1
/// (subtle) for a warm glow pulse effect. Retains the existing animated
/// checkmark (ScaleTransition + elasticOut) and auto-navigates back
/// to the today view after 2.5 seconds.
class InboxZeroCelebration extends StatefulWidget {
  const InboxZeroCelebration({super.key});

  @override
  State<InboxZeroCelebration> createState() => _InboxZeroCelebrationState();
}

class _InboxZeroCelebrationState extends State<InboxZeroCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Scale up from 0 to 1 with an elastic curve
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    // Fade in during first half
    _opacityAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.5, curve: Curves.easeIn),
    );

    // Start the animation
    _controller.forward();

    // Auto-navigate back after 2.5 seconds
    Future<void>.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        context.go('/today');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CelebrationOverlay(
      tier: CelebrationTier.subtle,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Animated checkmark ─────────────────────────────
            ScaleTransition(
              scale: _scaleAnimation,
              child: FadeTransition(
                opacity: _opacityAnimation,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 56,
                    color: AppColors.success,
                  ),
                ),
              ),
            ),

            const SizedBox(height: Spacing.xl),

            // ── Celebration text ───────────────────────────────
            FadeTransition(
              opacity: _opacityAnimation,
              child: Text(
                'Inbox Zero!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.isDark(context)
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),

            const SizedBox(height: Spacing.sm),

            FadeTransition(
              opacity: _opacityAnimation,
              child: Text(
                'All clear! Everything has been processed.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.isDark(context)
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
