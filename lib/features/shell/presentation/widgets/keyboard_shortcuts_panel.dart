import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/theme/warmth_theme_extension.dart';

/// Sidebar panel showing all keyboard shortcuts grouped by category.
///
/// Replaces the detail panel when toggled via `?` key or `Ctrl+/`.
/// Per CONTEXT.md: "Opens a sidebar panel that replaces the detail panel."
/// Not searchable — grouped list is sufficient.
class KeyboardShortcutsPanel extends StatelessWidget {
  const KeyboardShortcutsPanel({required this.onClose, super.key});

  /// Called when the user closes the panel (X button, Escape, or `?` again).
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final warmth = theme.extension<WarmthTheme>()!;
    final isDark = theme.brightness == Brightness.dark;
    final mod = _modifierSymbol;

    return Container(
      width: 360,
      decoration: BoxDecoration(
        color: warmth.cardSurface,
        border: Border(
          left: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.border,
          ),
        ),
        boxShadow: warmth.hoverShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.md,
              vertical: Spacing.sm,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.keyboard_rounded,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: Text(
                    'Keyboard Shortcuts',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: onClose,
                  tooltip: 'Close (Escape)',
                  splashRadius: 16,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                ),
              ],
            ),
          ),

          // ── Shortcut Categories ─────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Navigation ────────────────────────────────
                  const _SectionHeader(title: 'Navigation'),
                  _ShortcutRow(keys: '${mod}1', description: 'Go to Inbox'),
                  _ShortcutRow(keys: '${mod}2', description: 'Go to Today'),
                  _ShortcutRow(keys: '${mod}3', description: 'Go to Upcoming'),
                  _ShortcutRow(
                      keys: '${mod}4', description: 'Go to Next Actions'),
                  _ShortcutRow(keys: '${mod}5', description: 'Go to Someday'),
                  _ShortcutRow(keys: '${mod}6', description: 'Go to Logbook'),
                  const SizedBox(height: Spacing.lg),

                  // ── Task Actions ──────────────────────────────
                  const _SectionHeader(title: 'Task Actions'),
                  _ShortcutRow(
                      keys: '${mod}D',
                      description: 'Complete / uncomplete task'),
                  const _ShortcutRow(
                      keys: 'Delete', description: 'Delete selected task'),
                  const _ShortcutRow(
                      keys: 'M', description: 'Move task to destination'),
                  const _ShortcutRow(
                      keys: 'Escape',
                      description: 'Deselect task / close panel'),
                  const SizedBox(height: Spacing.lg),

                  // ── View Switching ────────────────────────────
                  const _SectionHeader(title: 'View Switching'),
                  _ShortcutRow(
                      keys: '${mod}K', description: 'Focus search bar'),
                  _ShortcutRow(
                      keys: '${mod}Shift+N', description: 'Quick capture'),
                  _ShortcutRow(
                      keys: '${mod}Z', description: 'Undo last action'),
                  const _ShortcutRow(
                      keys: '?', description: 'Show keyboard shortcuts'),
                  _ShortcutRow(keys: '$mod,', description: 'Open Settings'),
                  const SizedBox(height: Spacing.lg),

                  // ── Focus Mode ────────────────────────────────
                  const _SectionHeader(title: 'Focus Mode'),
                  const _ShortcutRow(
                      keys: 'Space',
                      description: 'Start / pause timer'),
                  _ShortcutRow(
                      keys: '${mod}D',
                      description: 'Complete current task'),
                  const _ShortcutRow(
                      keys: 'Escape', description: 'End focus session'),
                ],
              ),
            ),
          ),
        ],
      ),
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
            width: 120,
            child: Align(
              alignment: Alignment.centerRight,
              child: _KeyBadge(label: keys),
            ),
          ),
          const SizedBox(width: Spacing.md),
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

/// Styled keyboard key badge with warm theme styling.
class _KeyBadge extends StatelessWidget {
  const _KeyBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.sm,
        vertical: Spacing.xs,
      ),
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
