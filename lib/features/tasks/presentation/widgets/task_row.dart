import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/clarify/presentation/providers/clarify_providers.dart';
import 'package:task_gtd/features/contexts/domain/context_model.dart';
import 'package:task_gtd/features/contexts/presentation/providers/context_providers.dart';
import 'package:task_gtd/features/engage/domain/eisenhower.dart';
import 'package:task_gtd/features/focus/domain/task_suggestion_engine.dart';
import 'package:task_gtd/features/focus/presentation/providers/focus_session_providers.dart';
import 'package:task_gtd/features/projects/domain/project_model.dart';
import 'package:task_gtd/features/projects/presentation/providers/project_providers.dart';
import 'package:task_gtd/features/tags/domain/tag_model.dart';
import 'package:task_gtd/features/tags/presentation/providers/tag_providers.dart';
import 'package:task_gtd/features/tasks/data/task_repository.dart';
import 'package:task_gtd/features/tasks/domain/energy_level.dart';
import 'package:task_gtd/features/tasks/domain/recurrence_model.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:task_gtd/features/tasks/presentation/providers/selection_provider.dart';
import 'package:task_gtd/features/tasks/presentation/providers/subtask_provider.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_detail_provider.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/task_row_inline_edit.dart';

/// Medium-density task row per CONTEXT.md.
///
/// Layout: Drag handle | Leading checkbox | Title + notes preview |
///         Trailing (subtask badge + due date badge).
///
/// Overdue styling: only the due date text changes to warm coral
/// ([AppColors.overdue]). No row background tint, no icons.
///
/// Completion animation: When checkbox is toggled to complete:
///   1. Checkbox fills with scale animation
///   2. Title gets strikethrough text decoration
///   3. Brief background flash (subtle green tint)
///   4. After ~1000ms, the row slides out to the right
///
/// Subtask inline expand: A disclosure arrow appears when
/// subtaskCount > 0. Clicking it expands subtasks inline below
/// the parent task row.
///
/// Drag-and-drop: The row supports two drag modes:
///   1. Within-list reordering via [ReorderableDragStartListener]
///      (drag handle icon on the left)
///   2. Cross-list dragging via [LongPressDraggable] to sidebar projects
///      (long-press on the main row body)
class TaskRow extends ConsumerStatefulWidget {
  const TaskRow({
    required this.task,
    required this.onToggleComplete,
    this.onTap,
    this.onDismissed,
    this.dragIndex,
    this.rowIndex = 0,
    this.visibleIndex,
    this.onRangeSelect,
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

  /// Row index for alternating zebra stripe background.
  final int rowIndex;

  /// Index for ReorderableListView drag handle. Null if not in a
  /// reorderable context.
  final int? dragIndex;

  /// Position in the current visible list, for Shift+click range selection.
  final int? visibleIndex;

  /// Called for Shift+click range selection with (start, end) indices.
  final void Function(int start, int end)? onRangeSelect;

  @override
  ConsumerState<TaskRow> createState() => _TaskRowState();
}

class _TaskRowState extends ConsumerState<TaskRow>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  bool _isHovered = false;
  bool _isEditing = false;

  /// Controls the completion animation sequence.
  late final AnimationController _completionController;
  late final Animation<double> _checkScaleAnimation;
  late final Animation<Color?> _flashAnimation;

  /// Whether we're currently playing the completion animation.
  bool _isAnimatingCompletion = false;

  /// Whether to show the strikethrough decoration during animation.
  bool _showStrikethrough = false;

  bool get _isOverdue =>
      widget.task.dueDate != null &&
      widget.task.dueDate!.isBefore(DateTime.now()) &&
      !widget.task.isCompleted;

  bool get _hasSubtasks => widget.task.subtaskCount > 0;

  @override
  void initState() {
    super.initState();

    // Total animation: ~1200ms
    // 0-200ms: checkbox scale pulse
    // 0-300ms: background flash
    // 100ms: strikethrough appears
    // 800ms-1200ms: slide out
    _completionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Checkbox scale: pulse from 1.0 → 1.3 → 1.0 in first 200ms
    _checkScaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1, end: 1.3)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.3, end: 1)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _completionController,
        curve: const Interval(0, 0.17), // 0-200ms of 1200ms
      ),
    );

    // Background flash: subtle green tint in first 300ms
    _flashAnimation = ColorTween(
      begin: Colors.transparent,
      end: AppColors.success.withValues(alpha: 0.08),
    ).animate(
      CurvedAnimation(
        parent: _completionController,
        curve: const Interval(0, 0.25, curve: Curves.easeInOut),
      ),
    );

    _completionController
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          // Animation done — fire the actual completion callback.
          // Do NOT reset the controller or clear animation state here.
          // The row stays off-screen (slid to the right) until the
          // stream update removes this widget from the list.
          widget.onToggleComplete(true);
        }
      })
      // Show strikethrough after a short delay into the animation
      ..addListener(() {
        if (_completionController.value > 0.08 &&
            !_showStrikethrough &&
            _isAnimatingCompletion) {
          setState(() => _showStrikethrough = true);
        }
      });
  }

  @override
  void dispose() {
    _completionController.dispose();
    super.dispose();
  }

  void _handleCheckboxToggle(bool? value) {
    final completing = value ?? false;

    if (completing && !_isAnimatingCompletion) {
      // Start completion animation
      setState(() => _isAnimatingCompletion = true);
      _completionController.forward();
    } else if (!completing) {
      // Uncomplete immediately (no animation needed)
      widget.onToggleComplete(false);
    }
  }

  /// Enters inline edit mode for the task title.
  void _enterEditMode() {
    setState(() => _isEditing = true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isChecked = widget.task.isCompleted || _isAnimatingCompletion;
    final hasStrikethrough =
        widget.task.isCompleted || _showStrikethrough;

    // ── Multi-select state ─────────────────────────────────
    final isSelected = ref.watch(selectedTaskIdsProvider).contains(widget.task.id);

    // ── Inline edit mode ──────────────────────────────────
    if (_isEditing) {
      return TaskRowInlineEdit(
        task: widget.task,
        onSave: () => setState(() => _isEditing = false),
        onCancel: () => setState(() => _isEditing = false),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Main task row ───────────────────────────────────
        AnimatedBuilder(
          animation: _completionController,
          builder: (context, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: Offset.zero,
                end: const Offset(1.5, 0),
              ).animate(
                CurvedAnimation(
                  parent: _completionController,
                  curve: const Interval(
                    0.67,
                    1,
                    curve: Curves.easeInCubic,
                  ),
                ),
              ),
              child: LongPressDraggable<String>(
                data: widget.task.id,
                delay: const Duration(milliseconds: 300),
                feedback: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(Spacing.sm),
                  color: AppColors.surface,
                  child: Opacity(
                    opacity: 0.85,
                    child: Container(
                      width: 250,
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.lg,
                        vertical: Spacing.md,
                      ),
                      child: Text(
                        widget.task.title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
                childWhenDragging: Opacity(
                  opacity: 0.3,
                  child: _buildDismissibleRow(
                    theme,
                    isChecked,
                    hasStrikethrough,
                    isSelected: isSelected,
                  ),
                ),
                child: _buildDismissibleRow(
                  theme,
                  isChecked,
                  hasStrikethrough,
                  isSelected: isSelected,
                ),
              ),
            );
          },
        ),

        // ── Inline subtask expand ───────────────────────────
        if (_isExpanded && _hasSubtasks)
          _InlineSubtaskList(taskId: widget.task.id),
      ],
    );
  }

  /// Starts a focus session from this task, bypassing the wizard.
  ///
  /// Per CONTEXT.md: "Focus on this" auto-sets duration from task's time
  /// estimate and uses task's energy level.
  void _startFocusOnThisTask() {
    final task = widget.task;
    ref.read(focusSessionProvider.notifier).start(
          durationMinutes: task.estimatedMinutes ?? 25,
          energyLevel: task.energyLevel ?? defaultEnergyForTimeOfDay(),
          initialTaskId: task.id,
          initialTaskTitle: task.title,
          initialEstimatedMinutes: task.estimatedMinutes,
        );
    context.go('/focus');
  }

  Widget _buildDismissibleRow(
    ThemeData theme,
    bool isChecked,
    bool hasStrikethrough, {
    bool isSelected = false,
  }) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Dismissible(
      key: ValueKey('dismiss-${widget.task.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: widget.onDismissed != null
          ? (_) => widget.onDismissed!()
          : null,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: Spacing.lg + Spacing.xs),
        color: AppColors.overdue.withValues(alpha: 0.15),
        child: const Icon(
          Icons.delete_outline,
          color: AppColors.overdue,
        ),
      ),
      child: AnimatedBuilder(
        animation: _flashAnimation,
        builder: (context, child) {
          final isAlternate = widget.rowIndex.isOdd;
          final altColor = isAlternate
              ? AppColors.rowAlt(context)
              : Colors.transparent;
          return Container(
            color: _isAnimatingCompletion
                ? _flashAnimation.value
                : isSelected
                    ? theme.colorScheme.primary.withValues(alpha: 0.12)
                    : _isHovered
                        ? (AppColors.isDark(context)
                            ? Colors.white.withValues(alpha: 0.04)
                            : Colors.black.withValues(alpha: 0.03))
                        : altColor,
            child: child,
          );
        },
        child: Focus(
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent &&
                event.logicalKey == LogicalKeyboardKey.f2 &&
                !_isEditing) {
              _enterEditMode();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: GestureDetector(
          onSecondaryTapDown: (details) {
            _showContextMenu(details.globalPosition);
          },
          onDoubleTap: _enterEditMode,
          child: InkWell(
            onTap: () {
              final isCtrl = HardwareKeyboard.instance.isControlPressed ||
                  HardwareKeyboard.instance.isMetaPressed;
              final isShift = HardwareKeyboard.instance.isShiftPressed;

              if (isCtrl) {
                // Multi-select: toggle this task
                ref.read(selectedTaskIdsProvider.notifier).toggle(widget.task.id);
                ref.read(selectionAnchorProvider.notifier).set(widget.visibleIndex ?? 0);
              } else if (isShift && widget.visibleIndex != null) {
                // Range select: from anchor to current
                final anchor = ref.read(selectionAnchorProvider) ?? 0;
                final current = widget.visibleIndex!;
                final start = anchor < current ? anchor : current;
                final end = anchor < current ? current : anchor;
                widget.onRangeSelect?.call(start, end);
              } else {
                // Normal click: clear multi-select, open detail panel
                final selection = ref.read(selectedTaskIdsProvider);
                if (selection.isNotEmpty) {
                  ref.read(selectedTaskIdsProvider.notifier).clear();
                }
                ref.read(selectionAnchorProvider.notifier).set(widget.visibleIndex ?? 0);
                widget.onTap?.call();
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.sm,
                vertical: Spacing.sm,
              ),
            child: Row(
              children: [
                // ── Drag handle for reordering ────────────
                if (widget.dragIndex != null)
                  ReorderableDragStartListener(
                    index: widget.dragIndex!,
                    child: const MouseRegion(
                      cursor: SystemMouseCursors.grab,
                      child: Padding(
                        padding: EdgeInsets.only(right: Spacing.xs),
                        child: Icon(
                          Icons.drag_indicator_rounded,
                          size: 18,
                          color: AppColors.textHint,
                        ),
                      ),
                    ),
                  )
                else
                  const SizedBox(width: Spacing.sm),

                // ── Disclosure arrow ──────────────────────
                if (_hasSubtasks)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: Spacing.xs),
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
                  const SizedBox(width: Spacing.xl - 2),

                // ── Checkbox with scale animation ──────────
                AnimatedBuilder(
                  animation: _checkScaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _isAnimatingCompletion
                          ? _checkScaleAnimation.value
                          : 1,
                      child: child,
                    );
                  },
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: isChecked,
                      onChanged: _handleCheckboxToggle,
                    ),
                  ),
                ),
                const SizedBox(width: Spacing.md),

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
                          color: AppColors.isDark(context)
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                          decoration: hasStrikethrough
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
                              color: AppColors.isDark(context)
                                  ? AppColors.darkTextHint
                                  : AppColors.textHint,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),

                // ── Trailing: Edit hint + Focus-on-this + Eisenhower + recurrence + subtask badge + due date ────
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Pencil icon on hover — hints at inline editing
                    if (_isHovered && !_isEditing)
                      AnimatedOpacity(
                        opacity: _isHovered ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 150),
                        child: Tooltip(
                          message: 'Edit inline (double-click or F2)',
                          child: InkWell(
                            borderRadius: BorderRadius.circular(Spacing.xs),
                            onTap: _enterEditMode,
                            child: const Padding(
                              padding: EdgeInsets.all(2),
                              child: Icon(
                                Icons.edit_rounded,
                                size: 14,
                                color: AppColors.textHint,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (_isHovered && !_isEditing)
                      const SizedBox(width: Spacing.xs + 2),

                    // "Focus on this" hover-reveal icon
                    if (_isHovered)
                      Tooltip(
                        message: 'Focus on this task',
                        child: InkWell(
                          borderRadius: BorderRadius.circular(Spacing.xs),
                          onTap: _startFocusOnThisTask,
                          child: const Padding(
                            padding: EdgeInsets.all(2),
                            child: Icon(
                              Icons.center_focus_strong,
                              size: 18,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    if (_isHovered)
                      const SizedBox(width: Spacing.xs + 2),

                    // Eisenhower quadrant icon (cycles on tap)
                    _EisenhowerInlineIcon(
                      task: widget.task,
                    ),
                    SizedBox(width: Spacing.xs + 2),

                    // Energy level icon (cycles on tap)
                    _EnergyInlineIcon(task: widget.task),
                    const SizedBox(width: Spacing.xs + 2),

                    // Time estimate badge (only shown when set)
                    if (widget.task.estimatedMinutes != null) ...[
                      _TimeEstimateBadge(minutes: widget.task.estimatedMinutes!),
                      const SizedBox(width: Spacing.sm),
                    ],

                    // Recurrence indicator
                    if (widget.task.recurrenceRule != null &&
                        widget.task.recurrenceRule!.isNotEmpty) ...[
                      const Icon(
                        Icons.repeat_rounded,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: Spacing.xs - 1),
                      Text(
                        RecurrenceDisplay.toHumanReadable(
                          widget.task.recurrenceRule!,
                        ),
                        style:
                            theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: Spacing.sm),
                    ],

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
                      const SizedBox(width: Spacing.sm),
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
        ),
      ),
    ),
    );
  }

  /// Shows the full right-click context menu.
  ///
  /// When multiple tasks are selected (batch mode), shows simplified
  /// batch-aware menu with count labels. When single task, shows full
  /// 10-action menu with cascading submenus.
  void _showContextMenu(Offset position) {
    final task = widget.task;
    final selectedIds = ref.read(selectedTaskIdsProvider);

    // If right-clicked task is not in current selection, replace selection
    if (!selectedIds.contains(task.id)) {
      ref.read(selectedTaskIdsProvider.notifier).clear();
    }

    final currentSelection = ref.read(selectedTaskIdsProvider);
    final isMultiSelect = currentSelection.length > 1;
    final count = currentSelection.length;

    if (isMultiSelect) {
      _showBatchContextMenu(position, currentSelection.toList(), count);
    } else {
      _showSingleContextMenu(position);
    }
  }

  /// Shows batch-aware context menu for multi-select.
  void _showBatchContextMenu(Offset position, List<String> selectedIds, int count) {
    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx + 1,
        position.dy + 1,
      ),
      items: [
        PopupMenuItem<String>(
          value: 'complete',
          child: Row(
            children: [
              const Icon(Icons.check_circle_outline_rounded, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: Spacing.sm),
              Text('Complete $count tasks'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'priority',
          child: Row(
            children: [
              const Icon(Icons.flag_rounded, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: Spacing.sm),
              Expanded(child: Text('Set Priority ($count)')),
              const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textHint),
            ],
          ),
          onTap: () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _showBatchPrioritySubmenu(position, selectedIds);
            });
          },
        ),
        PopupMenuItem<String>(
          value: 'energy',
          child: Row(
            children: [
              const Icon(Icons.bolt_rounded, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: Spacing.sm),
              Expanded(child: Text('Set Energy ($count)')),
              const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textHint),
            ],
          ),
          onTap: () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _showBatchEnergySubmenu(position, selectedIds);
            });
          },
        ),
        PopupMenuItem<String>(
          value: 'move',
          child: Row(
            children: [
              const Icon(Icons.drive_file_move_outlined, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: Spacing.sm),
              Expanded(child: Text('Move $count tasks')),
              const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textHint),
            ],
          ),
          onTap: () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _showBatchMoveToSubmenu(position, selectedIds);
            });
          },
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.overdue),
              const SizedBox(width: Spacing.sm),
              Text('Delete $count tasks', style: const TextStyle(color: AppColors.overdue)),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (!mounted || value == null) return;
      switch (value) {
        case 'complete':
          ref.read(taskMutationsProvider.notifier).batchCompleteTasks(selectedIds);
          ref.read(selectedTaskIdsProvider.notifier).clear();
        case 'delete':
          ref.read(taskMutationsProvider.notifier).batchDeleteTasks(selectedIds);
          ref.read(selectedTaskIdsProvider.notifier).clear();
        default:
          break;
      }
    });
  }

  /// Shows batch priority submenu.
  void _showBatchPrioritySubmenu(Offset position, List<String> selectedIds) {
    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx + 10,
        position.dy,
        position.dx + 11,
        position.dy + 1,
      ),
      items: [
        ...Eisenhower.values.map((q) => PopupMenuItem<String>(
              value: q.dbValue,
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  const SizedBox(width: Spacing.sm),
                  Icon(q.icon, size: 16, color: q.color),
                  const SizedBox(width: Spacing.sm),
                  Text(q.label),
                ],
              ),
            )),
      ],
    ).then((value) {
      if (!mounted || value == null) return;
      ref.read(taskMutationsProvider.notifier).batchSetPriority(selectedIds, value);
      ref.read(selectedTaskIdsProvider.notifier).clear();
    });
  }

  /// Shows batch energy submenu.
  void _showBatchEnergySubmenu(Offset position, List<String> selectedIds) {
    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx + 10,
        position.dy,
        position.dx + 11,
        position.dy + 1,
      ),
      items: [
        ...EnergyLevel.values.map((e) => PopupMenuItem<String>(
              value: e.dbValue,
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  const SizedBox(width: Spacing.sm),
                  Icon(e.icon, size: 16, color: e.color),
                  const SizedBox(width: Spacing.sm),
                  Text(e.label),
                ],
              ),
            )),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'clear',
          child: Row(
            children: [
              SizedBox(width: 16),
              SizedBox(width: Spacing.sm),
              Text('Clear'),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (!mounted || value == null) return;
      ref.read(taskMutationsProvider.notifier).batchSetEnergy(
        selectedIds,
        value == 'clear' ? null : value,
      );
      ref.read(selectedTaskIdsProvider.notifier).clear();
    });
  }

  /// Shows batch move-to submenu.
  void _showBatchMoveToSubmenu(Offset position, List<String> selectedIds) {
    final projects = ref.read(projectListProvider).asData?.value ?? <ProjectModel>[];

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx + 10,
        position.dy,
        position.dx + 11,
        position.dy + 1,
      ),
      items: [
        const PopupMenuItem<String>(
          value: 'next_action',
          child: Row(
            children: [
              Icon(Icons.bolt_rounded, size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Text('Next Action'),
            ],
          ),
        ),
        ...projects.map((ProjectModel project) => PopupMenuItem<String>(
              value: 'project:${project.id}',
              child: Row(
                children: [
                  const Icon(Icons.folder_rounded, size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: Spacing.sm),
                  Expanded(
                    child: Text(
                      project.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            )),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'someday',
          child: Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded, size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Text('Someday/Maybe'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'waiting_for',
          child: Row(
            children: [
              Icon(Icons.hourglass_empty_rounded, size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Text('Waiting For'),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (!mounted || value == null) return;

      if (value == 'next_action') {
        ref.read(taskMutationsProvider.notifier).batchMoveTasks(
          selectedIds,
          status: 'next_action',
        );
      } else if (value.startsWith('project:')) {
        final projectId = value.substring('project:'.length);
        ref.read(taskMutationsProvider.notifier).batchMoveTasks(
          selectedIds,
          projectId: projectId,
        );
      } else if (value == 'someday') {
        ref.read(taskMutationsProvider.notifier).batchMoveTasks(
          selectedIds,
          status: 'someday',
        );
      } else if (value == 'waiting_for') {
        ref.read(taskMutationsProvider.notifier).batchMoveTasks(
          selectedIds,
          status: 'waiting_for',
        );
      }
      ref.read(selectedTaskIdsProvider.notifier).clear();
    });
  }

  /// Shows the full 10-action right-click context menu for a single task.
  ///
  /// Menu structure: Complete | Set Priority/Energy/Due Date/Time Estimate/
  /// Context/Tags | Move To/Duplicate | Delete.
  /// Cascading submenus use post-frame callback pattern.
  void _showSingleContextMenu(Offset position) {
    final task = widget.task;
    final isCompleted = task.isCompleted;

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx + 1,
        position.dy + 1,
      ),
      items: [
        // ── Group 1: Complete ──────────────────────────────
        PopupMenuItem<String>(
          value: 'complete',
          child: Row(
            children: [
              Icon(
                isCompleted ? Icons.undo_rounded : Icons.check_circle_outline_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: Spacing.sm),
              Text(isCompleted ? 'Uncomplete' : 'Complete'),
            ],
          ),
        ),
        const PopupMenuDivider(),

        // ── Group 2: Set fields ──────────────────────────────
        PopupMenuItem<String>(
          value: 'priority',
          child: const Row(
            children: [
              Icon(Icons.flag_rounded, size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Expanded(child: Text('Set Priority')),
              Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textHint),
            ],
          ),
          onTap: () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _showPrioritySubmenu(position);
            });
          },
        ),
        PopupMenuItem<String>(
          value: 'energy',
          child: const Row(
            children: [
              Icon(Icons.bolt_rounded, size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Expanded(child: Text('Set Energy')),
              Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textHint),
            ],
          ),
          onTap: () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _showEnergySubmenu(position);
            });
          },
        ),
        PopupMenuItem<String>(
          value: 'due_date',
          child: const Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Expanded(child: Text('Set Due Date')),
              Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textHint),
            ],
          ),
          onTap: () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _showDueDateSubmenu(position);
            });
          },
        ),
        PopupMenuItem<String>(
          value: 'time_estimate',
          child: const Row(
            children: [
              Icon(Icons.timer_outlined, size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Expanded(child: Text('Set Time Estimate')),
              Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textHint),
            ],
          ),
          onTap: () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _showTimeEstimateSubmenu(position);
            });
          },
        ),
        PopupMenuItem<String>(
          value: 'context',
          child: const Row(
            children: [
              Icon(Icons.place_rounded, size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Expanded(child: Text('Set Context')),
              Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textHint),
            ],
          ),
          onTap: () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _showContextSubmenu(position);
            });
          },
        ),
        PopupMenuItem<String>(
          value: 'tags',
          child: const Row(
            children: [
              Icon(Icons.label_outline_rounded, size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Expanded(child: Text('Set Tags')),
              Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textHint),
            ],
          ),
          onTap: () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _showTagsSubmenu(position);
            });
          },
        ),
        const PopupMenuDivider(),

        // ── Group 3: Move/Duplicate ──────────────────────────
        PopupMenuItem<String>(
          value: 'move',
          child: const Row(
            children: [
              Icon(Icons.drive_file_move_outlined, size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Expanded(child: Text('Move to')),
              Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textHint),
            ],
          ),
          onTap: () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _showMoveToSubmenu(position);
            });
          },
        ),
        const PopupMenuItem<String>(
          value: 'duplicate',
          child: Row(
            children: [
              Icon(Icons.copy_rounded, size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Text('Duplicate'),
            ],
          ),
        ),
        const PopupMenuDivider(),

        // ── Group 4: Delete ──────────────────────────────────
        const PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.overdue),
              SizedBox(width: Spacing.sm),
              Text('Delete', style: TextStyle(color: AppColors.overdue)),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (!mounted || value == null) return;
      switch (value) {
        case 'complete':
          if (isCompleted) {
            ref.read(taskMutationsProvider.notifier).uncompleteTask(task.id);
          } else {
            ref.read(taskMutationsProvider.notifier).completeTask(task.id);
          }
        case 'duplicate':
          ref.read(taskMutationsProvider.notifier).duplicateTask(task.id);
        case 'delete':
          // Immediate delete + undo toast (no confirmation dialog)
          ref.read(taskMutationsProvider.notifier).deleteTask(task.id);
        default:
          break;
      }
    });
  }

  /// Shows the priority submenu with Q1-Q4 + Clear.
  void _showPrioritySubmenu(Offset position) {
    final current = Eisenhower.fromString(widget.task.eisenhowerQuadrant);

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx + 10,
        position.dy,
        position.dx + 11,
        position.dy + 1,
      ),
      items: [
        ...Eisenhower.values.map((q) => PopupMenuItem<String>(
              value: q.dbValue,
              child: Row(
                children: [
                  if (q == current)
                    const Icon(Icons.check_rounded, size: 16, color: AppColors.primary)
                  else
                    const SizedBox(width: 16),
                  const SizedBox(width: Spacing.sm),
                  Icon(q.icon, size: 16, color: q.color),
                  const SizedBox(width: Spacing.sm),
                  Text(q.label),
                ],
              ),
            )),
      ],
    ).then((value) {
      if (!mounted || value == null) return;
      ref
          .read(taskDetailMutationsProvider(widget.task.id).notifier)
          .updateEisenhowerQuadrant(value);
    });
  }

  /// Shows the energy submenu with High/Medium/Low + Clear.
  void _showEnergySubmenu(Offset position) {
    final current = EnergyLevel.fromString(widget.task.energyLevel);

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx + 10,
        position.dy,
        position.dx + 11,
        position.dy + 1,
      ),
      items: [
        ...EnergyLevel.values.map((e) => PopupMenuItem<String>(
              value: e.dbValue,
              child: Row(
                children: [
                  if (e == current)
                    const Icon(Icons.check_rounded, size: 16, color: AppColors.primary)
                  else
                    const SizedBox(width: 16),
                  const SizedBox(width: Spacing.sm),
                  Icon(e.icon, size: 16, color: e.color),
                  const SizedBox(width: Spacing.sm),
                  Text(e.label),
                ],
              ),
            )),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'clear',
          child: Row(
            children: [
              if (current == null)
                const Icon(Icons.check_rounded, size: 16, color: AppColors.primary)
              else
                const SizedBox(width: 16),
              const SizedBox(width: Spacing.sm),
              const Text('Clear'),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (!mounted || value == null) return;
      ref
          .read(taskDetailMutationsProvider(widget.task.id).notifier)
          .updateEnergyLevel(value == 'clear' ? null : value);
    });
  }

  /// Shows the due date submenu with quick options + date picker.
  void _showDueDateSubmenu(Offset position) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    // Next Monday
    final daysUntilMonday = (DateTime.monday - now.weekday + 7) % 7;
    final nextMonday = today.add(Duration(days: daysUntilMonday == 0 ? 7 : daysUntilMonday));
    final hasDueDate = widget.task.dueDate != null;

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx + 10,
        position.dy,
        position.dx + 11,
        position.dy + 1,
      ),
      items: [
        const PopupMenuItem<String>(
          value: 'today',
          child: Row(
            children: [
              SizedBox(width: 16),
              SizedBox(width: Spacing.sm),
              Text('Today'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'tomorrow',
          child: Row(
            children: [
              SizedBox(width: 16),
              SizedBox(width: Spacing.sm),
              Text('Tomorrow'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'next_week',
          child: Row(
            children: [
              SizedBox(width: 16),
              SizedBox(width: Spacing.sm),
              Text('Next Week'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'pick',
          child: Row(
            children: [
              SizedBox(width: 16),
              SizedBox(width: Spacing.sm),
              Text('Pick Date...'),
            ],
          ),
        ),
        if (hasDueDate) ...[
          const PopupMenuDivider(),
          const PopupMenuItem<String>(
            value: 'clear',
            child: Row(
              children: [
                SizedBox(width: 16),
                SizedBox(width: Spacing.sm),
                Text('Clear'),
              ],
            ),
          ),
        ],
      ],
    ).then((value) async {
      if (!mounted || value == null) return;
      final mutations =
          ref.read(taskDetailMutationsProvider(widget.task.id).notifier);

      switch (value) {
        case 'today':
          await mutations.updateDueDate(today);
        case 'tomorrow':
          await mutations.updateDueDate(tomorrow);
        case 'next_week':
          await mutations.updateDueDate(nextMonday);
        case 'pick':
          if (!mounted) return;
          final picked = await showDatePicker(
            context: context,
            initialDate: widget.task.dueDate ?? today,
            firstDate: today.subtract(const Duration(days: 365)),
            lastDate: today.add(const Duration(days: 365 * 5)),
          );
          if (picked != null && mounted) {
            await mutations.updateDueDate(picked);
          }
        case 'clear':
          await mutations.updateDueDate(null);
      }
    });
  }

  /// Shows the time estimate submenu with preset options + custom.
  void _showTimeEstimateSubmenu(Offset position) {
    final currentMinutes = widget.task.estimatedMinutes;

    const presets = [
      (5, '5 min'),
      (15, '15 min'),
      (30, '30 min'),
      (60, '1 hour'),
      (120, '2 hours'),
    ];

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx + 10,
        position.dy,
        position.dx + 11,
        position.dy + 1,
      ),
      items: [
        ...presets.map((p) => PopupMenuItem<String>(
              value: '${p.$1}',
              child: Row(
                children: [
                  if (currentMinutes == p.$1)
                    const Icon(Icons.check_rounded, size: 16, color: AppColors.primary)
                  else
                    const SizedBox(width: 16),
                  const SizedBox(width: Spacing.sm),
                  Text(p.$2),
                ],
              ),
            )),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'custom',
          child: Row(
            children: [
              SizedBox(width: 16),
              SizedBox(width: Spacing.sm),
              Text('Custom...'),
            ],
          ),
        ),
        if (currentMinutes != null)
          const PopupMenuItem<String>(
            value: 'clear',
            child: Row(
              children: [
                SizedBox(width: 16),
                SizedBox(width: Spacing.sm),
                Text('Clear'),
              ],
            ),
          ),
      ],
    ).then((value) async {
      if (!mounted || value == null) return;
      final mutations =
          ref.read(taskDetailMutationsProvider(widget.task.id).notifier);

      if (value == 'clear') {
        await mutations.updateEstimatedMinutes(null);
      } else if (value == 'custom') {
        if (!mounted) return;
        _showCustomTimeDialog();
      } else {
        final minutes = int.tryParse(value);
        if (minutes != null) {
          await mutations.updateEstimatedMinutes(minutes);
        }
      }
    });
  }

  /// Shows a dialog for custom time estimate input.
  void _showCustomTimeDialog() {
    final controller = TextEditingController(
      text: widget.task.estimatedMinutes?.toString() ?? '',
    );

    showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Time Estimate'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: 'Minutes (e.g., 45)',
              border: OutlineInputBorder(),
              suffixText: 'min',
            ),
            onSubmitted: (value) {
              final minutes = int.tryParse(value);
              if (minutes != null && minutes > 0) {
                Navigator.of(dialogContext).pop(minutes);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final minutes = int.tryParse(controller.text);
                if (minutes != null && minutes > 0) {
                  Navigator.of(dialogContext).pop(minutes);
                }
              },
              child: const Text('Set'),
            ),
          ],
        );
      },
    ).then((minutes) {
      if (minutes != null && mounted) {
        ref
            .read(taskDetailMutationsProvider(widget.task.id).notifier)
            .updateEstimatedMinutes(minutes);
      }
    });
  }

  /// Shows the context submenu with all available contexts.
  void _showContextSubmenu(Offset position) {
    final contexts =
        ref.read(contextListProvider).asData?.value ?? <ContextModel>[];
    final currentContextId = widget.task.contextId;

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx + 10,
        position.dy,
        position.dx + 11,
        position.dy + 1,
      ),
      items: [
        PopupMenuItem<String>(
          value: 'none',
          child: Row(
            children: [
              if (currentContextId == null)
                const Icon(Icons.check_rounded, size: 16, color: AppColors.primary)
              else
                const SizedBox(width: 16),
              const SizedBox(width: Spacing.sm),
              const Text('None'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        ...contexts.map((ctx) => PopupMenuItem<String>(
              value: ctx.id,
              child: Row(
                children: [
                  if (currentContextId == ctx.id)
                    const Icon(Icons.check_rounded, size: 16, color: AppColors.primary)
                  else
                    const SizedBox(width: 16),
                  const SizedBox(width: Spacing.sm),
                  Text('@${ctx.name}'),
                ],
              ),
            )),
      ],
    ).then((value) async {
      if (!mounted || value == null) return;
      final repo = ref.read(taskRepositoryProvider);
      if (value == 'none') {
        // Clear context by updating the task
        final task = await ref.read(taskDetailProvider(widget.task.id).future);
        if (task != null) {
          await repo.updateTask(task.copyWith(contextId: null));
        }
      } else {
        await repo.updateTaskContext(widget.task.id, value);
      }
    });
  }

  /// Shows the tags submenu with checkbox-style toggles.
  void _showTagsSubmenu(Offset position) {
    final tags = ref.read(tagListProvider).asData?.value ?? <TagModel>[];
    // We don't have a direct way to get current task tags in this widget,
    // so we show all tags and let the user toggle them.
    // The tag provider handles add/remove.

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx + 10,
        position.dy,
        position.dx + 11,
        position.dy + 1,
      ),
      items: [
        if (tags.isEmpty)
          const PopupMenuItem<String>(
            enabled: false,
            value: '',
            child: Text('No tags available', style: TextStyle(color: AppColors.textHint)),
          )
        else
          ...tags.map((tag) => PopupMenuItem<String>(
                value: tag.id,
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      margin: const EdgeInsets.only(right: Spacing.sm),
                      decoration: BoxDecoration(
                        color: _parseTagColor(tag.color),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(child: Text('#${tag.name}')),
                  ],
                ),
              )),
      ],
    ).then((tagId) {
      if (!mounted || tagId == null || tagId.isEmpty) return;
      ref.read(tagMutationsProvider.notifier).addToTask(
            taskId: widget.task.id,
            tagId: tagId,
          );
    });
  }

  /// Parses a hex color string to a Color.
  static Color _parseTagColor(String? hex) {
    if (hex == null) return AppColors.primary;
    final cleaned = hex.replaceFirst('#', '');
    if (cleaned.length == 6) {
      return Color(int.parse('FF$cleaned', radix: 16));
    }
    return AppColors.primary;
  }

  /// Shows the "Move to →" submenu with all GTD destinations.
  void _showMoveToSubmenu(Offset position) {
    final projects = ref.read(projectListProvider).asData?.value ?? <ProjectModel>[];

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx + 10,
        position.dy,
        position.dx + 11,
        position.dy + 1,
      ),
      items: [
        const PopupMenuItem<String>(
          value: 'next_action',
          child: Row(
            children: [
              Icon(Icons.bolt_rounded, size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Text('Next Action'),
            ],
          ),
        ),
        ...projects.map((ProjectModel project) => PopupMenuItem<String>(
              value: 'project:${project.id}',
              child: Row(
                children: [
                  const Icon(Icons.folder_rounded, size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: Spacing.sm),
                  Expanded(
                    child: Text(
                      project.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            )),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'someday',
          child: Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded, size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Text('Someday/Maybe'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'waiting_for',
          child: Row(
            children: [
              Icon(Icons.hourglass_empty_rounded, size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Text('Waiting For'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'trash',
          child: Row(
            children: [
              Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.overdue),
              SizedBox(width: Spacing.sm),
              Text('Trash', style: TextStyle(color: AppColors.overdue)),
            ],
          ),
        ),
      ],
    ).then((value) async {
      if (!mounted || value == null) return;
      final notifier = ref.read(clarifyMutationsProvider.notifier);

      if (value == 'next_action') {
        // Show context picker dialog
        if (mounted) {
          _showContextPickerDialog(
            onContextSelected: (contextId) {
              notifier.routeToNextAction(widget.task.id, contextId);
            },
          );
        }
      } else if (value.startsWith('project:')) {
        final projectId = value.substring('project:'.length);
        // Show context picker dialog
        if (mounted) {
          _showContextPickerDialog(
            onContextSelected: (contextId) {
              notifier.routeToProject(widget.task.id, projectId, contextId);
            },
          );
        }
      } else if (value == 'someday') {
        await notifier.routeToSomeday(widget.task.id);
      } else if (value == 'waiting_for') {
        if (mounted) {
          _showWaitingForDialog();
        }
      } else if (value == 'trash') {
        await notifier.routeToTrash(widget.task.id);
      }
    });
  }

  /// Shows a dialog to pick a context for routing.
  void _showContextPickerDialog({
    required ValueChanged<String> onContextSelected,
  }) {
    final contexts = ref.read(contextListProvider).asData?.value ?? <ContextModel>[];

    if (contexts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No contexts available. Create one in Settings > Contexts.'),
        ),
      );
      return;
    }

    showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text('Select Context'),
          children: contexts.map((ContextModel ctx) {
            return SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(ctx.id),
              child: Row(
                children: [
                  const Icon(Icons.place_rounded, size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: Spacing.sm),
                  Text('@${ctx.name}'),
                ],
              ),
            );
          }).toList(),
        );
      },
    ).then((contextId) {
      if (contextId != null) {
        onContextSelected(contextId);
      }
    });
  }

  /// Shows a dialog to enter the "Waiting For" person name.
  void _showWaitingForDialog() {
    final controller = TextEditingController();

    showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Waiting For'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Who are you waiting for?',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                Navigator.of(dialogContext).pop(value.trim());
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  Navigator.of(dialogContext).pop(name);
                }
              },
              child: const Text('Delegate'),
            ),
          ],
        );
      },
    ).then((person) {
      if (person != null && person.isNotEmpty) {
        ref
            .read(clarifyMutationsProvider.notifier)
            .routeToWaitingFor(widget.task.id, person);
      }
    });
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

