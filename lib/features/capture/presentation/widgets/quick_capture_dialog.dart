import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/features/capture/domain/date_parser.dart';
import 'package:task_gtd/features/capture/presentation/providers/capture_providers.dart';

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

    // Use cleaned title if date was detected and accepted.
    final title = (_parsedDate != null && _dateAccepted)
        ? _parsedDate!.cleanedTitle
        : text;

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
          );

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
    return KeyboardListener(
      focusNode: FocusNode(),
      onKeyEvent: (event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          Navigator.of(context).pop();
        }
      },
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: AppColors.surface,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500, minWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Title Field ──────────────────────────────
                _TitleField(
                  controller: _titleController,
                  focusNode: _titleFocusNode,
                  parsedDate: _parsedDate,
                  dateAccepted: _dateAccepted,
                  onSubmit: _submit,
                ),

                const SizedBox(height: 8),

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
                  const SizedBox(height: 8),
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

                const SizedBox(height: 16),

                // ── Bottom Row ──────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 8),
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
                                color: Colors.white,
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

/// Title text field with inline date highlighting via TextSpan.
class _TitleField extends StatelessWidget {
  const _TitleField({
    required this.controller,
    required this.focusNode,
    required this.parsedDate,
    required this.dateAccepted,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final DateParseResult? parsedDate;
  final bool dateAccepted;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        // Enter (without Shift) submits.
        const SingleActivator(LogicalKeyboardKey.enter): onSubmit,
      },
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: true,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
        decoration: const InputDecoration(
          hintText: 'What needs to be done?',
          hintStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w400,
            color: AppColors.textHint,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 8),
        ),
        textInputAction: TextInputAction.done,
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
        avatar: const Text('📅', style: TextStyle(fontSize: 14)),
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
        padding: const EdgeInsets.symmetric(horizontal: 4),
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
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(
              isExpanded
                  ? Icons.expand_less_rounded
                  : Icons.expand_more_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              isExpanded ? 'Less options' : 'More options',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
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
        const SizedBox(height: 4),

        // Defer date picker.
        _DatePickerRow(
          label: 'Start date',
          icon: Icons.schedule_rounded,
          date: manualDeferDate,
          onPick: onPickDeferDate,
          onClear: onClearDeferDate,
        ),
        const SizedBox(height: 8),

        // Notes field.
        TextField(
          controller: notesController,
          maxLines: 3,
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Add notes...',
            hintStyle: const TextStyle(
              fontSize: 14,
              color: AppColors.textHint,
            ),
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            contentPadding: const EdgeInsets.all(12),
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
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 8),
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
            color: AppColors.textSecondary,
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
