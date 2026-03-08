import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/contexts/domain/context_model.dart';
import 'package:task_gtd/features/contexts/presentation/providers/context_providers.dart';
import 'package:task_gtd/features/tags/domain/tag_model.dart';
import 'package:task_gtd/features/tags/presentation/providers/tag_providers.dart';

/// Result of inline token detection after task submission.
///
/// Contains the original title (tokens kept in-place), plus any
/// tag IDs, new tag names, and context ID to apply after creation.
class TokenParseResult {
  const TokenParseResult({
    required this.title,
    this.tagIds = const [],
    this.newTagNames = const [],
    this.contextId,
    this.newContextName,
    this.energyLevel,
    this.estimatedMinutes,
  });

  /// The full task title, including #tag and @context tokens.
  final String title;

  /// IDs of existing tags matched by #token.
  final List<String> tagIds;

  /// Names of new tags to create (from "+ Create" selections).
  final List<String> newTagNames;

  /// ID of an existing context matched by @token.
  final String? contextId;

  /// Name of a new context to create (from "+ Create" selection).
  final String? newContextName;

  /// Parsed energy level dbValue ('high', 'medium', 'low'), or null.
  final String? energyLevel;

  /// Parsed time estimate in minutes, or null.
  final int? estimatedMinutes;

  /// Whether any tokens were detected.
  bool get hasTokens =>
      tagIds.isNotEmpty ||
      newTagNames.isNotEmpty ||
      contextId != null ||
      newContextName != null;
}

/// Detects #tag and @context tokens inline while typing in a TextField.
///
/// Wraps a [TextField] and shows a floating dropdown when the user types
/// `#` or `@` followed by text. The dropdown filters matching tags/contexts
/// and includes a "+ Create [name]" option for new ones.
///
/// Tokens are kept in the task title (e.g., "Wash dishes @home" stays as-is).
/// The detector tracks which tokens were confirmed via the dropdown and
/// auto-detects remaining tokens on submission.
///
/// Also provides static utility methods for parsing energy level tokens
/// (`!high`, `!med`, `!low`) and time estimate tokens (`~5m`, `~15m`,
/// `~30m`, `~1h`, `~2h`) from text. These tokens are stripped from the
/// title before saving.
///
/// Use [InlineTokenDetectorState.parseTokens] to get the [TokenParseResult].
class InlineTokenDetector extends ConsumerStatefulWidget {
  const InlineTokenDetector({
    required this.controller,
    required this.focusNode,
    this.decoration,
    this.style,
    this.onSubmitted,
    this.autofocus = false,
    this.dropUp = false,
    super.key,
  });

  /// The text controller for the input field.
  final TextEditingController controller;

  /// The focus node for the input field.
  final FocusNode focusNode;

  /// Optional decoration for the TextField.
  final InputDecoration? decoration;

  /// Optional text style for the TextField.
  final TextStyle? style;

  /// Called when the user presses Enter (after token processing).
  final VoidCallback? onSubmitted;

  /// Whether to autofocus the TextField.
  final bool autofocus;

  /// If true, the dropdown appears above the input instead of below.
  /// Use this when the input is at the bottom of the screen.
  final bool dropUp;

  // ── Energy / Time token patterns ──────────────────────────────

  /// Energy level token pattern: !high, !med, !medium, !low (case-insensitive).
  /// Matches at word boundaries to avoid false positives in regular text.
  static final _energyPattern = RegExp(
    r'(?:^|\s)!(high|med|medium|low)\b',
    caseSensitive: false,
  );

  /// Time estimate token pattern: ~5m, ~15m, ~30m, ~1h, ~2h.
  /// Supports common time formats with tilde prefix.
  static final _timePattern = RegExp(
    r'(?:^|\s)~(\d+)(m|h)\b',
    caseSensitive: false,
  );

  /// Parses energy level from NL tokens in text.
  ///
  /// Returns the energy level dbValue ('high', 'medium', 'low')
  /// if a token like !high, !med, or !low is found, null otherwise.
  static String? parseEnergyToken(String text) {
    final match = _energyPattern.firstMatch(text);
    if (match == null) return null;
    final value = match.group(1)!.toLowerCase();
    // Normalize !med → medium
    if (value == 'med') return 'medium';
    return value;
  }

  /// Parses time estimate from NL tokens in text.
  ///
  /// Returns minutes (int) if a token like ~30m or ~1h is found,
  /// null otherwise. Only accepts valid presets: 5, 15, 30, 60, 120.
  static int? parseTimeToken(String text) {
    final match = _timePattern.firstMatch(text);
    if (match == null) return null;
    final number = int.tryParse(match.group(1)!);
    final unit = match.group(2)!.toLowerCase();
    if (number == null) return null;

    final minutes = unit == 'h' ? number * 60 : number;

    // Only accept valid presets (don't allow arbitrary times)
    const validPresets = {5, 15, 30, 60, 120};
    if (!validPresets.contains(minutes)) return null;
    return minutes;
  }

