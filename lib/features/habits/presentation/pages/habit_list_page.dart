import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/widgets/empty_state.dart';
import 'package:task_gtd/features/habits/domain/habit_completion_model.dart';
import 'package:task_gtd/features/habits/domain/habit_model.dart';
import 'package:task_gtd/features/habits/domain/time_of_day_tag.dart';
import 'package:task_gtd/features/habits/presentation/providers/habit_providers.dart';
import 'package:task_gtd/features/habits/presentation/widgets/habit_creation_dialog.dart';
import 'package:task_gtd/features/habits/presentation/widgets/habit_filter_bar.dart';
import 'package:task_gtd/features/habits/presentation/widgets/habit_row.dart';

/// Main habit list page with time-of-day grouping.
///
/// Shows all non-archived habits grouped by TimeOfDayTag sections
/// (Anytime first, then Morning, Afternoon, Evening).
/// Within each group, incomplete habits sort before completed ones.
///
/// Header: date + progress count ("Monday, Jan 20 — 3/7 done")
/// Filter: completion status (All / Done / Not Done)
/// Confetti: fires when ALL habits for the day are completed.
class HabitListPage extends ConsumerStatefulWidget {
  const HabitListPage({super.key});

  @override
  ConsumerState<HabitListPage> createState() => _HabitListPageState();
}

class _HabitListPageState extends ConsumerState<HabitListPage> {
  var _filter = HabitFilterStatus.all;
  bool _hasAnimated = false;
  late final ConfettiController _confettiController;
  bool _confettiFired = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final habitsAsync = ref.watch(habitListProvider);
    final todayCompletionsAsync = ref.watch(todayHabitCompletionsProvider);

    return Stack(
      children: [
        Column(
          children: [
            // ── Header ──────────────────────────────────────────
            _HabitListHeader(
              habitsAsync: habitsAsync,
              todayCompletionsAsync: todayCompletionsAsync,
              isDark: isDark,
              onAddHabit: _showCreateDialog,
            ),

            // ── Filter Bar ──────────────────────────────────────
            HabitFilterBar(
              selectedFilter: _filter,
              onFilterChanged: (f) => setState(() => _filter = f),
            ),

            // ── Habit List ──────────────────────────────────────
            Expanded(
              child: habitsAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                error: (error, _) => Center(
                  child: Text('Error: $error'),
                ),
                data: (habits) => todayCompletionsAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  error: (error, _) => Center(
                    child: Text('Error: $error'),
                  ),
                  data: (todayCompletions) {
                    // Check for all-complete confetti
                    _checkConfetti(habits, todayCompletions);

                    if (habits.isEmpty) {
                      return const EmptyStateView(
                        icon: Icons.loop_rounded,
                        title: 'No habits yet',
                        subtitle:
                            'Start building your daily routine — tap + to create your first habit.',
                      );
                    }

                    return _HabitGroupedList(
                      habits: habits,
                      todayCompletions: todayCompletions,
                      filter: _filter,
                      hasAnimated: _hasAnimated,
                      onAnimated: () {
                        if (!_hasAnimated) {
                          setState(() => _hasAnimated = true);
                        }
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),

        // ── Confetti Overlay ──────────────────────────────────
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            
            colors: const [
              AppColors.warmAmber,
              AppColors.warmAmberLight,
              AppColors.warmCoral,
              AppColors.success,
              AppColors.primary,
            ],
            numberOfParticles: 20,
          ),
        ),
      ],
    );
  }

  void _checkConfetti(
    List<HabitModel> habits,
    List<HabitCompletionModel> todayCompletions,
  ) {
    if (habits.isEmpty || _confettiFired) return;

    final completedHabitIds =
        todayCompletions.map((c) => c.habitId).toSet();
    final allComplete =
        habits.every((h) => completedHabitIds.contains(h.id));

    if (allComplete && !_confettiFired) {
      _confettiFired = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _confettiController.play();
      });
    } else if (!allComplete) {
      _confettiFired = false;
    }
  }

  void _showCreateDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => const HabitCreationDialog(),
    );
  }
}

/// Header showing date + progress count with add button.
class _HabitListHeader extends StatelessWidget {
  const _HabitListHeader({
    required this.habitsAsync,
    required this.todayCompletionsAsync,
    required this.isDark,
    required this.onAddHabit,
  });

  final AsyncValue<List<HabitModel>> habitsAsync;
  final AsyncValue<List<HabitCompletionModel>> todayCompletionsAsync;
  final bool isDark;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateText = DateFormat('EEEE, MMM d').format(now);

    // Compute progress
    final habits = habitsAsync.asData?.value ?? [];
    final todayCompletions = todayCompletionsAsync.asData?.value ?? [];
    final completedCount = habits
        .where((h) => todayCompletions.any((c) => c.habitId == h.id))
        .length;
    final totalCount = habits.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Spacing.xl,
        Spacing.xl,
        Spacing.lg,
        Spacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Habits',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                ),
                const SizedBox(height: Spacing.xs),
                Text(
                  totalCount > 0
                      ? '$dateText — $completedCount/$totalCount done'
                      : dateText,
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
          IconButton(
            onPressed: onAddHabit,
            icon: const Icon(Icons.add_rounded),
            color: AppColors.warmAmber,
            tooltip: 'Create habit',
          ),
        ],
      ),
    );
  }
}

