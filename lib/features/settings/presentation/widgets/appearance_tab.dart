import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/providers/undo_providers.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart';
import 'package:task_gtd/features/settings/presentation/widgets/settings_card.dart';

/// Appearance category tab content.
///
/// Migrates theme mode and density controls from the old flat-list
/// settings page into card-style rows.
class AppearanceTab extends ConsumerWidget {
  const AppearanceTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final themeMode =
        ref.watch(themeModeProvider).asData?.value ?? ThemeMode.system;
    final densityMode =
        ref.watch(densityModeProvider).asData?.value ?? 'comfortable';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Theme',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: Spacing.md),
          SettingCard(
            label: 'Theme mode',
            control: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('Dark'),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('System'),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (selected) {
                ref
                    .read(themeModeMutationsProvider.notifier)
                    .setThemeMode(selected.first);
              },
              showSelectedIcon: false,
            ),
          ),

          const SizedBox(height: Spacing.xl),
          Text(
            'Display',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: Spacing.md),
          SettingCard(
            label: 'List density',
            subtitle: 'Comfortable shows fewer items with more breathing room',
            control: SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'comfortable',
                  label: Text('Comfortable'),
                ),
                ButtonSegment(
                  value: 'compact',
                  label: Text('Compact'),
                ),
              ],
              selected: {densityMode},
              onSelectionChanged: (selected) {
                ref
                    .read(densityModeMutationsProvider.notifier)
                    .setDensityMode(selected.first);
              },
              showSelectedIcon: false,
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
    // Store previous values for undo
    final prevTheme =
        ref.read(themeModeProvider).asData?.value ?? ThemeMode.system;
    final prevDensity =
        ref.read(densityModeProvider).asData?.value ?? 'comfortable';

    // Reset to defaults
    ref.read(themeModeMutationsProvider.notifier).setThemeMode(ThemeMode.system);
    ref.read(densityModeMutationsProvider.notifier).setDensityMode('comfortable');

    // Show undo snackbar
    final messenger = rootScaffoldMessengerKey.currentState;
    if (messenger == null) return;

    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: const Text(
            'Appearance settings reset to defaults',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              ref
                  .read(themeModeMutationsProvider.notifier)
                  .setThemeMode(prevTheme);
              ref
                  .read(densityModeMutationsProvider.notifier)
                  .setDensityMode(prevDensity);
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