  /// Removes energy and time tokens from text, returning the cleaned title.
  static String stripEnergyTimeTokens(String text) {
    return text
        .replaceAll(_energyPattern, ' ')
        .replaceAll(_timePattern, ' ')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();
  }

  @override
  ConsumerState<InlineTokenDetector> createState() =>
      InlineTokenDetectorState();
}

class InlineTokenDetectorState
    extends ConsumerState<InlineTokenDetector> {
  final _overlayLink = LayerLink();
  OverlayEntry? _overlayEntry;

  /// Accumulated confirmed tags (id -> name) from dropdown selections.
  final Map<String, String> _selectedTagIds = {};

  /// New tag names to create on submit (from "+ Create" selections).
  final List<String> _newTagNames = [];

  /// Confirmed context ID from dropdown selection.
  String? _selectedContextId;

  /// New context name to create on submit (from "+ Create" selection).
  String? _newContextName;

  /// Current active token being typed (e.g., "wor" after "#wor").
  String? _activeToken;

  /// Whether the active token is a tag (#) or context (@).
  bool _isTagToken = false;

  /// Index in the dropdown that is currently highlighted.
  int _highlightedIndex = 0;

  /// The items currently shown in the dropdown.
  List<_DropdownItem> _dropdownItems = [];

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
    widget.focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    widget.focusNode.removeListener(_onFocusChanged);
    _removeOverlay();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!widget.focusNode.hasFocus) {
      _removeOverlay();
    }
  }

  void _onTextChanged() {
    final text = widget.controller.text;
    final selection = widget.controller.selection;

    if (!selection.isValid || !selection.isCollapsed) {
      _removeOverlay();
      return;
    }

    final cursorPos = selection.baseOffset;
    final token = _extractActiveToken(text, cursorPos);

    if (token != null) {
      _activeToken = token.query;
      _isTagToken = token.isTag;
      _highlightedIndex = 0;
      _showOverlay();
    } else {
      _activeToken = null;
      _removeOverlay();
    }
  }

  /// Extracts the active #tag or @context token at the cursor position.
  _TokenInfo? _extractActiveToken(String text, int cursorPos) {
    if (cursorPos <= 0 || cursorPos > text.length) return null;

    // Walk backwards from cursor to find # or @
    var start = cursorPos - 1;
    while (start >= 0) {
      final char = text[start];
      if (char == '#' || char == '@') {
        // Check that # or @ is at start of text or preceded by whitespace
        if (start == 0 || text[start - 1] == ' ') {
          final query = text.substring(start + 1, cursorPos).toLowerCase();
          return _TokenInfo(
            isTag: char == '#',
            query: query,
            startIndex: start,
            endIndex: cursorPos,
          );
        }
        return null;
      }
      // Stop at whitespace — token can't contain spaces
      if (char == ' ') return null;
      start--;
    }
    return null;
  }

  void _showOverlay() {
    _removeOverlay();

    _overlayEntry = OverlayEntry(
      builder: (context) => _TokenDropdownOverlay(
        link: _overlayLink,
        isTag: _isTagToken,
        query: _activeToken ?? '',
        highlightedIndex: _highlightedIndex,
        dropUp: widget.dropUp,
        onSelect: _onTokenSelected,
        onItemsBuilt: (items) {
          _dropdownItems = items;
        },
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _dropdownItems = [];
  }

  void _onTokenSelected(_DropdownItem item) {
    final text = widget.controller.text;
    final selection = widget.controller.selection;
    final cursorPos = selection.baseOffset;

    // Find the token boundaries
    final tokenInfo = _extractActiveToken(text, cursorPos);
    if (tokenInfo == null) return;

    final prefix = tokenInfo.isTag ? '#' : '@';

    if (item.isCreateNew) {
      // "+ Create" was selected — keep the token as typed, track for creation
      final newName = _activeToken ?? '';
      if (newName.isNotEmpty) {
        if (_isTagToken) {
          if (!_newTagNames.contains(newName)) {
            _newTagNames.add(newName);
          }
        } else {
          _newContextName = newName;
        }
      }
      // Complete the token in-place: replace partial with full name
      // e.g., "@ho" -> "@home" (though for create, it's already the name)
      final before = text.substring(0, tokenInfo.startIndex);
      final after = text.substring(tokenInfo.endIndex);
      final replacement = '$prefix$newName';
      final newText = '$before$replacement$after';
      final newCursor = tokenInfo.startIndex + replacement.length;

      widget.controller
        ..text = newText
        ..selection = TextSelection.collapsed(offset: newCursor);
    } else {
      // Existing item selected — replace partial token with full name
      if (_isTagToken) {
        _selectedTagIds[item.id!] = item.name;
      } else {
        _selectedContextId = item.id;
      }

      final before = text.substring(0, tokenInfo.startIndex);
      final after = text.substring(tokenInfo.endIndex);
      final replacement = '$prefix${item.name}';
      final newText = '$before$replacement$after';
      final newCursor = tokenInfo.startIndex + replacement.length;

      widget.controller
        ..text = newText
        ..selection = TextSelection.collapsed(offset: newCursor);
    }

    _removeOverlay();
  }

  /// Parses the current text and returns the token result.
  ///
  /// Call this before submitting the task. Returns the full title
  /// (with tokens intact) plus all detected tag/context assignments.
  ///
  /// Auto-detects any remaining un-confirmed #tag or @context tokens
  /// in the text and matches them against known tags/contexts.
  TokenParseResult parseTokens() {
    final title = widget.controller.text.trim();

    // Collect confirmed selections
    final tagIds = <String>{..._selectedTagIds.keys};
    final newTagNames = <String>{..._newTagNames};
    var contextId = _selectedContextId;
    var newContextName = _newContextName;

    // Auto-detect remaining tokens in the title that weren't
    // explicitly confirmed via the dropdown
    final tagPattern = RegExp(r'(?:^|\s)#(\S+)');
    final contextPattern = RegExp(r'(?:^|\s)@(\S+)');

    // Get current lists for matching
    final tags =
        ref.read(tagListProvider).asData?.value ?? <TagModel>[];
    final contexts =
        ref.read(contextListProvider).asData?.value ?? <ContextModel>[];

    for (final match in tagPattern.allMatches(title)) {
      final name = match.group(1)!.toLowerCase();
      // Check if already confirmed
      final alreadyConfirmed = _selectedTagIds.values
          .any((v) => v.toLowerCase() == name);
      if (alreadyConfirmed) continue;
      final alreadyNew = _newTagNames
          .any((n) => n.toLowerCase() == name);
      if (alreadyNew) continue;

      // Try to match an existing tag
      final existing = tags
          .where((t) => t.name.toLowerCase() == name)
          .firstOrNull;
      if (existing != null) {
        tagIds.add(existing.id);
      } else {
        newTagNames.add(name);
      }
    }

    for (final match in contextPattern.allMatches(title)) {
      final name = match.group(1)!.toLowerCase();
      // Skip if context already set
      if (contextId != null || newContextName != null) continue;

      final existing = contexts
          .where((c) => c.name.toLowerCase() == name)
          .firstOrNull;
      if (existing != null) {
        contextId = existing.id;
      } else {
        newContextName = name;
      }
    }

    return TokenParseResult(
      title: title,
      tagIds: tagIds.toList(),
      newTagNames: newTagNames.toList(),
      contextId: contextId,
      newContextName: newContextName,
    );
  }

  /// Resets all tracked token state (call after task creation).
  void resetTokens() {
    _selectedTagIds.clear();
    _newTagNames.clear();
    _selectedContextId = null;
    _newContextName = null;
    _removeOverlay();
  }

  /// Handles keyboard navigation in the dropdown.
  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (_overlayEntry == null || _dropdownItems.isEmpty) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.arrowDown) {
      setState(() {
        _highlightedIndex =
            (_highlightedIndex + 1).clamp(0, _dropdownItems.length - 1);
      });
      _showOverlay(); // Rebuild with new highlight
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowUp) {
      setState(() {
        _highlightedIndex =
            (_highlightedIndex - 1).clamp(0, _dropdownItems.length - 1);
      });
      _showOverlay();
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.tab ||
        key == LogicalKeyboardKey.enter) {
      if (_dropdownItems.isNotEmpty) {
        final idx = _highlightedIndex.clamp(0, _dropdownItems.length - 1);
        _onTokenSelected(_dropdownItems[idx]);
        return KeyEventResult.handled;
      }
    }

    if (key == LogicalKeyboardKey.escape) {
      _removeOverlay();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _overlayLink,
      child: Focus(
        onKeyEvent: _handleKeyEvent,
        child: TextField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          style: widget.style,
          decoration: widget.decoration,
          onSubmitted: (_) {
            if (_overlayEntry != null && _dropdownItems.isNotEmpty) {
              // If dropdown is open, select the highlighted item
              final idx =
                  _highlightedIndex.clamp(0, _dropdownItems.length - 1);
              _onTokenSelected(_dropdownItems[idx]);
            } else {
              widget.onSubmitted?.call();
            }
          },
        ),
      ),
    );
  }
}

