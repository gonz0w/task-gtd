import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';

/// Medium-density task row per CONTEXT.md.
///
/// Layout: Leading checkbox | Title + notes preview |
///         Trailing (subtask badge + due date badge).
///
/// Overdue styling: only the due date text changes to warm coral
/// ([AppColors.overdue]). No row background tint, no icons.
class TaskRow extends StatelessWidget {
  const TaskRow({
    required this.task,
    required this.onToggleComplete,
    this.onTap,
    this.onDismissed,
    super.key,
  });

  /// The task to display.
  final TaskModel task;

  /// Called when the checkbox is toggled.
  final ValueChanged<bool> onToggleComplete;

  /// Called when the row is tapped (opens detail panel in Plan 04).
  final VoidCallback? onTap;

  /// Called when the row is swiped to dismiss (soft-delete).
  final VoidCallback? onDismissed;

  bool get _isOverdue =>
      task.dueDate != null &&
      task.dueDate!.isBefore(DateTime.now()) &&
      !task.isCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      onDismissed: onDismissed != null ? (_) => onDismissed!() : null,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.overdue.withValues(alpha: 0.15),
        child: const Icon(Icons.delete_outline, color: AppColors.overdue),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              // ── Checkbox ────────────────────────────────────
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: task.isCompleted,
                  onChanged: (value) =>
                      onToggleComplete(value ?? false),
                ),
              ),
              const SizedBox(width: 12),

              // ── Title + notes preview ───────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      task.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (task.notes.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          task.notes,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textHint,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),

              // ── Trailing: subtask badge + due date ──────────
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Subtask count badge
                  if (task.subtaskCount > 0) ...[
                    Text(
                      '${task.subtaskCompleted}/${task.subtaskCount}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],

                  // Due date badge
                  if (task.dueDate != null)
                    Text(
                      _formatDueDate(task.dueDate!),
                      style: TextStyle(
                        color: _isOverdue
                            ? AppColors.overdue
                            : AppColors.textSecondary,
                        fontSize: 12,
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

  /// Formats a due date as relative text.
  static String _formatDueDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(date.year, date.month, date.day);
    final diff = dueDay.difference(today).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';

    // Format as "Mar 15" for other dates
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}
