import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/tasks/domain/subtask_model.dart';
import 'package:task_gtd/features/tasks/presentation/providers/subtask_provider.dart';

/// Subtask list widget with always-ready input, reordering, and
/// individual completion.
///
/// - Each subtask row: checkbox | title | optional due date badge
/// - Always-ready empty input at the bottom (Google Keep style)
/// - Reorderable via drag-and-drop (ReorderableListView)
/// - Completing a subtask checks its checkbox
/// - Deleting a subtask via swipe-to-dismiss (soft-delete)
/// - One level only — no nesting
class SubtaskList extends ConsumerStatefulWidget {
  const SubtaskList({
    required this.taskId,
    required this.subtasks,
    super.key,
  });

  /// The parent task ID.
  final String taskId;

  /// The current list of subtasks.
  final List<SubtaskModel> subtasks;

  @override
  ConsumerState<SubtaskList> createState() => _SubtaskListState();
}

class _SubtaskListState extends ConsumerState<SubtaskList> {
  final _addController = TextEditingController();
  final _addFocusNode = FocusNode();

  @override
  void dispose() {
    _addController.dispose();
    _addFocusNode.dispose();
    super.dispose();
  }

  void _addSubtask() {
    final title = _addController.text.trim();
    if (title.isEmpty) return;

    ref
        .read(subtaskMutationsProvider(widget.taskId).notifier)
        .addSubtask(title);
    _addController.clear();
    _addFocusNode.requestFocus();
  }

  void _onReorder(int oldIndex, int newIndex) {
    // ReorderableListView adjusts newIndex when moving down
    var adjustedIndex = newIndex;
    if (oldIndex < adjustedIndex) {
      adjustedIndex -= 1;
    }

    final items = List<SubtaskModel>.from(widget.subtasks);
    final item = items.removeAt(oldIndex);
    items.insert(adjustedIndex, item);

    final orderedIds = items.map((s) => s.id).toList();
    ref
        .read(subtaskMutationsProvider(widget.taskId).notifier)
        .reorder(orderedIds);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Section header ──────────────────────────────────
        Padding(
          padding: const EdgeInsets.only(bottom: Spacing.sm),
          child: Text(
            'Subtasks',
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.isDark(context)
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // ── Subtask list (reorderable) ──────────────────────
        if (widget.subtasks.isNotEmpty)
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorder: _onReorder,
            itemCount: widget.subtasks.length,
            proxyDecorator: (child, index, animation) {
              return Material(
                elevation: 2,
                borderRadius: BorderRadius.circular(Spacing.xs),
                child: child,
              );
            },
            itemBuilder: (context, index) {
              final subtask = widget.subtasks[index];
              return _SubtaskRow(
                key: ValueKey(subtask.id),
                subtask: subtask,
                index: index,
                taskId: widget.taskId,
              );
            },
          ),

        // ── Always-ready add input ──────────────────────────
        Padding(
          padding: const EdgeInsets.only(top: Spacing.xs),
          child: Row(
            children: [
              Icon(
                Icons.add_rounded,
                size: 18,
                color: AppColors.isDark(context)
                    ? AppColors.darkTextHint
                    : AppColors.textHint,
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: KeyboardListener(
                  focusNode: FocusNode(),
                  onKeyEvent: (event) {
                    if (event is KeyDownEvent &&
                        event.logicalKey == LogicalKeyboardKey.enter) {
                      _addSubtask();
                    }
                  },
                  child: TextField(
                    controller: _addController,
                    focusNode: _addFocusNode,
                    decoration: InputDecoration(
                      hintText: 'Add a subtask...',
                      hintStyle: TextStyle(
                        color: AppColors.isDark(context)
                            ? AppColors.darkTextHint
                            : AppColors.textHint,
                        fontSize: 13,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding:
                          EdgeInsets.symmetric(vertical: Spacing.xs + 2),
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.isDark(context)
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                    onSubmitted: (_) => _addSubtask(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Individual subtask row with checkbox, title, due date, drag handle,
/// and swipe-to-dismiss.
class _SubtaskRow extends ConsumerWidget {
  const _SubtaskRow({
    required this.subtask,
    required this.index,
    required this.taskId,
    super.key,
  });

  final SubtaskModel subtask;
  final int index;
  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Dismissible(
      key: ValueKey('dismiss-${subtask.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        ref
            .read(subtaskMutationsProvider(taskId).notifier)
            .deleteSubtask(subtask.id);
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: Spacing.md),
        color: AppColors.overdue.withValues(alpha: 0.15),
        child: const Icon(
          Icons.delete_outline,
          color: AppColors.overdue,
          size: 18,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            // ── Drag handle ──────────────────────────────────
            ReorderableDragStartListener(
              index: index,
              child: Icon(
                Icons.drag_indicator,
                size: 16,
                color: AppColors.isDark(context)
                    ? AppColors.darkTextHint
                    : AppColors.textHint,
              ),
            ),
            const SizedBox(width: Spacing.xs),

            // ── Checkbox ─────────────────────────────────────
            SizedBox(
              width: 20,
              height: 20,
              child: Checkbox(
                value: subtask.isCompleted,
                onChanged: (value) {
                  final notifier = ref.read(
                    subtaskMutationsProvider(taskId).notifier,
                  );
                  if (value ?? false) {
                    notifier.completeSubtask(subtask.id);
                  } else {
                    notifier.uncompleteSubtask(subtask.id);
                  }
                },
              ),
            ),
            const SizedBox(width: Spacing.sm),

            // ── Title ────────────────────────────────────────
            Expanded(
              child: Text(
                subtask.title,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.isDark(context)
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                  decoration: subtask.isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // ── Due date badge ───────────────────────────────
            if (subtask.dueDate != null)
              Padding(
                padding: const EdgeInsets.only(left: Spacing.sm),
                child: Text(
                  _formatDueDate(subtask.dueDate!),
                  style: TextStyle(
                    fontSize: 11,
                    color: _isOverdue(subtask)
                        ? AppColors.overdue
                        : AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  bool _isOverdue(SubtaskModel subtask) {
    return subtask.dueDate != null &&
        subtask.dueDate!.isBefore(DateTime.now()) &&
        !subtask.isCompleted;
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