/// Info about a detected token in the text.
class _TokenInfo {
  const _TokenInfo({
    required this.isTag,
    required this.query,
    required this.startIndex,
    required this.endIndex,
  });

  final bool isTag;
  final String query;
  final int startIndex;
  final int endIndex;
}

/// A single item in the token dropdown.
class _DropdownItem {
  const _DropdownItem({
    required this.name,
    this.isCreateNew = false,
    this.id,
    this.color,
  });

  final String name;
  final String? id;
  final String? color;
  final bool isCreateNew;
}

/// Floating dropdown overlay for tag/context token selection.
///
/// Supports [dropUp] to render above the input (for bottom-of-screen inputs).
class _TokenDropdownOverlay extends ConsumerWidget {
  const _TokenDropdownOverlay({
    required this.link,
    required this.isTag,
    required this.query,
    required this.highlightedIndex,
    required this.dropUp,
    required this.onSelect,
    required this.onItemsBuilt,
  });

  final LayerLink link;
  final bool isTag;
  final String query;
  final int highlightedIndex;
  final bool dropUp;
  final ValueChanged<_DropdownItem> onSelect;
  final ValueChanged<List<_DropdownItem>> onItemsBuilt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = <_DropdownItem>[];

    if (isTag) {
      final tagsAsync = ref.watch(tagListProvider);
      final tags = tagsAsync.asData?.value ?? <TagModel>[];
      final filtered = query.isEmpty
          ? tags
          : tags
              .where(
                (t) => t.name.toLowerCase().contains(query),
              )
              .toList();

      for (final tag in filtered) {
        items.add(
          _DropdownItem(name: tag.name, id: tag.id, color: tag.color),
        );
      }

      // Add "+ Create" option if query doesn't exactly match an existing tag
      if (query.isNotEmpty &&
          !tags.any((t) => t.name.toLowerCase() == query)) {
        items.add(_DropdownItem(name: query, isCreateNew: true));
      }
    } else {
      final contextsAsync = ref.watch(contextListProvider);
      final contexts = contextsAsync.asData?.value ?? <ContextModel>[];
      final filtered = query.isEmpty
          ? contexts
          : contexts
              .where(
                (c) => c.name.toLowerCase().contains(query),
              )
              .toList();

      for (final ctx in filtered) {
        items.add(_DropdownItem(name: ctx.name, id: ctx.id));
      }

      // Add "+ Create" option
      if (query.isNotEmpty &&
          !contexts.any((c) => c.name.toLowerCase() == query)) {
        items.add(_DropdownItem(name: query, isCreateNew: true));
      }
    }

