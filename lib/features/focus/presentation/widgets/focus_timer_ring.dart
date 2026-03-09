import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/features/focus/domain/focus_session_model.dart';

/// Paints a circular progress arc for the focus timer.
///
/// [progress] is 0.0 (empty) to 1.0 (full). Overtime shows a full ring
/// with accent styling. Start angle is -pi/2 (top of circle).
class TimerRingPainter extends CustomPainter {
  const TimerRingPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
    this.strokeWidth = 4.0,
    this.isOvertime = false,
  });

  final double progress;
  final Color color;
  final Color backgroundColor;
  final double strokeWidth;
  final bool isOvertime;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - strokeWidth;

    // Background track
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
    const startAngle = -math.pi / 2; // Start from top

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(TimerRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.isOvertime != isOvertime;
}

/// Circular timer ring widget wrapping [TimerRingPainter].
///
/// Displays the timer ring with time text in center. When paused,
/// dims the ring (0.5 opacity) and applies a gentle pulse animation.
/// Size: ~80-100px diameter (subtle, for header area).
///
/// Uses `Timer.periodic(1 second)` ONLY for UI refresh — actual time
/// is always computed from `endTime - DateTime.now()`.
class FocusTimerRing extends StatefulWidget {
  const FocusTimerRing({
    required this.session,
    this.size = 80.0,
    super.key,
  });

  final FocusSessionState session;
  final double size;

  @override
  State<FocusTimerRing> createState() => _FocusTimerRingState();
}

class _FocusTimerRingState extends State<FocusTimerRing>
    with SingleTickerProviderStateMixin {
  Timer? _refreshTimer;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Pulse animation for paused state
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 0.5, end: 0.8).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _startRefreshTimer();
    _updatePulse();
  }

  @override
  void didUpdateWidget(FocusTimerRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session.isPaused != widget.session.isPaused) {
      _updatePulse();
    }
  }

  void _startRefreshTimer() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  void _updatePulse() {
    if (widget.session.isPaused) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController
        ..stop()
        ..value = 1.0;
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final session = widget.session;
    final isOvertime = session.isOvertime;

    final ringColor = isOvertime
        ? AppColors.warmCoral
        : AppColors.warmAmber;
    final bgColor = isDark
        ? AppColors.darkBorder
        : AppColors.border;

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        final opacity = session.isPaused ? _pulseAnimation.value : 1.0;

        return Opacity(
          opacity: opacity,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Timer ring
                CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: TimerRingPainter(
                    progress: session.progress,
                    color: ringColor,
                    backgroundColor: bgColor,
                    isOvertime: isOvertime,
                  ),
                ),
                // Time text in center
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      session.displayTime,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isOvertime
                            ? AppColors.warmCoral
                            : (isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary),
                      ),
                    ),
                    if (isOvertime)
                      Text(
                        'overtime',
                        style: TextStyle(
                          fontSize: 9,
                          color: AppColors.warmCoral
                              .withValues(alpha: 0.7),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
