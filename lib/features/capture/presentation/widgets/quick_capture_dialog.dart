import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/capture/domain/date_parser.dart';
import 'package:task_gtd/features/capture/domain/token_applicator.dart';
import 'package:task_gtd/features/capture/presentation/providers/capture_providers.dart';
import 'package:task_gtd/features/capture/presentation/widgets/inline_token_detector.dart';

/// Shows the quick capture dialog centered on screen.
///
/// Returns the created task ID if a task was captured, or null if dismissed.
Future<String?> showQuickCaptureDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (_) => const QuickCaptureDialog(),
  );
}

/// Zero-friction capture dialog — Todoist-style modal with inline NLP dates.
///
/// Features:
/// - Large autofocused title field
/// - Inline date detection as user types (highlights date text, shows chip)
/// - Optional fields (due date, defer date, notes) collapsed by default
/// - Enter to submit → immediate dismiss → SnackBar confirmation
/// - Escape to dismiss without creating task
class QuickCaptureDialog extends ConsumerStatefulWidget {
  const QuickCaptureDialog({super.key});

  @override
  ConsumerState<QuickCaptureDialog> createState() =>
      _QuickCaptureDialogState();
}

class _QuickCaptureDialogState extends ConsumerState<QuickCaptureDialog> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _titleFocusNode = FocusNode();
  final _tokenKey = GlobalKey<InlineTokenDetectorState>();

  DateParseResult? _parsedDate;
  bool _dateAccepted = true;
  bool _optionalExpanded = false;
  DateTime? _manualDueDate;
  DateTime? _manualDeferDate;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_onTitleChanged);
  }

  @override
  void dispose() {
    _titleController
      ..removeListener(_onTitleChanged)
      ..dispose();
    _notesController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  void _onTitleChanged() {
    final result = DateParser.parse(_titleController.text);
    if (result != _parsedDate) {
      setState(() {
        _parsedDate = result;
        _dateAccepted = result != null;
      });
    }
  }

  Future<void> _submit() async {
    final text = _titleController.text.trim();
    if (text.isEmpty || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    // Parse inline tokens (#tag, @context)
    final tokenState = _tokenKey.currentState;
    final tokens = tokenState?.parseTokens();

    // Parse energy and time tokens from input
    final energyLevel = InlineTokenDetector.parseEnergyToken(text);
    final estimatedMinutes = InlineTokenDetector.parseTimeToken(text);

    // Strip energy and time tokens from title first
    var title = InlineTokenDetector.stripEnergyTimeTokens(
        tokens?.title ?? text);

    // Date cleaning still applies if a date was detected.
    if (_parsedDate != null && _dateAccepted) {
      // Re-strip energy/time tokens from the date-cleaned title
      // in case the date parser preserved them
      title = InlineTokenDetector.stripEnergyTimeTokens(
          _parsedDate!.cleanedTitle);
    }

    // Determine due date: manual override > NLP parsed.
    final dueDate = _manualDueDate ??
        ((_parsedDate != null && _dateAccepted) ? _parsedDate!.parsedDate : null);

    final deferDate = _manualDeferDate;
    final notes = _notesController.text.trim().isEmpty
        ? null
        : _notesController.text.trim();

    try {
      final taskId = await ref.read(captureMutationsProvider.notifier).captureTask(
            title,
            dueDate: dueDate,
            deferDate: deferDate,
            notes: notes,
            energyLevel: energyLevel,
            estimatedMinutes: estimatedMinutes,
          );

      // Apply inline tokens (tags, context) to the created task
      if (tokens != null && tokens.hasTokens) {
        await applyTokensToTask(ref, taskId: taskId, tokens: tokens);
      }

      if (mounted) {
        Navigator.of(context).pop(taskId);
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            const SnackBar(
              content: Text('Added to Inbox'),
              duration: Duration(milliseconds: 1500),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to capture task: $e'),
            backgroundColor: AppColors.overdue,
          ),
        );
      }
    }
  }

  Future<void> _pickDate({required bool isDefer}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (picked != null && mounted) {
      setState(() {
        if (isDefer) {
          _manualDeferDate = picked;
        } else {
          _manualDueDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;

    return KeyboardListener(
      focusNode: FocusNode(),
      onKeyEvent: (event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          Navigator.of(context).pop();
        }
      },
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        backgroundColor: surface,
        elevation: 0,
        shadowColor: AppColors.shadowTint,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500, minWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(Spacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Title Field (with inline #tag/@context detection) ──
                InlineTokenDetector(
                  key: _tokenKey,
                  controller: _titleController,
                  focusNode: _titleFocusNode,
                  autofocus: true,
                  onSubmitted: _submit,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: AppColors.isDark(context)
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'What needs to be done? (#tag, @context)',
                    hintStyle: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: AppColors.isDark(context)
                          ? AppColors.darkTextHint
                          : AppColors.textHint,
                    ),
                    border: InputBorder.none,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: Spacing.sm),
                  ),
                ),

                const SizedBox(height: Spacing.sm),

                // ── Parsed Date Chip ────────────────────────
                if (_parsedDate != null && _dateAccepted)
                  _DateChip(
                    result: _parsedDate!,
                    onRemove: () => setState(() => _dateAccepted = false),
                  ),

                // ── Optional Fields Toggle ──────────────────
                _OptionalFieldsToggle(
                  isExpanded: _optionalExpanded,
                  onToggle: () =>
                      setState(() => _optionalExpanded = !_optionalExpanded),
                ),

                // ── Optional Fields ─────────────────────────
                if (_optionalExpanded) ...[
                  const SizedBox(height: Spacing.sm),
                  _OptionalFields(
                    notesController: _notesController,
                    manualDueDate: _manualDueDate,
                    manualDeferDate: _manualDeferDate,
                    onPickDueDate: () => _pickDate(isDefer: false),
                    onPickDeferDate: () => _pickDate(isDefer: true),
                    onClearDueDate: () =>
                        setState(() => _manualDueDate = null),
                    onClearDeferDate: () =>
                        setState(() => _manualDeferDate = null),
                  ),
                ],

                const SizedBox(height: Spacing.lg),

                // ── Bottom Row ──────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                      ),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: Spacing.sm),
                    FilledButton.icon(
                      onPressed:
                          _titleController.text.trim().isEmpty || _isSubmitting
                              ? null
                              : _submit,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.surface,
                              ),
                            )
                          : const Icon(Icons.inbox_rounded, size: 18),
                      label: const Text('Add to Inbox'),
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
}

/// Chip showing the NLP-parsed date, with a remove button.
class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.result,
    required this.onRemove,
  });

  final DateParseResult result;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final formatted = _formatDate(result.parsedDate);
    return Align(
      alignment: Alignment.centerLeft,
      child: Chip(
        avatar: const Text('\u{1F4C5}', style: TextStyle(fontSize: 14)),
        label: Text(
          formatted,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
        ),
        deleteIcon: const Icon(Icons.close, size: 16),
        onDeleted: onRemove,
        backgroundColor: AppColors.primaryLight.withValues(alpha: 0.15),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    final diff = dateOnly.difference(today).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    if (diff > 1 && diff <= 7) {
      return DateFormat('EEEE').format(date); // "Monday", "Tuesday", etc.
    }
    return DateFormat('MMM d').format(date); // "Mar 8", "Jan 15"
  }
}

/// Chevron toggle for optional fields.
class _OptionalFieldsToggle extends StatelessWidget {
  const _OptionalFieldsToggle({
    required this.isExpanded,
    required this.onToggle,
  });

  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final color = isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
        child: Row(
          children: [
            Icon(
              isExpanded
                  ? Icons.expand_less_rounded
                  : Icons.expand_more_rounded,
              size: 20,
              color: color,
            ),
            const SizedBox(width: Spacing.xs),
            Text(
              isExpanded ? 'Less options' : 'More options',
              style: TextStyle(
                fontSize: 13,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Expanded optional fields section: due date, defer date, notes.
class _OptionalFields extends StatelessWidget {
  const _OptionalFields({
    required this.notesController,
    required this.manualDueDate,
    required this.manualDeferDate,
    required this.onPickDueDate,
    required this.onPickDeferDate,
    required this.onClearDueDate,
    required this.onClearDeferDate,
  });

  final TextEditingController notesController;
  final DateTime? manualDueDate;
  final DateTime? manualDeferDate;
  final VoidCallback onPickDueDate;
  final VoidCallback onPickDeferDate;
  final VoidCallback onClearDueDate;
  final VoidCallback onClearDeferDate;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final hintColor = isDark ? AppColors.darkTextHint : AppColors.textHint;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.background;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Due date picker.
        _DatePickerRow(
          label: 'Due date',
          icon: Icons.event_rounded,
          date: manualDueDate,
          onPick: onPickDueDate,
          onClear: onClearDueDate,
        ),
        const SizedBox(height: Spacing.xs),

        // Defer date picker.
        _DatePickerRow(
          label: 'Start date',
          icon: Icons.schedule_rounded,
          date: manualDeferDate,
          onPick: onPickDeferDate,
          onClear: onClearDeferDate,
        ),
        const SizedBox(height: Spacing.sm),

        // Notes field.
        TextField(
          controller: notesController,
          maxLines: 3,
          style: TextStyle(fontSize: 14, color: textColor),
          decoration: InputDecoration(
            hintText: 'Add notes...',
            hintStyle: TextStyle(
              fontSize: 14,
              color: hintColor,
            ),
            filled: true,
            fillColor: bgColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.primary, width: 1.5),
            ),
            contentPadding: const EdgeInsets.all(Spacing.md),
          ),
        ),
      ],
    );
  }
}

/// Row with a date label, optional date display, and pick/clear buttons.
class _DatePickerRow extends StatelessWidget {
  const _DatePickerRow({
    required this.label,
    required this.icon,
    required this.date,
    required this.onPick,
    required this.onClear,
  });

  final String label;
  final IconData icon;
  final DateTime? date;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final secondaryColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Row(
      children: [
        Icon(icon, size: 18, color: secondaryColor),
        const SizedBox(width: Spacing.sm),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: secondaryColor,
          ),
        ),
        const SizedBox(width: Spacing.sm),
        if (date != null) ...[
          Text(
            DateFormat('MMM d, yyyy').format(date!),
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 16),
            onPressed: onClear,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
            splashRadius: 14,
            color: secondaryColor,
          ),
        ] else
          TextButton(
            onPressed: onPick,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Pick date', style: TextStyle(fontSize: 13)),
          ),
      ],
    );
  }
}
