import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/habits/domain/habit_completion_model.dart';
import 'package:task_gtd/features/habits/domain/habit_model.dart';
import 'package:task_gtd/features/habits/presentation/providers/habit_providers.dart';
import 'package:task_gtd/features/habits/presentation/widgets/mini_week_dots.dart';
import 'package:task_gtd/features/habits/presentation/widgets/streak_badge.dart';

/// Single habit row with checkbox, streak, and 7-day dot indicator.
///
/// Layout: Checkbox | Emoji | Title (expanded) | MiniWeekDots | StreakBadge | Best streak
///
/// Single-tap on checkbox completes the habit for today with scale animation.
/// Shows undo snackbar — NOT toggle behavior per CONTEXT.md.
/// Long-press opens a note dialog for the completion.
/// Tapping the row body navigates to the habit detail page.
class HabitRow extends ConsumerStatefulWidget {
  const HabitRow({
    required this.habit,
    required this.isCompletedToday,
    required this.streak,
    required this.recentCompletions,
    this.todayCompletionId,
    super.key,
  });

  /// The habit to display.
  final HabitModel habit;

  /// Whether this habit has been completed for today.
  final bool isCompletedToday;

  /// Current and best streak data.
  final ({int current, int best}) streak;

  /// Recent completions for the last 7 days (for MiniWeekDots).
  final List<HabitCompletionModel> recentCompletions;

  /// The completion ID for today (if completed), used for undo.
  final String? todayCompletionId;

  @override
  ConsumerState<HabitRow> createState() => _HabitRowState();
}

class _HabitRowState extends ConsumerState<HabitRow> {
  /// Track if we just completed to trigger animation
  bool _justCompleted = false;

  void _completeForToday() {
    if (widget.isCompletedToday) return; // No toggle — second tap does nothing

    ref
        .read(habitMutationsProvider.notifier)
        .complete(widget.habit.id, DateTime.now());

    setState(() => _justCompleted = true);

    // Show undo snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.habit.title} completed'),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        action: widget.todayCompletionId != null
            ? SnackBarAction(
                label: 'Undo',
                onPressed: () {
                  ref
                      .read(habitMutationsProvider.notifier)
                      .removeCompletion(widget.todayCompletionId!);
                },
              )
            : null,
      ),
    );
  }

  Future<void> _showNoteDialog() async {
    final noteController = TextEditingController();
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text('Note for ${widget.habit.title}'),
            content: TextField(
              controller: noteController,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Optional completion note...',
              ),
              maxLines: 3,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  final note = noteController.text.trim();
                  ref.read(habitMutationsProvider.notifier).complete(
                        widget.habit.id,
                        DateTime.now(),
                        note: note.isNotEmpty ? note : null,
                      );
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    } finally {
      noteController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final isCompleted = widget.isCompletedToday;
    final textColor = isCompleted
        ? (isDark ? AppColors.darkTextHint : AppColors.textHint)
        : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);
    final secondaryColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return GestureDetector(
      onTap: () => context.go('/habits/${widget.habit.id}'),
      onLongPress: _showNoteDialog,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.sm,
        ),
        child: Row(
          children: [
            // ── Checkbox ────────────────────────────────────
            _HabitCheckbox(
              isCompleted: isCompleted,
              justCompleted: _justCompleted,
              onTap: _completeForToday,
            ),
            const SizedBox(width: Spacing.md),

            // ── Emoji ───────────────────────────────────────
            if (widget.habit.emoji.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: Spacing.sm),
                child: Text(
                  widget.habit.emoji,
                  style: const TextStyle(fontSize: 20),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(right: Spacing.sm),
                child: Icon(
                  Icons.loop_rounded,
                  size: 20,
                  color: secondaryColor,
                ),
              ),

            // ── Title ───────────────────────────────────────
            Expanded(
              child: Text(
                widget.habit.title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: textColor,
                  decoration:
                      isCompleted ? TextDecoration.lineThrough : null,
                  decorationColor: textColor,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),

            const SizedBox(width: Spacing.sm),

            // ── Mini Week Dots ──────────────────────────────
            MiniWeekDots(completions: widget.recentCompletions),

            const SizedBox(width: Spacing.md),

            // ── Streak Badge ────────────────────────────────
            StreakBadge(
              streak: widget.streak.current,
            )
                .animate(
                  key: ValueKey(widget.streak.current),
                  autoPlay: true,
                )
                .fadeIn(duration: 300.ms)
                .slideY(begin: -0.2, end: 0, duration: 300.ms),

            const SizedBox(width: Spacing.sm),

            // ── Best Streak ─────────────────────────────────
            Text(
              'Best: ${widget.streak.best}',
              style: TextStyle(
                fontSize: 11,
                color: (isDark
                        ? AppColors.darkTextHint
                        : AppColors.textHint)
                    .withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom circular checkbox for habit completion.
///
/// Renders as a circle that fills with warm amber on completion.
/// Shows a subtle scale/bounce animation on tap via flutter_animate.
class _HabitCheckbox extends StatelessWidget {
  const _HabitCheckbox({
    required this.isCompleted,
    required this.justCompleted,
    required this.onTap,
  });

  final bool isCompleted;
  final bool justCompleted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    Widget checkbox = GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isCompleted
              ? AppColors.checkboxChecked
              : Colors.transparent,
          border: Border.all(
            color: isCompleted
                ? AppColors.checkboxChecked
                : (isDark
                    ? AppColors.darkTextHint
                    : AppColors.checkboxBorder),
            width: 2,
          ),
        ),
        child: isCompleted
            ? const Icon(
                Icons.check_rounded,
                size: 16,
                color: Colors.white,
              )
            : null,
      ),
    );

    // Scale/bounce animation on completion
    if (justCompleted) {
      checkbox = checkbox
          .animate(autoPlay: true)
          .scale(
            begin: const Offset(1, 1),
            end: const Offset(1.2, 1.2),
            duration: 150.ms,
          )
          .then()
          .scale(
            begin: const Offset(1.2, 1.2),
            end: const Offset(1, 1),
            duration: 150.ms,
          );
    }

    return checkbox;
  }
}
