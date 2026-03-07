import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/tags/domain/tag_model.dart';
import 'package:task_gtd/features/tags/presentation/providers/tag_providers.dart';

/// Preset color palette for tags — warm tones matching the app theme.
const _tagColorPresets = <String, Color>{
  '#E57373': Color(0xFFE57373), // Coral
  '#FFB74D': Color(0xFFFFB74D), // Amber
  '#FFD54F': Color(0xFFFFD54F), // Warm Yellow
  '#81C784': Color(0xFF81C784), // Sage Green
  '#4DB6AC': Color(0xFF4DB6AC), // Teal
  '#4FC3F7': Color(0xFF4FC3F7), // Sky Blue
  '#7986CB': Color(0xFF7986CB), // Indigo
  '#BA68C8': Color(0xFFBA68C8), // Lavender
  '#F06292': Color(0xFFF06292), // Rose
  '#A1887F': Color(0xFFA1887F), // Warm Brown
};

/// Management page for tags with colors.
///
/// Lists all tags with name and color swatch, allows add/edit/delete.
/// Color selection uses a preset palette with modern styling.
class TagManagementPage extends ConsumerStatefulWidget {
  const TagManagementPage({super.key});

  @override
  ConsumerState<TagManagementPage> createState() => _TagManagementPageState();
}

class _TagManagementPageState extends ConsumerState<TagManagementPage> {
  final _addController = TextEditingController();
  final _addFocusNode = FocusNode();
  String? _selectedColor;
  bool _showPalette = false;

  @override
  void dispose() {
    _addController.dispose();
    _addFocusNode.dispose();
    super.dispose();
  }

