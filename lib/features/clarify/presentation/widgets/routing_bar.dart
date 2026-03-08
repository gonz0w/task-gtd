import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/clarify/presentation/providers/clarify_providers.dart';
import 'package:task_gtd/features/contexts/presentation/providers/context_providers.dart';
import 'package:task_gtd/features/projects/domain/project_model.dart';
import 'package:task_gtd/features/projects/presentation/providers/project_providers.dart';
import 'package:task_gtd/features/tasks/data/task_repository.dart';
import 'package:task_gtd/features/tasks/domain/energy_level.dart';

/// Single row of all GTD routing destinations.
///
/// Per CONTEXT.md locked decision: "Single row of all destinations — show
/// Next Action, Project, Someday, Reference, Waiting For, Trash all at once.
/// No two-step 'actionable?' gate."
///
/// After selecting a destination that requires a context (Next Action, Project,
/// Waiting For), an inline context picker appears below the routing bar.
class RoutingBar extends ConsumerStatefulWidget {
  const RoutingBar({
    required this.taskId,
    required this.onRouted,
    super.key,
  });

  /// The ID of the task being routed.
  final String taskId;

  /// Called after a task has been successfully routed.
  final VoidCallback onRouted;

  @override
  ConsumerState<RoutingBar> createState() => _RoutingBarState();
}

class _RoutingBarState extends ConsumerState<RoutingBar> {
  /// The currently selected destination (null = no selection yet).
  _RoutingDestination? _selectedDestination;

  /// For Project routing: the selected project ID.
  String? _selectedProjectId;

  /// For Waiting For: the person's name.
  final _waitingForController = TextEditingController();

  /// For Project search: the text controller.
  final _projectSearchController = TextEditingController();

  /// Optional energy level to set during routing.
  String? _selectedEnergyLevel;

  /// Optional time estimate to set during routing.
  int? _selectedEstimatedMinutes;

  @override
  void dispose() {
    _waitingForController.dispose();
    _projectSearchController.dispose();
    super.dispose();
  }

  void _selectDestination(_RoutingDestination dest) {
    setState(() {
      _selectedDestination = dest;
      _selectedProjectId = null;
      _projectSearchController.clear();
      _waitingForController.clear();
      _selectedEnergyLevel = null;
      _selectedEstimatedMinutes = null;
    });

    // Direct routing for destinations that don't require context
    switch (dest) {
      case _RoutingDestination.someday:
        _routeSomeday();
      case _RoutingDestination.reference:
        _routeReference();
      case _RoutingDestination.trash:
        _routeTrash();
      case _RoutingDestination.nextAction:
      case _RoutingDestination.project:
      case _RoutingDestination.waitingFor:
        break; // Show context picker / additional fields
  }
}

  Future<void> _routeSomeday() async {
    final notifier = ref.read(clarifyMutationsProvider.notifier);
    await notifier.routeToSomeday(widget.taskId);
    widget.onRouted();
  }

  Future<void> _routeReference() async {
    final notifier = ref.read(clarifyMutationsProvider.notifier);
    await notifier.routeToReference(widget.taskId);
    widget.onRouted();
  }

  Future<void> _routeTrash() async {
    final notifier = ref.read(clarifyMutationsProvider.notifier);
    await notifier.routeToTrash(widget.taskId);
    widget.onRouted();
  }

  Future<void> _routeWithContext(String contextId) async {
    final dest = _selectedDestination;
    if (dest == null) return;

    final notifier = ref.read(clarifyMutationsProvider.notifier);

    switch (dest) {
      case _RoutingDestination.nextAction:
        await notifier.routeToNextAction(widget.taskId, contextId);
      case _RoutingDestination.project:
        if (_selectedProjectId != null) {
          await notifier.routeToProject(
            widget.taskId,
            _selectedProjectId!,
            contextId,
          );
        }
      case _RoutingDestination.waitingFor:
        final person = _waitingForController.text.trim();
        if (person.isNotEmpty) {
          await notifier.routeToWaitingFor(widget.taskId, person);
        }
      case _RoutingDestination.someday:
      case _RoutingDestination.reference:
      case _RoutingDestination.trash:
        break;
    }

    // Apply energy/time if set during routing
    await _applyEnergyTime();

    widget.onRouted();
  }

