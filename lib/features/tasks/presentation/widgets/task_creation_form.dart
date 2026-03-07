import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';

/// Detailed task creation form dialog.
///
/// Provides the "detailed" creation path per CONTEXT.md "dual creation paths":
///   - Quick path: inline quick-add row (InlineAddTask)
///   - Detailed path: this form with all fields (title, due date, defer date, notes)
///
/// Opens as a dialog via [showTaskCreationForm]. On submit, creates the task
/// with all populated fields and closes the dialog.
class TaskCreationForm extends ConsumerStatefulWidget {
  const TaskCreationForm({super.key});

  @override
  ConsumerState<TaskCreationForm> createState() => _TaskCreationFormState();
}

class _TaskCreationFormState extends ConsumerState<TaskCreationForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _dueDate;
  DateTime? _deferDate;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({
    required DateTime? current,
    required ValueChanged<DateTime?> onPicked,
  }) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      onPicked(picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      await ref.read(taskMutationsProvider.notifier).addTaskDetailed(
            title: _titleController.text.trim(),
            notes: _notesController.text.trim(),
            dueDate: _dueDate,
            deferDate: _deferDate,
          );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 520),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Header ─────────────────────────────────────
                Row(
                  children: [
                    Text(
                      'New Task',
                      style:
                          Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.isDark(context)
                                    ? AppColors.darkTextPrimary
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                      color: AppColors.isDark(context)
                          ? AppColors.darkTextHint
                          : AppColors.textHint,
                    ),
                  ],
                ),
                const SizedBox(height: Spacing.lg),

                // ── Title Field ────────────────────────────────
                TextFormField(
                  controller: _titleController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'What needs to be done?',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Title is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: Spacing.lg),

                // ── Date Pickers Row ───────────────────────────
                Row(
                  children: [
                    // Due date picker
                    Expanded(
                      child: _DatePickerField(
                        label: 'Due Date',
                        value: _dueDate,
                        onTap: () => _pickDate(
                          current: _dueDate,
                          onPicked: (date) =>
                              setState(() => _dueDate = date),
                        ),
                        onClear: () => setState(() => _dueDate = null),
                      ),
                    ),
                    const SizedBox(width: Spacing.md),

                    // Defer date picker
                    Expanded(
                      child: _DatePickerField(
                        label: 'Defer Until',
                        value: _deferDate,
                        onTap: () => _pickDate(
                          current: _deferDate,
                          onPicked: (date) =>
                              setState(() => _deferDate = date),
                        ),
                        onClear: () => setState(() => _deferDate = null),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Spacing.lg),

                // ── Notes Field ────────────────────────────────
                TextFormField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    hintText: 'Add any details or context...',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: Spacing.xl),

                // ── Action Buttons ─────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: Spacing.sm),
                    FilledButton(
                      onPressed: _isSubmitting ? null : _submit,
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.surface,
                              ),
                            )
                          : const Text('Create Task'),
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

/// A date picker field that displays the selected date or a hint.
class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
    required this.label,
    required this.value,
    required this.onTap,
    required this.onClear,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Spacing.sm),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: value != null
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 16),
                  onPressed: onClear,
                )
              : const Icon(Icons.calendar_today, size: 16),
        ),
        child: Text(
          value != null ? _formatDate(value!) : 'Not set',
          style: TextStyle(
            color: value != null
                ? (AppColors.isDark(context)
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary)
                : (AppColors.isDark(context)
                    ? AppColors.darkTextHint
                    : AppColors.textHint),
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

/// Shows the [TaskCreationForm] as a modal dialog.
///
/// Called from the FAB or toolbar button in the task list page.
void showTaskCreationForm(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (context) => const TaskCreationForm(),
  );
}
