import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/engage/presentation/providers/engage_providers.dart';
import 'package:task_gtd/features/tasks/domain/energy_level.dart';

// ── Reset helper ───────────────────────────────────────────────────

/// Resets all engage filter state to defaults (no filter active).
void _resetAll(WidgetRef ref) {
  ref.read(selectedEnergyFilterProvider.notifier).clear();
  ref.read(selectedTimeFilterProvider.notifier).clear();
  ref.read(includeNoEnergyProvider.notifier).set(value: true);
  ref.read(includeUnestimatedProvider.notifier).set(value: true);
}

// ── EngageFilterBar (public) ───────────────────────────────────────

/// Reusable filter bar with energy chips, time slider, include-unset
/// toggles, filtered counter, show-all reset, and responsive collapse.
///
/// Used by both Context Views and Next Actions pages.
/// Collapses into an icon button with badge below 480px width.
class EngageFilterBar extends ConsumerWidget {
  const EngageFilterBar({
    required this.totalTaskCount,
    required this.filteredTaskCount,
    super.key,
  });

  /// Total tasks before filtering.
  final int totalTaskCount;

  /// Tasks after filtering.
  final int filteredTaskCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedEnergy = ref.watch(selectedEnergyFilterProvider);
    final selectedMinutes = ref.watch(selectedTimeFilterProvider);
    final includeNoEnergy = ref.watch(includeNoEnergyProvider);
    final includeUnestimated = ref.watch(includeUnestimatedProvider);

    final isAnyFilterActive = selectedEnergy != null ||
        selectedMinutes != null ||
        !includeNoEnergy ||
        !includeUnestimated;

    final isDark = AppColors.isDark(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 480) {
          return _CollapsedFilterButton(
            totalTaskCount: totalTaskCount,
            filteredTaskCount: filteredTaskCount,
          );
        }

        // Full inline layout.
        final dividerColor =
            isDark ? AppColors.darkDivider : AppColors.divider;

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.lg,
            vertical: Spacing.sm,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurface.withValues(alpha: 0.7)
                : AppColors.sidebarBackground.withValues(alpha: 0.5),
            border: Border(
              bottom: BorderSide(
                color: dividerColor,
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              // Energy section
              Expanded(
                flex: 3,
                child: _EnergyFilterSection(
                  selectedEnergy: selectedEnergy,
                  includeNoEnergy: includeNoEnergy,
                  isDark: isDark,
                  onSelectEnergy: (dbValue) {
                    ref
                        .read(selectedEnergyFilterProvider.notifier)
                        .select(dbValue);
                  },
                  onToggleIncludeNoEnergy: () {
                    ref.read(includeNoEnergyProvider.notifier).toggle();
                  },
                ),
              ),
              // Vertical divider
              Container(
                width: 1,
                height: 40,
                margin:
                    const EdgeInsets.symmetric(horizontal: Spacing.md),
                color: dividerColor.withValues(alpha: 0.5),
              ),
              // Time section
              Expanded(
                flex: 4,
                child: _TimeFilterSection(
                  selectedMinutes: selectedMinutes,
                  includeUnestimated: includeUnestimated,
                  isDark: isDark,
                  onSelectMinutes: (minutes) {
                    ref
                        .read(selectedTimeFilterProvider.notifier)
                        .select(minutes);
                  },
                  onToggleIncludeUnestimated: () {
                    ref
                        .read(includeUnestimatedProvider.notifier)
                        .toggle();
                  },
                ),
              ),
              // Counter + Reset (when active)
              if (isAnyFilterActive) ...[
                const SizedBox(width: Spacing.md),
                _FilterCounter(
                  filteredCount: filteredTaskCount,
                  totalCount: totalTaskCount,
                ),
                const SizedBox(width: Spacing.sm),
                _ShowAllButton(onPressed: () => _resetAll(ref)),
              ],
            ],
          ),
        );
      },
    );
  }
}

