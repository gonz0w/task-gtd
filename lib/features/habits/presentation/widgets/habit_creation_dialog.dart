import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/habits/presentation/providers/habit_providers.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';

/// Curated emoji grid for habit selection.
const _habitEmojis = [
  '🏃', '💪', '📖', '🧘', '💊', '💧', '🛏️', '📝',
  '🎵', '🎨', '🧹', '🌿', '🍎', '☕', '🏋️', '🚶',
  '🧠', '📱', '❌', '🙏', '🎯', '📚', '💻', '🎸',
  '🏊', '🚴', '🥗', '🦷', '👨‍💻', '🧘‍♀️', '🏃‍♂️', '🍳',
];

/// Dialog for creating a new habit.
///
/// Two creation modes switchable via toggle:
/// - "Create new habit" — standalone, all fields
/// - "Convert recurring task" — select from recurring tasks, pre-fills title
///
/// Fields: title, emoji, frequency, weekly target, time of day,
/// grace days, and optional linked task.
class HabitCreationDialog extends ConsumerStatefulWidget {
  const HabitCreationDialog({super.key});

  @override
  ConsumerState<HabitCreationDialog> createState() =>
      _HabitCreationDialogState();
}

class _HabitCreationDialogState extends ConsumerState<HabitCreationDialog> {
  final _titleController = TextEditingController();
  var _selectedEmoji = '';
  var _frequency = 'daily';
  var _weeklyTarget = 3;
  var _timeOfDay = 'anytime';
  var _graceDays = 1; // overridden from settings default in build()
  var _isConvertMode = false;
  String? _linkedTaskId;
  bool _didInitDefaults = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  bool get _isValid => _titleController.text.trim().isNotEmpty;

