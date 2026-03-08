import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/theme/warmth_theme_extension.dart';
import 'package:task_gtd/features/engage/domain/eisenhower.dart';
import 'package:task_gtd/features/tasks/domain/energy_level.dart';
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

    final warmth = Theme.of(context).extension<WarmthTheme>()!;

    return Container(
      width: 400,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        border: Border(
          left: BorderSide(
            color: isDark ? AppColors.darkDivider : AppColors.divider,
          ),
        ),
        boxShadow: warmth.cardShadow,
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
                    const EdgeInsets.fromLTRB(Spacing.lg, Spacing.md, Spacing.sm, 0),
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
                  padding: const EdgeInsets.all(Spacing.lg),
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

                    const SizedBox(height: Spacing.lg),

                    // ── Due date ──────────────────────────────
                    _DateSection(
                      taskId: widget.taskId,
                      label: 'due date',
                      icon: Icons.event,
                      date: task.dueDate,
                      onDateChanged: (date) => ref
                          .read(
                            taskDetailMutationsProvider(
                              widget.taskId,
                            ).notifier,
                          )
                          .updateDueDate(date),
                    ),

                    const SizedBox(height: Spacing.sm),

                    // ── Defer date ────────────────────────────
                    _DateSection(
                      taskId: widget.taskId,
                      label: 'defer until',
                      icon: Icons.schedule,
                      date: task.deferDate,
                      onDateChanged: (date) => ref
                          .read(
                            taskDetailMutationsProvider(
                              widget.taskId,
                            ).notifier,
                          )
                          .updateDeferDate(date),
                    ),

                    const SizedBox(height: Spacing.sm),

                    // ── Repeat ────────────────────────────────
                    _RepeatSection(
                      taskId: widget.taskId,
                      rrule: task.recurrenceRule,
                      recurrenceType: task.recurrenceType,
                      dueDate: task.dueDate,
                    ),

                    const SizedBox(height: Spacing.sm),

                    // ── Priority (Eisenhower) ─────────────────
                    _EisenhowerField(
                      taskId: widget.taskId,
                      quadrant: Eisenhower.fromString(
                        task.eisenhowerQuadrant,
                      ),
                    ),

                    const SizedBox(height: Spacing.sm),

                    // ── Energy Level ─────────────────────────
                    _EnergyField(
                      taskId: widget.taskId,
                      energyLevel: EnergyLevel.fromString(
                        task.energyLevel,
                      ),
                    ),

                    const SizedBox(height: Spacing.sm),

                    // ── Time Estimate ────────────────────────
                    _TimeEstimateField(
                      taskId: widget.taskId,
                      estimatedMinutes: task.estimatedMinutes,
                    ),

                    const SizedBox(height: Spacing.lg + Spacing.xs),
                    Divider(
                      color: isDark
                          ? AppColors.darkDivider
                          : AppColors.divider,
                      height: 1,
                    ),
                    const SizedBox(height: Spacing.md),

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
                    const SizedBox(height: Spacing.sm),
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

                    const SizedBox(height: Spacing.lg + Spacing.xs),
                    Divider(
                      color: isDark
                          ? AppColors.darkDivider
                          : AppColors.divider,
                      height: 1,
                    ),
                    const SizedBox(height: Spacing.md),

                    // ── Subtasks ──────────────────────────────
                    subtasksAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(Spacing.sm),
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

                    const SizedBox(height: Spacing.xxl),
                    Divider(
                      color: isDark
                          ? AppColors.darkDivider
                          : AppColors.divider,
                      height: 1,
                    ),
                    const SizedBox(height: Spacing.md),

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
            padding: EdgeInsets.symmetric(vertical: Spacing.xs + 2),
            child: Row(
              children: [
                Icon(
                  Icons.repeat_rounded,
                  size: 18,
                  color: hasRecurrence
                      ? AppColors.primary
                      : (AppColors.isDark(context)
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary),
                ),
                const SizedBox(width: Spacing.md - 2),
                Expanded(
                  child: Text(
                    hasRecurrence ? displayText : 'Add repeat schedule',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: hasRecurrence
                          ? (AppColors.isDark(context)
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary)
                          : (AppColors.isDark(context)
                              ? AppColors.darkTextHint
                              : AppColors.textHint),
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: _isExpanded ? 0.25 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: AppColors.isDark(context)
                        ? AppColors.darkTextHint
                        : AppColors.textHint,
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
                  padding: const EdgeInsets.only(top: Spacing.sm),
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
      padding: EdgeInsets.symmetric(vertical: Spacing.xs + 2),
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
                        const SizedBox(width: Spacing.sm),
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
    );
  }
}

/// Energy level picker in the task detail panel.
///
/// Shows icon + text label chips for each energy level.
/// Per CONTEXT.md: "In the detail panel, energy picker shows
/// icon + text label ('High Energy' / 'Medium' / 'Low')."
class _EnergyField extends ConsumerWidget {
  const _EnergyField({
    required this.taskId,
    required this.energyLevel,
  });

  final String taskId;
  final EnergyLevel? energyLevel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = AppColors.isDark(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section label
          Row(
            children: [
              Icon(
                Icons.bolt_rounded,
                size: 16,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: Spacing.xs),
              Text(
                'Energy',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.xs),
          // Energy level chips
          Wrap(
            spacing: Spacing.sm,
            children: [
              for (final level in EnergyLevel.values)
                _EnergyChip(
                  level: level,
                  isSelected: energyLevel == level,
                  isDark: isDark,
                  onTap: () {
                    // Tap selected to deselect (set null), tap unselected to select
                    final newValue = energyLevel == level
                        ? null
                        : level.dbValue;
                    ref
                        .read(
                          taskDetailMutationsProvider(taskId)
                              .notifier,
                        )
                        .updateEnergyLevel(newValue);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Individual energy level chip showing icon + label.
class _EnergyChip extends StatelessWidget {
  const _EnergyChip({
    required this.level,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  final EnergyLevel level;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isDark ? level.darkColor : level.color;

    return InkWell(
      borderRadius: BorderRadius.circular(Spacing.sm),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.sm + 2,
          vertical: Spacing.xs,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.18)
              : Colors.transparent,
          border: Border.all(
            color: isSelected
                ? color.withValues(alpha: 0.5)
                : (isDark
                    ? AppColors.darkDivider
                    : AppColors.divider),
          ),
          borderRadius: BorderRadius.circular(Spacing.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              level.icon,
              size: 14,
              color: isSelected
                  ? color
                  : (isDark
                      ? AppColors.darkTextHint
                      : AppColors.textHint),
            ),
            const SizedBox(width: Spacing.xs),
            Text(
              level.label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected
                    ? color
                    : (isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Time estimate preset chips in the task detail panel.
///
/// Shows preset buttons: 5m, 15m, 30m, 1h, 2h.
/// Per CONTEXT.md: "Preset chips only — no custom input field."
/// The 2h chip has a tooltip: "Tasks over 2 hours should be broken down further."
class _TimeEstimateField extends ConsumerWidget {
  const _TimeEstimateField({
    required this.taskId,
    required this.estimatedMinutes,
  });

  final String taskId;
  final int? estimatedMinutes;

  static const _presets = [
    (minutes: 5, label: '5m'),
    (minutes: 15, label: '15m'),
    (minutes: 30, label: '30m'),
    (minutes: 60, label: '1h'),
    (minutes: 120, label: '2h'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = AppColors.isDark(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section label
          Row(
            children: [
              Icon(
                Icons.timer_outlined,
                size: 16,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: Spacing.xs),
              Text(
                'Time Estimate',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.xs),
          // Time preset chips
          Wrap(
            spacing: Spacing.sm,
            children: [
              for (final preset in _presets)
                _TimeChip(
                  label: preset.label,
                  isSelected: estimatedMinutes == preset.minutes,
                  isDark: isDark,
                  tooltip: preset.minutes == 120
                      ? 'Tasks over 2 hours should be broken down further'
                      : null,
                  onTap: () {
                    // Tap selected to clear, tap unselected to set
                    final newValue = estimatedMinutes == preset.minutes
                        ? null
                        : preset.minutes;
                    ref
                        .read(
                          taskDetailMutationsProvider(taskId)
                              .notifier,
                        )
                        .updateEstimatedMinutes(newValue);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Individual time estimate chip.
class _TimeChip extends StatelessWidget {
  const _TimeChip({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
    this.tooltip,
  });

  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final accentColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    Widget chip = InkWell(
      borderRadius: BorderRadius.circular(Spacing.sm),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.sm + 2,
          vertical: Spacing.xs,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withValues(alpha: 0.15)
              : Colors.transparent,
          border: Border.all(
            color: isSelected
                ? accentColor.withValues(alpha: 0.4)
                : (isDark
                    ? AppColors.darkDivider
                    : AppColors.divider),
          ),
          borderRadius: BorderRadius.circular(Spacing.sm),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isSelected
                ? (isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary)
                : accentColor,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );

    if (tooltip != null) {
      chip = Tooltip(message: tooltip!, child: chip);
    }

    return chip;
  }
}

/// Expandable inline date picker section in the task detail panel.
///
/// Tapping the header row expands to reveal quick-pick buttons (Today,
/// Tomorrow, Next Week, etc.) and a compact calendar month view.
/// Follows the same AnimatedSize slide-in pattern as [_RepeatSection].
class _DateSection extends StatefulWidget {
  const _DateSection({
    required this.taskId,
    required this.label,
    required this.icon,
    required this.date,
    required this.onDateChanged,
  });

  final String taskId;
  final String label;
  final IconData icon;
  final DateTime? date;
  final ValueChanged<DateTime?> onDateChanged;

  @override
  State<_DateSection> createState() => _DateSectionState();
}

class _DateSectionState extends State<_DateSection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = AppColors.isDark(context);
    final hasDate = widget.date != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Header row ──────────────────────────────────────
        InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: Spacing.xs + 2),
            child: Row(
              children: [
                Icon(
                  widget.icon,
                  size: 18,
                  color: hasDate
                      ? AppColors.primary
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary),
                ),
                const SizedBox(width: Spacing.md - 2),
                Expanded(
                  child: Text(
                    hasDate
                        ? _formatDate(widget.date!)
                        : 'Add ${widget.label}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: hasDate
                          ? (isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary)
                          : (isDark
                              ? AppColors.darkTextHint
                              : AppColors.textHint),
                    ),
                  ),
                ),
                if (hasDate)
                  IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    color: isDark
                        ? AppColors.darkTextHint
                        : AppColors.textHint,
                    onPressed: () {
                      widget.onDateChanged(null);
                      setState(() => _isExpanded = false);
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 24,
                      minHeight: 24,
                    ),
                    tooltip: 'Clear ${widget.label}',
                  ),
                AnimatedRotation(
                  turns: _isExpanded ? 0.25 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: isDark
                        ? AppColors.darkTextHint
                        : AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Expanded inline picker ──────────────────────────
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: _isExpanded
              ? Padding(
                  padding: const EdgeInsets.only(top: Spacing.xs),
                  child: _InlineDatePicker(
                    selectedDate: widget.date,
                    onDateSelected: (date) {
                      widget.onDateChanged(date);
                      setState(() => _isExpanded = false);
                    },
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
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

/// Compact inline date picker with quick-pick chips and a calendar grid.
///
/// Designed for the 400px detail panel — fits without scrolling.
class _InlineDatePicker extends StatefulWidget {
  const _InlineDatePicker({
    required this.selectedDate,
    required this.onDateSelected,
  });

  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  @override
  State<_InlineDatePicker> createState() => _InlineDatePickerState();
}

class _InlineDatePickerState extends State<_InlineDatePicker> {
  late DateTime _displayMonth;

  @override
  void initState() {
    super.initState();
    _displayMonth = widget.selectedDate ?? DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = AppColors.isDark(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Quick-pick chips ──────────────────────────────
        Wrap(
          spacing: Spacing.xs + 2,
          runSpacing: Spacing.xs,
          children: [
            _QuickChip(
              label: 'Today',
              onTap: () => widget.onDateSelected(today),
              isSelected: _isSameDay(widget.selectedDate, today),
            ),
            _QuickChip(
              label: 'Tomorrow',
              onTap: () => widget.onDateSelected(
                today.add(const Duration(days: 1)),
              ),
              isSelected: _isSameDay(
                widget.selectedDate,
                today.add(const Duration(days: 1)),
              ),
            ),
            _QuickChip(
              label: 'Next Week',
              onTap: () {
                // Next Monday
                final daysUntilMonday = (DateTime.monday - today.weekday + 7) % 7;
                final nextMon = today.add(
                  Duration(days: daysUntilMonday == 0 ? 7 : daysUntilMonday),
                );
                widget.onDateSelected(nextMon);
              },
              isSelected: false,
            ),
            _QuickChip(
              label: 'In 3 days',
              onTap: () => widget.onDateSelected(
                today.add(const Duration(days: 3)),
              ),
              isSelected: false,
            ),
          ],
        ),

        const SizedBox(height: Spacing.sm),

        // ── Month navigation ─────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left, size: 18),
              onPressed: () => setState(() {
                _displayMonth = DateTime(
                  _displayMonth.year,
                  _displayMonth.month - 1,
                );
              }),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 28,
                minHeight: 28,
              ),
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
            Text(
              _monthYear(_displayMonth),
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right, size: 18),
              onPressed: () => setState(() {
                _displayMonth = DateTime(
                  _displayMonth.year,
                  _displayMonth.month + 1,
                );
              }),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 28,
                minHeight: 28,
              ),
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ],
        ),

        const SizedBox(height: Spacing.xs),

        // ── Day-of-week headers ──────────────────────────
        Row(
          children: ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su']
              .map(
                (d) => Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isDark
                            ? AppColors.darkTextHint
                            : AppColors.textHint,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),

        const SizedBox(height: 2),  // tight spacing for compact calendar

        // ── Calendar grid ────────────────────────────────
        _buildCalendarGrid(theme, isDark, today),
      ],
    );
  }

  Widget _buildCalendarGrid(ThemeData theme, bool isDark, DateTime today) {
    final firstOfMonth = DateTime(_displayMonth.year, _displayMonth.month, 1);
    // Monday = 1, so offset is (weekday - 1)
    final startOffset = (firstOfMonth.weekday - 1) % 7;
    final daysInMonth = DateTime(
      _displayMonth.year,
      _displayMonth.month + 1,
      0,
    ).day;

    final cells = <Widget>[];

    // Empty leading cells
    for (var i = 0; i < startOffset; i++) {
      cells.add(const SizedBox.shrink());
    }

    // Day cells
    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_displayMonth.year, _displayMonth.month, day);
      final isToday = _isSameDay(date, today);
      final isSelected = _isSameDay(date, widget.selectedDate);
      final isPast = date.isBefore(today);

      cells.add(
        GestureDetector(
          onTap: () => widget.onDateSelected(date),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary.withValues(alpha: 0.15)
                  : null,
              border: isToday
                  ? Border.all(
                      color: AppColors.primary.withValues(alpha: 0.5),
                      width: 1,
                    )
                  : null,
              borderRadius: BorderRadius.circular(Spacing.xs + 2),
            ),
            child: Text(
              '$day',
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : null,
                color: isSelected
                    ? AppColors.primary
                    : isPast
                        ? (isDark
                            ? AppColors.darkTextHint
                            : AppColors.textHint)
                        : (isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary),
              ),
            ),
          ),
        ),
      );
    }

    // Build rows of 7
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 7) {
      final rowCells = <Widget>[];
      for (var j = i; j < i + 7; j++) {
        rowCells.add(
          Expanded(
            child: SizedBox(
              height: 30,
              child: j < cells.length ? cells[j] : const SizedBox.shrink(),
            ),
          ),
        );
      }
      rows.add(Row(children: rowCells));
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: rows,
    );
  }

  bool _isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static String _monthYear(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}

/// Small chip for quick date selection.
class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.label,
    required this.onTap,
    required this.isSelected,
  });

  final String label;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Spacing.md - 2,
          vertical: Spacing.xs + 1,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.15)
              : (isDark
                  ? AppColors.darkSurface
                  : AppColors.sidebarBackground),
          borderRadius: BorderRadius.circular(Spacing.sm),
          border: isSelected
              ? Border.all(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  width: 1,
                )
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected
                ? AppColors.primary
                : (isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}
