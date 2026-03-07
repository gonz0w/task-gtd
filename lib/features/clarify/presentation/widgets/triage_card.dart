import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/theme/warmth_theme_extension.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';

/// Large focused triage card for a single inbox item.
///
/// Per CONTEXT.md: "The triage card should feel like a focused decision
/// moment — not a form to fill out, but a routing decision."
///
/// Shows task title (large text), notes preview, due date, and creation
/// date. No edit capability — this is a routing decision, not a form.
///
/// Entry animation: fade + slight slide up for each new card.
class TriageCard extends StatelessWidget {
  const TriageCard({required this.task, super.key});

  /// The inbox task to display for triage.
  final TaskModel task;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat.yMMMd();
    final isDark = AppColors.isDark(context);
    final warmth = Theme.of(context).extension<WarmthTheme>();

    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final textHint = isDark ? AppColors.darkTextHint : AppColors.textHint;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(14),
            boxShadow: warmth?.cardShadow,
          ),
          padding: const EdgeInsets.all(Spacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Task title (large, prominent) ──────────────
              Text(
                task.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 22,
                  height: 1.3,
                ),
              ),

              // ── Notes preview ─────────────────────────────
              if (task.notes.isNotEmpty) ...[
                const SizedBox(height: Spacing.lg),
                Text(
                  task.notes,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: textSecondary,
                    height: 1.5,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              const SizedBox(height: Spacing.xl),

              // ── Metadata row (due date + creation date) ───
              Row(
                children: [
                  if (task.dueDate != null) ...[
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: _isDueOverdue(task.dueDate!)
                          ? AppColors.overdue
                          : textHint,
                    ),
                    const SizedBox(width: Spacing.xs),
                    Text(
                      'Due ${dateFormat.format(task.dueDate!)}',
                      style: TextStyle(
                        fontSize: 13,
                        color: _isDueOverdue(task.dueDate!)
                            ? AppColors.overdue
                            : textHint,
                      ),
                    ),
                    const SizedBox(width: Spacing.lg),
                  ],
                  Icon(
                    Icons.schedule_rounded,
                    size: 14,
                    color: textHint,
                  ),
                  const SizedBox(width: Spacing.xs),
                  Text(
                    'Captured ${dateFormat.format(task.createdAt)}',
                    style: TextStyle(
                      fontSize: 13,
                      color: textHint,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isDueOverdue(DateTime dueDate) {
    return dueDate.isBefore(DateTime.now());
  }
}
