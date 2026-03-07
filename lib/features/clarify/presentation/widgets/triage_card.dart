import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:task_gtd/core/theme/colors.dart';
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

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Card(
          elevation: 4,
          shadowColor: AppColors.textHint.withValues(alpha: 0.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: AppColors.surface,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Task title (large, prominent) ──────────────
                Text(
                  task.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 22,
                    height: 1.3,
                  ),
                ),

                // ── Notes preview ─────────────────────────────
                if (task.notes.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    task.notes,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                const SizedBox(height: 24),

                // ── Metadata row (due date + creation date) ───
                Row(
                  children: [
                    if (task.dueDate != null) ...[
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 14,
                        color: _isDueOverdue(task.dueDate!)
                            ? AppColors.overdue
                            : AppColors.textHint,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Due ${dateFormat.format(task.dueDate!)}',
                        style: TextStyle(
                          fontSize: 13,
                          color: _isDueOverdue(task.dueDate!)
                              ? AppColors.overdue
                              : AppColors.textHint,
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    const Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Captured ${dateFormat.format(task.createdAt)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _isDueOverdue(DateTime dueDate) {
    return dueDate.isBefore(DateTime.now());
  }
}
