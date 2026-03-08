import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';

/// Warm empty state for when engage filters hide all tasks.
///
/// Shows:
/// 1. Filter-off icon (warm amber, 48px)
/// 2. "No tasks match these filters" title
/// 3. Smart suggestion analyzing which filter change would reveal most results
/// 4. "Show all tasks" button to reset all filters
///
/// This is distinct from `EmptyStateView` (which shows when genuinely no
/// tasks exist). `FilteredEmptyState` appears only when
/// `filteredCount == 0 && unfilteredCount > 0`.
class FilteredEmptyState extends StatelessWidget {
  const FilteredEmptyState({
    required this.unfilteredTasks,
    required this.selectedEnergy,
    required this.timeThreshold,
    required this.includeNoEnergy,
    required this.includeUnestimated,
    required this.onShowAll,
    super.key,
  });

  final List<TaskModel> unfilteredTasks;
  final String? selectedEnergy;
  final int? timeThreshold;
  final bool includeNoEnergy;
  final bool includeUnestimated;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final suggestion = _computeSuggestion();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.filter_list_off_rounded,
              size: 48,
              color: AppColors.warmAmber.withValues(alpha: isDark ? 0.7 : 0.6),
            ),
            const SizedBox(height: Spacing.lg),
            Text(
              'No tasks match these filters',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              ),
            ),
            if (suggestion.isNotEmpty) ...[
              const SizedBox(height: Spacing.sm),
              Text(
                suggestion,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark ? AppColors.darkTextHint : AppColors.textHint,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: Spacing.xl),
            ElevatedButton(
              onPressed: onShowAll,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.warmAmber,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Show all tasks'),
            ),
          ],
        ),
      ),
    );
  }

  String _computeSuggestion() {
    final suggestions = <MapEntry<String, int>>[];

    if (selectedEnergy != null) {
      final count = unfilteredTasks.where(_passesTime).length;
      suggestions.add(MapEntry('Try showing all energy levels', count));
    }

    if (timeThreshold != null) {
      final count = unfilteredTasks.where(_passesEnergy).length;
      final nextUp = _nextTimeThreshold(timeThreshold!);
      final label = nextUp != null
          ? 'Try raising time to ${_fmtMin(nextUp)}'
          : 'Try removing the time filter';
      suggestions.add(MapEntry(label, count));
    }

    if (!includeNoEnergy) {
      final count = unfilteredTasks.where((t) => t.energyLevel == null && _passesTime(t)).length;
      suggestions.add(MapEntry('Try including tasks without energy levels', count));
    }

    if (!includeUnestimated) {
      final count = unfilteredTasks.where((t) => t.estimatedMinutes == null && _passesEnergy(t)).length;
      suggestions.add(MapEntry('Try including tasks without time estimates', count));
    }

    if (suggestions.isEmpty) return '';
    suggestions.sort((a, b) => b.value.compareTo(a.value));
    return suggestions.first.key;
  }

  bool _passesEnergy(TaskModel t) {
    if (selectedEnergy == null) return true;
    if (t.energyLevel == null) return includeNoEnergy;
    return t.energyLevel == selectedEnergy;
  }

  bool _passesTime(TaskModel t) {
    if (timeThreshold == null) return true;
    if (t.estimatedMinutes == null) return includeUnestimated;
    return t.estimatedMinutes! <= timeThreshold!;
  }

  static int? _nextTimeThreshold(int current) {
    const presets = [5, 15, 30, 60, 120];
    final idx = presets.indexOf(current);
    if (idx < 0 || idx >= presets.length - 1) return null;
    return presets[idx + 1];
  }

  static String _fmtMin(int m) => m >= 60 ? '${m ~/ 60}h' : '${m}m';
}