/// Inline Eisenhower quadrant icon that cycles through quadrants on tap.
///
/// Shows a small (16px) icon with the quadrant's subtle color and a
/// tooltip showing the quadrant label. Tapping cycles to the next
/// quadrant and persists via TaskDetailMutations.
class _EisenhowerInlineIcon extends ConsumerWidget {
  const _EisenhowerInlineIcon({required this.task});

  final TaskModel task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quadrant = Eisenhower.fromString(task.eisenhowerQuadrant);

    return Tooltip(
      message: quadrant.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(Spacing.xs),
        onTap: () {
          final next = quadrant.next;
          ref
              .read(taskDetailMutationsProvider(task.id).notifier)
              .updateEisenhowerQuadrant(next.dbValue);
        },
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Icon(
            quadrant.icon,
            size: 16,
            color: quadrant.color,
          ),
        ),
      ),
    );
  }
}

/// Inline energy level icon that cycles through levels on tap.
///
/// Shows a lightning bolt (14px) with color indicating level.
/// When energy is null (unset), shows a faded ghost bolt to signal
/// the field exists and can be set. Tapping cycles:
/// null → High → Medium → Low → null.
class _EnergyInlineIcon extends ConsumerWidget {
  const _EnergyInlineIcon({required this.task});

  final TaskModel task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final energy = EnergyLevel.fromString(task.energyLevel);
    final isDark = AppColors.isDark(context);

