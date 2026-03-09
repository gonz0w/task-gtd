import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/theme/warmth_theme_extension.dart';
import 'package:task_gtd/features/capture/presentation/widgets/inline_token_detector.dart';
import 'package:task_gtd/features/engage/domain/eisenhower.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_detail_provider.dart';

/// Inline edit widget for TaskRow.
///
/// Renders an elevated card with a title TextField (NLP token detection),
/// Eisenhower priority tap-to-cycle, and detected token chips.
/// Activated by double-click or F2 on a task row.
///
/// Key behaviors:
/// - Enter or blur → save (strip NLP tokens, apply parsed fields)
/// - Escape → cancel and revert all changes
/// - Tab → cycle focus between title and Eisenhower picker
class TaskRowInlineEdit extends ConsumerStatefulWidget {
  const TaskRowInlineEdit({
    required this.task,
    required this.onSave,
    required this.onCancel,
    super.key,
  });

  /// The task being edited.
  final TaskModel task;

  /// Called when edit completes (save).
  final VoidCallback onSave;

  /// Called when edit is cancelled (Escape).
  final VoidCallback onCancel;

  @override
  ConsumerState<TaskRowInlineEdit> createState() => _TaskRowInlineEditState();
}

class _TaskRowInlineEditState extends ConsumerState<TaskRowInlineEdit> {
  late final TextEditingController _titleController;
  late final FocusNode _titleFocusNode;
  late String _originalTitle;
  late String _currentEisenhower;
  bool _saving = false;

  // Detected NLP tokens for chip display
  String? _detectedEnergy;
  int? _detectedTime;

  @override
  void initState() {
    super.initState();
    _originalTitle = widget.task.title;
    _currentEisenhower = widget.task.eisenhowerQuadrant;
    _titleController = TextEditingController(text: widget.task.title);
    _titleFocusNode = FocusNode();

    _titleController.addListener(_onTextChanged);

    // Auto-focus and select all text after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _titleFocusNode.requestFocus();
        _titleController.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _titleController.text.length,
        );
      }
    });

    // Save on blur (focus lost)
    _titleFocusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _titleController.removeListener(_onTextChanged);
    _titleFocusNode.removeListener(_onFocusChanged);
    _titleController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!_titleFocusNode.hasFocus && !_saving && mounted) {
      _save();
    }
  }

  void _onTextChanged() {
    final text = _titleController.text;
    setState(() {
      _detectedEnergy = InlineTokenDetector.parseEnergyToken(text);
      _detectedTime = InlineTokenDetector.parseTimeToken(text);
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    _saving = true;

    final text = _titleController.text.trim();
    if (text.isEmpty) {
      // Don't save empty titles — cancel instead
      _cancel();
      return;
    }

    // Parse NLP tokens
    final energy = InlineTokenDetector.parseEnergyToken(text);
    final time = InlineTokenDetector.parseTimeToken(text);
    final cleanTitle = InlineTokenDetector.stripEnergyTimeTokens(text);

    if (cleanTitle.isEmpty) {
      _cancel();
      return;
    }

    final mutations =
        ref.read(taskDetailMutationsProvider(widget.task.id).notifier);

    // Update title if changed
    if (cleanTitle != _originalTitle) {
      await mutations.updateTitle(cleanTitle);
    }

    // Apply parsed energy token
    if (energy != null) {
      await mutations.updateEnergyLevel(energy);
    }

    // Apply parsed time token
    if (time != null) {
      await mutations.updateEstimatedMinutes(time);
    }

    // Apply Eisenhower change if modified
    if (_currentEisenhower != widget.task.eisenhowerQuadrant) {
      await mutations.updateEisenhowerQuadrant(_currentEisenhower);
    }

    widget.onSave();
  }

  void _cancel() {
    _saving = true; // Prevent focus-loss save during cancel
    widget.onCancel();
  }

  void _cycleEisenhower() {
    final current = Eisenhower.fromString(_currentEisenhower);
    final next = current.next;
    setState(() {
      _currentEisenhower = next.dbValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final warmth = theme.extension<WarmthTheme>()!;
    final isDark = AppColors.isDark(context);
    final quadrant = Eisenhower.fromString(_currentEisenhower);

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: Spacing.xs,
        vertical: Spacing.xs,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.sm,
      ),
      decoration: BoxDecoration(
        color: warmth.cardSurface,
        borderRadius: warmth.cardBorderRadius,
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            spreadRadius: 2,
            color: warmth.cardShadow.first.color.withValues(alpha: 0.15),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Title field + Eisenhower picker ──────────────────
          Row(
            children: [
              // Title text field with NLP token detection
              Expanded(
                child: Focus(
                  onKeyEvent: (node, event) {
                    if (event is KeyDownEvent) {
                      if (event.logicalKey == LogicalKeyboardKey.escape) {
                        _cancel();
                        return KeyEventResult.handled;
                      }
                    }
                    return KeyEventResult.ignored;
                  },
                  child: TextField(
                    controller: _titleController,
                    focusNode: _titleFocusNode,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Task title...',
                      hintStyle: TextStyle(
                        color: isDark
                            ? AppColors.darkTextHint
                            : AppColors.textHint,
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: Spacing.sm,
                      ),
                    ),
                    onSubmitted: (_) => _save(),
                  ),
                ),
              ),

              const SizedBox(width: Spacing.sm),

              // Eisenhower priority tap-to-cycle
              _EisenhowerPicker(
                quadrant: quadrant,
                onTap: _cycleEisenhower,
              ),
            ],
          ),

          // ── Detected NLP token chips ────────────────────────
          if (_detectedEnergy != null || _detectedTime != null)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.xs),
              child: Row(
                children: [
                  if (_detectedEnergy != null)
                    _TokenChip(
                      label: '!$_detectedEnergy',
                      color: _energyChipColor(_detectedEnergy!, isDark),
                    ),
                  if (_detectedEnergy != null && _detectedTime != null)
                    const SizedBox(width: Spacing.xs),
                  if (_detectedTime != null)
                    _TokenChip(
                      label: '~${_formatMinutes(_detectedTime!)}',
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Color _energyChipColor(String energy, bool isDark) {
    switch (energy) {
      case 'high':
        return isDark ? AppColors.darkEnergyHigh : AppColors.energyHigh;
      case 'medium':
        return isDark ? AppColors.darkEnergyMedium : AppColors.energyMedium;
      case 'low':
        return isDark ? AppColors.darkEnergyLow : AppColors.energyLow;
      default:
        return isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    }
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

/// Inline Eisenhower tap-to-cycle picker showing Q1-Q4 indicators.
///
/// Current quadrant is highlighted with full opacity; others are faded.
class _EisenhowerPicker extends StatelessWidget {
  const _EisenhowerPicker({
    required this.quadrant,
    required this.onTap,
  });

  final Eisenhower quadrant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Priority: ${quadrant.label} (tap to cycle)',
      child: InkWell(
        borderRadius: BorderRadius.circular(Spacing.xs),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: Eisenhower.values.map((q) {
              final isActive = q == quadrant;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: Icon(
                  q.icon,
                  size: 14,
                  color: isActive
                      ? q.color
                      : q.color.withValues(alpha: 0.25),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

/// Small colored chip for displaying detected NLP tokens.
class _TokenChip extends StatelessWidget {
  const _TokenChip({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.xs + 2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(Spacing.xs + 2),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 0.5,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
