import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/providers/undo_providers.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart';
import 'package:task_gtd/features/settings/presentation/widgets/settings_card.dart';
import 'package:task_gtd/features/settings/presentation/widgets/settings_slider.dart';

/// Workflow category tab content.
///
/// Organized in sub-sections: Weekly Review, Task Defaults, Habits,
/// Focus Mode — each with a header label and spacing.
/// Per CONTEXT.md: "Sub-sections within categories with header labels
/// and spacing (no divider lines)".
class WorkflowTab extends ConsumerWidget {
  const WorkflowTab({super.key});

  static const _days = <String, String>{
    'monday': 'Monday',
    'tuesday': 'Tuesday',
    'wednesday': 'Wednesday',
    'thursday': 'Thursday',
    'friday': 'Friday',
    'saturday': 'Saturday',
    'sunday': 'Sunday',
  };

  static final _reminderOptions = <Duration, String>{
    const Duration(minutes: 15): '15 minutes before',
    const Duration(minutes: 30): '30 minutes before',
    const Duration(hours: 1): '1 hour before',
    const Duration(hours: 2): '2 hours before',
    const Duration(hours: 8): 'Morning of due date',
  };

  static String _formatDuration(double minutes) {
    final m = minutes.round();
    if (m < 60) return '${m}m';
    if (m == 60) return '1h';
    if (m == 90) return '1.5h';
    if (m == 120) return '2h';
    return '${m}m';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final reviewDay = ref.watch(settingsReviewDayProvider).asData?.value ?? 'sunday';
    final reminderOffset = ref.watch(reminderOffsetProvider).asData?.value ??
        const Duration(minutes: 15);
    final defaultEnergy =
        ref.watch(defaultEnergyLevelProvider).asData?.value;
    final defaultTime =
        ref.watch(defaultTimeEstimateProvider).asData?.value;
    final graceDays =
        ref.watch(defaultHabitGraceDaysProvider).asData?.value ?? 1;
    final focusDuration =
        ref.watch(defaultFocusDurationProvider).asData?.value ?? 25;
    final energyAware =
        ref.watch(focusEnergyAwareFilteringProvider).asData?.value ?? true;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Weekly Review ──────────────────────────────────
          const _SectionHeader(title: 'Weekly Review'),
          const SizedBox(height: Spacing.md),
          SettingCard(
            label: 'Review day',
            control: DropdownButton<String>(
              value: _days.containsKey(reviewDay) ? reviewDay : 'sunday',
              underline: const SizedBox.shrink(),
              items: _days.entries.map((entry) {
                return DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(entry.value),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  ref
                      .read(reviewDayMutationsProvider.notifier)
                      .setReviewDay(value);
                }
              },
            ),
          ),
          SettingCard(
            label: 'Reminder timing',
            subtitle: 'How far in advance to remind you of due tasks',
            control: DropdownButton<Duration>(
              value: _reminderOptions.containsKey(reminderOffset)
                  ? reminderOffset
                  : const Duration(minutes: 15),
              underline: const SizedBox.shrink(),
              items: _reminderOptions.entries.map((entry) {
                return DropdownMenuItem<Duration>(
                  value: entry.key,
                  child: Text(entry.value),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  ref
                      .read(reminderOffsetMutationsProvider.notifier)
                      .setReminderOffset(value);
                }
              },
            ),
          ),

          // ── Task Defaults ─────────────────────────────────
          const SizedBox(height: Spacing.xl),
          const _SectionHeader(title: 'Task Defaults'),
          const SizedBox(height: Spacing.xs),
          Text(
            'Set defaults for newly created tasks',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: Spacing.md),
          SettingCard(
            label: 'Default energy level',
            control: SegmentedButton<String?>(
              segments: const [
                ButtonSegment(value: null, label: Text('None')),
                ButtonSegment(value: 'high', label: Text('High')),
                ButtonSegment(value: 'medium', label: Text('Med')),
                ButtonSegment(value: 'low', label: Text('Low')),
              ],
              selected: {defaultEnergy},
              onSelectionChanged: (selected) {
                ref
                    .read(defaultEnergyLevelMutationsProvider.notifier)
                    .setDefaultEnergyLevel(selected.first);
              },
              showSelectedIcon: false,
            ),
          ),
          SettingCard(
            label: 'Default time estimate',
            control: SizedBox(
              width: 220,
              child: SettingsSlider(
                value: defaultTime?.toDouble() ?? 15,
                min: 15,
                max: 120,
                snapPoints: const [15, 30, 45, 60, 90, 120],
                labelFormatter: _formatDuration,
                showNoneToggle: true,
                isNone: defaultTime == null,
                onNoneToggled: () {
                  if (defaultTime == null) {
                    ref
                        .read(defaultTimeEstimateMutationsProvider.notifier)
                        .setDefaultTimeEstimate(30);
                  } else {
                    ref
                        .read(defaultTimeEstimateMutationsProvider.notifier)
                        .setDefaultTimeEstimate(null);
                  }
                },
                onChanged: (value) {
                  ref
                      .read(defaultTimeEstimateMutationsProvider.notifier)
                      .setDefaultTimeEstimate(value.round());
                },
              ),
            ),
          ),

          // ── Habits ────────────────────────────────────────
          const SizedBox(height: Spacing.xl),
          const _SectionHeader(title: 'Habits'),
          const SizedBox(height: Spacing.xs),
          Text(
            'Configure default habit behavior',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: Spacing.md),
          SettingCard(
            label: 'Grace days',
            subtitle: 'Days you can miss before streak resets',
            control: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('0')),
                ButtonSegment(value: 1, label: Text('1')),
                ButtonSegment(value: 2, label: Text('2')),
              ],
              selected: {graceDays},
              onSelectionChanged: (selected) {
                ref
                    .read(defaultHabitGraceDaysMutationsProvider.notifier)
                    .setDefaultHabitGraceDays(selected.first);
              },
              showSelectedIcon: false,
            ),
          ),

          // ── Focus Mode ────────────────────────────────────
          const SizedBox(height: Spacing.xl),
          const _SectionHeader(title: 'Focus Mode'),
          const SizedBox(height: Spacing.xs),
          Text(
            'Configure focus session behavior',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: Spacing.md),
          SettingCard(
            label: 'Default duration',
            control: SizedBox(
              width: 220,
              child: SettingsSlider(
                value: focusDuration.toDouble(),
                min: 15,
                max: 120,
                snapPoints: const [15, 25, 45, 60, 120],
                labelFormatter: _formatDuration,
                onChanged: (value) {
                  ref
                      .read(defaultFocusDurationMutationsProvider.notifier)
                      .setDefaultFocusDuration(value.round());
                },
              ),
            ),
          ),
          SettingCard(
            label: 'Energy-aware filtering',
            subtitle: 'Suggest tasks matching your current energy level',
            control: Switch(
              value: energyAware,
              activeThumbColor: theme.colorScheme.primary,
              onChanged: (value) {
                ref
                    .read(focusEnergyAwareFilteringMutationsProvider.notifier)
                    .setFocusEnergyAwareFiltering(enabled: value);
              },
            ),
          ),

          // ── Reset to Defaults ─────────────────────────────
          const SizedBox(height: Spacing.xxl),
          Center(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.restore),
              label: const Text('Reset to Defaults'),
              onPressed: () => _resetToDefaults(ref),
            ),
          ),
          const SizedBox(height: Spacing.lg),
        ],
      ),
    );
  }

  void _resetToDefaults(WidgetRef ref) {
    // Store previous values for undo — read current state
    final prevEnergy =
        ref.read(defaultEnergyLevelProvider).asData?.value;
    final prevTime =
        ref.read(defaultTimeEstimateProvider).asData?.value;
    final prevGrace =
        ref.read(defaultHabitGraceDaysProvider).asData?.value ?? 1;
    final prevFocusDur =
        ref.read(defaultFocusDurationProvider).asData?.value ?? 25;
    final prevEnergyAware =
        ref.read(focusEnergyAwareFilteringProvider).asData?.value ?? true;

    // Reset all workflow settings to defaults
    ref
        .read(defaultEnergyLevelMutationsProvider.notifier)
        .setDefaultEnergyLevel(null);
    ref
        .read(defaultTimeEstimateMutationsProvider.notifier)
        .setDefaultTimeEstimate(null);
    ref
        .read(defaultHabitGraceDaysMutationsProvider.notifier)
        .setDefaultHabitGraceDays(1);
    ref
        .read(defaultFocusDurationMutationsProvider.notifier)
        .setDefaultFocusDuration(25);
    ref
        .read(focusEnergyAwareFilteringMutationsProvider.notifier)
        .setFocusEnergyAwareFiltering(enabled: true);

    // Show undo snackbar
    final messenger = rootScaffoldMessengerKey.currentState;
    if (messenger == null) return;

    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: const Text(
            'Workflow settings reset to defaults',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              ref
                  .read(defaultEnergyLevelMutationsProvider.notifier)
                  .setDefaultEnergyLevel(prevEnergy);
              ref
                  .read(defaultTimeEstimateMutationsProvider.notifier)
                  .setDefaultTimeEstimate(prevTime);
              ref
                  .read(defaultHabitGraceDaysMutationsProvider.notifier)
                  .setDefaultHabitGraceDays(prevGrace);
              ref
                  .read(defaultFocusDurationMutationsProvider.notifier)
                  .setDefaultFocusDuration(prevFocusDur);
              ref
                  .read(focusEnergyAwareFilteringMutationsProvider.notifier)
                  .setFocusEnergyAwareFiltering(enabled: prevEnergyAware);
            },
          ),
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          elevation: 2,
          margin:
              const EdgeInsets.symmetric(horizontal: 16).copyWith(bottom: 64),
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          dismissDirection: DismissDirection.horizontal,
        ),
      );
  }
}

/// Section header for sub-sections within a tab.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
    );
  }
}
