import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';

/// Dialog showing all available keyboard shortcuts in organized sections.
///
/// Accessible via Ctrl+/ (or Cmd+/ on macOS). Uses warm theme styling
/// consistent with the app design. Sections: Navigation, Actions, Global.
class ShortcutCheatSheet extends StatelessWidget {
  const ShortcutCheatSheet({super.key});

  /// Shows the cheat sheet dialog.
  static void show(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => const ShortcutCheatSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mod = _modifierSymbol;
    final theme = Theme.of(context);

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.keyboard_rounded, color: theme.colorScheme.primary),
          const SizedBox(width: Spacing.sm),
          const Text('Keyboard Shortcuts'),
        ],
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _SectionHeader(title: 'Navigation'),
              _ShortcutRow(keys: '${mod}1', description: 'Go to Inbox'),
              _ShortcutRow(keys: '${mod}2', description: 'Go to Today'),
              _ShortcutRow(keys: '${mod}3', description: 'Go to Upcoming'),
              _ShortcutRow(keys: '${mod}4', description: 'Go to Next Actions'),
              _ShortcutRow(keys: '${mod}5', description: 'Go to Someday'),
              _ShortcutRow(keys: '${mod}6', description: 'Go to Logbook'),
              const SizedBox(height: Spacing.lg),

              _SectionHeader(title: 'Actions'),
              _ShortcutRow(keys: '${mod}D', description: 'Complete / uncomplete task'),
              _ShortcutRow(keys: 'Delete', description: 'Delete selected task'),
              _ShortcutRow(keys: 'M', description: 'Move task to destination'),
              _ShortcutRow(keys: 'Escape', description: 'Deselect task / close panel'),
              const SizedBox(height: Spacing.lg),

              _SectionHeader(title: 'Global'),
              _ShortcutRow(keys: '${mod}K', description: 'Focus search bar'),
              _ShortcutRow(keys: '${mod}Shift+N', description: 'Quick capture'),
              _ShortcutRow(keys: '${mod}Z', description: 'Undo last action'),
              _ShortcutRow(keys: '${mod}/', description: 'Show this cheat sheet'),
              _ShortcutRow(keys: '${mod},', description: 'Open Settings'),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }

  /// Returns the platform-appropriate modifier symbol.
  static String get _modifierSymbol => Platform.isMacOS ? '\u2318' : 'Ctrl+';
}

/// Section header for shortcut categories.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm, top: Spacing.xs),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

/// A single shortcut row with keyboard key badge and description.
class _ShortcutRow extends StatelessWidget {
  const _ShortcutRow({
    required this.keys,
    required this.description,
  });

  final String keys;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Align(
              alignment: Alignment.centerRight,
              child: _KeyBadge(label: keys),
            ),
          ),
          const SizedBox(width: Spacing.lg),
          Expanded(
            child: Text(
              description,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// Styled keyboard key badge.
class _KeyBadge extends StatelessWidget {
  const _KeyBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm, vertical: Spacing.xs),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkTextPrimary.withValues(alpha: 0.1)
            : AppColors.sidebarBackground,
        borderRadius: BorderRadius.circular(Spacing.xs),
        border: Border.all(
          color: isDark
              ? AppColors.darkTextPrimary.withValues(alpha: 0.2)
              : AppColors.border,
        ),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          fontFamily: 'monospace',
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Returns platform-appropriate shortcut hint text for tooltips.
///
/// Examples:
/// - `shortcutHint('Complete', 'D')` -> "Complete (Ctrl+D)" on Linux,
///   "Complete (\u2318D)" on macOS
/// - `shortcutHint('Delete', 'Del')` -> "Delete (Del)"
String shortcutHint(String action, String key) {
  if (key == 'Del' || key == 'Delete' || key == 'Escape') {
    return '$action ($key)';
  }
  final mod = Platform.isMacOS ? '\u2318' : 'Ctrl+';
  return '$action ($mod$key)';
}
