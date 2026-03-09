import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/theme/warmth_theme_extension.dart';
import 'package:task_gtd/features/engage/domain/eisenhower.dart';
import 'package:task_gtd/features/projects/domain/project_model.dart';
import 'package:task_gtd/features/projects/presentation/providers/project_providers.dart';
import 'package:task_gtd/features/tasks/domain/energy_level.dart';
import 'package:task_gtd/features/tasks/presentation/providers/selection_provider.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';

/// Floating batch action bar shown when multiple tasks are selected.
///
/// Inspired by Gmail's batch action bar. Appears at the bottom center
/// of the content area when tasks are selected via Ctrl+click or
/// Shift+click. Provides batch Complete, Set Priority, Set Energy,
/// Move To, and Delete actions.
///
/// All batch actions create a single [BatchUndoAction] for Ctrl+Z undo.
/// Selection clears automatically after each batch action.
class BatchActionBar extends ConsumerWidget {
  const BatchActionBar({
    required this.selectedIds,
    required this.onClearSelection,
    super.key,
  });

  /// The set of currently selected task IDs.
  final Set<String> selectedIds;

  /// Called when the close (X) button is pressed.
  final VoidCallback onClearSelection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final warmth = Theme.of(context).extension<WarmthTheme>()!;
    final isDark = AppColors.isDark(context);
    final count = selectedIds.length;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.sm,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: warmth.cardBorderRadius,
        boxShadow: warmth.cardShadow,
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.divider,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Count label ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '$count',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                  TextSpan(
                    text: ' selected',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Divider ──────────────────────────────────────
          _verticalDivider(isDark),

          // ── Complete ─────────────────────────────────────
          _BatchBarButton(
            icon: Icons.check_circle_outline_rounded,
            label: 'Complete',
            onPressed: () {
              ref.read(taskMutationsProvider.notifier)
                  .batchCompleteTasks(selectedIds.toList());
              ref.read(selectedTaskIdsProvider.notifier).clear();
            },
          ),

          // ── Set Priority ─────────────────────────────────
          _BatchBarButton(
            icon: Icons.flag_rounded,
            label: 'Priority',
            onPressed: () => _showPriorityMenu(context, ref),
          ),

          // ── Set Energy ───────────────────────────────────
          _BatchBarButton(
            icon: Icons.bolt_rounded,
            label: 'Energy',
            onPressed: () => _showEnergyMenu(context, ref),
          ),

          // ── Move To ──────────────────────────────────────
          _BatchBarButton(
            icon: Icons.drive_file_move_outlined,
            label: 'Move',
            onPressed: () => _showMoveMenu(context, ref),
          ),

          // ── Delete ───────────────────────────────────────
          _BatchBarButton(
            icon: Icons.delete_outline_rounded,
            label: 'Delete',
            iconColor: AppColors.overdue,
            onPressed: () {
              ref.read(taskMutationsProvider.notifier)
                  .batchDeleteTasks(selectedIds.toList());
              ref.read(selectedTaskIdsProvider.notifier).clear();
            },
          ),

          // ── Divider ──────────────────────────────────────
          _verticalDivider(isDark),

          // ── Close ────────────────────────────────────────
          IconButton(
            icon: Icon(
              Icons.close_rounded,
              size: 18,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
            onPressed: onClearSelection,
            tooltip: 'Clear selection (Esc)',
            iconSize: 18,
            padding: const EdgeInsets.all(Spacing.xs),
            constraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            ),
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider(bool isDark) {
    return Container(
      width: 1,
      height: 24,
      margin: const EdgeInsets.symmetric(horizontal: Spacing.xs),
      color: isDark
          ? Colors.white.withValues(alpha: 0.1)
          : AppColors.divider,
    );
  }

  /// Shows the priority submenu above the batch bar.
  void _showPriorityMenu(BuildContext context, WidgetRef ref) {
    final renderBox = context.findRenderObject()! as RenderBox;
    final position = renderBox.localToGlobal(Offset.zero);

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx + 150,
        position.dy - 10,
        position.dx + 151,
        position.dy - 9,
      ),
      items: [
        ...Eisenhower.values.map((q) => PopupMenuItem<String>(
              value: q.dbValue,
              child: Row(
                children: [
                  Icon(q.icon, size: 16, color: q.color),
                  const SizedBox(width: Spacing.sm),
                  Text(q.label),
                ],
              ),
            )),
      ],
    ).then((value) {
      if (value == null) return;
      ref.read(taskMutationsProvider.notifier)
          .batchSetPriority(selectedIds.toList(), value);
      ref.read(selectedTaskIdsProvider.notifier).clear();
    });
  }

