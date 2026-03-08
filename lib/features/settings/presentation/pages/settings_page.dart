import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart';

/// Settings page with theme switching, review day, and notification config.
///
/// Sections:
///   - Appearance: theme mode toggle (Light / Dark / System),
///     density toggle (Comfortable / Compact)
///   - Weekly Review: review day preference (Monday–Sunday)
///   - Notifications: reminder timing selector
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeModeAsync = ref.watch(themeModeProvider);
    final densityModeAsync = ref.watch(densityModeProvider);
    final reviewDayAsync = ref.watch(settingsReviewDayProvider);
    final reminderOffsetAsync = ref.watch(reminderOffsetProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.xl, vertical: Spacing.lg),
        children: [
          // ── Appearance Section ──────────────────────────────
          Text(
            'Appearance',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: Spacing.md),
          _ThemeModeSelector(
            currentMode: themeModeAsync.asData?.value ?? ThemeMode.system,
            onChanged: (mode) {
              ref
                  .read(themeModeMutationsProvider.notifier)
                  .setThemeMode(mode);
            },
          ),
          const SizedBox(height: Spacing.lg),
          Text(
            'List Density',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: Spacing.sm),
          _DensityModeSelector(
            currentMode: densityModeAsync.asData?.value ?? 'comfortable',
            onChanged: (mode) {
              ref
                  .read(densityModeMutationsProvider.notifier)
                  .setDensityMode(mode);
            },
          ),
          const SizedBox(height: Spacing.xs),
          Text(
            'Comfortable shows fewer items with more breathing room',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: Spacing.xxl),
          Divider(color: theme.dividerColor),
          const SizedBox(height: Spacing.lg),
          // ── Weekly Review Section ──────────────────────────
          Text(
            'Weekly Review',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: Spacing.md),
          _ReviewDaySelector(
            currentDay: reviewDayAsync.asData?.value ?? 'sunday',
            onChanged: (day) {
              ref
                  .read(reviewDayMutationsProvider.notifier)
                  .setReviewDay(day);
            },
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            "You'll see a reminder badge on the review day each week",
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: Spacing.xxl),
          Divider(color: theme.dividerColor),
          const SizedBox(height: Spacing.lg),
          // ── Notifications Section ──────────────────────────
          Text(
            'Notifications',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: Spacing.md),
          _ReminderOffsetSelector(
            currentOffset: reminderOffsetAsync.asData?.value ??
                const Duration(minutes: 15),
            onChanged: (offset) {
              ref
                  .read(reminderOffsetMutationsProvider.notifier)
                  .setReminderOffset(offset);
            },
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            'How far in advance to remind you of tasks with due dates',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

/// Three-segment toggle for Light / Dark / System theme modes.
class _ThemeModeSelector extends StatelessWidget {
  const _ThemeModeSelector({
    required this.currentMode,
    required this.onChanged,
  });

  final ThemeMode currentMode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<ThemeMode>(
      segments: const [
        ButtonSegment(
          value: ThemeMode.light,
          label: Text('Light'),
          icon: Icon(Icons.wb_sunny_rounded, size: 18),
        ),
        ButtonSegment(
          value: ThemeMode.dark,
          label: Text('Dark'),
          icon: Icon(Icons.nightlight_round, size: 18),
        ),
        ButtonSegment(
          value: ThemeMode.system,
          label: Text('System'),
          icon: Icon(Icons.desktop_windows_rounded, size: 18),
        ),
      ],
      selected: {currentMode},
      onSelectionChanged: (selected) {
        onChanged(selected.first);
      },
      showSelectedIcon: false,
    );
  }
}

/// Two-segment toggle for Comfortable / Compact display density.
class _DensityModeSelector extends StatelessWidget {
  const _DensityModeSelector({
    required this.currentMode,
    required this.onChanged,
  });

  final String currentMode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(
          value: 'comfortable',
          label: Text('Comfortable'),
          icon: Icon(Icons.view_agenda_rounded, size: 18),
        ),
        ButtonSegment(
          value: 'compact',
          label: Text('Compact'),
          icon: Icon(Icons.view_list_rounded, size: 18),
        ),
      ],
      selected: {currentMode},
      onSelectionChanged: (selected) => onChanged(selected.first),
      showSelectedIcon: false,
    );
  }
}

/// Dropdown selector for the preferred weekly review day.
///
/// Shows Monday through Sunday options, defaulting to Sunday.
class _ReviewDaySelector extends StatelessWidget {
  const _ReviewDaySelector({
    required this.currentDay,
    required this.onChanged,
  });

  final String currentDay;
  final ValueChanged<String> onChanged;

  static const _days = <String, String>{
    'monday': 'Monday',
    'tuesday': 'Tuesday',
    'wednesday': 'Wednesday',
    'thursday': 'Thursday',
    'friday': 'Friday',
    'saturday': 'Saturday',
    'sunday': 'Sunday',
  };

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: _days.containsKey(currentDay) ? currentDay : 'sunday',
      decoration: const InputDecoration(
        labelText: 'Review Day',
        contentPadding: EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.md,
        ),
      ),
      items: _days.entries.map((entry) {
        return DropdownMenuItem<String>(
          value: entry.key,
          child: Text(entry.value),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}

/// Dropdown selector for notification reminder timing offset.
class _ReminderOffsetSelector extends StatelessWidget {
  const _ReminderOffsetSelector({
    required this.currentOffset,
    required this.onChanged,
  });

  final Duration currentOffset;
  final ValueChanged<Duration> onChanged;

  static final _options = <Duration, String>{
    const Duration(minutes: 15): '15 minutes before',
    const Duration(minutes: 30): '30 minutes before',
    const Duration(hours: 1): '1 hour before',
    const Duration(hours: 2): '2 hours before',
    const Duration(hours: 8): 'Morning of due date (8:00 AM)',
  };

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<Duration>(
      initialValue: _options.containsKey(currentOffset)
          ? currentOffset
          : const Duration(minutes: 15),
      decoration: const InputDecoration(
        labelText: 'Reminder timing',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.md),
      ),
      items: _options.entries.map((entry) {
        return DropdownMenuItem<Duration>(
          value: entry.key,
          child: Text(entry.value),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}
