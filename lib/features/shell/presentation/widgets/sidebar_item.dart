import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';

/// Individual navigation item in the GTD sidebar.
///
/// Shows icon + label when expanded, icon only when collapsed.
/// Displays a right-aligned subtle count badge when count > 0.
/// Uses warm gray text with the primary color for selected state.
/// Includes smooth hover background animation (150ms).
class SidebarItem extends StatefulWidget {
  const SidebarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.count = 0,
    this.isCollapsed = false,
    this.isDisabled = false,
    super.key,
  });

  /// The icon displayed for this navigation item.
  final IconData icon;

  /// The text label shown when the sidebar is expanded.
  final String label;

  /// Whether this item is currently selected/active.
  final bool isSelected;

  /// Callback when the item is tapped.
  final VoidCallback onTap;

  /// The task count badge value. Hidden when 0.
  final int count;

  /// Whether the sidebar is in collapsed (icon-only) mode.
  final bool isCollapsed;

  /// Whether this item is disabled (e.g., Projects/Areas placeholders).
  final bool isDisabled;

  @override
  State<SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<SidebarItem> {
  bool _isHovered = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final opacity = widget.isDisabled ? 0.4 : 1.0;

    return Opacity(
      opacity: opacity,
      child: Focus(
        onFocusChange: (focused) {
          setState(() => _isFocused = focused);
        },
        onKeyEvent: (node, event) {
          // Activate on Enter or Space when focused via keyboard
          if (event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
               event.logicalKey == LogicalKeyboardKey.space)) {
            if (!widget.isDisabled) widget.onTap();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: InkWell(
            onTap: widget.isDisabled ? null : widget.onTap,
            borderRadius: BorderRadius.circular(Spacing.sm),
            hoverColor: Colors.transparent, // handled by AnimatedContainer
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // During the first layout frame on some window managers,
                // the sidebar may receive a tight constraint before the
                // window reaches its configured size. Fall back to icon-only
                // rendering when the available width is too small.
                final tooNarrow = constraints.maxWidth < 80;
                final showExpanded = !widget.isCollapsed && !tooNarrow;

                final isDark = AppColors.isDark(context);

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.symmetric(
                    horizontal: Spacing.md,
                    vertical: Spacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: widget.isSelected
                        ? AppColors.sidebarSel(context)
                        : _isHovered
                            ? AppColors.sidebarHov(context)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(Spacing.sm),
                    // Warm amber focus ring for keyboard navigation
                    border: _isFocused
                        ? Border.all(
                            color: AppColors.warmAmber.withValues(alpha: 0.5),
                            width: 2,
                          )
                        : null,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        widget.icon,
                        size: 20,
                        color: widget.isSelected
                            ? AppColors.primary
                            : isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.textSecondary,
                      ),
                  if (showExpanded) ...[
                    const SizedBox(width: Spacing.md),
                    Expanded(
                      child: Text(
                        widget.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: widget.isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: widget.isSelected
                              ? AppColors.primary
                              : isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (widget.count > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spacing.sm,
                          vertical: 2,
                        ),
                        child: Text(
                          '${widget.count}',
                          style: TextStyle(
                            fontSize: 12,
                            color: (isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.textSecondary)
                                .withValues(alpha: 0.7),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            );
              },
            ),
          ),
        ),
      ),
    );
  }
}
