import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/widgets/celebration_overlay.dart';
import 'package:task_gtd/features/capture/presentation/widgets/quick_capture_dialog.dart';
import 'package:task_gtd/features/review/domain/review_session_model.dart';
import 'package:task_gtd/features/review/domain/review_step.dart';
import 'package:task_gtd/features/review/presentation/providers/project_health_providers.dart';
import 'package:task_gtd/features/review/presentation/providers/review_providers.dart';
import 'package:task_gtd/features/review/presentation/widgets/review_inbox_step.dart';
import 'package:task_gtd/features/review/presentation/widgets/review_next_actions_step.dart';
import 'package:task_gtd/features/review/presentation/widgets/review_projects_step.dart';
import 'package:task_gtd/features/review/presentation/widgets/review_someday_step.dart';
import 'package:task_gtd/features/review/presentation/widgets/review_step_content.dart';
import 'package:task_gtd/features/review/presentation/widgets/review_step_indicator.dart';
import 'package:task_gtd/features/review/presentation/widgets/review_waiting_for_step.dart';
import 'package:task_gtd/features/tasks/presentation/providers/section_providers.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';

/// Full-page 5-step guided weekly review wizard.
///
/// Uses AnimatedSwitcher with FadeThroughTransition for step transitions.
/// Keyboard navigation: PgUp/PgDown/Arrow move steps, Enter completes
/// current step, Escape exits, Ctrl+N opens quick capture dialog.
///
/// Watches live Riverpod providers — step content updates in real-time
/// as the user takes actions. Session persists for resume-later.
///
/// When all 5 steps are completed, triggers a grand celebration overlay
/// with confetti and displays a completion summary with session stats.
class ReviewWizardPage extends ConsumerStatefulWidget {
  const ReviewWizardPage({super.key});

  @override
  ConsumerState<ReviewWizardPage> createState() => _ReviewWizardPageState();
}

class _ReviewWizardPageState extends ConsumerState<ReviewWizardPage> {
  final _focusNode = FocusNode();

  /// The session ID once created/restored.
  String? _sessionId;

  /// Whether a celebration is currently playing.
  bool _showCelebration = false;

  /// Snapshot of the session at completion time (for stats display).
  /// Stored before finishReview() clears the active session.
  ReviewSessionModel? _completedSession;

  /// Whether we've already initialized the session.
  bool _initialized = false;

  /// Current step index for transition keying.
  int _currentStepIndex = 0;

