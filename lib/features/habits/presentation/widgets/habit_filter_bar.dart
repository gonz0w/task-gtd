import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';

/// Completion status filter options for the habit list.
enum HabitFilterStatus {
  /// Show all habits.
  all,

  /// Show only completed habits.
  done,

  /// Show only incomplete habits.
  notDone;

  /// Human-readable label for UI display.
  String get label => switch (this) {
        HabitFilterStatus.all => 'All',
        HabitFilterStatus.done => 'Done',
        HabitFilterStatus.notDone => 'Not Done',
      };
}

/// Compact filter bar for the habit list with completion status filter.
///
/// Displays a row of ChoiceChips for All / Done / Not Done filtering.
/// Matches the compact styling from the EngageFilterBar pattern.
class HabitFilterBar extends StatelessWidget {
  const HabitFilterBar({
    required this.selectedFilter,
    required this.onFilterChanged,
    super.key,
  });

  /// The currently selected filter.
  final HabitFilterStatus selectedFilter;

  /// Called when the user selects a different filter.
  final ValueChanged<HabitFilterStatus> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final dividerColor = isDark ? AppColors.darkDivider : AppColors.divider;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.lg,
            vertical: Spacing.xs,
          ),
          child: Row(
            children: [
              Icon(
                Icons.filter_list_rounded,
                size: 16,
                color: selectedFilter != HabitFilterStatus.all
                    ? AppColors.warmAmber
                    : (isDark
                        ? AppColors.darkTextHint
                        : AppColors.textHint),
              ),
              const SizedBox(width: Spacing.sm),
              for (final filter in HabitFilterStatus.values)
                Padding(
                  padding: const EdgeInsets.only(right: Spacing.xs),
                  child: _FilterChip(
                    label: filter.label,
                    isSelected: selectedFilter == filter,
                    isDark: isDark,
                    onTap: () => onFilterChanged(filter),
                  ),
                ),
            ],
          ),
        ),
        Container(
          height: 0.5,
          color: dividerColor,
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dividerColor = isDark ? AppColors.darkDivider : AppColors.divider;

    return InkWell(
      borderRadius: BorderRadius.circular(Spacing.sm),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.sm + 2,
          vertical: Spacing.xs,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.warmAmber.withValues(alpha: 0.18)
              : Colors.transparent,
          border: Border.all(
            color: isSelected
                ? AppColors.warmAmber.withValues(alpha: 0.5)
                : dividerColor,
          ),
          borderRadius: BorderRadius.circular(Spacing.sm),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isSelected
                ? AppColors.warmAmber
                : (isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
