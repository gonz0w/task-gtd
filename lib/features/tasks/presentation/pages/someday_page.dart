import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/shell/presentation/pages/shell_page.dart';
import 'package:task_gtd/features/tasks/data/task_repository.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:task_gtd/features/tasks/presentation/providers/section_providers.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';

/// Someday/Maybe dedicated view for deferred, non-actionable ideas.
///
/// Shows tasks with status='someday'. Each task row displays title,
/// notes preview, creation date, and tags (if any). No due date display.
///
/// Actions:
/// - Tap row → opens detail panel
/// - "Move to Active" → sets status back to 'inbox' for re-clarifying
/// - Inline quick-add creates tasks with status='someday'
class SomedayPage extends ConsumerStatefulWidget {
  const SomedayPage({super.key});

  @override
  ConsumerState<SomedayPage> createState() => _SomedayPageState();
}

class _SomedayPageState extends ConsumerState<SomedayPage> {
  bool _hasAnimated = false;

  @override
  Widget build(BuildContext context) {
    final somedayAsync = ref.watch(somedayTasksProvider);

    return Column(
      children: [
        // ── Section Header ──────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.xl, Spacing.xl, Spacing.xl, Spacing.sm),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Someday / Maybe',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),

        // ── Task List ───────────────────────────────────────
        Expanded(
          child: somedayAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Padding(
                padding: const EdgeInsets.all(Spacing.xl),
                child: Text(
                  'Something went wrong.\n$error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),
            data: (tasks) {
              if (tasks.isEmpty) {
                return _EmptyState();
              }

              final shouldAnimate = !_hasAnimated;
              if (shouldAnimate) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _hasAnimated = true;
                });
              }

              return ListView.builder(
                padding: const EdgeInsets.only(bottom: Spacing.xxxl),
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  final row = _SomedayTaskRow(
                    task: task,
                    onTap: () {
                      ref
                          .read(selectedTaskIdProvider.notifier)
                          .select(task.id);
                    },
                    onMoveToActive: () {
                      ref
                          .read(taskMutationsProvider.notifier)
                          .updateTaskStatus(task.id, 'inbox');
                    },
                  );

                  if (shouldAnimate && index < 10) {
                    return row
                        .animate()
                        .fadeIn(
                          duration: 250.ms,
                          curve: Curves.easeOut,
                          delay: (index * 55).ms,
                        )
                        .slideY(
                          begin: 0.15,
                          end: 0,
                          duration: 250.ms,
                          curve: Curves.easeOut,
                          delay: (index * 55).ms,
                        );
                  }
                  return row;
                },
              );
            },
          ),
        ),

        // ── Inline Quick-Add (creates as someday) ───────────
        const Divider(height: 1, color: AppColors.divider),
        _SomedayInlineAdd(
          onAdd: (title) {
            final repo = ref.read(
              taskRepositoryProvider,
            );
            repo.createTask(title: title, status: 'someday');
          },
        ),
      ],
    );
  }
}

/// A task row in the Someday/Maybe view.
///
/// Shows: title | notes preview | creation date.
/// Right-click or long-press: context menu with "Move to Active".
class _SomedayTaskRow extends StatelessWidget {
  const _SomedayTaskRow({
    required this.task,
    required this.onTap,
    required this.onMoveToActive,
  });

  final TaskModel task;
  final VoidCallback onTap;
  final VoidCallback onMoveToActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: Spacing.sm),
        child: Row(
          children: [
            // ── Lightbulb icon ─────────────────────────────
            Icon(
              Icons.lightbulb_outline_rounded,
              size: 20,
              color: (AppColors.isDark(context)
                      ? AppColors.darkTextHint
                      : AppColors.textHint)
                  .withValues(alpha: 0.7),
            ),
            const SizedBox(width: Spacing.md),

            // ── Title + notes preview ─────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    task.title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.isDark(context)
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (task.notes.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        task.notes,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.isDark(context)
                              ? AppColors.darkTextHint
                              : AppColors.textHint,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),

            // ── Creation date ─────────────────────────────
            Padding(
              padding: const EdgeInsets.only(left: Spacing.sm),
              child: Text(
                _formatDate(task.createdAt),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.isDark(context)
                      ? AppColors.darkTextHint
                      : AppColors.textHint,
                  fontSize: 12,
                ),
              ),
            ),

            // ── Move to Active button ─────────────────────
            const SizedBox(width: Spacing.sm),
            Tooltip(
              message: 'Move to Inbox for re-clarifying',
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_upward_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                onPressed: onMoveToActive,
                splashRadius: 18,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: Spacing.xxl,
                  minHeight: Spacing.xxl,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}

/// Inline add task for the Someday page — creates tasks with status='someday'.
class _SomedayInlineAdd extends StatefulWidget {
  const _SomedayInlineAdd({required this.onAdd});

  final ValueChanged<String> onAdd;

  @override
  State<_SomedayInlineAdd> createState() => _SomedayInlineAddState();
}

class _SomedayInlineAddState extends State<_SomedayInlineAdd> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _controller.text.trim();
    if (title.isEmpty) return;

    widget.onAdd(title);
    _controller.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: Spacing.sm),
      child: Row(
        children: [
          const Icon(
            Icons.add_rounded,
            size: 20,
            color: AppColors.textHint,
          ),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              decoration: const InputDecoration(
                hintText: 'Add a someday idea...',
                hintStyle: TextStyle(
                  color: AppColors.textHint,
                  fontSize: 14,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: Spacing.sm),
              ),
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
              onSubmitted: (_) => _submit(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Empty state for the Someday/Maybe view.
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            size: 48,
            color: AppColors.textHint.withValues(alpha: 0.5),
          ),
          const SizedBox(height: Spacing.lg),
          Text(
            'Your Someday/Maybe list is empty',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: Spacing.xs),
          Text(
            'During clarify, route non-actionable ideas here.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textHint,
                ),
          ),
        ],
      ),
    );
  }
}