  /// Shows the energy submenu above the batch bar.
  void _showEnergyMenu(BuildContext context, WidgetRef ref) {
    final renderBox = context.findRenderObject()! as RenderBox;
    final position = renderBox.localToGlobal(Offset.zero);

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx + 200,
        position.dy - 10,
        position.dx + 201,
        position.dy - 9,
      ),
      items: [
        ...EnergyLevel.values.map((e) => PopupMenuItem<String>(
              value: e.dbValue,
              child: Row(
                children: [
                  Icon(e.icon, size: 16, color: e.color),
                  const SizedBox(width: Spacing.sm),
                  Text(e.label),
                ],
              ),
            )),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'clear',
          child: Text('Clear'),
        ),
      ],
    ).then((value) {
      if (value == null) return;
      ref.read(taskMutationsProvider.notifier).batchSetEnergy(
        selectedIds.toList(),
        value == 'clear' ? null : value,
      );
      ref.read(selectedTaskIdsProvider.notifier).clear();
    });
  }

  /// Shows the move-to submenu above the batch bar.
  void _showMoveMenu(BuildContext context, WidgetRef ref) {
    final renderBox = context.findRenderObject()! as RenderBox;
    final position = renderBox.localToGlobal(Offset.zero);
    final projects =
        ref.read(projectListProvider).asData?.value ?? <ProjectModel>[];

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx + 250,
        position.dy - 10,
        position.dx + 251,
        position.dy - 9,
      ),
      items: [
        const PopupMenuItem<String>(
          value: 'next_action',
          child: Row(
            children: [
              Icon(Icons.bolt_rounded, size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Text('Next Action'),
            ],
          ),
        ),
        ...projects.map((project) => PopupMenuItem<String>(
              value: 'project:${project.id}',
              child: Row(
                children: [
                  const Icon(Icons.folder_rounded,
                      size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: Spacing.sm),
                  Expanded(
                    child: Text(
                      project.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            )),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'someday',
          child: Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded,
                  size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Text('Someday/Maybe'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'waiting_for',
          child: Row(
            children: [
              Icon(Icons.hourglass_empty_rounded,
                  size: 18, color: AppColors.textSecondary),
              SizedBox(width: Spacing.sm),
              Text('Waiting For'),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (value == null) return;
      final ids = selectedIds.toList();

      if (value == 'next_action') {
        ref.read(taskMutationsProvider.notifier)
            .batchMoveTasks(ids, status: 'next_action');
      } else if (value.startsWith('project:')) {
        final projectId = value.substring('project:'.length);
        ref.read(taskMutationsProvider.notifier)
            .batchMoveTasks(ids, projectId: projectId);
      } else if (value == 'someday') {
        ref.read(taskMutationsProvider.notifier)
            .batchMoveTasks(ids, status: 'someday');
      } else if (value == 'waiting_for') {
        ref.read(taskMutationsProvider.notifier)
            .batchMoveTasks(ids, status: 'waiting_for');
      }

      ref.read(selectedTaskIdsProvider.notifier).clear();
    });
  }
}

/// Compact icon+label button for the batch action bar.
class _BatchBarButton extends StatelessWidget {
  const _BatchBarButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final defaultColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    return Tooltip(
      message: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(Spacing.xs),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.sm,
            vertical: Spacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: iconColor ?? defaultColor,
              ),
              const SizedBox(width: Spacing.xs),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: iconColor ?? (isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
