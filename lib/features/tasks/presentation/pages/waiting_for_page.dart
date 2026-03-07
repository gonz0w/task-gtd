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

/// Sorting column for the Waiting For table.
enum _SortColumn { name, person, delegatedDate, dueDate }

/// Waiting For dedicated view showing delegated tasks in a table layout.
///
/// Per CONTEXT.md: "flat list with person column, sortable by person,
/// date delegated, or task name."
///
/// Columns: Task Name | Person | Delegated Date | Due Date
/// Default sort: by waitingForDate (most recently delegated first).
///
/// Actions:
/// - Tap task → opens detail panel
/// - "Resolve" → marks task as completed (moves to Logbook)
/// - "Follow Up" → creates a new inbox task "Follow up with [person] about [title]"
class WaitingForPage extends ConsumerStatefulWidget {
  const WaitingForPage({super.key});

  @override
  ConsumerState<WaitingForPage> createState() => _WaitingForPageState();
}

class _WaitingForPageState extends ConsumerState<WaitingForPage> {
  _SortColumn _sortColumn = _SortColumn.delegatedDate;
  bool _sortAscending = false; // Most recent first by default
  bool _hasAnimated = false;

  void _onSort(_SortColumn column) {
    setState(() {
      if (_sortColumn == column) {
        _sortAscending = !_sortAscending;
      } else {
        _sortColumn = column;
        _sortAscending = true;
      }
      // Re-trigger stagger on sort change
      _hasAnimated = false;
    });
  }

