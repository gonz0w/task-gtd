import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/focus/domain/focus_session_model.dart';
import 'package:task_gtd/features/focus/presentation/providers/focus_session_providers.dart';
import 'package:task_gtd/features/tasks/data/task_repository.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_detail_provider.dart';

/// Timer controls: pause/resume toggle, +5m, +15m, and End Session.
///
/// On "End Session" with an active task, shows a "Did you finish?" dialog
/// with Complete / Not yet / Partially options.
class FocusTimerControls extends ConsumerWidget {
  const FocusTimerControls({
    required this.session,
    required this.onSessionEnd,
    super.key,
  });

  final FocusSessionState session;

  /// Called after the session has been ended (state set to null).
  /// Receives the final session state for the summary view.
  final void Function(FocusSessionState finalState) onSessionEnd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final isPaused = session.isPaused;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pause/Resume toggle
        Tooltip(
          message: isPaused ? 'Resume' : 'Pause',
          child: IconButton(
            icon: Icon(
              isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              size: 28,
            ),
            onPressed: () {
              final notifier = ref.read(focusSessionProvider.notifier);
              if (isPaused) {
                notifier.resume();
              } else {
                notifier.pause();
              }
            },
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: Spacing.sm),

        // +5m
        TextButton(
          onPressed: () {
            ref
                .read(focusSessionProvider.notifier)
                .extendTimer(const Duration(minutes: 5));
          },
          style: TextButton.styleFrom(
            foregroundColor: isDark
                ? AppColors.darkTextSecondary
                : AppColors.textSecondary,
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.sm,
              vertical: Spacing.xs,
            ),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('+5m', style: TextStyle(fontSize: 13)),
        ),
        const SizedBox(width: Spacing.xs),

        // +15m
        TextButton(
          onPressed: () {
            ref
                .read(focusSessionProvider.notifier)
                .extendTimer(const Duration(minutes: 15));
          },
          style: TextButton.styleFrom(
            foregroundColor: isDark
                ? AppColors.darkTextSecondary
                : AppColors.textSecondary,
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.sm,
              vertical: Spacing.xs,
            ),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('+15m', style: TextStyle(fontSize: 13)),
        ),
        const SizedBox(width: Spacing.md),

        // End Session
        OutlinedButton(
          onPressed: () => _handleEndSession(context, ref),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.warmCoral,
            side: BorderSide(
              color: AppColors.warmCoral.withValues(alpha: 0.5),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.md,
              vertical: Spacing.sm,
            ),
          ),
          child: const Text('End Session', style: TextStyle(fontSize: 13)),
        ),
      ],
    );
  }

  Future<void> _handleEndSession(BuildContext context, WidgetRef ref) async {
    // Only show "Did you finish?" if there is a current task
    if (session.currentTaskId != null) {
      final result = await showDialog<_EndSessionChoice>(
        context: context,
        builder: (ctx) => _DidYouFinishDialog(isDark: AppColors.isDark(ctx)),
      );

      if (result == null) return; // Dismissed

      if (result == _EndSessionChoice.complete) {
        // Mark the current task as done in the database
        final taskId = session.currentTaskId!;
        final task =
            await ref.read(taskDetailProvider(taskId).future);
        if (task != null) {
          final repo = ref.read(taskRepositoryProvider);
          await repo.updateTask(task.copyWith(
            isCompleted: true,
            completedAt: DateTime.now(),
          ));
        }
        ref.read(focusSessionProvider.notifier).completeCurrentTask();
      }
      // "Not yet" and "Partially" — don't mark task complete
    }

    final finalState = ref.read(focusSessionProvider.notifier).end();
    if (finalState != null) {
      onSessionEnd(finalState);
    }
  }
}

enum _EndSessionChoice { complete, notYet, partially }

class _DidYouFinishDialog extends StatelessWidget {
  const _DidYouFinishDialog({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor:
          isDark ? AppColors.darkSurface : AppColors.surface,
      title: Text(
        'Did you finish?',
        style: TextStyle(
          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        ),
      ),
      content: Text(
        'What happened with the current task?',
        style: TextStyle(
          color: isDark
              ? AppColors.darkTextSecondary
              : AppColors.textSecondary,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(_EndSessionChoice.partially),
          child: Text(
            'Partially',
            style: TextStyle(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ),
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(_EndSessionChoice.notYet),
          child: Text(
            'Not yet',
            style: TextStyle(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context).pop(_EndSessionChoice.complete),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.success,
            foregroundColor: AppColors.surface,
          ),
          child: const Text('Complete'),
        ),
      ],
    );
  }
}
