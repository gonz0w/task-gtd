import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';

/// Tiered celebration intensity for milestone moments.
///
/// - [subtle] — Inbox zero: warm glow pulse (~5% opacity, 500ms)
/// - [medium] — Project complete: slightly more intense glow (~8% opacity, 700ms)
/// - [grand] — Weekly review complete: glow + confetti burst (Phase 8 triggers)
enum CelebrationTier { subtle, medium, grand }

/// A reusable celebration overlay that plays tiered effects over [child].
///
/// Per CONTEXT.md: "Subtle full-view overlay — a very faint warm pulse/glow
/// washes over the entire view briefly (~500ms) before settling into the
/// empty state. Noticeable but not disruptive."
///
/// Respects system reduce-motion setting via
/// [MediaQueryData.disableAnimations]. When reduce-motion is active, the
/// celebration is skipped entirely and only the [child] is shown.
///
/// Usage:
/// ```dart
/// CelebrationOverlay(
///   tier: CelebrationTier.subtle,
///   onComplete: () => context.go('/today'),
///   child: Text('Inbox Zero!'),
/// )
/// ```
class CelebrationOverlay extends StatefulWidget {
  const CelebrationOverlay({
    required this.tier,
    required this.child,
    this.onComplete,
    super.key,
  });

  /// The celebration intensity tier.
  final CelebrationTier tier;

  /// The content beneath the overlay.
  final Widget child;

  /// Called when the celebration animation finishes.
  final VoidCallback? onComplete;

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;
  late final Animation<double> _glowAnimation;
  ConfettiController? _confettiController;

  @override
  void initState() {
    super.initState();

    final glowDuration = switch (widget.tier) {
      CelebrationTier.subtle => const Duration(milliseconds: 500),
      CelebrationTier.medium => const Duration(milliseconds: 700),
      CelebrationTier.grand => const Duration(milliseconds: 800),
    };

    _glowController = AnimationController(
      vsync: this,
      duration: glowDuration,
    );

    // Glow fades in then out (0 → peak → 0)
    _glowAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0, end: 1).chain(CurveTween(curve: Curves.easeIn)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1, end: 0).chain(CurveTween(curve: Curves.easeOut)),
        weight: 60,
      ),
    ]).animate(_glowController);

    // Set up confetti for grand tier
    if (widget.tier == CelebrationTier.grand) {
      _confettiController = ConfettiController(
        duration: const Duration(milliseconds: 300),
      );
    }

    // Start celebrations after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startCelebration();
    });
  }

  void _startCelebration() {
    if (!mounted) return;

    // Respect reduce-motion preference
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion) {
      // Skip animation, fire completion immediately
      Future<void>.delayed(const Duration(milliseconds: 100), () {
        if (mounted) widget.onComplete?.call();
      });
      return;
    }

    _glowController.forward();

    // Fire confetti for grand tier
    _confettiController?.play();

    // Fire onComplete after the full celebration settles
    final completionDelay = switch (widget.tier) {
      CelebrationTier.subtle => const Duration(milliseconds: 800),
      CelebrationTier.medium => const Duration(milliseconds: 1000),
      CelebrationTier.grand => const Duration(milliseconds: 2500),
    };

    Future<void>.delayed(completionDelay, () {
      if (mounted) widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _glowController.dispose();
    _confettiController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glowAlpha = switch (widget.tier) {
      CelebrationTier.subtle => 0.05,
      CelebrationTier.medium => 0.08,
      CelebrationTier.grand => 0.10,
    };

    return Stack(
      children: [
        // ── Child content beneath ─────────────────────────────
        widget.child,

        // ── Warm glow overlay ─────────────────────────────────
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _glowAnimation,
              builder: (context, _) {
                return Container(
                  decoration: BoxDecoration(
                    color: AppColors.warmAmber.withValues(
                      alpha: _glowAnimation.value * glowAlpha,
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // ── Confetti (grand tier only) ────────────────────────
        if (_confettiController != null)
          Positioned.fill(
            child: IgnorePointer(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController!,
                  blastDirectionality: BlastDirectionality.explosive,
                  particleDrag: 0.05,
                  emissionFrequency: 0.05,
                  numberOfParticles: 20,
                  gravity: 0.2,
                  shouldLoop: false,
                  colors: const [
                    AppColors.warmAmber,
                    AppColors.warmCoral,
                    AppColors.success,
                    AppColors.warmAmberLight,
                    AppColors.warning,
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
