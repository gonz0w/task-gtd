import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/providers/sync_providers.dart';
import 'package:task_gtd/core/sync/sync_orchestrator.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';

/// Sync status indicator displayed at the bottom of the sidebar.
///
/// Shows the current sync state with a colored dot and label:
/// - **synced/idle:** Green dot + "Synced" (tap to trigger manual sync)
/// - **syncing:** Animated spinner + "Syncing..."
/// - **error:** Coral dot + "Sync error" (tap to retry)
/// - **disabled:** Gray dot + "Sync off" (no sync directory found)
///
/// When the sidebar is collapsed, only the dot icon is shown (no text).
class SyncStatusIndicator extends ConsumerWidget {
  const SyncStatusIndicator({
    required this.isCollapsed,
    super.key,
  });

  /// Whether the sidebar is collapsed (icon-only mode).
  final bool isCollapsed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncEnabledAsync = ref.watch(syncEnabledProvider);

    return syncEnabledAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => _buildIndicator(
        context,
        ref,
        _SyncVisualState.disabled,
      ),
      data: (isEnabled) {
        if (!isEnabled) {
          return _buildIndicator(
            context,
            ref,
            _SyncVisualState.disabled,
          );
        }

        final statusAsync = ref.watch(syncStatusProvider);
        return statusAsync.when(
          loading: () => _buildIndicator(
            context,
            ref,
            _SyncVisualState.syncing,
          ),
          error: (_, __) => _buildIndicator(
            context,
            ref,
            _SyncVisualState.error,
          ),
          data: (status) {
            final visualState = switch (status) {
              SyncStatus.syncing => _SyncVisualState.syncing,
              SyncStatus.synced => _SyncVisualState.synced,
              SyncStatus.error => _SyncVisualState.error,
              SyncStatus.idle => _SyncVisualState.synced,
            };
            return _buildIndicator(context, ref, visualState);
          },
        );
      },
    );
  }

  Widget _buildIndicator(
    BuildContext context,
    WidgetRef ref,
    _SyncVisualState state,
  ) {
    final canTap = state == _SyncVisualState.synced ||
        state == _SyncVisualState.error;

    return InkWell(
      onTap: canTap
          ? () async {
              try {
                final orchestrator = ref.read(syncOrchestratorProvider);
                await orchestrator.exportChanges();
                await orchestrator.importChanges();
              } catch (e) {
                debugPrint('SyncStatusIndicator: Manual sync failed — $e');
              }
            }
          : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isCollapsed ? Spacing.sm : Spacing.lg,
          vertical: Spacing.md,
        ),
        child: Row(
          mainAxisAlignment:
              isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDot(state),
            if (!isCollapsed) ...[
              const SizedBox(width: Spacing.sm),
              Flexible(
                child: Text(
                  state.label,
                  style: TextStyle(
                    fontSize: 12,
                    color: state.labelColor,
                    fontWeight: FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDot(_SyncVisualState state) {
    if (state == _SyncVisualState.syncing) {
      return const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
        ),
      );
    }

    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: state.dotColor,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Visual states for the sync indicator.
enum _SyncVisualState {
  synced,
  syncing,
  error,
  disabled;

  String get label => switch (this) {
        synced => 'Synced',
        syncing => 'Syncing...',
        error => 'Sync error',
        disabled => 'Sync off',
      };

  Color get dotColor => switch (this) {
        synced => AppColors.success,
        syncing => AppColors.primary,
        error => AppColors.overdue,
        disabled => AppColors.textHint,
      };

  Color get labelColor => switch (this) {
        synced => AppColors.textSecondary,
        syncing => AppColors.textSecondary,
        error => AppColors.overdue,
        disabled => AppColors.textHint,
      };
}
