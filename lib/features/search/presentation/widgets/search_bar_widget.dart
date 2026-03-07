import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/search/presentation/providers/search_providers.dart';
import 'package:task_gtd/features/search/presentation/widgets/search_results_popover.dart';

/// Persistent search bar placed at the top of the main content area.
///
/// Features:
/// - TextField with search icon and "Search tasks, projects, notes..." hint
/// - Ctrl/Cmd+K keyboard shortcut to focus
/// - Real-time query updates to [SearchQuery] provider
/// - Clear button (X) and Escape to dismiss
/// - Compact 40px height to avoid dominating the content area
/// - Shows [SearchResultsPopover] overlay when results exist
class SearchBarWidget extends ConsumerStatefulWidget {
  const SearchBarWidget({super.key});

  @override
  ConsumerState<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends ConsumerState<SearchBarWidget> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _removeOverlay();
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      // Delay removal to allow click events on the popover to fire first
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted && !_focusNode.hasFocus) {
          _removeOverlay();
        }
      });
    }
  }

  void _onQueryChanged(String value) {
    ref.read(searchQueryProvider.notifier).update(value);
    if (value.length >= 2) {
      _showOverlay();
    } else {
      _removeOverlay();
    }
  }

  void _clearSearch() {
    _controller.clear();
    ref.read(searchQueryProvider.notifier).clear();
    _removeOverlay();
    _focusNode.unfocus();
  }

  void _showOverlay() {
    if (_overlayEntry != null) return;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: 400,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: const Offset(0, 44),
          child: SearchResultsPopover(
            onResultSelected: _clearSearch,
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final isDark = AppColors.isDark(context);

    // Listen to focus trigger from global Ctrl+K shortcut
    ref.listen(searchFocusTriggerProvider, (_, __) {
      _focusNode.requestFocus();
    });

    // Rebuild overlay when results change
    if (query.length >= 2 && _overlayEntry != null) {
      _overlayEntry!.markNeedsBuild();
    }

    return CompositedTransformTarget(
      link: _layerLink,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.xs),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          border: Border(
            bottom: BorderSide(
              color: isDark ? AppColors.darkDivider : AppColors.divider,
            ),
          ),
        ),
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(
              LogicalKeyboardKey.keyK,
              control: true,
            ): _focusNode.requestFocus,
            const SingleActivator(LogicalKeyboardKey.escape): _clearSearch,
          },
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            onChanged: _onQueryChanged,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Search tasks, projects, notes...',
              hintStyle: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.darkTextHint : AppColors.textHint,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                size: 18,
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 32,
                minHeight: 32,
              ),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                      ),
                      onPressed: _clearSearch,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
                    )
                  : null,
              suffixIconConstraints: const BoxConstraints(
                minWidth: 28,
                minHeight: 28,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: Spacing.sm),
              isDense: true,
            ),
          ),
        ),
      ),
    );
  }
}
