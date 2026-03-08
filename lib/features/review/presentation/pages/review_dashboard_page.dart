import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/core/theme/warmth_theme_extension.dart';
import 'package:task_gtd/features/habits/presentation/widgets/habit_dashboard_widget.dart';
import 'package:task_gtd/features/review/domain/project_health.dart';
import 'package:task_gtd/features/review/domain/review_aggregate_data.dart';
import 'package:task_gtd/features/review/domain/review_session_model.dart';
import 'package:task_gtd/features/review/presentation/providers/project_health_providers.dart';
import 'package:task_gtd/features/review/presentation/providers/review_aggregate_providers.dart';
import 'package:task_gtd/features/review/presentation/providers/review_providers.dart';

/// Review Dashboard page showing GTD system health at a glance.
///
/// Layout (top to bottom per CONTEXT.md locked layout):
/// 1. Title bar — "Dashboard"
/// 2. Hero section — 4 health metric stat cards (inbox, overdue, stale, waiting-for)
/// 3. Stale projects list with health badges
/// 4. Streak counter with flame icon
/// 5. Last review summary card
///
/// Each health metric card navigates to the relevant view on tap.
/// All data comes from existing Riverpod providers (no new DB queries).
class ReviewDashboardPage extends ConsumerWidget {
  const ReviewDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Spacing.xl,
          Spacing.lg,
          Spacing.xl,
          Spacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── 1. Title Bar ──────────────────────────────────────
            Text(
              'Dashboard',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: Spacing.xl),

            // ── 2. Health Metric Stat Cards ───────────────────────
            _HealthMetricsSection(isDark: isDark),

            const SizedBox(height: Spacing.xl),

            // ── 3. Stale Projects List ────────────────────────────
            _StaleProjectsSection(isDark: isDark),

            const SizedBox(height: Spacing.xl),

            // ── 3b. Habit Progress ───────────────────────────────
            const HabitDashboardWidget(),

            const SizedBox(height: Spacing.xl),

            // ── 4. Streak Counter ─────────────────────────────────
            _StreakSection(isDark: isDark),

            const SizedBox(height: Spacing.xl),

            // ── 5. Last Review Summary ────────────────────────────
            _LastReviewSection(isDark: isDark),
          ],
        ),
      ),
    );
  }
}

// ── Health Metrics Section ───────────────────────────────────────────