  void _addTag() {
    final name = _addController.text.trim();
    if (name.isEmpty) return;

    ref
        .read(tagMutationsProvider.notifier)
        .addTag(name, color: _selectedColor);
    _addController.clear();
    setState(() => _selectedColor = null);
    _addFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final tagsAsync = ref.watch(tagListProvider);
    final isDark = AppColors.isDark(context);
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final hintColor = isDark ? AppColors.darkTextHint : AppColors.textHint;
    final secondaryColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final dividerColor = isDark ? AppColors.darkDivider : AppColors.divider;

    return Column(
      children: [
        // ── Section Header ──────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.xl, Spacing.xl, Spacing.xl, Spacing.sm),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Tags',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),

        // ── Tag List ────────────────────────────────────────
        Expanded(
          child: tagsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Padding(
                padding: const EdgeInsets.all(Spacing.xl),
                child: Text(
                  'Something went wrong.\n$error',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: secondaryColor),
                ),
              ),
            ),
            data: (tags) {
              if (tags.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.label_outline_rounded,
                        size: 48,
                        color: hintColor.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: Spacing.lg),
                      Text(
                        'No tags yet',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: secondaryColor,
                                ),
                      ),
                      const SizedBox(height: Spacing.xs),
                      Text(
                        'Add tags to categorize your tasks',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: hintColor,
                            ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.lg,
                  vertical: Spacing.sm,
                ),
                itemCount: tags.length,
                separatorBuilder: (_, __) => const SizedBox(height: 2),
                itemBuilder: (context, index) {
                  final tag = tags[index];
                  return _TagTile(tag: tag, rowIndex: index);
                },
              );
            },
          ),
        ),

        // ── Add Tag Input ───────────────────────────────────
        Divider(height: 1, color: dividerColor),
        Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.md, Spacing.lg, Spacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Input container — modern rounded style
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.xs),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    // Palette toggle — tap to show/hide color picker
                    GestureDetector(
                      onTap: () =>
                          setState(() => _showPalette = !_showPalette),
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: _selectedColor != null
                              ? _tagColorPresets[_selectedColor] ?? hintColor
                              : Colors.transparent,
                          shape: BoxShape.circle,
                          border: _selectedColor == null
                              ? Border.all(
                                  color: hintColor.withValues(alpha: 0.5),
                                  width: 1.5,
                                )
                              : null,
                        ),
                        child: Icon(
                          Icons.palette_outlined,
                          size: 12,
                          color: _selectedColor != null
                              ? AppColors.surface
                              : hintColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: Spacing.sm),
                    Expanded(
                      child: TextField(
                        controller: _addController,
                        focusNode: _addFocusNode,
                        decoration: InputDecoration(
                          hintText: 'Add a new tag...',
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
                              const EdgeInsets.symmetric(vertical: Spacing.sm),
                        ),
                        style: TextStyle(fontSize: 14, color: textColor),
                        onSubmitted: (_) => _addTag(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_rounded,
                          color: AppColors.primary, size: 20),
                      onPressed: _addTag,
                      tooltip: 'Add tag',
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
              // Color palette — slides in when palette icon tapped
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: _showPalette
                    ? Padding(
                        padding: const EdgeInsets.only(top: Spacing.sm),
                        child: _ColorPaletteRow(
                          selectedColor: _selectedColor,
                          isDark: isDark,
                          onColorSelected: (color) {
                            setState(() {
                              _selectedColor =
                                  _selectedColor == color ? null : color;
                            });
                          },
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Color palette row for tag color selection.
///
/// Shows preset colors as rounded circles with subtle selection state.
class _ColorPaletteRow extends StatelessWidget {
  const _ColorPaletteRow({
    required this.selectedColor,
    required this.isDark,
    required this.onColorSelected,
  });

  final String? selectedColor;
  final bool isDark;
  final ValueChanged<String> onColorSelected;

  @override
  Widget build(BuildContext context) {
    final borderColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return SizedBox(
      height: 36,
      child: Row(
        children: _tagColorPresets.entries.map((entry) {
          final isSelected = entry.key == selectedColor;
          return Padding(
            padding: const EdgeInsets.only(right: Spacing.xs),
            child: GestureDetector(
              onTap: () => onColorSelected(entry.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: isSelected ? 28 : 24,
                height: isSelected ? 28 : 24,
                decoration: BoxDecoration(
                  color: entry.value,
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(color: borderColor, width: 2.5)
                      : null,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: entry.value.withValues(alpha: 0.4),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: AppColors.surface,
                      )
                    : null,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Individual tag tile with color swatch and swipe-to-dismiss.
///
/// Uses a custom styled row instead of ListTile for consistent
/// warm aesthetic with the rest of the app.
class _TagTile extends ConsumerStatefulWidget {
  const _TagTile({required this.tag, this.rowIndex = 0});

  final TagModel tag;
  final int rowIndex;

  @override
  ConsumerState<_TagTile> createState() => _TagTileState();
}

class _TagTileState extends ConsumerState<_TagTile> {
  bool _isEditing = false;
  bool _isHovered = false;
  late TextEditingController _editController;

  @override
  void initState() {
    super.initState();
    _editController = TextEditingController(text: widget.tag.name);
  }

  @override
  void dispose() {
    _editController.dispose();
    super.dispose();
  }

  void _saveEdit() {
    final newName = _editController.text.trim();
    if (newName.isEmpty || newName == widget.tag.name) {
      setState(() => _isEditing = false);
      return;
    }

    ref
        .read(tagMutationsProvider.notifier)
        .updateTag(widget.tag.copyWith(name: newName));
    setState(() => _isEditing = false);
  }

  Color _parseColor(String? hex) {
    if (hex == null || hex.isEmpty) return AppColors.textHint;
    return _tagColorPresets[hex] ?? AppColors.textHint;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final tagColor = _parseColor(widget.tag.color);

    return Dismissible(
      key: ValueKey(widget.tag.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: Spacing.xl),
        decoration: BoxDecoration(
          color: AppColors.overdue.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: AppColors.overdue,
          size: 20,
        ),
      ),
      onDismissed: (_) {
        ref.read(tagMutationsProvider.notifier).deleteTag(widget.tag.id);
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: () {
            setState(() => _isEditing = true);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: _isHovered
                  ? AppColors.sidebarHov(context)
                  : widget.rowIndex.isOdd
                      ? AppColors.rowAlt(context)
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: Spacing.sm),
            child: Row(
              children: [
                // Color dot
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: tagColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: Spacing.md),
                // Name or edit field
                Expanded(
                  child: _isEditing
                      ? TextField(
                          controller: _editController,
                          autofocus: true,
                          style: TextStyle(fontSize: 14, color: textColor),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onSubmitted: (_) => _saveEdit(),
                          onTapOutside: (_) => _saveEdit(),
                        )
                      : Text(
                          widget.tag.name,
                          style: TextStyle(
                            fontSize: 14,
                            color: textColor,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