  /// Applies optional energy level and time estimate to the task being routed.
  Future<void> _applyEnergyTime() async {
    if (_selectedEnergyLevel == null && _selectedEstimatedMinutes == null) {
      return;
    }

    final repo = ref.read(taskRepositoryProvider);
    final taskStream = repo.watchTaskById(widget.taskId);
    final task = await taskStream.first;
    if (task == null) return;

    await repo.updateTask(
      task.copyWith(
        energyLevel: _selectedEnergyLevel ?? task.energyLevel,
        estimatedMinutes: _selectedEstimatedMinutes ?? task.estimatedMinutes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Destination buttons row ─────────────────────
            Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              alignment: WrapAlignment.center,
              children: [
                _DestinationButton(
                  icon: Icons.bolt_rounded,
                  label: 'Next Action',
                  isSelected:
                      _selectedDestination == _RoutingDestination.nextAction,
                  onTap: () =>
                      _selectDestination(_RoutingDestination.nextAction),
                ),
                _DestinationButton(
                  icon: Icons.folder_rounded,
                  label: 'Project',
                  isSelected:
                      _selectedDestination == _RoutingDestination.project,
                  onTap: () =>
                      _selectDestination(_RoutingDestination.project),
                ),
                _DestinationButton(
                  icon: Icons.lightbulb_outline_rounded,
                  label: 'Someday',
                  isSelected:
                      _selectedDestination == _RoutingDestination.someday,
                  onTap: () =>
                      _selectDestination(_RoutingDestination.someday),
                ),
                _DestinationButton(
                  icon: Icons.bookmark_outline_rounded,
                  label: 'Reference',
                  isSelected:
                      _selectedDestination == _RoutingDestination.reference,
                  onTap: () =>
                      _selectDestination(_RoutingDestination.reference),
                ),
                _DestinationButton(
                  icon: Icons.hourglass_empty_rounded,
                  label: 'Waiting For',
                  isSelected:
                      _selectedDestination == _RoutingDestination.waitingFor,
                  onTap: () =>
                      _selectDestination(_RoutingDestination.waitingFor),
                ),
                _DestinationButton(
                  icon: Icons.delete_outline_rounded,
                  label: 'Trash',
                  isSelected:
                      _selectedDestination == _RoutingDestination.trash,
                  onTap: () =>
                      _selectDestination(_RoutingDestination.trash),
                ),
              ],
            ),

            // ── Project picker (if Project selected) ────────
            if (_selectedDestination == _RoutingDestination.project) ...[
              const SizedBox(height: Spacing.lg),
              _ProjectPicker(
                searchController: _projectSearchController,
                selectedProjectId: _selectedProjectId,
                onProjectSelected: (projectId) {
                  setState(() => _selectedProjectId = projectId);
                },
              ),
            ],

            // ── Waiting For person field ────────────────────
            if (_selectedDestination == _RoutingDestination.waitingFor) ...[
              const SizedBox(height: Spacing.lg),
              _WaitingForField(
                controller: _waitingForController,
                onSubmitted: () {
                  if (_waitingForController.text.trim().isNotEmpty) {
                    // Waiting For doesn't require context per plan
                    ref
                        .read(clarifyMutationsProvider.notifier)
                        .routeToWaitingFor(
                          widget.taskId,
                          _waitingForController.text.trim(),
                        );
                    widget.onRouted();
                  }
                },
              ),
            ],

            // ── Energy / Time chips (for actionable destinations) ─
            if (_showOrganizeFields) ...[
              const SizedBox(height: Spacing.md),
              _CompactEnergyChips(
                selectedLevel: _selectedEnergyLevel,
                onChanged: (level) =>
                    setState(() => _selectedEnergyLevel = level),
              ),
              const SizedBox(height: Spacing.sm),
              _CompactTimeChips(
                selectedMinutes: _selectedEstimatedMinutes,
                onChanged: (minutes) =>
                    setState(() => _selectedEstimatedMinutes = minutes),
              ),
            ],

            // ── Context picker (for actionable destinations) ─
            if (_needsContext) ...[
              const SizedBox(height: Spacing.lg),
              _ContextPicker(onContextSelected: _routeWithContext),
            ],
          ],
        ),
      ),
    );
  }

  /// Whether to show optional energy/time organize fields.
  ///
  /// Shown for actionable destinations (Next Action, Project) where
  /// the user is organizing the task for execution.
  bool get _showOrganizeFields {
    return _selectedDestination == _RoutingDestination.nextAction ||
        _selectedDestination == _RoutingDestination.project;
  }

  /// Whether the current destination requires a context picker.
  bool get _needsContext {
    if (_selectedDestination == _RoutingDestination.nextAction) {
      return true;
    }
    if (_selectedDestination == _RoutingDestination.project &&
        _selectedProjectId != null) {
      return true;
    }
    return false;
  }
}

