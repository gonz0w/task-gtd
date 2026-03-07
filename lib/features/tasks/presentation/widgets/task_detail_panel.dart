import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/features/engage/domain/eisenhower.dart';
import 'package:task_gtd/features/tasks/domain/recurrence_model.dart';
import 'package:task_gtd/features/tasks/presentation/providers/subtask_provider.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_detail_provider.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/notes_editor.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/recurrence_picker.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/subtask_list.dart';

/// Right-side sliding detail panel for task editing.
///
/// Slides in from the right when a task is selected.
/// Panel width: 400px. Layout is scrollable.
/// Content:
///   1. Title (editable TextField, auto-save debounced ~500ms)
///   2. Due date picker
///   3. Defer date picker
///   4. Notes section (NotesEditor with flutter_quill)
///   5. Subtasks section (SubtaskList)
///   6. Delete button at bottom
///
/// Close button (X) in top-right corner to deselect the task.
class TaskDetailPanel extends ConsumerStatefulWidget {
  const TaskDetailPanel({
    required this.taskId,
    required this.onClose,
    super.key,
  });

  /// The ID of the task to display/edit.
  final String taskId;

  /// Called when the close button is pressed.
  final VoidCallback onClose;

  @override
  ConsumerState<TaskDetailPanel> createState() =>
      _TaskDetailPanelState();
}

class _TaskDetailPanelState extends ConsumerState<TaskDetailPanel> {
  final _titleController = TextEditingController();
  Timer? _titleDebounce;
  bool _titleInitialized = false;

  @override
  void dispose() {
    _titleDebounce?.cancel();
    _titleController.dispose();
    super.dispose();
  }

  void _onTitleChanged(String value) {
    _titleDebounce?.cancel();
    _titleDebounce = Timer(const Duration(milliseconds: 500), () {
      ref
          .read(
            taskDetailMutationsProvider(widget.taskId).notifier,
          )
          .updateTitle(value);
    });
  }

  Future<void> _pickDate({
    required DateTime? currentDate,
    required Future<void> Function(DateTime?) onPicked,
  }) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: currentDate ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      await onPicked(picked);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content:
            const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.overdue,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await ref
          .read(
            taskDetailMutationsProvider(widget.taskId).notifier,
          )
          .deleteTask();
      widget.onClose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final taskAsync = ref.watch(taskDetailProvider(widget.taskId));
    final subtasksAsync =
        ref.watch(subtaskListProvider(widget.taskId));

    final isDark = AppColors.isDark(context);