  List<TaskModel> _sortTasks(List<TaskModel> tasks) {
    final sorted = List<TaskModel>.from(tasks);
    sorted.sort((a, b) {
      int result;
      switch (_sortColumn) {
        case _SortColumn.name:
          result = a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case _SortColumn.person:
          final aPerson = a.waitingForPerson ?? '';
          final bPerson = b.waitingForPerson ?? '';
          result = aPerson.toLowerCase().compareTo(bPerson.toLowerCase());
        case _SortColumn.delegatedDate:
          final aDate = a.waitingForDate ?? DateTime(1970);
          final bDate = b.waitingForDate ?? DateTime(1970);
          result = aDate.compareTo(bDate);
        case _SortColumn.dueDate:
          final aDate = a.dueDate ?? DateTime(2099);
          final bDate = b.dueDate ?? DateTime(2099);
          result = aDate.compareTo(bDate);
      }
      return _sortAscending ? result : -result;
    });
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final waitingAsync = ref.watch(waitingForTasksProvider);

    return Column(
      children: [
        // ── Section Header ──────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.xl, Spacing.xl, Spacing.xl, Spacing.sm),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Waiting For',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),

        // ── Content ─────────────────────────────────────────
        Expanded(
          child: waitingAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Padding(
                padding: const EdgeInsets.all(Spacing.xl),
                child: Text(
                  'Something went wrong.\n$error',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            data: (tasks) {
              if (tasks.isEmpty) {
                return _EmptyState();
              }

              final sorted = _sortTasks(tasks);

              final shouldAnimate = !_hasAnimated;
              if (shouldAnimate) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _hasAnimated = true;
                });
              }

              return Column(
                children: [
                  // ── Table Header ──────────────────────────
                  _TableHeader(
                    sortColumn: _sortColumn,
                    sortAscending: _sortAscending,
                    onSort: _onSort,
                  ),

                  // ── Table Rows ────────────────────────────
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: Spacing.xl),
                      itemCount: sorted.length,
                      itemBuilder: (context, index) {
                        final task = sorted[index];
                        final row = _WaitingForRow(
                          task: task,
                          onTap: () {
                            ref
                                .read(selectedTaskIdProvider.notifier)
                                .select(task.id);
                          },
                          onResolve: () {
                            ref
                                .read(taskMutationsProvider.notifier)
                                .completeTask(task.id);
                          },
                          onFollowUp: () {
                            _createFollowUpTask(task);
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
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  /// Creates a follow-up inbox task for a waiting-for item.
  void _createFollowUpTask(TaskModel task) {
    final person = task.waitingForPerson ?? 'someone';
    final title = 'Follow up with $person about ${task.title}';
    ref.read(taskRepositoryProvider).createTask(title: title, status: 'inbox');
  }
}

/// Elegant table header with subtle background and clean typography.
class _TableHeader extends StatelessWidget {
  const _TableHeader({
    required this.sortColumn,
    required this.sortAscending,
    required this.onSort,
  });

  final _SortColumn sortColumn;
  final bool sortAscending;
  final ValueChanged<_SortColumn> onSort;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: Spacing.lg),
      padding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: Spacing.sm),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface.withValues(alpha: 0.6)
            : AppColors.sidebarBackground.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          _SortableColumnHeader(
            label: 'Task',
            flex: 3,
            column: _SortColumn.name,
            currentColumn: sortColumn,
            ascending: sortAscending,
            onTap: () => onSort(_SortColumn.name),
          ),
          _SortableColumnHeader(
            label: 'Person',
            flex: 2,
            column: _SortColumn.person,
            currentColumn: sortColumn,
            ascending: sortAscending,
            onTap: () => onSort(_SortColumn.person),
          ),
          _SortableColumnHeader(
            label: 'Delegated',
            flex: 2,
            column: _SortColumn.delegatedDate,
            currentColumn: sortColumn,
            ascending: sortAscending,
            onTap: () => onSort(_SortColumn.delegatedDate),
          ),
          _SortableColumnHeader(
            label: 'Due Date',
            flex: 2,
            column: _SortColumn.dueDate,
            currentColumn: sortColumn,
            ascending: sortAscending,
            onTap: () => onSort(_SortColumn.dueDate),
          ),
          // Space for action buttons
          const SizedBox(width: 80),
        ],
      ),
    );
  }
}

/// A column header that shows sort direction indicator.
class _SortableColumnHeader extends StatelessWidget {
  const _SortableColumnHeader({
    required this.label,
    required this.flex,
    required this.column,
    required this.currentColumn,
    required this.ascending,
    required this.onTap,
  });

  final String label;
  final int flex;
  final _SortColumn column;
  final _SortColumn currentColumn;
  final bool ascending;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isActive = column == currentColumn;
    final isDark = AppColors.isDark(context);
    final activeColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final inactiveColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Expanded(
      flex: flex,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Spacing.xs, horizontal: Spacing.xs),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                  color: isActive ? activeColor : inactiveColor,
                  letterSpacing: 0.8,
                ),
              ),
              if (isActive) ...[
                const SizedBox(width: 2),
                Icon(
                  ascending
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  size: 13,
                  color: activeColor,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A row in the Waiting For table.
class _WaitingForRow extends StatelessWidget {
  const _WaitingForRow({
    required this.task,
    required this.onTap,
    required this.onResolve,
    required this.onFollowUp,
  });

  final TaskModel task;
  final VoidCallback onTap;
  final VoidCallback onResolve;
  final VoidCallback onFollowUp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = AppColors.isDark(context);
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final textHint = isDark ? AppColors.darkTextHint : AppColors.textHint;
    final dividerColor = isDark ? AppColors.darkDivider : AppColors.divider;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.xxl, vertical: Spacing.md),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: dividerColor.withValues(alpha: 0.4),
            ),
          ),
        ),
        child: Row(
          children: [
            // ── Task Name ───────────────────────────────────
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.only(right: Spacing.sm),
                child: Text(
                  task.title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),

            // ── Person ──────────────────────────────────────
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.only(right: Spacing.sm),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      size: 14,
                      color: textHint.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: Spacing.xs),
                    Flexible(
                      child: Text(
                        task.waitingForPerson ?? '\u2014',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: task.waitingForPerson != null
                              ? textSecondary
                              : textHint,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Delegated Date ──────────────────────────────
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.only(right: Spacing.sm),
                child: Text(
                  task.waitingForDate != null
                      ? _formatDate(task.waitingForDate!)
                      : '\u2014',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ),

            // ── Due Date ────────────────────────────────────
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.only(right: Spacing.sm),
                child: Text(
                  task.dueDate != null ? _formatDate(task.dueDate!) : '\u2014',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: _isOverdue(task)
                        ? AppColors.overdue
                        : textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ),

            // ── Actions ─────────────────────────────────────
            SizedBox(
              width: 80,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Tooltip(
                    message: 'Resolve (mark complete)',
                    child: IconButton(
                      icon: const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 18,
                        color: AppColors.success,
                      ),
                      onPressed: onResolve,
                      splashRadius: 16,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: Spacing.xxl,
                        minHeight: Spacing.xxl,
                      ),
                    ),
                  ),
                  Tooltip(
                    message: 'Create follow-up task',
                    child: IconButton(
                      icon: Icon(
                        Icons.reply_rounded,
                        size: 18,
                        color: textSecondary,
                      ),
                      onPressed: onFollowUp,
                      splashRadius: 16,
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
          ],
        ),
      ),
    );
  }

  static bool _isOverdue(TaskModel task) {
    return task.dueDate != null &&
        task.dueDate!.isBefore(DateTime.now()) &&
        !task.isCompleted;
  }

  static String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(dateDay).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff == -1) return 'Tomorrow';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}

/// Empty state for the Waiting For view.
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.person_outline_rounded,
            size: 48,
            color: (isDark ? AppColors.darkTextHint : AppColors.textHint)
                .withValues(alpha: 0.5),
          ),
          const SizedBox(height: Spacing.lg),
          Text(
            'Nothing delegated',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: Spacing.xs),
          Text(
            'During clarify, route delegated items here with a person name.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark ? AppColors.darkTextHint : AppColors.textHint,
                ),
          ),
        ],
      ),
    );
  }
}
