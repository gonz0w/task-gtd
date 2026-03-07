import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:task_gtd/core/theme/colors.dart';

/// Celebration state shown when the inbox is empty.
///
/// Per CONTEXT.md: "Celebration state on Inbox Zero — satisfying visual
/// moment (illustration, checkmark animation), then auto-navigate back
/// to previous view."
///
/// Uses pure Flutter animations: AnimatedScale + AnimatedOpacity for
/// a Lottie-like checkmark scale-up effect. After 2.5 seconds,
/// auto-navigates back via GoRouter.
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
    return Center(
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

          const SizedBox(height: 24),

          // ── Celebration text ───────────────────────────────
          FadeTransition(
            opacity: _opacityAnimation,
            child: Text(
              'Inbox Zero!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),

          const SizedBox(height: 8),

          FadeTransition(
            opacity: _opacityAnimation,
            child: const Text(
              'All clear! Everything has been processed.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
