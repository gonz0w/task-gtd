import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/theme/warmth_theme_extension.dart';
import 'package:task_gtd/features/search/domain/search_result_model.dart';
import 'package:task_gtd/features/search/presentation/providers/search_providers.dart';
import 'package:task_gtd/features/shell/presentation/pages/shell_page.dart';

/// Dropdown popover showing categorized search results with highlighted matches.
///
/// Anchored below the [SearchBarWidget] via [CompositedTransformFollower].
/// Groups results by entity type with category headers.
/// Supports keyboard navigation (arrow keys + Enter) and click selection.
/// Navigates to the relevant item on selection.
class SearchResultsPopover extends ConsumerStatefulWidget {
  const SearchResultsPopover({
    required this.onResultSelected,
    super.key,
  });

  /// Callback invoked after a result is selected (to clear search).
  final VoidCallback onResultSelected;

  @override
  ConsumerState<SearchResultsPopover> createState() =>
      _SearchResultsPopoverState();
}

class _SearchResultsPopoverState extends ConsumerState<SearchResultsPopover> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(searchResultsProvider);
    final isDark = AppColors.isDark(context);

    return resultsAsync.when(
      loading: () => _buildContainer(
        isDark: isDark,
        child: const Padding(
          padding: EdgeInsets.all(Spacing.lg),
          child: Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (results) {
        if (results.isEmpty) {
          return _buildContainer(
            isDark: isDark,
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Text(
                'No results found',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
            ),
          );
        }

        // Limit display to 20 results
        final displayResults = results.take(20).toList();
        final hasMore = results.length > 20;

        // Group by entity type
        final grouped = <SearchEntityType, List<SearchResultModel>>{};
        for (final result in displayResults) {
          grouped.putIfAbsent(result.entityType, () => []).add(result);
        }

        // Build flat list of items (headers + results) for keyboard nav
        final flatItems = <_PopoverItem>[];
        for (final type in _typeOrder) {
          final items = grouped[type];
          if (items == null || items.isEmpty) continue;
          flatItems.add(_PopoverItem.header(type));
          for (final item in items) {
            flatItems.add(_PopoverItem.result(item));
          }
        }

        // Count selectable items (results only, not headers)
        final selectableCount =
            flatItems.where((i) => i.isResult).length;
        if (_selectedIndex >= selectableCount) {
          _selectedIndex = 0;
        }

        return _buildContainer(
          isDark: isDark,
          child: KeyboardListener(
            focusNode: FocusNode(),
            onKeyEvent: (event) =>
                _handleKeyEvent(event, flatItems, selectableCount),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 400),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
                children: [
                  ..._buildItems(flatItems, isDark),
                  if (hasMore)
                    Padding(
                      padding: const EdgeInsets.all(Spacing.sm),
                      child: Text(
                        '${results.length - 20} more results...',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.darkTextHint
                              : AppColors.textHint,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContainer({required bool isDark, required Widget child}) {
    final warmth = Theme.of(context).extension<WarmthTheme>();
    return Material(
      elevation: 0,
      borderRadius: BorderRadius.circular(Spacing.md),
      color: isDark ? AppColors.darkSurface : AppColors.surface,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Spacing.md),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.border,
          ),
          boxShadow: warmth?.dialogShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Spacing.md),
          child: child,
        ),
      ),
    );
  }

  List<Widget> _buildItems(List<_PopoverItem> items, bool isDark) {
    final widgets = <Widget>[];
    var selectableIndex = 0;

    for (final item in items) {
      if (item.isHeader) {
        widgets.add(_buildCategoryHeader(item.type!, isDark));
      } else {
        final isSelected = selectableIndex == _selectedIndex;
        final currentIndex = selectableIndex;
        widgets.add(
          _buildResultRow(item.result!, isDark, isSelected, currentIndex),
        );
        selectableIndex++;
      }
    }

    return widgets;
  }

  Widget _buildCategoryHeader(SearchEntityType type, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: Spacing.md, right: Spacing.md, top: Spacing.sm, bottom: 2),
      child: Text(
        _categoryLabel(type),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: isDark ? AppColors.darkTextHint : AppColors.textHint,
        ),
      ),
    );
  }

  Widget _buildResultRow(
    SearchResultModel result,
    bool isDark,
    bool isSelected,
    int index,
  ) {
    return InkWell(
      onTap: () => _navigateToResult(result),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
        color: isSelected
            ? (isDark
                ? AppColors.darkSidebarSelected
                : AppColors.sidebarSelected)
            : null,
        child: Row(
          children: [
            Icon(
              _categoryIcon(result.entityType),
              size: 16,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHighlightedTitle(result, isDark),
                  if (result.snippet.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        result.snippet.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.darkTextHint
                              : AppColors.textHint,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the title text with the matched substring highlighted.
  Widget _buildHighlightedTitle(SearchResultModel result, bool isDark) {
    final title = result.title;
    final matchStart = result.matchStart;
    final matchEnd = matchStart + result.matchLength;

    // Validate match bounds against title
    if (matchStart < 0 ||
        matchStart >= title.length ||
        matchEnd > title.length) {
      return Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 13,
          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        ),
      );
    }

    final before = title.substring(0, matchStart);
    final match = title.substring(matchStart, matchEnd);
    final after = title.substring(matchEnd);

    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: TextStyle(
          fontSize: 13,
          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        ),
        children: [
          TextSpan(text: before),
          TextSpan(
            text: match,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          TextSpan(text: after),
        ],
      ),
    );
  }

  void _handleKeyEvent(
    KeyEvent event,
    List<_PopoverItem> items,
    int selectableCount,
  ) {
    if (event is! KeyDownEvent) return;
    if (selectableCount == 0) return;

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      setState(() {
        _selectedIndex = (_selectedIndex + 1) % selectableCount;
      });
    } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      setState(() {
        _selectedIndex =
            (_selectedIndex - 1 + selectableCount) % selectableCount;
      });
    } else if (event.logicalKey == LogicalKeyboardKey.enter) {
      var selectableIndex = 0;
      for (final item in items) {
        if (item.isResult) {
          if (selectableIndex == _selectedIndex) {
            _navigateToResult(item.result!);
            return;
          }
          selectableIndex++;
        }
      }
    }
  }

  void _navigateToResult(SearchResultModel result) {
    switch (result.entityType) {
      case SearchEntityType.task:
        // Select task via selectedTaskIdProvider (opens detail panel)
        ref.read(selectedTaskIdProvider.notifier).select(result.id);
      case SearchEntityType.subtask:
        // Navigate to the parent task (subtask's parentId is the task ID)
        if (result.parentId != null) {
          ref.read(selectedTaskIdProvider.notifier).select(result.parentId!);
        }
      case SearchEntityType.project:
        context.go('/projects/${result.id}');
      case SearchEntityType.context:
        context.go('/contexts/${result.id}');
      case SearchEntityType.tag:
        context.go('/tags');
    }

    widget.onResultSelected();
  }

  static const _typeOrder = [
    SearchEntityType.task,
    SearchEntityType.project,
    SearchEntityType.context,
    SearchEntityType.tag,
    SearchEntityType.subtask,
  ];

  static String _categoryLabel(SearchEntityType type) {
    switch (type) {
      case SearchEntityType.task:
        return 'TASKS';
      case SearchEntityType.subtask:
        return 'SUBTASKS';
      case SearchEntityType.project:
        return 'PROJECTS';
      case SearchEntityType.context:
        return 'CONTEXTS';
      case SearchEntityType.tag:
        return 'TAGS';
    }
  }

  static IconData _categoryIcon(SearchEntityType type) {
    switch (type) {
      case SearchEntityType.task:
        return Icons.check_circle_outline_rounded;
      case SearchEntityType.subtask:
        return Icons.subdirectory_arrow_right_rounded;
      case SearchEntityType.project:
        return Icons.folder_rounded;
      case SearchEntityType.context:
        return Icons.place_rounded;
      case SearchEntityType.tag:
        return Icons.label_outline_rounded;
    }
  }
}

/// Internal item model for the flat list (either a header or result).
class _PopoverItem {
  _PopoverItem.header(this.type) : result = null;
  _PopoverItem.result(this.result) : type = null;

  final SearchEntityType? type;
  final SearchResultModel? result;

  bool get isHeader => type != null;
  bool get isResult => result != null;
}