    return Container(
      width: 400,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        border: Border(
          left: BorderSide(
            color: isDark ? AppColors.darkDivider : AppColors.divider,
          ),
        ),
      ),
      child: taskAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, __) => Center(
          child: Text(
            'Error loading task\n$error',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
        data: (task) {
          if (task == null) {
            // Task was deleted or not found — close panel
            WidgetsBinding.instance.addPostFrameCallback((_) {
              widget.onClose();
            });
            return const SizedBox.shrink();
          }

          // Initialize title controller once
          if (!_titleInitialized) {
            _titleController.text = task.title;
            _titleInitialized = true;
          }

          return Column(
            children: [
              // ── Header with close button ────────────────────
              Padding(
                padding:
                    const EdgeInsets.fromLTRB(16, 12, 8, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Task Details',
                        style:
                            theme.textTheme.titleSmall?.copyWith(
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                      onPressed: widget.onClose,
                      tooltip: 'Close',
                    ),
                  ],
                ),
              ),

              Divider(
                color: isDark
                    ? AppColors.darkDivider
                    : AppColors.divider,
                height: 1,
              ),

              // ── Scrollable content ─────────────────────────
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // ── Title ─────────────────────────────────
                    TextField(
                      controller: _titleController,
                      onChanged: _onTitleChanged,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Task title',
                        hintStyle: TextStyle(
                          color: isDark
                              ? AppColors.darkTextHint
                              : AppColors.textHint,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      maxLines: null,
                    ),

                    const SizedBox(height: 16),

                    // ── Due date ──────────────────────────────
                    _DateField(
                      label: 'Due date',
                      icon: Icons.event,
                      date: task.dueDate,
                      onTap: () => _pickDate(
                        currentDate: task.dueDate,
                        onPicked: (date) => ref
                            .read(
                              taskDetailMutationsProvider(
                                widget.taskId,
                              ).notifier,
                            )
                            .updateDueDate(date),
                      ),
                      onClear: task.dueDate != null
                          ? () => ref
                              .read(
                                taskDetailMutationsProvider(
                                  widget.taskId,
                                ).notifier,
                              )
                              .updateDueDate(null)
                          : null,
                    ),

                    const SizedBox(height: 8),

                    // ── Defer date ────────────────────────────
                    _DateField(
                      label: 'Defer until',
                      icon: Icons.schedule,
                      date: task.deferDate,
                      onTap: () => _pickDate(
                        currentDate: task.deferDate,
                        onPicked: (date) => ref
                            .read(
                              taskDetailMutationsProvider(
                                widget.taskId,
                              ).notifier,
                            )
                            .updateDeferDate(date),
                      ),
                      onClear: task.deferDate != null
                          ? () => ref
                              .read(
                                taskDetailMutationsProvider(
                                  widget.taskId,
                                ).notifier,
                              )
                              .updateDeferDate(null)
                          : null,
                    ),

                    const SizedBox(height: 8),

                    // ── Repeat ────────────────────────────────
                    _RepeatSection(
                      taskId: widget.taskId,
                      rrule: task.recurrenceRule,
                      recurrenceType: task.recurrenceType,
                      dueDate: task.dueDate,
                    ),

                    const SizedBox(height: 8),

                    // ── Priority (Eisenhower) ─────────────────
                    _EisenhowerField(
                      taskId: widget.taskId,
                      quadrant: Eisenhower.fromString(
                        task.eisenhowerQuadrant,
                      ),
                    ),

                    const SizedBox(height: 20),
                    Divider(
                      color: isDark
                          ? AppColors.darkDivider
                          : AppColors.divider,
                      height: 1,
                    ),
                    const SizedBox(height: 16),

                    // ── Notes ─────────────────────────────────
                    Text(
                      'Notes',
                      style:
                          theme.textTheme.titleSmall?.copyWith(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    NotesEditor(
                      initialMarkdown: task.notes,
                      onSave: (markdown) {
                        ref
                            .read(
                              taskDetailMutationsProvider(
                                widget.taskId,
                              ).notifier,
                            )
                            .updateNotes(markdown);
                      },
                    ),

                    const SizedBox(height: 20),
                    Divider(
                      color: isDark
                          ? AppColors.darkDivider
                          : AppColors.divider,
                      height: 1,
                    ),
                    const SizedBox(height: 16),

                    // ── Subtasks ──────────────────────────────
                    subtasksAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(8),
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                      error: (error, __) => Text(
                        'Error loading subtasks: $error',
                        style: const TextStyle(
                          color: AppColors.overdue,
                          fontSize: 12,
                        ),
                      ),
                      data: (subtasks) => SubtaskList(
                        taskId: widget.taskId,
                        subtasks: subtasks,
                      ),
                    ),

                    const SizedBox(height: 32),
                    Divider(
                      color: isDark
                          ? AppColors.darkDivider
                          : AppColors.divider,
                      height: 1,
                    ),
                    const SizedBox(height: 16),

                    // ── Delete button ─────────────────────────
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _confirmDelete,
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 18,
                        ),
                        label: const Text('Delete task'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.overdue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Expandable "Repeat" section in the task detail panel.
///
/// Shows current recurrence summary if set, or "None" with an "Add" button.
/// Tapping expands to reveal the full [RecurrencePicker].
class _RepeatSection extends ConsumerStatefulWidget {
  const _RepeatSection({
    required this.taskId,
    this.rrule,
    this.recurrenceType,
    this.dueDate,
  });

  final String taskId;
  final String? rrule;
  final String? recurrenceType;
  final DateTime? dueDate;

  @override
  ConsumerState<_RepeatSection> createState() => _RepeatSectionState();
}

class _RepeatSectionState extends ConsumerState<_RepeatSection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasRecurrence =
        widget.rrule != null && widget.rrule!.isNotEmpty;
    final displayText = hasRecurrence
        ? RecurrenceDisplay.toHumanReadable(widget.rrule!)
        : 'None';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Header row ──────────────────────────────────────
        InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(
                  Icons.repeat_rounded,
                  size: 18,
                  color: hasRecurrence
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    hasRecurrence ? displayText : 'Add repeat schedule',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: hasRecurrence
                          ? AppColors.textPrimary
                          : AppColors.textHint,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: _isExpanded ? 0.25 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Expanded picker ─────────────────────────────────
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: _isExpanded
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: RecurrencePicker(
                    initialRrule: widget.rrule,
                    initialType: widget.recurrenceType,
                    dueDate: widget.dueDate,
                    onChanged: (rrule, type) {
                      ref
                          .read(
                            taskDetailMutationsProvider(
                              widget.taskId,
                            ).notifier,
                          )
                          .updateRecurrence(rrule, type);
                    },
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Eisenhower quadrant picker row in the task detail panel.
///
/// Uses a DropdownButton with all four quadrant options, each showing
/// the quadrant's colored icon and GTD-friendly label.
class _EisenhowerField extends ConsumerWidget {
  const _EisenhowerField({
    required this.taskId,
    required this.quadrant,
  });

  final String taskId;
  final Eisenhower quadrant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            quadrant.icon,
            size: 18,
            color: quadrant.color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<Eisenhower>(
                value: quadrant,
                isDense: true,
                isExpanded: true,
                style: theme.textTheme.bodyMedium,
                items: Eisenhower.values.map((q) {
                  return DropdownMenuItem<Eisenhower>(
                    value: q,
                    child: Row(
                      children: [
                        Icon(q.icon, size: 16, color: q.color),
                        const SizedBox(width: 8),
                        Text(q.label),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) {
                    ref
                        .read(
                          taskDetailMutationsProvider(taskId)
                              .notifier,
                        )
                        .updateEisenhowerQuadrant(newValue.dbValue);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable date field row showing label, date value, and clear action.
class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.icon,
    required this.date,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final IconData icon;
  final DateTime? date;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                date != null
                    ? _formatDate(date!)
                    : 'Add $label',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: date != null
                      ? AppColors.textPrimary
                      : AppColors.textHint,
                ),
              ),
            ),
            if (onClear != null)
              IconButton(
                icon: const Icon(Icons.close, size: 16),
                color: AppColors.textHint,
                onPressed: onClear,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 24,
                  minHeight: 24,
                ),
                tooltip: 'Clear $label',
              ),
          ],
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateDay = DateTime(date.year, date.month, date.day);
    final diff = dateDay.difference(today).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
