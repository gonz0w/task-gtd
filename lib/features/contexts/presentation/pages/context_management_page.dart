import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/features/contexts/domain/context_model.dart';
import 'package:task_gtd/features/contexts/presentation/providers/context_providers.dart';

/// Management page for GTD contexts.
///
/// Lists all contexts with "@" prefix, allows inline add/edit,
/// and swipe-to-dismiss deletion (consistent with task pattern).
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

    return Column(
      children: [
        // ── Section Header ──────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Contexts',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.textPrimary,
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
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Something went wrong.\n$error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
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
                        color: AppColors.textHint.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No contexts yet',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Add contexts like @computer, @home, @errands',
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
                itemCount: contexts.length,
                itemBuilder: (context, index) {
                  final ctx = contexts[index];
                  return _ContextTile(context: ctx);
                },
              );
            },
          ),
        ),

        // ── Add Context Input ───────────────────────────────
        const Divider(height: 1, color: AppColors.divider),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Text(
                '@',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: TextField(
                  controller: _addController,
                  focusNode: _addFocusNode,
                  decoration: const InputDecoration(
                    hintText: 'Add context (e.g., computer, home)',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                  style: const TextStyle(fontSize: 14),
                  onSubmitted: (_) => _addContext(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_rounded, color: AppColors.primary),
                onPressed: _addContext,
                tooltip: 'Add context',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Individual context tile with inline edit and swipe-to-dismiss.
class _ContextTile extends ConsumerStatefulWidget {
  const _ContextTile({required this.context});

  final ContextModel context;

  @override
  ConsumerState<_ContextTile> createState() => _ContextTileState();
}

class _ContextTileState extends ConsumerState<_ContextTile> {
  bool _isEditing = false;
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
    return Dismissible(
      key: ValueKey(widget.context.id),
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
        ref
            .read(contextMutationsProvider.notifier)
            .deleteContext(widget.context.id);
      },
      child: ListTile(
        leading: const Icon(
          Icons.place_rounded,
          color: AppColors.textSecondary,
          size: 20,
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
                '@${widget.context.name}',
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
