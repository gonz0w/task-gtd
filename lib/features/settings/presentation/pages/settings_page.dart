import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart';

/// Settings page with theme switching and future notification config.
///
/// Sections:
///   - Appearance: theme mode toggle (Light / Dark / System)
///   - (Future: Notifications — added in Plan 05-04)
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeModeAsync = ref.watch(themeModeProvider);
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
          // Placeholder for future sections (notifications, etc.)
          Text(
            'More settings coming soon…',
            style: theme.textTheme.bodySmall,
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