// ── _EnergyFilterSection ───────────────────────────────────────────

class _EnergyFilterSection extends StatelessWidget {
  const _EnergyFilterSection({
    required this.selectedEnergy,
    required this.includeNoEnergy,
    required this.isDark,
    required this.onSelectEnergy,
    required this.onToggleIncludeNoEnergy,
  });

  final String? selectedEnergy;
  final bool includeNoEnergy;
  final bool isDark;
  final ValueChanged<String?> onSelectEnergy;
  final VoidCallback onToggleIncludeNoEnergy;

  @override
  Widget build(BuildContext context) {
    final hintColor = isDark ? AppColors.darkTextHint : AppColors.textHint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Caption label
        Text(
          'ENERGY',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: hintColor,
          ),
        ),
        const SizedBox(height: Spacing.xs),
        // Energy chips row
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final level in EnergyLevel.values)
              Padding(
                padding: EdgeInsets.only(
                  right: level != EnergyLevel.values.last
                      ? Spacing.xs
                      : 0,
                ),
                child: _EnergyFilterChip(
                  level: level,
                  isSelected: selectedEnergy == level.dbValue,
                  isDark: isDark,
                  onTap: () => onSelectEnergy(level.dbValue),
                ),
              ),
          ],
        ),
        const SizedBox(height: Spacing.xs),
        // Include no-energy toggle
        _IncludeToggle(
          label: 'Include no-energy',
          value: includeNoEnergy,
          isDark: isDark,
          onChanged: onToggleIncludeNoEnergy,
        ),
      ],
    );
  }
}

// ── _EnergyFilterChip ──────────────────────────────────────────────

