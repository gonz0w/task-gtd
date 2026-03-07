import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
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
/// Color selection uses a simple preset palette.
class TagManagementPage extends ConsumerStatefulWidget {
  const TagManagementPage({super.key});

  @override
  ConsumerState<TagManagementPage> createState() => _TagManagementPageState();
}

class _TagManagementPageState extends ConsumerState<TagManagementPage> {
  final _addController = TextEditingController();
  final _addFocusNode = FocusNode();
  String? _selectedColor;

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

    return Column(
      children: [
        // ── Section Header ──────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Tags',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.textPrimary,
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
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Something went wrong.\n$error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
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
                        color: AppColors.textHint.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No tags yet',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Add tags to categorize your tasks',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textHint,
                            ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 72),
                itemCount: tags.length,
                itemBuilder: (context, index) {
                  final tag = tags[index];
                  return _TagTile(tag: tag);
                },
              );
            },
          ),
        ),

        // ── Add Tag Input ───────────────────────────────────
        const Divider(height: 1, color: AppColors.divider),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              Row(
                children: [
                  // Color swatch indicator
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: _selectedColor != null
                          ? _tagColorPresets[_selectedColor] ??
                              AppColors.textHint
                          : AppColors.textHint,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _addController,
                      focusNode: _addFocusNode,
                      decoration: const InputDecoration(
                        hintText: 'Add tag (e.g., urgent, research)',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      style: const TextStyle(fontSize: 14),
                      onSubmitted: (_) => _addTag(),
                    ),
                  ),
                  IconButton(
                    icon:
                        const Icon(Icons.add_rounded, color: AppColors.primary),
                    onPressed: _addTag,
                    tooltip: 'Add tag',
                  ),
                ],
              ),
              // Color palette row
              SizedBox(
                height: 32,
                child: Row(
                  children: _tagColorPresets.entries.map((entry) {
                    final isSelected = entry.key == _selectedColor;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedColor =
                                _selectedColor == entry.key ? null : entry.key;
                          });
                        },
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: entry.value,
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(
                                    color: AppColors.textPrimary, width: 2)
                                : null,
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  size: 14,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Individual tag tile with color swatch and swipe-to-dismiss.
class _TagTile extends ConsumerStatefulWidget {
  const _TagTile({required this.tag});

  final TagModel tag;

  @override
  ConsumerState<_TagTile> createState() => _TagTileState();
}

class _TagTileState extends ConsumerState<_TagTile> {
  bool _isEditing = false;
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
    return Dismissible(
      key: ValueKey(widget.tag.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: AppColors.overdue.withValues(alpha: 0.15),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: AppColors.overdue,
        ),
      ),
      onDismissed: (_) {
        ref.read(tagMutationsProvider.notifier).deleteTag(widget.tag.id);
      },
      child: ListTile(
        leading: Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: _parseColor(widget.tag.color),
            shape: BoxShape.circle,
          ),
        ),
        title: _isEditing
            ? TextField(
                controller: _editController,
                autofocus: true,
                style: const TextStyle(fontSize: 14),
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
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
        onTap: () {
          setState(() => _isEditing = true);
        },
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
      ),
    );
  }
}
