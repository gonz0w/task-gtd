import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/theme/warmth_theme_extension.dart';
import 'package:task_gtd/features/habits/domain/habit_completion_model.dart';
import 'package:task_gtd/features/habits/domain/habit_frequency.dart';
import 'package:task_gtd/features/habits/domain/habit_model.dart';
import 'package:task_gtd/features/habits/domain/streak_engine.dart';
import 'package:task_gtd/features/habits/domain/time_of_day_tag.dart';
import 'package:task_gtd/features/habits/presentation/providers/habit_providers.dart';
import 'package:task_gtd/features/habits/presentation/widgets/habit_stats_cards.dart';
import 'package:task_gtd/features/habits/presentation/widgets/heatmap_grid.dart';
import 'package:task_gtd/features/habits/presentation/widgets/milestone_badges.dart';

/// Full habit detail page with heatmap hero, stats cards, milestone badges,
/// and inline edit fields.
///
/// Accessed by navigating to `/habits/:habitId`.
class HabitDetailPage extends ConsumerStatefulWidget {
  const HabitDetailPage({
    required this.habitId,
    super.key,
  });

  /// ID of the habit to display.
  final String habitId;

  @override
  ConsumerState<HabitDetailPage> createState() => _HabitDetailPageState();
}

class _HabitDetailPageState extends ConsumerState<HabitDetailPage> {
  bool _editMode = false;
  late TextEditingController _titleController;
  bool _titleInitialized = false;