class _EnergyFilterChip extends StatelessWidget {
  const _EnergyFilterChip({
    required this.level,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  final EnergyLevel level;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isDark ? level.darkColor : level.color;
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
              ? color.withValues(alpha: 0.18)
              : Colors.transparent,
          border: Border.all(
            color: isSelected
                ? color.withValues(alpha: 0.5)
                : dividerColor,
          ),
          borderRadius: BorderRadius.circular(Spacing.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              level.icon,
              size: 14,
              color: isSelected
                  ? color
                  : (isDark
                      ? AppColors.darkTextHint
                      : AppColors.textHint),
            ),
            const SizedBox(width: Spacing.xs),
            Text(
              level.shortLabel,
              style: TextStyle(
                fontSize: 12,
                color: isSelected
                    ? color
                    : (isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary),
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── _TimeFilterSection ─────────────────────────────────────────────

class _TimeFilterSection extends StatelessWidget {
  const _TimeFilterSection({
    required this.selectedMinutes,
    required this.includeUnestimated,
    required this.isDark,
    required this.onSelectMinutes,
    required this.onToggleIncludeUnestimated,
  });

  final int? selectedMinutes;
  final bool includeUnestimated;
  final bool isDark;
  final ValueChanged<int?> onSelectMinutes;
  final VoidCallback onToggleIncludeUnestimated;

  /// Snap stop definitions: (minutes | null, label).
  static const _stops = [
    (5, '5m'),
    (15, '15m'),
    (30, '30m'),
    (60, '1h'),
    (120, '2h'),
  ];

  String _thresholdLabel(int? minutes) {
    if (minutes == null) return 'Any';
    for (final stop in _stops) {
      if (stop.$1 == minutes) return '≤ ${stop.$2}';
    }
    return '≤ ${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final hintColor = isDark ? AppColors.darkTextHint : AppColors.textHint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Caption + current threshold
        Row(
          children: [
            Text(
              'TIME',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
                color: hintColor,
              ),
            ),
            const SizedBox(width: Spacing.sm),
            Text(
              _thresholdLabel(selectedMinutes),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selectedMinutes != null
                    ? AppColors.warmAmber
                    : hintColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.xs),
        // Time slider
        _TimeSlider(
          selectedMinutes: selectedMinutes,
          isDark: isDark,
          onChanged: onSelectMinutes,
        ),
        const SizedBox(height: Spacing.xs),
        // Include unestimated toggle
        _IncludeToggle(
          label: 'Include unestimated',
          value: includeUnestimated,
          isDark: isDark,
          onChanged: onToggleIncludeUnestimated,
        ),
      ],
    );
  }
}

// ── _TimeSlider ────────────────────────────────────────────────────

class _TimeSlider extends StatelessWidget {
  const _TimeSlider({
    required this.selectedMinutes,
    required this.isDark,
    required this.onChanged,
  });

  final int? selectedMinutes;
  final bool isDark;
  final ValueChanged<int?> onChanged;

  /// Ordered stops: 5m, 15m, 30m, 1h, 2h, Any (null).
  static const _minuteStops = [5, 15, 30, 60, 120];
  static const _labels = ['5m', '15m', '30m', '1h', '2h', 'Any'];

  int _indexFromMinutes(int? minutes) {
    if (minutes == null) return 5;
    final idx = _minuteStops.indexOf(minutes);
    return idx >= 0 ? idx : 5;
  }

  int? _minutesFromIndex(int index) {
    if (index >= _minuteStops.length) return null;
    return _minuteStops[index];
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _indexFromMinutes(selectedMinutes);
    final hintColor = isDark ? AppColors.darkTextHint : AppColors.textHint;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.warmAmber,
            inactiveTrackColor: (isDark
                    ? AppColors.darkDivider
                    : AppColors.divider)
                .withValues(alpha: 0.8),
            thumbColor: AppColors.warmAmber,
            overlayColor: AppColors.warmAmber.withValues(alpha: 0.12),
            trackHeight: 3,
            thumbShape:
                const RoundSliderThumbShape(enabledThumbRadius: 7),
          ),
          child: Slider(
            value: currentIndex.toDouble(),
            max: 5,
            divisions: 5,
            onChanged: (value) {
              onChanged(_minutesFromIndex(value.round()));
            },
          ),
        ),
        // Tick labels
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _labels
                .map(
                  (label) => Text(
                    label,
                    style: TextStyle(fontSize: 9, color: hintColor),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

// ── _IncludeToggle ─────────────────────────────────────────────────

class _IncludeToggle extends StatelessWidget {
  const _IncludeToggle({
    required this.label,
    required this.value,
    required this.isDark,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final bool isDark;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final hintColor = isDark ? AppColors.darkTextHint : AppColors.textHint;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 28,
          height: 16,
          child: FittedBox(
            child: Switch(
              value: value,
              onChanged: (_) => onChanged(),
              activeThumbColor: AppColors.warmAmber,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ),
        const SizedBox(width: Spacing.xs),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: hintColor),
        ),
      ],
    );
  }
}

// ── _FilterCounter ─────────────────────────────────────────────────

class _FilterCounter extends StatelessWidget {
  const _FilterCounter({
    required this.filteredCount,
    required this.totalCount,
  });

  final int filteredCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final textColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Text(
        '$filteredCount of $totalCount shown',
        key: ValueKey('$filteredCount-$totalCount'),
        style: TextStyle(
          fontSize: 11,
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ── _ShowAllButton ─────────────────────────────────────────────────

class _ShowAllButton extends StatelessWidget {
  const _ShowAllButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.warmAmber,
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.sm,
          vertical: Spacing.xs,
        ),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
      child: const Text('Show all'),
    );
  }
}

// ── _CollapsedFilterButton ─────────────────────────────────────────

class _CollapsedFilterButton extends ConsumerWidget {
  const _CollapsedFilterButton({
    required this.totalTaskCount,
    required this.filteredTaskCount,
  });

  final int totalTaskCount;
  final int filteredTaskCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedEnergy = ref.watch(selectedEnergyFilterProvider);
    final selectedMinutes = ref.watch(selectedTimeFilterProvider);
    final includeNoEnergy = ref.watch(includeNoEnergyProvider);
    final includeUnestimated = ref.watch(includeUnestimatedProvider);

    var activeCount = 0;
    if (selectedEnergy != null) activeCount++;
    if (selectedMinutes != null) activeCount++;
    if (!includeNoEnergy) activeCount++;
    if (!includeUnestimated) activeCount++;

    final isDark = AppColors.isDark(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.sm,
        vertical: Spacing.xs,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface.withValues(alpha: 0.7)
            : AppColors.sidebarBackground.withValues(alpha: 0.5),
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkDivider : AppColors.divider,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: Icon(
                  Icons.tune_rounded,
                  color: activeCount > 0
                      ? AppColors.warmAmber
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary),
                  size: 20,
                ),
                tooltip: 'Filters',
                onPressed: () => _showFilterPopover(context, ref),
              ),
              if (activeCount > 0)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.warmAmber,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$activeCount',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (activeCount > 0) ...[
            const SizedBox(width: Spacing.xs),
            _FilterCounter(
              filteredCount: filteredTaskCount,
              totalCount: totalTaskCount,
            ),
            const Spacer(),
            _ShowAllButton(onPressed: () => _resetAll(ref)),
          ],
        ],
      ),
    );
  }

  void _showFilterPopover(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return _FilterPopoverDialog(
          totalTaskCount: totalTaskCount,
          filteredTaskCount: filteredTaskCount,
        );
      },
    );
  }
}