/// Hero section with 4 health metric stat cards in a 2×2 grid.
class _HealthMetricsSection extends ConsumerWidget {
  const _HealthMetricsSection({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aggregatesAsync = ref.watch(reviewAggregatesProvider);

    return aggregatesAsync.when(
      loading: () => const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Text(
        'Error loading metrics: $error',
        style: const TextStyle(color: AppColors.overdue),
      ),
      data: (data) => _buildMetricCards(context, data),
    );
  }

  Widget _buildMetricCards(BuildContext context, ReviewAggregateData data) {
    return Wrap(
      spacing: Spacing.md,
      runSpacing: Spacing.md,
      children: [
        _HealthMetricCard(
          icon: Icons.inbox_rounded,
          count: data.inboxCount,
          label: 'Inbox',
          severity: _inboxSeverity(data.inboxCount),
          isDark: isDark,
          onTap: () => context.go('/inbox'),
        ),
        _HealthMetricCard(
          icon: Icons.warning_amber_rounded,
          count: data.overdueCount,
          label: 'Overdue',
          severity: data.overdueCount > 0
              ? _Severity.critical
              : _Severity.good,
          isDark: isDark,
          onTap: () => context.go('/upcoming'),
        ),
        _HealthMetricCard(
          icon: Icons.folder_off_rounded,
          count: data.staleProjectCount,
          label: 'Stale Projects',
          severity: data.staleProjectCount > 0
              ? _Severity.warning
              : _Severity.good,
          isDark: isDark,
          onTap: () => context.go('/projects'),
        ),
        _HealthMetricCard(
          icon: Icons.hourglass_top_rounded,
          count: data.waitingForCount,
          label: 'Waiting For',
          subtitle: data.oldestWaitingForDays > 0
              ? 'Oldest: ${data.oldestWaitingForDays}d'
              : null,
          severity: data.waitingForCount > 0 &&
                  data.oldestWaitingForDays > 14
              ? _Severity.warning
              : _Severity.neutral,
          isDark: isDark,
          onTap: () => context.go('/waiting-for'),
        ),
      ],
    );
  }

  _Severity _inboxSeverity(int count) {
    if (count == 0) return _Severity.good;
    if (count <= 10) return _Severity.neutral;
    return _Severity.warning;
  }
}

/// Severity level for health metric card color coding.
enum _Severity { good, neutral, warning, critical }

/// A single health metric stat card.
///
/// Displays a large count number, label, and optional subtitle.
/// Color-coded left border accent based on severity level.
/// Navigates to relevant view on tap via [onTap].
class _HealthMetricCard extends StatefulWidget {
  const _HealthMetricCard({
    required this.icon,
    required this.count,
    required this.label,
    required this.severity,
    required this.isDark,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final int count;
  final String label;
  final _Severity severity;
  final bool isDark;
  final VoidCallback onTap;
  final String? subtitle;

  @override
  State<_HealthMetricCard> createState() => _HealthMetricCardState();
}

class _HealthMetricCardState extends State<_HealthMetricCard> {
  bool _isHovered = false;

  Color get _accentColor {
    switch (widget.severity) {
      case _Severity.good:
        return AppColors.success;
      case _Severity.neutral:
        return widget.isDark
            ? AppColors.darkTextSecondary
            : AppColors.textSecondary;
      case _Severity.warning:
        return AppColors.warning;
      case _Severity.critical:
        return AppColors.overdue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final warmth = Theme.of(context).extension<WarmthTheme>()!;
    final cardBg = widget.isDark ? AppColors.darkSurface : AppColors.surface;
    final textPrimary = widget.isDark
        ? AppColors.darkTextPrimary
        : AppColors.textPrimary;
    final textSecondary = widget.isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 200,
          padding: const EdgeInsets.all(Spacing.lg),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(warmth.cardRadius),
            border: Border(
              left: BorderSide(
                color: _accentColor,
                width: 4,
              ),
            ),
            boxShadow: _isHovered ? warmth.hoverShadow : warmth.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(
                    widget.icon,
                    size: 20,
                    color: _accentColor,
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                '${widget.count}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                widget.label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: textSecondary,
                    ),
              ),
              if (widget.subtitle != null) ...[
                const SizedBox(height: Spacing.xs),
                Text(
                  widget.subtitle!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: widget.isDark
                            ? AppColors.darkTextHint
                            : AppColors.textHint,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Stale Projects Section ──────────────────────────────────────────

/// Section listing projects with `needs_action` or `stalled` health status.
///
/// Shows project name with colored health badge. Each row navigates to
/// the project detail page on tap. Shows "All projects healthy" when empty.
class _StaleProjectsSection extends ConsumerWidget {
  const _StaleProjectsSection({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthAsync = ref.watch(allProjectsHealthProvider);
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Icon(
              Icons.folder_off_rounded,
              size: 18,
              color: textSecondary,
            ),
            const SizedBox(width: Spacing.sm),
            Text(
              'Stale Projects',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.md),

        healthAsync.when(
          loading: () => const SizedBox(
            height: 40,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          error: (error, _) => Text(
            'Error: $error',
            style: const TextStyle(color: AppColors.overdue, fontSize: 13),
          ),
          data: (projects) {
            final stale = projects
                .where((p) =>
                    p.healthStatus == 'needs_action' ||
                    p.healthStatus == 'stalled')
                .toList();

            if (stale.isEmpty) {
              return Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: Spacing.sm),
                  Text(
                    'All projects healthy',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.success,
                        ),
                  ),
                ],
              );
            }

            return Column(
              children: stale.map((project) {
                return _StaleProjectRow(
                  project: project,
                  isDark: isDark,
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

/// A single stale project row with name and health badge.
class _StaleProjectRow extends StatelessWidget {
  const _StaleProjectRow({
    required this.project,
    required this.isDark,
  });

  final ProjectHealth project;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final isNeedsAction = project.healthStatus == 'needs_action';
    final badgeColor = isNeedsAction ? AppColors.overdue : AppColors.warning;
    final badgeText = isNeedsAction
        ? 'Needs next action'
        : 'Stalled (${project.stalledDays}d)';

    return InkWell(
      onTap: () => context.go('/projects/${project.projectId}'),
      borderRadius: BorderRadius.circular(Spacing.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: Spacing.sm,
          horizontal: Spacing.xs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                project.projectName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: textPrimary,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: Spacing.md),
            // Health badge (8px colored circle + colored text at 12px)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: Spacing.xs),
            Text(
              badgeText,
              style: TextStyle(
                fontSize: 12,
                color: badgeColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Streak Section ──────────────────────────────────────────────────

/// Streak counter section with flame icon, current streak, and best.
///
/// Shows large streak number with flame icon and "week streak" label.
/// If streak is 0, shows muted styling with "Start your streak!" copy.
/// Shows "Best: N weeks" below in muted text.
class _StreakSection extends ConsumerWidget {
  const _StreakSection({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final warmth = Theme.of(context).extension<WarmthTheme>()!;
    final streakAsync = ref.watch(reviewStreakProvider);
    final cardBg = isDark ? AppColors.darkSurface : AppColors.surface;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final textHint = isDark ? AppColors.darkTextHint : AppColors.textHint;

    return streakAsync.when(
      loading: () => const SizedBox(
        height: 80,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (error, _) => Text(
        'Error loading streak: $error',
        style: const TextStyle(color: AppColors.overdue, fontSize: 13),
      ),
      data: (streak) {
        final isActive = streak.current > 0;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            vertical: Spacing.xl,
            horizontal: Spacing.lg,
          ),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(warmth.cardRadius),
            boxShadow: warmth.cardShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,

                children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 32,
                    color: isActive
                        ? AppColors.warmAmber
                        : textHint,
                  ),
                  const SizedBox(width: Spacing.sm),
                  Text(
                    '${streak.current}',
                    style:
                        Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: isActive
                                  ? AppColors.warmAmber
                                  : textHint,
                              fontWeight: FontWeight.w700,
                            ),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                isActive ? 'week streak' : 'Start your streak!',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: textSecondary,
                    ),
              ),
              if (streak.best > 0) ...[
                const SizedBox(height: Spacing.xs),
                Text(
                  'Best: ${streak.best} weeks',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: textHint,
                      ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

// ── Last Review Summary Section ─────────────────────────────────────

/// Last review summary card showing stats from the most recent review.
///
/// Displays items processed, tasks created, projects reviewed, tasks moved,
/// and duration. Shows "No reviews completed yet" when no data.
class _LastReviewSection extends ConsumerWidget {
  const _LastReviewSection({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final warmth = Theme.of(context).extension<WarmthTheme>()!;
    final lastReviewAsync = ref.watch(lastCompletedReviewProvider);
    final cardBg = isDark ? AppColors.darkSurface : AppColors.surface;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final textHint = isDark ? AppColors.darkTextHint : AppColors.textHint;

    return lastReviewAsync.when(
      loading: () => const SizedBox(
        height: 120,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (error, _) => Text(
        'Error loading review: $error',
        style: const TextStyle(color: AppColors.overdue, fontSize: 13),
      ),
      data: (session) {
        if (session == null) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Spacing.xl),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(warmth.cardRadius),
              boxShadow: warmth.cardShadow,
            ),
            child: Column(
              children: [
                Icon(
                  Icons.rate_review_rounded,
                  size: 32,
                  color: textHint,
                ),
                const SizedBox(height: Spacing.sm),
                Text(
                  'No reviews completed yet',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: textSecondary,
                      ),
                ),
                const SizedBox(height: Spacing.xs),
                Text(
                  'Complete your first weekly review to see a summary here.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: textHint,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return _buildSummaryCard(
          context,
          session,
          warmth,
          cardBg,
          textPrimary,
          textSecondary,
          textHint,
        );
      },
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    ReviewSessionModel session,
    WarmthTheme warmth,
    Color cardBg,
    Color textPrimary,
    Color textSecondary,
    Color textHint,
  ) {
    final dateStr = session.completedAt != null
        ? DateFormat.yMMMd().format(session.completedAt!)
        : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(warmth.cardRadius),
        boxShadow: warmth.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title and date
          Row(
            children: [
              Text(
                'Last Review',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const Spacer(),
              Text(
                dateStr,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: textHint,
                    ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.md),

          // Stat rows
          _SummaryStatRow(
            label: 'Items processed',
            value: '${session.itemsProcessed}',
            isDark: isDark,
          ),
          _SummaryStatRow(
            label: 'Tasks created',
            value: '${session.tasksCreated}',
            isDark: isDark,
          ),
          _SummaryStatRow(
            label: 'Projects reviewed',
            value: '${session.projectsReviewed}',
            isDark: isDark,
          ),
          _SummaryStatRow(
            label: 'Tasks moved',
            value: '${session.tasksMoved}',
            isDark: isDark,
          ),
          _SummaryStatRow(
            label: 'Duration',
            value: _formatDuration(session.duration),
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

/// A single stat row in the last review summary card.
class _SummaryStatRow extends StatelessWidget {
  const _SummaryStatRow({
    required this.label,
    required this.value,
    required this.isDark,
  });

  final String label;
  final String value;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Helpers ─────────────────────────────────────────────────────────

/// Formats a Duration as a human-readable string (e.g., "12 min").
String _formatDuration(Duration d) {
  final minutes = d.inMinutes;
  if (minutes < 1) return '<1 min';
  return '$minutes min';
}