    // Determine display properties
    const icon = Icons.bolt_rounded;
    final Color color;
    final String tooltip;
    final double opacity;

    if (energy != null) {
      color = energy.effectiveColor(context);
      tooltip = energy.label;
      opacity = 1.0;
    } else {
      // Ghost bolt for unset energy
      color = isDark ? AppColors.darkTextHint : AppColors.textHint;
      tooltip = 'Set energy level';
      opacity = 0.5;
    }

    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(Spacing.xs),
        onTap: () {
          // Cycle: null → high → medium → low → null
          final String? nextValue;
          if (energy == null) {
            nextValue = EnergyLevel.high.dbValue;
          } else if (energy == EnergyLevel.low) {
            nextValue = null; // cycle back to unset
          } else {
            nextValue = energy.next.dbValue;
          }
          ref
              .read(taskDetailMutationsProvider(task.id).notifier)
              .updateEnergyLevel(nextValue);
        },
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Opacity(
            opacity: opacity,
            child: Icon(
              icon,
              size: 14, // Slightly smaller than Eisenhower (16px)
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

/// Small muted pill badge showing the time estimate.
///
/// Displays formatted time text (e.g., "15m", "1h", "2h") in a
/// compact rounded container. Only rendered when estimatedMinutes
/// is non-null.
class _TimeEstimateBadge extends StatelessWidget {
  const _TimeEstimateBadge({required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.xs + 2,
        vertical: 1,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkTextHint.withValues(alpha: 0.15)
            : AppColors.textHint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Spacing.xs + 2),
      ),
      child: Text(
        _formatMinutes(minutes),
        style: TextStyle(
          fontSize: 11,
          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  static String _formatMinutes(int minutes) {
    if (minutes >= 60) {
      final hours = minutes ~/ 60;
      final mins = minutes % 60;
      if (mins == 0) return '${hours}h';
      return '${hours}h${mins}m';
    }
    return '${minutes}m';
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
      loading: () => Padding(
        padding: EdgeInsets.only(left: 56, top: Spacing.xs, bottom: Spacing.xs),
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
          padding: EdgeInsets.only(left: Spacing.xxxl + Spacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: subtasks.map((subtask) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 2),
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
                    const SizedBox(width: Spacing.sm),
                    Expanded(
                      child: Text(
                        subtask.title,
                        style:
                            theme.textTheme.bodySmall?.copyWith(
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
                    if (subtask.dueDate != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          left: Spacing.sm,
                          right: Spacing.lg,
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