// ── _FilterPopoverDialog ───────────────────────────────────────────

class _FilterPopoverDialog extends ConsumerWidget {
  const _FilterPopoverDialog({
    required this.totalTaskCount,
    required this.filteredTaskCount,
  });

  final int totalTaskCount;
  final int filteredTaskCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedEnergy = ref.watch(selectedEnergyFilterProvider);
    final selectedMinutes = ref.watch(selectedTimeFilterProvider);
    final includeNoEnergy = ref.watch(includeNoEnergyProvider);
    final includeUnestimated = ref.watch(includeUnestimatedProvider);

    final isDark = AppColors.isDark(context);

    final isAnyFilterActive = selectedEnergy != null ||
        selectedMinutes != null ||
        !includeNoEnergy ||
        !includeUnestimated;

    return AlertDialog(
      title: Row(
        children: [
          const Expanded(child: Text('Filters')),
          if (isAnyFilterActive)
            TextButton(
              onPressed: () => _resetAll(ref),
              child: const Text('Reset all'),
            ),
        ],
      ),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Energy section
            _EnergyFilterSection(
              selectedEnergy: selectedEnergy,
              includeNoEnergy: includeNoEnergy,
              isDark: isDark,
              onSelectEnergy: (dbValue) {
                ref
                    .read(selectedEnergyFilterProvider.notifier)
                    .select(dbValue);
              },
              onToggleIncludeNoEnergy: () {
                ref.read(includeNoEnergyProvider.notifier).toggle();
              },
            ),
            const SizedBox(height: Spacing.md),
            Divider(
              color: isDark ? AppColors.darkDivider : AppColors.divider,
              height: 1,
            ),
            const SizedBox(height: Spacing.md),
            // Time section
            _TimeFilterSection(
              selectedMinutes: selectedMinutes,
              includeUnestimated: includeUnestimated,
              isDark: isDark,
              onSelectMinutes: (minutes) {
                ref
                    .read(selectedTimeFilterProvider.notifier)
                    .select(minutes);
              },
              onToggleIncludeUnestimated: () {
                ref
                    .read(includeUnestimatedProvider.notifier)
                    .toggle();
              },
            ),
            if (isAnyFilterActive) ...[
              const SizedBox(height: Spacing.md),
              _FilterCounter(
                filteredCount: filteredTaskCount,
                totalCount: totalTaskCount,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
