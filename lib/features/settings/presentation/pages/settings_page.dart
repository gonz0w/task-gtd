import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart';

/// Settings page with theme switching and notification config.
///
/// Sections:
///   - Appearance: theme mode toggle (Light / Dark / System)
///   - Notifications: reminder timing selector
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeModeAsync = ref.watch(themeModeProvider);
    final reminderOffsetAsync = ref.watch(reminderOffsetProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        children: [
          // ── Appearance Section ──────────────────────────────
          Text(
            'Appearance',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _ThemeModeSelector(
            currentMode: themeModeAsync.asData?.value ?? ThemeMode.system,
            onChanged: (mode) {
              ref
                  .read(themeModeMutationsProvider.notifier)
                  .setThemeMode(mode);
            },
          ),
          const SizedBox(height: 32),
          Divider(color: theme.dividerColor),
          const SizedBox(height: 16),
          // ── Notifications Section ──────────────────────────
          Text(
            'Notifications',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _ReminderOffsetSelector(
            currentOffset: reminderOffsetAsync.asData?.value ??
                const Duration(minutes: 15),
            onChanged: (offset) {
              ref
                  .read(reminderOffsetMutationsProvider.notifier)
                  .setReminderOffset(offset);
            },
          ),
          const SizedBox(height: 8),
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
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
