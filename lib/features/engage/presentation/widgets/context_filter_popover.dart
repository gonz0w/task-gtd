import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/contexts/presentation/providers/context_providers.dart';
import 'package:task_gtd/features/engage/presentation/providers/engage_providers.dart';

/// Multi-context filter popover for the Next Actions view.
///
/// Renders an IconButton that opens a popover/dialog for multi-context
/// selection. Uses OR logic: shows tasks matching ANY selected context.
///
/// When filter is active (non-empty selection), shows a visual indicator
/// on the filter button (filled icon + badge dot).
class ContextFilterPopover extends ConsumerWidget {
  const ContextFilterPopover({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIds = ref.watch(selectedContextFilterProvider);
    final isFilterActive = selectedIds.isNotEmpty;

    return Stack(
      children: [
        IconButton(
          icon: Icon(
            isFilterActive
                ? Icons.filter_list_rounded
                : Icons.filter_list_off_rounded,
            color: isFilterActive
                ? AppColors.primary
                : AppColors.textSecondary,
          ),
          tooltip: 'Filter by context',
          onPressed: () => _showFilterDialog(context, ref),
        ),
        // ── Active filter badge dot ───────────────────
        if (isFilterActive)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }

  void _showFilterDialog(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return _ContextFilterDialog();
      },
    );
  }
}

/// Dialog content for multi-context filter selection.
///
/// Each context shown as a CheckboxListTile with "@name" label.
/// "Clear all" button resets the filter.
class _ContextFilterDialog extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contextsAsync = ref.watch(contextListProvider);
    final selectedIds = ref.watch(selectedContextFilterProvider);

    return AlertDialog(
      title: Row(
        children: [
          const Expanded(
            child: Text('Filter by Context'),
          ),
          if (selectedIds.isNotEmpty)
            TextButton(
              onPressed: () {
                ref.read(selectedContextFilterProvider.notifier).clear();
              },
              child: const Text('Clear all'),
            ),
        ],
      ),
      content: SizedBox(
        width: 320,
        child: contextsAsync.when(
          loading: () => const SizedBox(
            height: 100,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Text(
            'Failed to load contexts: $error',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          data: (contexts) {
            if (contexts.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: Spacing.lg),
                child: Text(
                  'No contexts available.\nCreate contexts to filter tasks.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textHint),
                ),
              );
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Hint text ─────────────────────────────
                Padding(
                  padding: const EdgeInsets.only(bottom: Spacing.sm),
                  child: Text(
                    selectedIds.isEmpty
                        ? 'Showing all contexts'
                        : '${selectedIds.length} context${selectedIds.length == 1 ? '' : 's'} selected (OR logic)',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textHint,
                        ),
                  ),
                ),
                // ── Context checkboxes ────────────────────
                ...contexts.map((ctx) {
                  final isSelected = selectedIds.contains(ctx.id);
                  return CheckboxListTile(
                    dense: true,
                    value: isSelected,
                    title: Text(
                      '@${ctx.name}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textPrimary,
                          ),
                    ),
                    secondary: Icon(
                      Icons.place_rounded,
                      size: 18,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textHint,
                    ),
                    onChanged: (_) {
                      ref
                          .read(selectedContextFilterProvider.notifier)
                          .toggle(ctx.id);
                    },
                  );
                }),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
