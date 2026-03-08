import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/widgets/celebration_overlay.dart';
import 'package:task_gtd/features/focus/domain/focus_session_model.dart';
import 'package:task_gtd/features/focus/presentation/providers/focus_session_providers.dart';
import 'package:task_gtd/features/focus/presentation/widgets/focus_suggestion_card.dart';
import 'package:task_gtd/features/focus/presentation/widgets/focus_task_view.dart';
import 'package:task_gtd/features/focus/presentation/widgets/focus_timer_controls.dart';
import 'package:task_gtd/features/focus/presentation/widgets/focus_timer_ring.dart';
import 'package:task_gtd/features/focus/presentation/widgets/focus_wizard.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:window_manager/window_manager.dart';

/// Full-screen focus session page orchestrating three states:
///
/// 1. **No session (null):** Shows [FocusWizard]
/// 2. **Active session:** Shows timer + task view layout
/// 3. **Session ended:** Shows summary with stats
///
/// Manages window title updates, 0:00 notification, and celebration
/// on mid-session task completion.
class FocusSessionPage extends ConsumerStatefulWidget {
  const FocusSessionPage({super.key});

  @override
  ConsumerState<FocusSessionPage> createState() => _FocusSessionPageState();
}

class _FocusSessionPageState extends ConsumerState<FocusSessionPage> {
  Timer? _tickTimer;

  /// The completed session state for summary display.
  FocusSessionState? _completedSession;

  /// Whether the timer has crossed zero (for one-time notification).
  bool _notifiedZero = false;

  /// Whether a celebration overlay is currently showing.
  bool _showCelebration = false;

  /// Task ID that just completed (for celebration tracking).
  String? _celebratedTaskId;

  /// Whether wakelock is currently enabled.
  bool _wakelockActive = false;

  @override
  void initState() {
    super.initState();
    _startTick();
  }

  void _startTick() {
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;

      final session = ref.read(focusSessionProvider);
      if (session == null) return;

      setState(() {}); // Refresh UI for timer display

      // Update window title
      _updateWindowTitle(session);

      // Check for 0:00 crossing
      if (!_notifiedZero && !session.isPaused && session.isOvertime) {
        _notifiedZero = true;
        _fireZeroNotification();
      }
    });
  }

  void _updateWindowTitle(FocusSessionState session) {
    windowManager.setTitle('${session.displayTime} - TaskGTD');
  }

  void _restoreWindowTitle() {
    windowManager.setTitle('TaskGTD');
  }

  void _fireZeroNotification() {
    // Fire a simple notification — reuses system notification infrastructure
    // if available. For now, this is a visual-only transition since
    // NotificationService integration will be handled in 13-03.
    debugPrint('Focus timer: time is up!');
  }

  void _enableWakelock() {
    if (!_wakelockActive) {
      WakelockPlus.enable();
      _wakelockActive = true;
    }
  }

  void _disableWakelock() {
    if (_wakelockActive) {
      WakelockPlus.disable();
      _wakelockActive = false;
    }
  }

  void _handleSessionEnd(FocusSessionState finalState) {
    _restoreWindowTitle();
    _disableWakelock();
    setState(() {
      _completedSession = finalState;
      _notifiedZero = false;
    });
  }

  void _handleTaskCompletion() {
    // Show brief celebration
    setState(() => _showCelebration = true);

    // Auto-dismiss celebration after delay
    Future<void>.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _showCelebration = false);
      }
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _restoreWindowTitle();
    _disableWakelock();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final session = ref.watch(focusSessionProvider);

    // Track task completion for celebration
    if (session != null && _celebratedTaskId != null) {
      // The task was completed (currentTaskId changed to null)
      if (session.currentTaskId == null &&
          session.tasksCompleted > 0) {
        // Only celebrate once per task
        if (_celebratedTaskId != '__celebrated__') {
          _celebratedTaskId = '__celebrated__';
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _handleTaskCompletion();
          });
        }
      }
    }
    // Track current task for next completion detection
    if (session?.currentTaskId != null) {
      _celebratedTaskId = session!.currentTaskId;
    }

    // Summary view after session ends
    if (_completedSession != null) {
      return Scaffold(
        backgroundColor:
            isDark ? AppColors.darkBackground : AppColors.background,
        body: _FocusSummaryView(
          session: _completedSession!,
          onNewSession: () {
            setState(() => _completedSession = null);
          },
          onBackToTasks: () {
            setState(() => _completedSession = null);
            // Navigation to tasks will be handled by 13-03 router integration
          },
        ),
      );
    }

    // No session — show wizard
    if (session == null) {
      return Scaffold(
        backgroundColor:
            isDark ? AppColors.darkBackground : AppColors.background,
        body: const FocusWizard(),
      );
    }

    // Active session — enable wakelock
    _enableWakelock();
    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.background,
      body: Stack(
        children: [
          Column(
            children: [
              // Header: timer ring + display + controls
              _ActiveSessionHeader(
                session: session,
                onSessionEnd: _handleSessionEnd,
              ),

              const Divider(height: 1),

              // Main content: task view or suggestion cards
              Expanded(
                child: session.currentTaskId != null
                    ? FocusTaskView(
                        taskId: session.currentTaskId!,
                        session: session,
                      )
                    : _BetweenTasksView(session: session),
              ),
            ],
          ),

          // Celebration overlay
          if (_showCelebration)
            Positioned.fill(
              child: CelebrationOverlay(
                tier: CelebrationTier.subtle,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.xl,
                      vertical: Spacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: (isDark
                              ? AppColors.darkSurface
                              : AppColors.surface)
                          .withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Task completed!',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Header row for the active session: timer ring, time display, controls.
class _ActiveSessionHeader extends StatelessWidget {
  const _ActiveSessionHeader({
    required this.session,
    required this.onSessionEnd,
  });

  final FocusSessionState session;
  final void Function(FocusSessionState) onSessionEnd;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Spacing.lg,
        Spacing.md,
        Spacing.lg,
        Spacing.md,
      ),
      child: Row(
        children: [
          // Timer ring (subtle, left side)
          FocusTimerRing(session: session),
          const SizedBox(width: Spacing.lg),

          // Focus mode label
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Focus Mode',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                session.isPaused ? 'Paused' : 'In progress',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.darkTextHint
                      : AppColors.textHint,
                ),
              ),
            ],
          ),
          const Spacer(),

          // Timer controls
          FocusTimerControls(
            session: session,
            onSessionEnd: onSessionEnd,
          ),
        ],
      ),
    );
  }
}