/// GTD routing destinations.
enum _RoutingDestination {
  nextAction,
  project,
  someday,
  reference,
  waitingFor,
  trash,
}

/// A warm-toned outlined destination button.
class _DestinationButton extends StatelessWidget {
  const _DestinationButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: isSelected
            ? AppColors.primary
            : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
        side: BorderSide(
          color: isSelected
              ? AppColors.primary
              : (isDark ? AppColors.darkBorder : AppColors.border),
          width: isSelected ? 2 : 1,
        ),
        backgroundColor:
            isSelected ? AppColors.primary.withValues(alpha: 0.08) : null,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: Spacing.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

/// Autocomplete project picker for "Route to Project".
///
/// Type to search existing projects, or type a new name for
/// "Create '[name]'" option.
class _ProjectPicker extends ConsumerStatefulWidget {
  const _ProjectPicker({
    required this.searchController,
    required this.selectedProjectId,
    required this.onProjectSelected,
  });

  final TextEditingController searchController;
  final String? selectedProjectId;
  final ValueChanged<String> onProjectSelected;

  @override
  ConsumerState<_ProjectPicker> createState() => _ProjectPickerState();
}

class _ProjectPickerState extends ConsumerState<_ProjectPicker> {
  @override
  void initState() {
    super.initState();
    widget.searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    widget.searchController.removeListener(_onSearchChanged);
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {}); // Rebuild to filter project list
  }

  @override
  Widget build(BuildContext context) {
    final projectsAsync = ref.watch(projectListProvider);

    return projectsAsync.when(
      loading: () => const SizedBox(
        height: 48,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (projects) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: widget.searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search or create project...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: AppColors.isDark(context)
                        ? AppColors.darkBorder
                        : AppColors.border,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: Spacing.lg,
                  vertical: Spacing.md,
                ),
              ),
            ),
            const SizedBox(height: Spacing.sm),
            _ProjectList(
              projects: projects,
              searchQuery: widget.searchController.text,
              selectedProjectId: widget.selectedProjectId,
              onProjectSelected: widget.onProjectSelected,
              onProjectCreated: (name) async {
                final notifier =
                    ref.read(projectMutationsProvider.notifier);
                await notifier.addProject(name);
                // After creating, select the newly created project
                // It will appear in the list via reactive stream
              },
            ),
          ],
        );
      },
    );
  }
}

/// Filtered project list with optional "Create" option.
class _ProjectList extends StatelessWidget {
  const _ProjectList({
    required this.projects,
    required this.searchQuery,
    required this.selectedProjectId,
    required this.onProjectSelected,
    required this.onProjectCreated,
  });

  final List<ProjectModel> projects;
  final String searchQuery;
  final String? selectedProjectId;
  final ValueChanged<String> onProjectSelected;
  final ValueChanged<String> onProjectCreated;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final query = searchQuery.toLowerCase().trim();
    final filtered = query.isEmpty
        ? projects
        : projects
            .where((p) => p.name.toLowerCase().contains(query))
            .toList();

    final showCreate =
        query.isNotEmpty && !filtered.any((p) => p.name.toLowerCase() == query);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 200),
      child: ListView(
        shrinkWrap: true,
        children: [
          ...filtered.map((project) {
            final isSelected = project.id == selectedProjectId;
            return ListTile(
              dense: true,
              leading: Icon(
                Icons.folder_rounded,
                size: 18,
                color: isSelected
                    ? AppColors.primary
                    : (isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary),
              ),
              title: Text(
                project.name,
                style: TextStyle(
                  color: isSelected
                      ? AppColors.primary
                      : (isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary),
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              selected: isSelected,
              selectedTileColor: AppColors.primary.withValues(alpha: 0.08),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              onTap: () => onProjectSelected(project.id),
            );
          }),
          if (showCreate)
            ListTile(
              dense: true,
              leading: const Icon(
                Icons.add_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              title: Text(
                "Create '$searchQuery'",
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              onTap: () => onProjectCreated(searchQuery),
            ),
        ],
      ),
    );
  }
}

/// Text field for "Waiting For" person name.
class _WaitingForField extends StatelessWidget {
  const _WaitingForField({
    required this.controller,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Who are you waiting for?',
              prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: AppColors.isDark(context)
                      ? AppColors.darkBorder
                      : AppColors.border,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: Spacing.lg,
                vertical: Spacing.md,
              ),
            ),
            onSubmitted: (_) => onSubmitted(),
          ),
        ),
        const SizedBox(width: Spacing.sm),
        FilledButton(
          onPressed: onSubmitted,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.xl,
              vertical: Spacing.md,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text('Delegate'),
        ),
      ],
    );
  }
}

