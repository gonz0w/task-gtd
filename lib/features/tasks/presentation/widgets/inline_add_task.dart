import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';

/// Inline quick-add row at the bottom of the task list.
///
/// Shows a subtle, modern rounded container with a "+" icon and
/// a [TextField] with placeholder "Enter a new task...".
/// On Enter: creates task with title only, clears the field.
/// Focus returns to the field after creating (ready for rapid entry).
///
/// No [KeyboardListener] wrapper — the [TextField.onSubmitted] handles
/// Enter, and removing the wrapper prevents backspace/key interception.
class InlineAddTask extends StatefulWidget {
  const InlineAddTask({required this.onAdd, super.key});

  /// Called with the title when the user presses Enter.
  final ValueChanged<String> onAdd;

  @override
  State<InlineAddTask> createState() => _InlineAddTaskState();
}

class _InlineAddTaskState extends State<InlineAddTask> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _controller.text.trim();
    if (title.isEmpty) return;

    widget.onAdd(title);
    _controller.clear();

    // Keep focus for rapid entry
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final hintColor =
        isDark ? AppColors.darkTextHint : AppColors.textHint;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.add_rounded, size: 20, color: hintColor),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              decoration: InputDecoration(
                hintText: 'Enter a new task...',
                hintStyle: TextStyle(
                  color: hintColor,
                  fontSize: 14,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 10),
              ),
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary,
              ),
              onSubmitted: (_) => _submit(),
            ),
          ),
        ],
      ),
    );
  }
}
