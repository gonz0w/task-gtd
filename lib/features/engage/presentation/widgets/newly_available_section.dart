import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/engage/presentation/providers/engage_providers.dart';
import 'package:task_gtd/features/shell/presentation/pages/shell_page.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';
import 'package:task_gtd/features/tasks/presentation/widgets/task_row.dart';

/// Collapsible "Became available today" section.
///
/// Shows tasks whose defer date arrived within the last 24 hours.
/// If no newly available tasks exist, renders nothing.
/// Each task row shows a subtle "NEW" badge next to the title.
/// Badge auto-disappears because the query filters by 24-hour window.
class NewlyAvailableSection extends ConsumerStatefulWidget {
  const NewlyAvailableSection({super.key});

  @override
  ConsumerState<NewlyAvailableSection> createState() =>
      _NewlyAvailableSectionState();
}

class _NewlyAvailableSectionState extends ConsumerState<NewlyAvailableSection> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final newlyAvailableAsync = ref.watch(newlyAvailableTasksProvider);

    return newlyAvailableAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (tasks) {
        if (tasks.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Section header ─────────────────────────────
            InkWell(
              onTap: () {
                setState(() => _isExpanded = !_isExpanded);
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Spacing.xl, Spacing.lg, Spacing.xl, Spacing.sm),
                child: Row(
                  children: [
                    Icon(
                      _isExpanded
                          ? Icons.expand_more_rounded
                          : Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: Spacing.sm),
                    Text(
                      'Became available today (${tasks.length})',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Task list with NEW badge ───────────────────
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: _isExpanded
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: tasks.map((task) {
                        return _NewlyAvailableTaskRow(task: task);
                      }).toList(),
                    )
                  : const SizedBox.shrink(),
            ),

            // ── Divider after section ─────────────────────
            if (_isExpanded)
              const Divider(
                height: 1,
                color: AppColors.divider,
                indent: 24,
                endIndent: 24,
              ),
          ],
        );
      },
    );
  }
}

/// Task row wrapper with "NEW" badge for newly available tasks.
class _NewlyAvailableTaskRow extends ConsumerWidget {
  const _NewlyAvailableTaskRow({required this.task});

  final TaskModel task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      children: [
        TaskRow(
          task: task,
          onToggleComplete: (isCompleted) {
            final notifier = ref.read(taskMutationsProvider.notifier);
            if (isCompleted) {
              notifier.completeTask(task.id);
            } else {
              notifier.uncompleteTask(task.id);
            }
          },
          onDismissed: () {
            ref.read(taskMutationsProvider.notifier).deleteTask(task.id);
          },
          onTap: () {
            ref.read(selectedTaskIdProvider.notifier).select(task.id);
          },
        ),
        // ── "NEW" badge ─────────────────────────────────
        Positioned(
          top: 6,
          right: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.sm, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.warmCoral.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(Spacing.xs),
            ),
            child: const Text(
              'NEW',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: AppColors.warmCoral,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