/// Compact energy level chips for the routing bar organize step.
class _CompactEnergyChips extends StatelessWidget {
  const _CompactEnergyChips({
    required this.selectedLevel,
    required this.onChanged,
  });

  final String? selectedLevel;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Row(
      children: [
        Icon(Icons.bolt_rounded,
            size: 14,
            color:
                isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
        const SizedBox(width: Spacing.xs),
        Text('Energy',
            style: TextStyle(
              fontSize: 12,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            )),
        const SizedBox(width: Spacing.sm),
        ...EnergyLevel.values.map((level) {
          final isSelected = selectedLevel == level.dbValue;
          final color = isDark ? level.darkColor : level.color;
          return Padding(
            padding: const EdgeInsets.only(right: Spacing.xs),
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => onChanged(isSelected ? null : level.dbValue),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: Spacing.sm, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withValues(alpha: 0.18)
                      : Colors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? color.withValues(alpha: 0.5)
                        : (isDark
                            ? AppColors.darkDivider
                            : AppColors.divider),
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(level.shortLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected
                          ? color
                          : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary),
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                    )),
              ),
            ),
          );
        }),
      ],
    );
  }
}

/// Compact time estimate chips for the routing bar organize step.
class _CompactTimeChips extends StatelessWidget {
  const _CompactTimeChips({
    required this.selectedMinutes,
    required this.onChanged,
  });

  final int? selectedMinutes;
  final ValueChanged<int?> onChanged;

  /// Wraps a time chip in a [Tooltip] only for the 2h preset.
  static Widget _wrapTimeChipTooltip({
    required int minutes,
    required Widget child,
  }) {
    if (minutes == 120) {
      return Tooltip(
        message: 'Tasks over 2 hours should be broken down further',
        child: child,
      );
    }
    return child;
  }

  static const _presets = [
    (5, '5m'),
    (15, '15m'),
    (30, '30m'),
    (60, '1h'),
    (120, '2h'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Row(
      children: [
        Icon(Icons.timer_outlined,
            size: 14,
            color:
                isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
        const SizedBox(width: Spacing.xs),
        Text('Time',
            style: TextStyle(
              fontSize: 12,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            )),
        const SizedBox(width: Spacing.sm),
        ..._presets.map((preset) {
          final isSelected = selectedMinutes == preset.$1;
          return Padding(
            padding: const EdgeInsets.only(right: Spacing.xs),
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => onChanged(isSelected ? null : preset.$1),
              child: _wrapTimeChipTooltip(
                minutes: preset.$1,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.sm, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : Colors.transparent,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.5)
                          : (isDark
                              ? AppColors.darkDivider
                              : AppColors.divider),
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(preset.$2,
                      style: TextStyle(
                        fontSize: 11,
                        color: isSelected
                            ? AppColors.primary
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.textSecondary),
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                      )),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

/// Inline context picker — required before routing actionable items.
///
/// Per CONTEXT.md: "Route with required minimum — after picking destination,
/// must assign at least a context before the item moves."
class _ContextPicker extends ConsumerWidget {
  const _ContextPicker({required this.onContextSelected});

  final ValueChanged<String> onContextSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final contextsAsync = ref.watch(contextListProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Assign a context:',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        contextsAsync.when(
          loading: () => const SizedBox(
            height: 40,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          error: (_, __) => const Text(
            'Could not load contexts',
            style: TextStyle(color: AppColors.overdue),
          ),
          data: (contexts) {
            if (contexts.isEmpty) {
              return Text(
                'No contexts yet. Create one in Settings > Contexts.',
                style: TextStyle(
                  color: isDark ? AppColors.darkTextHint : AppColors.textHint,
                  fontSize: 13,
                ),
              );
            }

            return Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: contexts.map((ctx) {
                return ActionChip(
                  avatar: const Icon(Icons.place_rounded, size: 16),
                  label: Text('@${ctx.name}'),
                  onPressed: () => onContextSelected(ctx.id),
                  backgroundColor:
                      isDark ? AppColors.darkSurface : AppColors.surface,
                  side: BorderSide(
                      color: isDark ? AppColors.darkBorder : AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