/// View shown between tasks (when currentTaskId is null during session).
///
/// Shows suggestion cards so the user can pick their next task.
class _BetweenTasksView extends ConsumerWidget {
  const _BetweenTasksView({required this.session});

  final FocusSessionState session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final suggestions = ref.watch(focusSuggestionsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What would you like to work on next?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: Spacing.lg),

          if (suggestions.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Spacing.xxl),
                child: Text(
                  'No tasks match your current filters',
                  style: TextStyle(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            )
          else
            ...suggestions.take(5).map((suggestion) {
              return FocusSuggestionCard(
                suggestion: suggestion,
                isRecommended: suggestion == suggestions.first,
                onSelect: () {
                  ref.read(focusSessionProvider.notifier).selectTask(
                        suggestion.task.id,
                        suggestion.task.title,
                        estimatedMinutes: suggestion.task.estimatedMinutes,
                      );
                },
                onSkip: () {}, // Skip is less relevant between tasks
              );
            }),
        ],
      ),
    );
  }
}

/// Summary view shown after a focus session ends.
///
/// Displays total time, tasks completed, per-task breakdown,
/// subtasks checked off, and estimated vs actual comparison.
class _FocusSummaryView extends StatelessWidget {
  const _FocusSummaryView({
    required this.session,
    required this.onNewSession,
    required this.onBackToTasks,
  });

  final FocusSessionState session;
  final VoidCallback onNewSession;
  final VoidCallback onBackToTasks;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final totalTime = DateTime.now().difference(session.startTime);
    final taskHistory = session.taskHistory;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_rounded,
              size: 56,
              color: AppColors.success.withValues(alpha: 0.8),
            ),
            const SizedBox(height: Spacing.lg),
            Text(
              'Focus Session Complete',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: Spacing.xl),

            // Stats
            _SummaryStatRow(
              label: 'Total time',
              value: _formatDuration(totalTime),
              isDark: isDark,
            ),
            _SummaryStatRow(
              label: 'Selected duration',
              value: '${session.selectedDurationMinutes}m',
              isDark: isDark,
            ),
            _SummaryStatRow(
              label: 'Tasks completed',
              value: '${session.tasksCompleted}',
              isDark: isDark,
            ),
            _SummaryStatRow(
              label: 'Tasks worked on',
              value: '${taskHistory.length}',
              isDark: isDark,
            ),
            _SummaryStatRow(
              label: 'Subtasks checked off',
              value: '${session.subtasksCheckedOff}',
              isDark: isDark,
            ),

            const SizedBox(height: Spacing.xl),

            // Per-task breakdown
            if (taskHistory.isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Task Breakdown',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: Spacing.sm),
              ...taskHistory.map((record) {
                final duration = record.actualDuration;
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: Spacing.xs),
                  child: Row(
                    children: [
                      Icon(
                        record.wasCompleted
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked,
                        size: 16,
                        color: record.wasCompleted
                            ? AppColors.success
                            : (isDark
                                ? AppColors.darkTextHint
                                : AppColors.textHint),
                      ),
                      const SizedBox(width: Spacing.sm),
                      Expanded(
                        child: Text(
                          record.taskTitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: Spacing.sm),
                      Text(
                        _formatDuration(duration),
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                        ),
                      ),
                      // Estimated vs actual
                      if (record.estimatedMinutes != null) ...[
                        const SizedBox(width: Spacing.sm),
                        Text(
                          '(est. ${record.estimatedMinutes}m)',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? AppColors.darkTextHint
                                : AppColors.textHint,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),
              const SizedBox(height: Spacing.xl),
            ],

            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: onBackToTasks,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                    side: BorderSide(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.border,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.xl,
                      vertical: Spacing.md,
                    ),
                  ),
                  child: const Text('Back to Tasks'),
                ),
                const SizedBox(width: Spacing.md),
                FilledButton(
                  onPressed: onNewSession,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.warmAmber,
                    foregroundColor: AppColors.surface,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.xl,
                      vertical: Spacing.md,
                    ),
                  ),
                  child: const Text('New Session'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    if (d.inMinutes < 1) return '<1 min';
    if (d.inMinutes < 60) return '${d.inMinutes} min';
    final hours = d.inHours;
    final mins = d.inMinutes % 60;
    return '${hours}h ${mins}m';
  }
}

class _SummaryStatRow extends StatelessWidget {
  const _SummaryStatRow({
    required this.label,
    required this.value,
    required this.isDark,
  });

  final String label;
  final String value;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 170,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