/// Groups habits by TimeOfDayTag and renders section headers + HabitRows.
class _HabitGroupedList extends ConsumerWidget {
  const _HabitGroupedList({
    required this.habits,
    required this.todayCompletions,
    required this.filter,
    required this.hasAnimated,
    required this.onAnimated,
  });

  final List<HabitModel> habits;
  final List<HabitCompletionModel> todayCompletions;
  final HabitFilterStatus filter;
  final bool hasAnimated;
  final VoidCallback onAnimated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final completedHabitIds =
        todayCompletions.map((c) => c.habitId).toSet();

    // Apply filter
    final filtered = switch (filter) {
      HabitFilterStatus.all => habits,
      HabitFilterStatus.done =>
        habits.where((h) => completedHabitIds.contains(h.id)).toList(),
      HabitFilterStatus.notDone =>
        habits.where((h) => !completedHabitIds.contains(h.id)).toList(),
    };

    // Group by time of day
    final groups = <TimeOfDayTag, List<HabitModel>>{};
    for (final habit in filtered) {
      final tag = habit.timeOfDayEnum;
      groups.putIfAbsent(tag, () => []).add(habit);
    }

    // Sort groups by TimeOfDayTag.sortIndex
    final sortedTags = groups.keys.toList()
      ..sort((a, b) => a.sortIndex.compareTo(b.sortIndex));

    // Sort habits within each group: incomplete first, then by sortOrder
    for (final tag in sortedTags) {
      groups[tag]!.sort((a, b) {
        final aCompleted = completedHabitIds.contains(a.id);
        final bCompleted = completedHabitIds.contains(b.id);
        if (aCompleted != bCompleted) {
          return aCompleted ? 1 : -1;
        }
        return a.sortOrder.compareTo(b.sortOrder);
      });
    }

    // Build flat list of section headers + habit rows
    final items = <_ListItem>[];
    for (final tag in sortedTags) {
      items.add(_ListItem.header(tag.label));
      for (final habit in groups[tag]!) {
        items.add(_ListItem.habit(habit));
      }
    }

    if (items.isEmpty) {
      return EmptyStateView(
        icon: Icons.check_circle_outline_rounded,
        title: filter == HabitFilterStatus.done
            ? 'No completed habits'
            : 'All habits done!',
        subtitle: filter == HabitFilterStatus.notDone
            ? 'Great job — all habits are completed for today.'
            : 'Switch filter to see habits.',
      );
    }

    // Fire onAnimated after first frame
    if (!hasAnimated) {
      WidgetsBinding.instance.addPostFrameCallback((_) => onAnimated());
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: Spacing.xxl),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];

        if (item.isHeader) {
          Widget header = _SectionHeader(
            title: item.headerTitle!,
            isDark: isDark,
          );
          if (!hasAnimated) {
            header = header
                .animate()
                .fadeIn(duration: 300.ms, delay: (index * 50).ms)
                .slideY(
                  begin: 0.1,
                  end: 0,
                  duration: 300.ms,
                  delay: (index * 50).ms,
                );
          }
          return header;
        }

        final habit = item.habit!;
        final isCompletedToday = completedHabitIds.contains(habit.id);

        // Find today's completion ID for undo
        final todayCompletion = todayCompletions
            .where((c) => c.habitId == habit.id)
            .toList();
        final completionId =
            todayCompletion.isNotEmpty ? todayCompletion.first.id : null;

        // Get recent completions (last 7 days) for this habit
        final recentCompletionsAsync =
            ref.watch(habitCompletionsProvider(habit.id));
        final recentCompletions =
            recentCompletionsAsync.asData?.value ?? [];
        final now = DateTime.now();
        final sevenDaysAgo = DateTime(now.year, now.month, now.day)
            .subtract(const Duration(days: 6));
        final last7 = recentCompletions
            .where((c) => c.dateOnly.isAfter(
                sevenDaysAgo.subtract(const Duration(days: 1))))
            .toList();

        // Get streak
        final streakAsync = ref.watch(habitStreakProvider(habit.id));
        final streak = streakAsync.asData?.value ?? (current: 0, best: 0);

        Widget row = HabitRow(
          habit: habit,
          isCompletedToday: isCompletedToday,
          streak: streak,
          recentCompletions: last7,
          todayCompletionId: completionId,
        );

        if (!hasAnimated) {
          row = row
              .animate()
              .fadeIn(duration: 300.ms, delay: (index * 50).ms)
              .slideY(
                begin: 0.1,
                end: 0,
                duration: 300.ms,
                delay: (index * 50).ms,
              );
        }

        return row;
      },
    );
  }
}

/// Union type for section headers and habit rows in the flat list.
class _ListItem {
  _ListItem.header(this.headerTitle) : habit = null;
  _ListItem.habit(this.habit) : headerTitle = null;

  final String? headerTitle;
  final HabitModel? habit;

  bool get isHeader => headerTitle != null;
}

/// Section header for time-of-day groups.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.isDark,
  });

  final String title;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Spacing.lg,
        Spacing.lg,
        Spacing.lg,
        Spacing.xs,
      ),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
          color: (isDark ? AppColors.darkTextHint : AppColors.textHint)
              .withValues(alpha: 0.7),
        ),
      ),
    );
  }
}
