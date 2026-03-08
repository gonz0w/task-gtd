import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/providers/sync_providers.dart';
import 'package:task_gtd/core/sync/sync_orchestrator.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/settings/domain/settings_model.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart';
import 'package:task_gtd/features/settings/presentation/widgets/settings_card.dart';

/// The Sync settings tab.
///
/// Allows users to:
/// - Toggle sync on/off with directory picker
/// - View sync status (directory path, last synced, history)
/// - Trigger manual sync
/// - See sync errors with suggested fixes
class SyncTab extends ConsumerStatefulWidget {
  const SyncTab({super.key});

  @override
  ConsumerState<SyncTab> createState() => _SyncTabState();
}

class _SyncTabState extends ConsumerState<SyncTab> {
  bool _isFinishingSync = false;

  @override
  Widget build(BuildContext context) {
    final syncEnabledAsync = ref.watch(settingsSyncEnabledProvider);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Spacing.lg),
      child: syncEnabledAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => _buildDisabledState(theme, isEnabled: false),
        data: (isEnabled) =>
            isEnabled ? _buildEnabledState(theme) : _buildDisabledState(theme, isEnabled: false),
      ),
    );
  }

  Widget _buildDisabledState(ThemeData theme, {required bool isEnabled}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSyncToggle(isEnabled: isEnabled),
        const SizedBox(height: Spacing.lg),
        SettingCard(
          label: 'About File Sync',
          subtitle: 'Sync keeps your tasks, habits, and projects in sync '
              'across devices using a shared folder (iCloud Drive, '
              'Syncthing, Dropbox, etc.). Enable sync to get started.',
          control: const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildEnabledState(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSyncToggle(isEnabled: true),
        if (_isFinishingSync) ...[
          const SizedBox(height: Spacing.md),
          _buildFinishingSyncBanner(theme),
        ],
        const SizedBox(height: Spacing.lg),
        _buildSyncStatus(theme),
        const SizedBox(height: Spacing.lg),
        _buildSyncHistory(theme),
      ],
    );
  }

  Widget _buildSyncToggle({required bool isEnabled}) {
    return SettingCard(
      label: 'File Sync',
      subtitle: 'Sync tasks, habits, and projects between devices via shared folder',
      control: Switch(
        value: isEnabled,
        onChanged: (value) => value ? _enableSync() : _disableSync(),
      ),
    );
  }

  Widget _buildFinishingSyncBanner(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: AppColors.warmAmberLight.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: Spacing.md),
          Text(
            'Finishing sync…',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildSyncStatus(ThemeData theme) {
    final syncStatusAsync = ref.watch(syncStatusProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sync Status',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        // Directory path
        FutureBuilder<String?>(
          future: ref.read(settingsRepositoryProvider).getSyncDirectoryPath(),
          builder: (context, snapshot) {
            final path = snapshot.data ?? 'Auto-detected';
            final abbreviated = _abbreviatePath(path);
            return SettingCard(
              label: 'Sync Directory',
              subtitle: abbreviated,
              control: TextButton(
                onPressed: _changeDirectory,
                child: const Text('Change'),
              ),
            );
          },
        ),
        // Last synced + sync now
        FutureBuilder<List<SyncHistoryEntry>>(
          future: ref.read(settingsRepositoryProvider).getSyncHistory(),
          builder: (context, snapshot) {
            final entries = snapshot.data ?? [];
            final lastSynced = entries.isNotEmpty
                ? _formatRelativeTime(entries.first.time)
                : 'Never';
            return SettingCard(
              label: 'Last Synced',
              subtitle: lastSynced,
              control: ElevatedButton(
                onPressed: _syncNow,
                child: const Text('Sync Now'),
              ),
            );
          },
        ),
        // Error display
        syncStatusAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (e, _) => _buildErrorCard(theme, e.toString()),
          data: (status) {
            if (status == SyncStatus.error) {
              return _buildErrorCard(
                theme,
                'Sync encountered an error. Try syncing again or check your sync folder.',
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  Widget _buildErrorCard(ThemeData theme, String message) {
    final isDark = AppColors.isDark(context);
    return Container(
      margin: const EdgeInsets.only(top: Spacing.sm),
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: AppColors.overdue.withValues(alpha: isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.overdue.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: AppColors.overdue,
            size: 20,
          ),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.overdue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncHistory(ThemeData theme) {
    return FutureBuilder<List<SyncHistoryEntry>>(
      future: ref.read(settingsRepositoryProvider).getSyncHistory(),
      builder: (context, snapshot) {
        final entries = snapshot.data ?? [];
        if (entries.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Activity',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            ...entries.take(5).map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: Spacing.xs),
                  child: SettingCard(
                    label: _formatRelativeTime(entry.time),
                    subtitle: entry.outcome,
                    control: const SizedBox.shrink(),
                  ),
                )),
          ],
        );
      },
    );
  }

  // ── Actions ───────────────────────────────────────────────

  Future<void> _enableSync() async {
    final result = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Select Sync Directory',
    );

    if (result == null) return; // User cancelled

    final repo = ref.read(settingsRepositoryProvider);
    await repo.setSyncDirectoryPath(result);
    await repo.setSyncEnabled(enabled: true);

    final syncDir = ref.read(syncDirectoryProvider);
    syncDir.setOverridePath(result);
    ref.invalidate(syncEnabledProvider);

    // Trigger first sync
    final lifecycle = ref.read(syncLifecycleProvider);
    await lifecycle.initialize();

    // Record sync event
    await repo.addSyncHistoryEntry(SyncHistoryEntry(
      time: DateTime.now(),
      outcome: 'Sync enabled — initial sync started',
      itemCount: 0,
    ));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sync enabled — initial sync started'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _disableSync() async {
    final orchestrator = ref.read(syncOrchestratorProvider);
    final isSyncing = orchestrator.status.value == SyncStatus.syncing;

    if (isSyncing) {
      setState(() => _isFinishingSync = true);
      orchestrator.stopPeriodicSync();
      // Wait briefly for current operation to finish
      await Future<void>.delayed(const Duration(seconds: 2));
      if (mounted) setState(() => _isFinishingSync = false);
    }

    final repo = ref.read(settingsRepositoryProvider);
    await repo.setSyncEnabled(enabled: false);
    ref.invalidate(syncEnabledProvider);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Your data is safe locally. Sync can be re-enabled anytime.',
          ),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _changeDirectory() async {
    final result = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Select Sync Directory',
    );

    if (result == null) return; // User cancelled

    final repo = ref.read(settingsRepositoryProvider);
    await repo.setSyncDirectoryPath(result);

    final syncDir = ref.read(syncDirectoryProvider);
    syncDir.setOverridePath(result);
    ref.invalidate(syncEnabledProvider);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sync directory updated'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _syncNow() async {
    try {
      final orchestrator = ref.read(syncOrchestratorProvider);
      await orchestrator.exportChanges();
      final result = await orchestrator.importChanges();

      final repo = ref.read(settingsRepositoryProvider);
      final itemCount = result.rowsInserted + result.rowsUpdated;
      final outcome = result.hasChanges
          ? 'Synced $itemCount items'
          : 'No changes';
      await repo.addSyncHistoryEntry(SyncHistoryEntry(
        time: DateTime.now(),
        outcome: outcome,
        itemCount: itemCount,
      ));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(outcome),
            duration: const Duration(seconds: 3),
          ),
        );
        setState(() {}); // Refresh history
      }
    } catch (e) {
      final repo = ref.read(settingsRepositoryProvider);
      await repo.addSyncHistoryEntry(SyncHistoryEntry(
        time: DateTime.now(),
        outcome: 'Error: $e',
        itemCount: 0,
      ));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sync failed: $e'),
            duration: const Duration(seconds: 3),
          ),
        );
        setState(() {}); // Refresh history
      }
    }
  }

  // ── Helpers ───────────────────────────────────────────────

  String _abbreviatePath(String path) {
    final home = Platform.environment['HOME'];
    if (home != null && path.startsWith(home)) {
      return '~${path.substring(home.length)}';
    }
    return path;
  }

  String _formatRelativeTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${time.month}/${time.day}/${time.year}';
  }
}
