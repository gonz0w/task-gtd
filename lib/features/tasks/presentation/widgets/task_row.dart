import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:task_gtd/features/tasks/presentation/providers/subtask_provider.dart';

/// Medium-density task row per CONTEXT.md.
///
/// Layout: Leading checkbox | Title + notes preview |
///         Trailing (subtask badge + due date badge).
///
/// Overdue styling: only the due date text changes to warm coral
/// ([AppColors.overdue]). No row background tint, no icons.
///
/// Subtask inline expand: A disclosure arrow appears when
/// subtaskCount > 0. Clicking it expands subtasks inline below
/// the parent task row.
class TaskRow extends ConsumerStatefulWidget {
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

  /// Called when the row is tapped (opens detail panel).
  final VoidCallback? onTap;

  /// Called when the row is swiped to dismiss (soft-delete).
  final VoidCallback? onDismissed;

  @override
  ConsumerState<TaskRow> createState() => _TaskRowState();
}

class _TaskRowState extends ConsumerState<TaskRow> {
  bool _isExpanded = false;

  bool get _isOverdue =>
      widget.task.dueDate != null &&
      widget.task.dueDate!.isBefore(DateTime.now()) &&
      !widget.task.isCompleted;

  bool get _hasSubtasks => widget.task.subtaskCount > 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Main task row ───────────────────────────────────
        Dismissible(
          key: ValueKey(widget.task.id),
          direction: DismissDirection.endToStart,
          onDismissed: widget.onDismissed != null
              ? (_) => widget.onDismissed!()
              : null,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: AppColors.overdue.withValues(alpha: 0.15),
            child: const Icon(
              Icons.delete_outline,
              color: AppColors.overdue,
            ),
          ),
          child: InkWell(
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              child: Row(
                children: [
                  // ── Disclosure arrow ──────────────────────
                  if (_hasSubtasks)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isExpanded = !_isExpanded;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: AnimatedRotation(
                          turns: _isExpanded ? 0.25 : 0,
                          duration:
                              const Duration(milliseconds: 200),
                          child: const Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: AppColors.textHint,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 22),

                  // ── Checkbox ──────────────────────────────
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: widget.task.isCompleted,
                      onChanged: (value) =>
                          widget.onToggleComplete(value ?? false),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // ── Title + notes preview ─────────────────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.task.title,
                          style:
                              theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textPrimary,
                            decoration: widget.task.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (widget.task.notes.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              widget.task.notes,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(
                                color: AppColors.textHint,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),

                  // ── Trailing: subtask badge + due date ────
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Subtask count badge
                      if (_hasSubtasks) ...[
                        Text(
                          '${widget.task.subtaskCompleted}/'
                          '${widget.task.subtaskCount}',
                          style:
                              theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],

                      // Due date badge
                      if (widget.task.dueDate != null)
                        Text(
                          _formatDueDate(widget.task.dueDate!),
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
        ),

        // ── Inline subtask expand ───────────────────────────
        if (_isExpanded && _hasSubtasks)
          _InlineSubtaskList(taskId: widget.task.id),
      ],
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

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}

/// Inline subtask list shown when a task row is expanded.
///
/// Displays indented subtask rows with checkboxes beneath the parent task.
class _InlineSubtaskList extends ConsumerWidget {
  const _InlineSubtaskList({required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subtasksAsync = ref.watch(subtaskListProvider(taskId));
    final theme = Theme.of(context);

    return subtasksAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.only(left: 56, top: 4, bottom: 4),
        child: SizedBox(
          height: 16,
          width: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (subtasks) {
        if (subtasks.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(left: 56),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: subtasks.map((subtask) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: Checkbox(
                        value: subtask.isCompleted,
                        onChanged: (value) {
                          final notifier = ref.read(
                            subtaskMutationsProvider(taskId)
                                .notifier,
                          );
                          if (value ?? false) {
                            notifier
                                .completeSubtask(subtask.id);
                          } else {
                            notifier
                                .uncompleteSubtask(subtask.id);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        subtask.title,
                        style:
                            theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textPrimary,
                          decoration: subtask.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (subtask.dueDate != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 8,
                          right: 16,
                        ),
                        child: Text(
                          _formatSubtaskDueDate(
                            subtask.dueDate!,
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            color: subtask.dueDate!
                                        .isBefore(DateTime.now()) &&
                                    !subtask.isCompleted
                                ? AppColors.overdue
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  static String _formatSubtaskDueDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(date.year, date.month, date.day);
    final diff = dueDay.difference(today).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}