  Future<void> _submit() async {
    if (!_isValid) return;

    await ref.read(habitMutationsProvider.notifier).create(
          title: _titleController.text.trim(),
          emoji: _selectedEmoji,
          frequency: _frequency,
          weeklyTarget: _weeklyTarget,
          graceDays: _graceDays,
          timeOfDay: _timeOfDay,
          linkedTaskId: _linkedTaskId,
        );

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // Pre-fill grace days from settings default (once).
    if (!_didInitDefaults) {
      _didInitDefaults = true;
      _graceDays =
          ref.read(defaultHabitGraceDaysProvider).asData?.value ?? 1;
    }

    final isDark = AppColors.isDark(context);
    final hintColor = isDark ? AppColors.darkTextHint : AppColors.textHint;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: const Text('New Habit'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Mode Toggle ─────────────────────────────────
              _ModeToggle(
                isConvertMode: _isConvertMode,
                isDark: isDark,
                onChanged: (convert) {
                  setState(() {
                    _isConvertMode = convert;
                    if (!convert) _linkedTaskId = null;
                  });
                },
              ),
              const SizedBox(height: Spacing.md),

              // ── Convert from task ───────────────────────────
              if (_isConvertMode) ...[
                _RecurringTaskPicker(
                  selectedTaskId: _linkedTaskId,
                  onTaskSelected: (task) {
                    setState(() {
                      _linkedTaskId = task.id;
                      _titleController.text = task.title;
                    });
                  },
                ),
                const SizedBox(height: Spacing.md),
              ],

              // ── Title ───────────────────────────────────────
              TextFormField(
                controller: _titleController,
                autofocus: !_isConvertMode,
                decoration: InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g., Morning meditation',
                  filled: true,
                  fillColor: isDark
                      ? AppColors.darkSurface
                      : AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: Spacing.md),

              // ── Emoji Picker ────────────────────────────────
              Text(
                'EMOJI',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  color: hintColor,
                ),
              ),
              const SizedBox(height: Spacing.xs),
              Wrap(
                spacing: Spacing.xs,
                runSpacing: Spacing.xs,
                children: _habitEmojis.map((emoji) {
                  final isSelected = _selectedEmoji == emoji;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedEmoji = isSelected ? '' : emoji;
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.warmAmber.withValues(alpha: 0.2)
                            : Colors.transparent,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.warmAmber
                              : Colors.transparent,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(emoji, style: const TextStyle(fontSize: 20)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: Spacing.lg),

              // ── Frequency ───────────────────────────────────
              Text(
                'FREQUENCY',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  color: hintColor,
                ),
              ),
              const SizedBox(height: Spacing.xs),
              _FrequencyChips(
                selected: _frequency,
                isDark: isDark,
                onChanged: (f) => setState(() => _frequency = f),
              ),

              // ── Weekly Target (only when frequency = weekly) ─
              if (_frequency == 'weekly') ...[
                const SizedBox(height: Spacing.md),
                Row(
                  children: [
                    Text(
                      'Times per week: ',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(
                      width: 60,
                      child: TextField(
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: Spacing.sm,
                            vertical: Spacing.sm,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        controller: TextEditingController(
                          text: '$_weeklyTarget',
                        ),
                        onChanged: (v) {
                          final n = int.tryParse(v);
                          if (n != null && n >= 1 && n <= 7) {
                            setState(() => _weeklyTarget = n);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: Spacing.lg),

              // ── Time of Day ─────────────────────────────────
              Text(
                'TIME OF DAY',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  color: hintColor,
                ),
              ),
              const SizedBox(height: Spacing.xs),
              _TimeOfDayChips(
                selected: _timeOfDay,
                isDark: isDark,
                onChanged: (t) => setState(() => _timeOfDay = t),
              ),
              const SizedBox(height: Spacing.lg),

              // ── Grace Days ──────────────────────────────────
              Text(
                'GRACE DAYS',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  color: hintColor,
                ),
              ),
              const SizedBox(height: Spacing.xs),
              _GraceDayChips(
                selected: _graceDays,
                isDark: isDark,
                onChanged: (g) => setState(() => _graceDays = g),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isValid ? _submit : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.warmAmber,
          ),
          child: const Text('Create'),
        ),
      ],
    );
  }
}

/// Toggle between "Create new" and "Convert task" modes.
class _ModeToggle extends StatelessWidget {
  const _ModeToggle({
    required this.isConvertMode,
    required this.isDark,
    required this.onChanged,
  });

  final bool isConvertMode;
  final bool isDark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final dividerColor = isDark ? AppColors.darkDivider : AppColors.divider;

    return Row(
      children: [
        _ToggleChip(
          label: 'Create new',
          isSelected: !isConvertMode,
          isDark: isDark,
          dividerColor: dividerColor,
          onTap: () => onChanged(false),
        ),
        const SizedBox(width: Spacing.xs),
        _ToggleChip(
          label: 'From task',
          isSelected: isConvertMode,
          isDark: isDark,
          dividerColor: dividerColor,
          onTap: () => onChanged(true),
        ),
      ],
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.dividerColor,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isDark;
  final Color dividerColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(Spacing.sm),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.warmAmber.withValues(alpha: 0.18)
              : Colors.transparent,
          border: Border.all(
            color: isSelected
                ? AppColors.warmAmber.withValues(alpha: 0.5)
                : dividerColor,
          ),
          borderRadius: BorderRadius.circular(Spacing.sm),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isSelected
                ? AppColors.warmAmber
                : (isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// Dropdown listing recurring tasks for conversion to habit.
class _RecurringTaskPicker extends ConsumerWidget {
  const _RecurringTaskPicker({
    required this.selectedTaskId,
    required this.onTaskSelected,
  });

  final String? selectedTaskId;
  final ValueChanged<TaskModel> onTaskSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    // Watch all inbox/next_action tasks and filter to recurring
    final tasksAsync = ref.watch(
      taskListProvider(section: 'next_action'),
    );

    return tasksAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(Spacing.md),
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      error: (_, __) => Text(
        'Could not load tasks',
        style: TextStyle(
          color: isDark ? AppColors.darkTextHint : AppColors.textHint,
        ),
      ),
      data: (tasks) {
        final recurring = tasks
            .where((t) =>
                t.recurrenceRule != null && t.recurrenceRule!.isNotEmpty)
            .toList();

        if (recurring.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(Spacing.sm),
            child: Text(
              'No recurring tasks found',
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? AppColors.darkTextHint
                    : AppColors.textHint,
              ),
            ),
          );
        }

        return DropdownButtonFormField<String>(
          initialValue: selectedTaskId,
          decoration: InputDecoration(
            labelText: 'Select recurring task',
            filled: true,
            fillColor:
                isDark ? AppColors.darkSurface : AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          items: recurring.map((task) {
            return DropdownMenuItem(
              value: task.id,
              child: Text(
                task.title,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (taskId) {
            if (taskId != null) {
              final task = recurring.firstWhere((t) => t.id == taskId);
              onTaskSelected(task);
            }
          },
        );
      },
    );
  }
}

/// ChoiceChip row for frequency selection.
class _FrequencyChips extends StatelessWidget {
  const _FrequencyChips({
    required this.selected,
    required this.isDark,
    required this.onChanged,
  });

  final String selected;
  final bool isDark;
  final ValueChanged<String> onChanged;

  static const _options = [
    ('daily', 'Daily'),
    ('weekdays', 'Weekdays'),
    ('weekly', 'Weekly'),
  ];

  @override
  Widget build(BuildContext context) {
    final dividerColor = isDark ? AppColors.darkDivider : AppColors.divider;

    return Row(
      children: _options.map((option) {
        final isSelected = selected == option.$1;
        return Padding(
          padding: const EdgeInsets.only(right: Spacing.xs),
          child: InkWell(
            borderRadius: BorderRadius.circular(Spacing.sm),
            onTap: () => onChanged(option.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.sm + 2,
                vertical: Spacing.xs,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.warmAmber.withValues(alpha: 0.18)
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? AppColors.warmAmber.withValues(alpha: 0.5)
                      : dividerColor,
                ),
                borderRadius: BorderRadius.circular(Spacing.sm),
              ),
              child: Text(
                option.$2,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected
                      ? AppColors.warmAmber
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary),
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// ChoiceChip row for time-of-day selection.
class _TimeOfDayChips extends StatelessWidget {
  const _TimeOfDayChips({
    required this.selected,
    required this.isDark,
    required this.onChanged,
  });

  final String selected;
  final bool isDark;
  final ValueChanged<String> onChanged;

  static const _options = [
    ('anytime', 'Anytime'),
    ('morning', 'Morning'),
    ('afternoon', 'Afternoon'),
    ('evening', 'Evening'),
  ];

  @override
  Widget build(BuildContext context) {
    final dividerColor = isDark ? AppColors.darkDivider : AppColors.divider;

    return Wrap(
      spacing: Spacing.xs,
      runSpacing: Spacing.xs,
      children: _options.map((option) {
        final isSelected = selected == option.$1;
        return InkWell(
          borderRadius: BorderRadius.circular(Spacing.sm),
          onTap: () => onChanged(option.$1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.sm + 2,
              vertical: Spacing.xs,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.warmAmber.withValues(alpha: 0.18)
                  : Colors.transparent,
              border: Border.all(
                color: isSelected
                    ? AppColors.warmAmber.withValues(alpha: 0.5)
                    : dividerColor,
              ),
              borderRadius: BorderRadius.circular(Spacing.sm),
            ),
            child: Text(
              option.$2,
              style: TextStyle(
                fontSize: 12,
                color: isSelected
                    ? AppColors.warmAmber
                    : (isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary),
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// ChoiceChip row for grace day selection (0, 1, or 2 days).
class _GraceDayChips extends StatelessWidget {
  const _GraceDayChips({
    required this.selected,
    required this.isDark,
    required this.onChanged,
  });

  final int selected;
  final bool isDark;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final dividerColor = isDark ? AppColors.darkDivider : AppColors.divider;

    return Row(
      children: [0, 1, 2].map((days) {
        final isSelected = selected == days;
        final label = days == 0 ? 'None' : '$days day${days > 1 ? 's' : ''}';
        return Padding(
          padding: const EdgeInsets.only(right: Spacing.xs),
          child: InkWell(
            borderRadius: BorderRadius.circular(Spacing.sm),
            onTap: () => onChanged(days),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.sm + 2,
                vertical: Spacing.xs,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.warmAmber.withValues(alpha: 0.18)
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? AppColors.warmAmber.withValues(alpha: 0.5)
                      : dividerColor,
                ),
                borderRadius: BorderRadius.circular(Spacing.sm),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected
                      ? AppColors.warmAmber
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary),
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
