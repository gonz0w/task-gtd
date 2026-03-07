import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/areas/domain/area_model.dart';
import 'package:task_gtd/features/areas/presentation/providers/area_providers.dart';
import 'package:task_gtd/features/projects/presentation/providers/project_providers.dart';

/// Area dashboard page showing project progress overview.
///
/// Route: `/areas/:areaId`
///
/// Per CONTEXT.md: "summary view with project progress bars, total task
/// counts, overdue items across all projects in the area. Status report feel."
///
/// Layout:
///   - Area header: area name (editable), total task count, total overdue
///   - Grid/list of project summary cards with:
///     - Project name
///     - Progress bar (thin, same style as sidebar)
///     - Task count: "4/7 complete"
///     - Next Action task title (truncated)
///   - Tap a project card → navigate to `/projects/:projectId`
///   - Empty state: "No projects in this area yet."
class AreaDashboardPage extends ConsumerStatefulWidget {
  const AreaDashboardPage({required this.areaId, super.key});

  final String areaId;

  @override
  ConsumerState<AreaDashboardPage> createState() =>
      _AreaDashboardPageState();
}

class _AreaDashboardPageState extends ConsumerState<AreaDashboardPage> {
  bool _isEditingName = false;
  bool _hasAnimated = false;
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void didUpdateWidget(AreaDashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.areaId != widget.areaId) {
      _hasAnimated = false;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _startEditingName(String currentName) {
    _nameController.text = currentName;
    setState(() => _isEditingName = true);
  }

  void _saveName() {
    final newName = _nameController.text.trim();
    if (newName.isNotEmpty) {
      final areaData =
          ref.read(areaWithProjectsProvider(widget.areaId)).value;
      if (areaData?.area != null) {
        ref.read(areaMutationsProvider.notifier).updateArea(
              AreaModel(
                id: areaData!.area!.id,
                name: newName,
                sortOrder: areaData.area!.sortOrder,
                createdAt: areaData.area!.createdAt,
              ),
            );
      }
    }
    setState(() => _isEditingName = false);
  }

  @override
  Widget build(BuildContext context) {
    final areaAsync =
        ref.watch(areaWithProjectsProvider(widget.areaId));
    final theme = Theme.of(context);

    return areaAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text('Error: $e',
            style: const TextStyle(color: AppColors.textSecondary)),
      ),
      data: (areaData) {
        if (areaData.area == null) {
          return const Center(
            child: Text('Area not found',
                style: TextStyle(color: AppColors.textSecondary)),
          );
        }

        final area = areaData.area!;
        final projects = areaData.projects;

        return Column(
          children: [
            // ── Area Header ─────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.xl, Spacing.xl, Spacing.xl, Spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Area name (editable)
                  if (_isEditingName)
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _nameController,
                            autofocus: true,
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              isDense: true,
                            ),
                            onSubmitted: (_) => _saveName(),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.check_rounded,
                              color: AppColors.primary),
                          onPressed: _saveName,
                          iconSize: 20,
                        ),
                      ],
                    )
                  else
                    GestureDetector(
                      onTap: () => _startEditingName(area.name),
                      child: Text(
                        area.name,
                        style:
                            theme.textTheme.headlineSmall?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                  const SizedBox(height: Spacing.xs),

                  // Summary stats
                  Text(
                    '${projects.length} project${projects.length == 1 ? '' : 's'}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: AppColors.divider),

            // ── Project Cards ───────────────────────────────
            Expanded(
              child: projects.isEmpty
                  ? const _AreaEmptyState()
                  : Builder(
                      builder: (context) {
                        final shouldAnimate = !_hasAnimated;
                        if (shouldAnimate) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) _hasAnimated = true;
                          });
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.all(Spacing.lg),
                          itemCount: projects.length,
                          itemBuilder: (context, index) {
                            final card = _ProjectSummaryCard(
                              projectId: projects[index].id,
                              projectName: projects[index].name,
                            );

                            if (shouldAnimate && index < 10) {
                              return card
                                  .animate()
                                  .fadeIn(
                                    duration: 250.ms,
                                    curve: Curves.easeOut,
                                    delay: (index * 55).ms,
                                  )
                                  .slideY(
                                    begin: 0.15,
                                    end: 0,
                                    duration: 250.ms,
                                    curve: Curves.easeOut,
                                    delay: (index * 55).ms,
                                  );
                            }
                            return card;
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// Project summary card in the area dashboard.
///
/// Shows project name, progress bar, task count, and next action title.
/// Tapping navigates to the project detail page.
class _ProjectSummaryCard extends ConsumerWidget {
  const _ProjectSummaryCard({
    required this.projectId,
    required this.projectName,
  });

  final String projectId;
  final String projectName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(projectProgressProvider(projectId));
    final nextActionAsync =
        ref.watch(projectNextActionProvider(projectId));
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: AppColors.divider.withValues(alpha: 0.5),
        ),
      ),
      margin: const EdgeInsets.only(bottom: Spacing.md),
      child: InkWell(
        onTap: () => context.go('/projects/$projectId'),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Project name
              Text(
                projectName,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: Spacing.sm),

              // Progress bar + count
              progressAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (progress) {
                  final ratio = progress.total > 0
                      ? progress.completed / progress.total
                      : 0.0;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: ratio,
                          backgroundColor: AppColors.divider
                              .withValues(alpha: 0.5),
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(
                            AppColors.success,
                          ),
                          minHeight: 4,
                        ),
                      ),
                      const SizedBox(height: Spacing.xs),
                      Text(
                        '${progress.completed}/${progress.total} complete',
                        style:
                            theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: Spacing.sm),

              // Next Action
              nextActionAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (nextAction) {
                  if (nextAction == null) {
                    return Text(
                      'No next action',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textHint,
                        fontStyle: FontStyle.italic,
                      ),
                    );
                  }

                  return Row(
                    children: [
                      const Text('⚡', style: TextStyle(fontSize: 12)),
                      const SizedBox(width: Spacing.xs),
                      Expanded(
                        child: Text(
                          nextAction.title,
                          style:
                              theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Empty state for area with no projects.
class _AreaEmptyState extends StatelessWidget {
  const _AreaEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.dashboard_outlined,
            size: 48,
            color: AppColors.textHint.withValues(alpha: 0.5),
          ),
          const SizedBox(height: Spacing.lg),
          Text(
            'No projects in this area yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}
