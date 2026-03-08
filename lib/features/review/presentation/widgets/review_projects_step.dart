import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/widgets/empty_state.dart';
import 'package:task_gtd/features/review/domain/project_health.dart';
import 'package:task_gtd/features/review/presentation/providers/project_health_providers.dart';
import 'package:task_gtd/features/review/presentation/providers/review_providers.dart';

/// Step 3: Review Projects — shows projects grouped by health status.
///
/// Watches `allProjectsHealthProvider` for project health data.
/// Projects are grouped: needs_action first (coral), stalled second (amber),
/// healthy last (green/muted). Each row shows name, progress bar, health
/// badge, and next action status.
class ReviewProjectsStep extends ConsumerWidget {
  const ReviewProjectsStep({
    required this.sessionId,
    super.key,
  });

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthAsync = ref.watch(allProjectsHealthProvider);
    final isDark = AppColors.isDark(context);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: healthAsync.when(
        loading: () => const Center(
          key: ValueKey('loading'),
          child: CircularProgressIndicator(),
        ),
        error: (error, _) => Center(
          key: const ValueKey('error'),
          child: Text(
            'Error: $error',
            style: const TextStyle(color: AppColors.overdue),
          ),
        ),
        data: (projects) {
          if (projects.isEmpty) {
            return const EmptyStateView(
              key: ValueKey('empty'),
              icon: Icons.folder_rounded,
              title: 'No projects',
              subtitle: 'Create a project to track multi-step outcomes.',
            );
          }

          final needsAction = projects
              .where((p) => p.healthStatus == 'needs_action')
              .toList();
          final stalled = projects
              .where((p) => p.healthStatus == 'stalled')
              .toList();
          final healthy = projects
              .where((p) => p.healthStatus == 'healthy')
              .toList();

          final attentionCount = needsAction.length + stalled.length;

          return Column(
            key: ValueKey('projects-${projects.length}'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // -- Summary badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.md,
                  vertical: Spacing.sm,
                ),
                decoration: BoxDecoration(
                  color: attentionCount > 0
                      ? AppColors.warmCoral.withValues(alpha: 0.1)
                      : AppColors.warmAmber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  attentionCount > 0
                      ? '$attentionCount project${attentionCount == 1 ? '' : 's'} need${attentionCount == 1 ? 's' : ''} attention'
                      : '${projects.length} project${projects.length == 1 ? '' : 's'} — all healthy',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ),

              const SizedBox(height: Spacing.md),

              Text(
                'Ensure every project has a clear next action. '
                'Tap a project to add one.',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: Spacing.lg),

              // -- Project list grouped by health
              Expanded(
                child: ListView(
                  children: [
                    if (needsAction.isNotEmpty) ...[
                      _GroupHeader(
                        label: 'Needs Action',
                        color: AppColors.warmCoral,
                        isDark: isDark,
                      ),
                      ...needsAction.map((p) => _ProjectHealthRow(
                            project: p,
                            isDark: isDark,
                            onTap: () {
                              ref
                                  .read(reviewSessionProvider.notifier)
                                  .recordProjectReviewed(sessionId);
                              context.push('/projects/${p.projectId}');
                            },
                          )),
                    ],
                    if (stalled.isNotEmpty) ...[
                      _GroupHeader(
                        label: 'Stalled',
                        color: AppColors.warning,
                        isDark: isDark,
                      ),
                      ...stalled.map((p) => _ProjectHealthRow(
                            project: p,
                            isDark: isDark,
                            onTap: () {
                              ref
                                  .read(reviewSessionProvider.notifier)
                                  .recordProjectReviewed(sessionId);
                              context.push('/projects/${p.projectId}');
                            },
                          )),
                    ],
                    if (healthy.isNotEmpty) ...[
                      _GroupHeader(
                        label: 'Healthy',
                        color: AppColors.success,
                        isDark: isDark,
                      ),
                      ...healthy.map((p) => _ProjectHealthRow(
                            project: p,
                            isDark: isDark,
                            onTap: () {
                              ref
                                  .read(reviewSessionProvider.notifier)
                                  .recordProjectReviewed(sessionId);
                              context.push('/projects/${p.projectId}');
                            },
                          )),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Section header for project health grouping.
class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.label,
    required this.color,
    required this.isDark,
  });

  final String label;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: Spacing.md,
        bottom: Spacing.xs,
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
          ),
          const SizedBox(width: Spacing.sm),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// A row displaying project health info: name, progress bar, health badge.
class _ProjectHealthRow extends StatelessWidget {
  const _ProjectHealthRow({
    required this.project,
    required this.isDark,
    required this.onTap,
  });

  final ProjectHealth project;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final dividerColor = isDark ? AppColors.darkDivider : AppColors.divider;

    final statusColor = switch (project.healthStatus) {
      'needs_action' => AppColors.warmCoral,
      'stalled' => AppColors.warning,
      _ => AppColors.success,
    };

    final statusLabel = switch (project.healthStatus) {
      'needs_action' => 'No next action',
      'stalled' => 'Stalled ${project.stalledDays}d',
      _ => 'Healthy',
    };

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.sm,
          vertical: Spacing.md,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: dividerColor.withValues(alpha: 0.4),
            ),
          ),
        ),
        child: Row(
          children: [
            // Project name
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    project.projectName,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: Spacing.xs),
                  // Progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: project.progress,
                      minHeight: 4,
                      backgroundColor: isDark
                          ? AppColors.darkDivider
                          : AppColors.divider,
                      valueColor: AlwaysStoppedAnimation(
                        AppColors.warmAmber.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: Spacing.md),

            // Health badge
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.sm,
                vertical: Spacing.xs,
              ),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                statusLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
              ),
            ),

            const SizedBox(width: Spacing.sm),

            // Navigate chevron
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