    // Report items back for keyboard navigation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      onItemsBuilt(items);
    });

    if (items.isEmpty) return const SizedBox.shrink();

    final isDark = AppColors.isDark(context);

    // Estimate dropdown height for upward positioning
    const itemHeight = 36.0;
    const verticalPadding = 8.0;
    final dropdownHeight =
        (items.length * itemHeight + verticalPadding).clamp(0.0, 220.0);

    // Position: below input (offset +40) or above input (negative offset)
    final offset = dropUp
        ? Offset(0, -(dropdownHeight + 8))
        : const Offset(0, 40);

    return Positioned(
      width: 240,
      child: CompositedTransformFollower(
        link: link,
        showWhenUnlinked: false,
        offset: offset,
        child: Material(
          elevation: isDark ? 8 : 4,
          borderRadius: BorderRadius.circular(8),
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          shadowColor: AppColors.shadowTint,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
                shrinkWrap: true,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final isHighlighted = index == highlightedIndex;

                  return InkWell(
                    onTap: () => onSelect(item),
                    child: Container(
                      color: isHighlighted
                          ? (isDark
                              ? AppColors.primary.withValues(alpha: 0.15)
                              : AppColors.primaryLight
                                  .withValues(alpha: 0.2))
                          : null,
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.md,
                        vertical: Spacing.sm,
                      ),
                      child: item.isCreateNew
                          ? Row(
                              children: [
                                const Icon(
                                  Icons.add_rounded,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: Spacing.sm),
                                Text(
                                  'Create "${item.name}"',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                if (isTag && item.color != null)
                                  Container(
                                    width: 12,
                                    height: 12,
                                    margin:
                                        const EdgeInsets.only(right: Spacing.sm),
                                    decoration: BoxDecoration(
                                      color: _parseColor(item.color!),
                                      shape: BoxShape.circle,
                                    ),
                                  )
                                else
                                  Icon(
                                    isTag
                                        ? Icons.label_outline_rounded
                                        : Icons.place_rounded,
                                    size: 16,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.textSecondary,
                                  ),
                                const SizedBox(width: Spacing.sm),
                                Expanded(
                                  child: Text(
                                    isTag
                                        ? '#${item.name}'
                                        : '@${item.name}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _parseColor(String hex) {
    final cleaned = hex.replaceFirst('#', '');
    if (cleaned.length == 6) {
      return Color(int.parse('FF$cleaned', radix: 16));
    }
    return AppColors.primary;
  }
}
