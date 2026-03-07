import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:task_gtd/core/theme/colors.dart';

/// Inline quick-add row at the bottom of the task list.
///
/// Shows a "+" icon and a [TextField] with placeholder "Add a task...".
/// On Enter: creates task with title only, clears the field.
/// Focus returns to the field after creating (ready for rapid entry).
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(
            Icons.add_rounded,
            size: 20,
            color: AppColors.textHint,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: KeyboardListener(
              focusNode: FocusNode(),
              onKeyEvent: (event) {
                if (event is KeyDownEvent &&
                    event.logicalKey == LogicalKeyboardKey.enter) {
                  _submit();
                }
              },
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                decoration: const InputDecoration(
                  hintText: 'Add a task...',
                  hintStyle: TextStyle(
                    color: AppColors.textHint,
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
                onSubmitted: (_) => _submit(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