  @override
  void initState() {
    super.initState();
    // Request focus for keyboard handling after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  /// Initialize or restore the review session from the active provider.
  Future<void> _initSession(ReviewSessionModel? activeSession) async {
    if (_initialized) return;
    _initialized = true;

    if (activeSession != null) {
      // Restore existing session
      _sessionId = activeSession.id;
      _currentStepIndex = activeSession.currentStep;
    } else {
      // Start new session
      final id = await ref.read(reviewSessionProvider.notifier).startReview();
      _sessionId = id;
    }
  }

  void _goToStep(int stepIndex) {
    if (stepIndex < 0 || stepIndex > 4) return;
    final sessionId = _sessionId;
    if (sessionId == null) return;

    setState(() => _currentStepIndex = stepIndex);
    ref.read(reviewSessionProvider.notifier).advanceStep(sessionId, stepIndex);
  }

  void _nextStep() {
    if (_currentStepIndex < 4) {
      _goToStep(_currentStepIndex + 1);
    }
  }

  void _previousStep() {
    if (_currentStepIndex > 0) {
      _goToStep(_currentStepIndex - 1);
    }
  }

  Future<void> _completeCurrentStep(ReviewSessionModel session) async {
    final sessionId = _sessionId;
    if (sessionId == null) return;

    final step = ReviewStep.fromIndex(_currentStepIndex);
    await ref
        .read(reviewSessionProvider.notifier)
        .completeStep(sessionId, step);

    // Check if all steps are complete after this one
    final updatedCompleted = {...session.completedSteps, step.index};
    if (updatedCompleted.length == ReviewStep.values.length) {
      // All steps done — snapshot session stats BEFORE finishing
      // (finishReview sets completedAt which makes activeReview emit null)
      _completedSession = session;
      setState(() => _showCelebration = true);
      // Now finish the review in the DB (provider will emit null, but
      // _showCelebration is already true so we show the celebration view)
      await ref
          .read(reviewSessionProvider.notifier)
          .finishReview(sessionId);
    } else {
      // Advance to next incomplete step
      _advanceToNextIncomplete(updatedCompleted);
    }
  }

  void _advanceToNextIncomplete(Set<int> completedSteps) {
    // Find next incomplete step from current position forward
    for (var i = _currentStepIndex + 1; i < 5; i++) {
      if (!completedSteps.contains(i)) {
        _goToStep(i);
        return;
      }
    }
    // Wrap around to find any incomplete step before current
    for (var i = 0; i < _currentStepIndex; i++) {
      if (!completedSteps.contains(i)) {
        _goToStep(i);
        return;
      }
    }
  }

  void _exitReview() {
    // Review is a shell branch, not a pushed route — navigate to inbox
    context.go('/inbox');
  }

  Future<void> _openQuickCapture() async {
    final taskId = await showQuickCaptureDialog(context);
    if (taskId != null && _sessionId != null) {
      await ref
          .read(reviewSessionProvider.notifier)
          .recordTaskCreated(_sessionId!);
    }
    // Refocus for keyboard handling after dialog closes
    _focusNode.requestFocus();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    // Ctrl+N → quick capture
    if (HardwareKeyboard.instance.isControlPressed &&
        event.logicalKey == LogicalKeyboardKey.keyN) {
      _openQuickCapture();
      return KeyEventResult.handled;
    }

    switch (event.logicalKey) {
      case LogicalKeyboardKey.pageDown:
      case LogicalKeyboardKey.arrowRight:
        _nextStep();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.pageUp:
      case LogicalKeyboardKey.arrowLeft:
        _previousStep();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.enter:
        final session = ref.read(activeReviewProvider).asData?.value;
        if (session != null) {
          _completeCurrentStep(session);
        }
        return KeyEventResult.handled;
      case LogicalKeyboardKey.escape:
        _exitReview();
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final activeSessionAsync = ref.watch(activeReviewProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: activeSessionAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text(
            'Error loading review: $error',
            style: const TextStyle(color: AppColors.overdue),
          ),
        ),
        data: (session) {
          // Initialize session on first data
          _initSession(session);

          // Celebration view after all steps complete
          if (_showCelebration) {
            return _ReviewCompletionView(
              session: _completedSession ?? session,
              onDone: () => context.go('/inbox'),
            );
          }

          // Safety: if no session yet (init in progress)
          if (session == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Focus(
            focusNode: _focusNode,
            autofocus: true,
            onKeyEvent: _handleKeyEvent,
            child: Column(
              children: [
                // -- Top bar with title, capture, and exit
                _TopBar(
                  isDark: isDark,
                  onCapture: _openQuickCapture,
                  onExit: _exitReview,
                ),

                // -- Horizontal step progress indicator
                ReviewStepIndicator(
                  currentStep: _currentStepIndex,
                  completedSteps: session.completedSteps,
                  onStepTapped: _goToStep,
                ),

                const SizedBox(height: Spacing.sm),

                // -- Step content with fade-through animation
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) {
                      return FadeThroughTransition(
                        animation: animation,
                        secondaryAnimation:
                            ReverseAnimation(animation),
                        child: child,
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey(_currentStepIndex),
                      child: _buildStepContent(
                        _currentStepIndex,
                        session,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Builds the ReviewStepContent wrapper with the appropriate step widget.
  Widget _buildStepContent(int stepIndex, ReviewSessionModel session) {
    final step = ReviewStep.fromIndex(stepIndex);
    final isComplete = session.isStepComplete(step);
    final sessionId = _sessionId ?? session.id;

    return ReviewStepContent(
      step: step,
      isComplete: isComplete,
      onMarkComplete: () => _completeCurrentStep(session),
      headerBadge: _buildHeaderBadge(stepIndex),
      child: _buildStepWidget(stepIndex, sessionId),
    );
  }

  /// Builds a count pill badge for the given step's header row.
  Widget? _buildHeaderBadge(int stepIndex) {
    switch (stepIndex) {
      case 0: // Inbox
        final inboxAsync = ref.watch(taskListProvider());
        return inboxAsync.whenOrNull(
          data: (tasks) => tasks.isNotEmpty ? _CountPill(count: tasks.length) : null,
        );
      case 1: // Next Actions
        final nextAsync = ref.watch(taskListProvider(section: 'next_action'));
        return nextAsync.whenOrNull(
          data: (tasks) => tasks.isNotEmpty ? _CountPill(count: tasks.length) : null,
        );
      case 2: // Projects
        final healthAsync = ref.watch(allProjectsHealthProvider);
        return healthAsync.whenOrNull(
          data: (projects) {
            if (projects.isEmpty) return null;
            final attentionCount = projects
                .where((p) =>
                    p.healthStatus == 'needs_action' ||
                    p.healthStatus == 'stalled')
                .length;
            return _CountPill(
              count: projects.length,
              attentionCount: attentionCount,
            );
          },
        );
      case 3: // Waiting For
        final waitAsync = ref.watch(waitingForTasksProvider);
        return waitAsync.whenOrNull(
          data: (tasks) => tasks.isNotEmpty ? _CountPill(count: tasks.length) : null,
        );
      case 4: // Someday
        final somedayAsync = ref.watch(somedayTasksProvider);
        return somedayAsync.whenOrNull(
          data: (tasks) => tasks.isNotEmpty ? _CountPill(count: tasks.length) : null,
        );
      default:
        return null;
    }
  }

  /// Returns the step-specific content widget for the given index.
  Widget _buildStepWidget(int stepIndex, String sessionId) {
    return switch (stepIndex) {
      0 => ReviewInboxStep(sessionId: sessionId),
      1 => ReviewNextActionsStep(sessionId: sessionId),
      2 => ReviewProjectsStep(sessionId: sessionId),
      3 => ReviewWaitingForStep(sessionId: sessionId),
      4 => ReviewSomedayStep(sessionId: sessionId),
      _ => const SizedBox.shrink(),
    };
  }
}

/// Top bar with "Weekly Review" title, capture button, and exit button.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.isDark,
    required this.onCapture,
    required this.onExit,
  });

  final bool isDark;
  final VoidCallback onCapture;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Spacing.xl,
        Spacing.lg,
        Spacing.lg,
        Spacing.xs,
      ),
      child: Row(
        children: [
          Text(
            'Weekly Review',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const Spacer(),
          // Capture button
          Tooltip(
            message: 'Quick capture (Ctrl+N)',
            child: IconButton(
              icon: const Icon(Icons.add_rounded),
              onPressed: onCapture,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: Spacing.xs),
          // Exit button
          Tooltip(
            message: 'Exit review (Escape)',
            child: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: onExit,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Completion view shown after all 5 steps are done.
///
/// Displays a grand celebration overlay with confetti, a completion
/// message, session statistics, review duration, and streak counter
/// before allowing the user to return.
class _ReviewCompletionView extends ConsumerWidget {
  const _ReviewCompletionView({
    required this.session,
    required this.onDone,
  });

  final ReviewSessionModel? session;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final textHint = isDark ? AppColors.darkTextHint : AppColors.textHint;

    return CelebrationOverlay(
      tier: CelebrationTier.grand,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.celebration_rounded,
                size: 56,
                color: AppColors.warmAmber.withValues(alpha: 0.8),
              ),
              const SizedBox(height: Spacing.lg),
              Text(
                'Weekly Review Complete!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                "You're all caught up. Great work!",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: textSecondary,
                    ),
              ),
              const SizedBox(height: Spacing.xl),

              // Stats summary
              if (session != null) ...[
                _StatRow(
                  label: 'Items processed',
                  value: '${session!.itemsProcessed}',
                  isDark: isDark,
                ),
                _StatRow(
                  label: 'Tasks created',
                  value: '${session!.tasksCreated}',
                  isDark: isDark,
                ),
                _StatRow(
                  label: 'Projects reviewed',
                  value: '${session!.projectsReviewed}',
                  isDark: isDark,
                ),
                _StatRow(
                  label: 'Tasks moved',
                  value: '${session!.tasksMoved}',
                  isDark: isDark,
                ),
                _StatRow(
                  label: 'Review duration',
                  value: _formatDuration(session!.duration),
                  isDark: isDark,
                ),
                const SizedBox(height: Spacing.lg),
              ],

              // Streak display
              ref.watch(reviewStreakProvider).when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (streak) => Column(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.local_fire_department_rounded,
                              color: AppColors.warmAmber,
                              size: 28,
                            ),
                            const SizedBox(width: Spacing.sm),
                            Text(
                              '${streak.current}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color: AppColors.warmAmber,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(width: Spacing.xs),
                            Text(
                              'week streak',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: textSecondary,
                                  ),
                            ),
                          ],
                        ),
                        if (streak.best > streak.current)
                          Padding(
                            padding: const EdgeInsets.only(top: Spacing.xs),
                            child: Text(
                              'Best: ${streak.best} weeks',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: textHint,
                                  ),
                            ),
                          ),
                        const SizedBox(height: Spacing.lg),
                      ],
                    ),
                  ),

              ElevatedButton(
                onPressed: onDone,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.warmAmber,
                  foregroundColor: AppColors.surface,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: Spacing.xxl,
                    vertical: Spacing.md,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Formats a Duration as a human-readable string (e.g., "12 min").
  String _formatDuration(Duration d) {
    final minutes = d.inMinutes;
    if (minutes < 1) return '<1 min';
    return '$minutes min';
  }
}

/// A single stat row in the completion summary.
class _StatRow extends StatelessWidget {
  const _StatRow({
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
            width: 160,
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

/// A compact count pill badge for the ReviewStepContent header row.
///
/// Shows total count with warm amber styling. If [attentionCount] is
/// provided and > 0, shows it in coral with a slash separator.
class _CountPill extends StatelessWidget {
  const _CountPill({
    required this.count,
    this.attentionCount,
  });

  final int count;
  final int? attentionCount;

  @override
  Widget build(BuildContext context) {
    final hasAttention = attentionCount != null && attentionCount! > 0;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.xs,
      ),
      decoration: BoxDecoration(
        color: hasAttention
            ? AppColors.warmCoral.withValues(alpha: 0.1)
            : AppColors.warmAmber.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: hasAttention
          ? Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$attentionCount',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmCoral,
                    ),
                  ),
                  TextSpan(
                    text: ' / $count',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: AppColors.warmCoral.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            )
          : Text(
              '$count',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.warmAmber,
              ),
            ),
    );
  }
}