  @override
  void dispose() {
    if (_titleInitialized) _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final habitAsync = ref.watch(habitDetailProvider(widget.habitId));
    final completionsAsync =
        ref.watch(habitCompletionsProvider(widget.habitId));
    final streakAsync = ref.watch(habitStreakProvider(widget.habitId));
    final isDark = AppColors.isDark(context);
    final warmth = Theme.of(context).extension<WarmthTheme>()!;

    return Scaffold(
      body: habitAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text(
            'Error loading habit: $e',
            style: TextStyle(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ),
        data: (habit) {
          if (habit == null) {
            return Center(
              child: Text(
                'Habit not found',
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
            );
          }

          // Initialize title controller once
          if (!_titleInitialized) {
            _titleController = TextEditingController(text: habit.title);
            _titleInitialized = true;
          }

          return _buildContent(
            context,
            habit: habit,
            completionsAsync: completionsAsync,
            streakAsync: streakAsync,
            isDark: isDark,
            warmth: warmth,
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required HabitModel habit,
    required AsyncValue<List<HabitCompletionModel>> completionsAsync,
    required AsyncValue<({int current, int best})> streakAsync,
    required bool isDark,
    required WarmthTheme warmth,
  }) {
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final subtitleColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    // Compute completions data
    final completions = completionsAsync.asData?.value ?? [];
    final completionMap = <DateTime, CompletionType>{};
    for (final c in completions) {
      final date = c.dateOnly;
      if (c.isSkip) {
        completionMap[date] = CompletionType.skipped;
      } else {
        completionMap[date] = CompletionType.completed;
      }
    }

    final streak = streakAsync.asData?.value ?? (current: 0, best: 0);
    final totalCompletions = completions.where((c) => !c.isSkip).length;
    final totalSkips = completions.where((c) => c.isSkip).length;

    // Compute completion rate
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysSinceCreation =
        today.difference(DateTime(
          habit.createdAt.year,
          habit.createdAt.month,
          habit.createdAt.day,
        )).inDays +
            1;
    final rate = StreakEngine.completionRate(
      completions: completions,
      totalDays: daysSinceCreation,
    );

    // At-risk detection: streak > 0, today not completed, habit active > 1 day
    final todayCompleted = completionMap.containsKey(today);
    final isAtRisk =
        streak.current > 0 && !todayCompleted && daysSinceCreation > 1;

    // Streak break detection: best > 0 but current == 0
    final isStreakBroken = streak.best > 0 && streak.current == 0;

    return CustomScrollView(
      slivers: [
        // ── App bar ──
        SliverAppBar(
          pinned: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/habits'),
          ),
          title: Row(
            children: [
              if (habit.emoji.isNotEmpty) ...[
                Text(habit.emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: Spacing.sm),
              ],
              Expanded(
                child: Text(
                  habit.title,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: Icon(_editMode ? Icons.done : Icons.edit_outlined),
              onPressed: () => setState(() => _editMode = !_editMode),
            ),
          ],
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Streak break compassionate banner ──
                if (isStreakBroken) ...[
                  Container(
                    width: double.infinity,
                    padding: Spacing.allMd,
                    decoration: BoxDecoration(
                      color: AppColors.warmAmberLight
                          .withValues(alpha: isDark ? 0.15 : 0.2),
                      borderRadius: BorderRadius.circular(
                        warmth.cardRadius,
                      ),
                    ),
                    child: Text(
                      'New start! Your best was ${streak.best} days \u{1F4AA}',
                      style: TextStyle(
                        color: isDark
                            ? AppColors.warmAmberLight
                            : AppColors.warmAmberDark,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: Spacing.md),
                ],

                // ── Heatmap hero section ──
                const SizedBox(height: Spacing.sm),
                Center(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: HeatmapGrid(
                      completions: completionMap,
                      onCellTap: (date) =>
                          _showCompletionNote(context, date, completions),
                    ),
                  ),
                ),
                const SizedBox(height: Spacing.xl),

                // ── Stats cards ──
                HabitStatsCards(
                  currentStreak: streak.current,
                  bestStreak: streak.best,
                  completionRate: rate,
                  totalCompletions: totalCompletions,
                  totalSkips: totalSkips,
                  isAtRisk: isAtRisk,
                ),

                // ── At-risk nudge ──
                if (isAtRisk) ...[
                  const SizedBox(height: Spacing.sm),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.xs,
                    ),
                    child: Text(
                      "You're at risk of losing your "
                      '${streak.current}-day streak \u{2014} '
                      'still time today!',
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: Spacing.xl),

                // ── Milestone badges ──
                MilestoneBadges(
                  currentStreak: streak.current,
                  bestStreak: streak.best,
                ),
                const SizedBox(height: Spacing.xl),

                // ── Edit fields (collapsible) ──
                if (_editMode) ...[
                  _buildEditSection(
                    context,
                    habit: habit,
                    isDark: isDark,
                    warmth: warmth,
                    textColor: textColor,
                    subtitleColor: subtitleColor,
                  ),
                ],

                const SizedBox(height: Spacing.xxl),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditSection(
    BuildContext context, {
    required HabitModel habit,
    required bool isDark,
    required WarmthTheme warmth,
    required Color textColor,
    required Color subtitleColor,
  }) {
    final mutations = ref.read(habitMutationsProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Text(
          'Settings',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        const SizedBox(height: Spacing.md),

        // ── Title ──
        TextFormField(
          controller: _titleController,
          decoration: InputDecoration(
            labelText: 'Title',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(warmth.inputRadius),
            ),
          ),
          onFieldSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              mutations.updateHabit(widget.habitId, title: value.trim());
            }
          },
        ),
        const SizedBox(height: Spacing.md),

        // ── Frequency ──
        Text('Frequency', style: TextStyle(color: subtitleColor, fontSize: 13)),
        const SizedBox(height: Spacing.xs),
        SegmentedButton<HabitFrequency>(
          segments: HabitFrequency.values
              .map((f) => ButtonSegment(
                    value: f,
                    label: Text(f.label, style: const TextStyle(fontSize: 12)),
                  ))
              .toList(),
          selected: {habit.frequencyEnum},
          onSelectionChanged: (selected) {
            mutations.updateHabit(
              widget.habitId,
              frequency: selected.first.name,
            );
          },
        ),
        const SizedBox(height: Spacing.md),

        // ── Weekly target (only for weekly frequency) ──
        if (habit.frequencyEnum == HabitFrequency.weekly) ...[
          Text(
            'Weekly target: ${habit.weeklyTarget}',
            style: TextStyle(color: subtitleColor, fontSize: 13),
          ),
          const SizedBox(height: Spacing.xs),
          Slider(
            value: habit.weeklyTarget.toDouble(),
            min: 1,
            max: 6,
            divisions: 5,
            label: '${habit.weeklyTarget}',
            onChanged: (value) {
              mutations.updateHabit(
                widget.habitId,
                weeklyTarget: value.round(),
              );
            },
          ),
          const SizedBox(height: Spacing.md),
        ],

        // ── Grace days ──
        Text('Grace days', style: TextStyle(color: subtitleColor, fontSize: 13)),
        const SizedBox(height: Spacing.xs),
        Wrap(
          spacing: Spacing.sm,
          children: [0, 1, 2].map((days) {
            return ChoiceChip(
              label: Text('$days'),
              selected: habit.graceDays == days,
              onSelected: (_) {
                mutations.updateHabit(widget.habitId, graceDays: days);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: Spacing.md),

        // ── Max skips per week ──
        Text(
          'Max skips per week',
          style: TextStyle(color: subtitleColor, fontSize: 13),
        ),
        const SizedBox(height: Spacing.xs),
        Wrap(
          spacing: Spacing.sm,
          children: [1, 2].map((skips) {
            return ChoiceChip(
              label: Text('$skips'),
              selected: habit.maxSkipsPerWeek == skips,
              onSelected: (_) {
                mutations.updateHabit(widget.habitId, maxSkipsPerWeek: skips);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: Spacing.md),

        // ── Time of day ──
        Text(
          'Time of day',
          style: TextStyle(color: subtitleColor, fontSize: 13),
        ),
        const SizedBox(height: Spacing.xs),
        Wrap(
          spacing: Spacing.sm,
          children: TimeOfDayTag.values.map((tag) {
            return ChoiceChip(
              label: Text(tag.label),
              selected: habit.timeOfDayEnum == tag,
              onSelected: (_) {
                mutations.updateHabit(widget.habitId, timeOfDay: tag.name);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: Spacing.md),

        // ── Linked task display ──
        if (habit.linkedTaskId != null) ...[
          Row(
            children: [
              Icon(Icons.link, size: 16, color: subtitleColor),
              const SizedBox(width: Spacing.xs),
              Text(
                'Linked task',
                style: TextStyle(color: subtitleColor, fontSize: 13),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  mutations.updateHabit(widget.habitId, linkedTaskId: '');
                },
                child: const Text('Unlink'),
              ),
            ],
          ),
          const SizedBox(height: Spacing.md),
        ],

        const Divider(),
        const SizedBox(height: Spacing.sm),

        // ── Archive button ──
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.archive_outlined),
            label: const Text('Archive habit'),
            onPressed: () => _confirmArchive(context),
          ),
        ),
        const SizedBox(height: Spacing.sm),

        // ── Delete button ──
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.delete_outline, color: AppColors.overdue),
            label: const Text(
              'Delete habit',
              style: TextStyle(color: AppColors.overdue),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: AppColors.overdue.withValues(alpha: 0.5),
              ),
            ),
            onPressed: () => _confirmDelete(context),
          ),
        ),
        const SizedBox(height: Spacing.lg),
      ],
    );
  }

  void _showCompletionNote(
    BuildContext context,
    DateTime date,
    List<HabitCompletionModel> completions,
  ) {
    final matching = completions.where((c) => c.dateOnly == date);
    final isDark = AppColors.isDark(context);
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final subtitleColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';

    String content;
    if (matching.isEmpty) {
      content = 'No record for $dateStr';
    } else {
      final c = matching.first;
      if (c.isSkip) {
        content = 'Skipped on $dateStr';
      } else if (c.note.isNotEmpty) {
        content = c.note;
      } else {
        content = 'Completed on $dateStr (no note)';
      }
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          dateStr,
          style: TextStyle(color: textColor, fontSize: 16),
        ),
        content: Text(
          content,
          style: TextStyle(color: subtitleColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _confirmArchive(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Archive habit?'),
        content: const Text(
          'Archived habits are hidden but can be restored later. '
          'History is preserved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              ref
                  .read(habitMutationsProvider.notifier)
                  .archive(widget.habitId);
              Navigator.of(ctx).pop();
              context.go('/habits');
            },
            child: const Text('Archive'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete habit?'),
        content: const Text(
          'This will permanently delete the habit and all its completion '
          'history. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.overdue,
            ),
            onPressed: () {
              ref
                  .read(habitMutationsProvider.notifier)
                  .delete(widget.habitId);
              Navigator.of(ctx).pop();
              context.go('/habits');
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
