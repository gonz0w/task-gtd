import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/contexts/domain/context_model.dart';
import 'package:task_gtd/features/contexts/presentation/providers/context_providers.dart';

/// Management page for GTD contexts.
///
/// Lists all contexts with "@" prefix, allows inline add/edit,
/// and swipe-to-dismiss deletion. Styled to match the warm
/// Wunderlist aesthetic with full dark mode support.
class ContextManagementPage extends ConsumerStatefulWidget {
  const ContextManagementPage({super.key});

  @override
  ConsumerState<ContextManagementPage> createState() =>
      _ContextManagementPageState();
}

class _ContextManagementPageState extends ConsumerState<ContextManagementPage> {
  final _addController = TextEditingController();
  final _addFocusNode = FocusNode();

  @override
  void dispose() {
    _addController.dispose();
    _addFocusNode.dispose();
    super.dispose();
  }

  void _addContext() {
    final name = _addController.text.trim();
    if (name.isEmpty) return;

    ref.read(contextMutationsProvider.notifier).addContext(name);
    _addController.clear();
    _addFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final contextsAsync = ref.watch(contextListProvider);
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
              'Contexts',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),

        // ── Context List ────────────────────────────────────
        Expanded(
          child: contextsAsync.when(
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
            data: (contexts) {
              if (contexts.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.place_rounded,
                        size: 48,
                        color: hintColor.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: Spacing.lg),
                      Text(
                        'No contexts yet',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: secondaryColor,
                                ),
                      ),
                      const SizedBox(height: Spacing.xs),
                      Text(
                        'Add contexts like @computer, @home, @errands',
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
                itemCount: contexts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 2),
                itemBuilder: (context, index) {
                  final ctx = contexts[index];
                  return _ContextTile(context: ctx, rowIndex: index);
                },
              );
            },
          ),
        ),

        // ── Add Context Input ───────────────────────────────
        Divider(height: 1, color: dividerColor),
        Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.md, Spacing.lg, Spacing.md),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.xs),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Text(
                  '@',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: TextField(
                    controller: _addController,
                    focusNode: _addFocusNode,
                    decoration: InputDecoration(
                      hintText: 'Add a new context...',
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
                    onSubmitted: (_) => _addContext(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_rounded,
                      color: AppColors.primary, size: 20),
                  onPressed: _addContext,
                  tooltip: 'Add context',
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Individual context tile with inline edit and swipe-to-dismiss.
///
/// Uses a custom styled row instead of ListTile for consistent
/// warm aesthetic with the rest of the app.
class _ContextTile extends ConsumerStatefulWidget {
  const _ContextTile({required this.context, this.rowIndex = 0});

  final ContextModel context;
  final int rowIndex;

  @override
  ConsumerState<_ContextTile> createState() => _ContextTileState();
}

class _ContextTileState extends ConsumerState<_ContextTile> {
  bool _isEditing = false;
  bool _isHovered = false;
  late TextEditingController _editController;

  @override
  void initState() {
    super.initState();
    _editController = TextEditingController(text: widget.context.name);
  }

  @override
  void dispose() {
    _editController.dispose();
    super.dispose();
  }

  void _saveEdit() {
    final newName = _editController.text.trim();
    if (newName.isEmpty || newName == widget.context.name) {
      setState(() => _isEditing = false);
      return;
    }

    ref
        .read(contextMutationsProvider.notifier)
        .updateContext(widget.context.copyWith(name: newName));
    setState(() => _isEditing = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Dismissible(
      key: ValueKey(widget.context.id),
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
        ref
            .read(contextMutationsProvider.notifier)
            .deleteContext(widget.context.id);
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
                // @ prefix badge
                Text(
                  '@',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(width: Spacing.sm),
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
                          widget.context.name,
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
