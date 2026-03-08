import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/capture/presentation/widgets/inline_token_detector.dart';

/// Inline quick-add row at the bottom of the task list.
///
/// Shows a subtle, modern rounded container with a "+" icon and
/// a [TextField] with placeholder "Enter a new task...".
/// On Enter: creates task with title only, clears the field.
/// Focus returns to the field after creating (ready for rapid entry).
///
/// Supports inline #tag and @context detection — typing `#` or `@`
/// triggers a dropdown (above the input) with matching items and a
/// "+ Create" option. Tokens are kept in the task title and the
/// corresponding tag/context is associated with the task.
class InlineAddTask extends ConsumerStatefulWidget {
  const InlineAddTask({required this.onAdd, super.key});

  /// Called with the title when the user presses Enter.
  /// Returns the created task ID so tokens can be applied.
  final Future<String> Function(String title, TokenParseResult tokens) onAdd;

  @override
  ConsumerState<InlineAddTask> createState() => _InlineAddTaskState();
}

class _InlineAddTaskState extends ConsumerState<InlineAddTask> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _tokenKey = GlobalKey<InlineTokenDetectorState>();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    final tokenState = _tokenKey.currentState;
    final tokens = tokenState?.parseTokens() ??
        TokenParseResult(title: text);

    // Parse energy and time tokens from input
    final energyLevel = InlineTokenDetector.parseEnergyToken(text);
    final estimatedMinutes = InlineTokenDetector.parseTimeToken(text);

    // Strip energy and time tokens from the title
    final cleanedTitle =
        InlineTokenDetector.stripEnergyTimeTokens(tokens.title);
    if (cleanedTitle.isEmpty) return;

    // Build enriched token result with energy/time
    final enrichedTokens = TokenParseResult(
      title: cleanedTitle,
      tagIds: tokens.tagIds,
      newTagNames: tokens.newTagNames,
      contextId: tokens.contextId,
      newContextName: tokens.newContextName,
      energyLevel: energyLevel,
      estimatedMinutes: estimatedMinutes,
    );

    await widget.onAdd(cleanedTitle, enrichedTokens);
    _controller.clear();
    tokenState?.resetTokens();

    // Keep focus for rapid entry
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final hintColor =
        isDark ? AppColors.darkTextHint : AppColors.textHint;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: Spacing.lg,
        vertical: Spacing.sm,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.xs,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Spacing.md),
      ),
      child: Row(
        children: [
          Icon(Icons.add_rounded, size: 20, color: hintColor),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: InlineTokenDetector(
              key: _tokenKey,
              controller: _controller,
              focusNode: _focusNode,
              onSubmitted: _submit,
              dropUp: true, // Dropdown appears above (input is at bottom)
              decoration: InputDecoration(
                hintText: 'Enter a new task... (#tag, @context)',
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
                    EdgeInsets.symmetric(vertical: Spacing.md - 2),
              ),
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
