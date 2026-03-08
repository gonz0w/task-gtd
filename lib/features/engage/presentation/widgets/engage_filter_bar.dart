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
}

// ── EngageFilterBar (public) ───────────────────────────────────────

/// Reusable filter bar with energy chips, time slider, include-unset
/// toggles, filtered counter, show-all reset, and responsive collapse.
///
/// Collapses by default. A header row with filter icon + counter is
/// always visible; tapping expands/collapses the full filter controls.
/// Below 480px width, expansion opens a dialog instead of inline.
class EngageFilterBar extends ConsumerStatefulWidget {
  const EngageFilterBar({
    required this.totalTaskCount,
    required this.filteredTaskCount,
    super.key,
  });

  final int totalTaskCount;
  final int filteredTaskCount;

  @override
  ConsumerState<EngageFilterBar> createState() => _EngageFilterBarState();
}

class _EngageFilterBarState extends ConsumerState<EngageFilterBar> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final selectedEnergy = ref.watch(selectedEnergyFilterProvider);
    final selectedMinutes = ref.watch(selectedTimeFilterProvider);

    final isAnyFilterActive = selectedEnergy != null ||
        selectedMinutes != null;

    final isDark = AppColors.isDark(context);
    final dividerColor = isDark ? AppColors.darkDivider : AppColors.divider;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Always-visible header row ───────────────────────
        _FilterHeaderRow(
          isExpanded: _expanded,
          isAnyFilterActive: isAnyFilterActive,
          filteredCount: widget.filteredTaskCount,
          totalCount: widget.totalTaskCount,
          isDark: isDark,
          onToggleExpand: () {
            setState(() => _expanded = !_expanded);
          },
          onShowAll: () => _resetAll(ref),
        ),

        // ── Expandable filter body ──────────────────────────
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 480) {
                // Narrow: show a button to open dialog
                return _NarrowFilterBody(
                  totalTaskCount: widget.totalTaskCount,
                  filteredTaskCount: widget.filteredTaskCount,
                );
              }
              // Wide: inline filter controls
              return Container(
                padding: const EdgeInsets.fromLTRB(
                  Spacing.lg,
                  Spacing.xs,
                  Spacing.lg,
                  Spacing.xs,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurface.withValues(alpha: 0.7)
                      : AppColors.sidebarBackground.withValues(alpha: 0.5),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Energy section
                    Expanded(
                      flex: 3,
                      child: _EnergyFilterSection(
                        selectedEnergy: selectedEnergy,
                        isDark: isDark,
                        onSelectEnergy: (dbValue) {
                          ref
                              .read(selectedEnergyFilterProvider.notifier)
                              .select(dbValue);
                        },
                      ),
                    ),
                    // Vertical divider
                    Container(
                      width: 1,
                      height: 36,
                      margin: const EdgeInsets.symmetric(
                          horizontal: Spacing.md),
                      color: dividerColor.withValues(alpha: 0.5),
                    ),
                    // Time section
                    Expanded(
                      flex: 4,
                      child: _TimeFilterSection(
                        selectedMinutes: selectedMinutes,
                        isDark: isDark,
                        onSelectMinutes: (minutes) {
                          ref
                              .read(selectedTimeFilterProvider.notifier)
                              .select(minutes);
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          crossFadeState: _expanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
          sizeCurve: Curves.easeInOut,
        ),

        // Bottom divider
        Container(
          height: 0.5,
          color: dividerColor,
        ),
      ],
    );
  }
}

// ── _FilterHeaderRow ───────────────────────────────────────────────

/// Always-visible compact row: filter icon + counter + show-all.
class _FilterHeaderRow extends StatelessWidget {
  const _FilterHeaderRow({
    required this.isExpanded,
    required this.isAnyFilterActive,
    required this.filteredCount,
    required this.totalCount,
    required this.isDark,
    required this.onToggleExpand,
    required this.onShowAll,
  });

  final bool isExpanded;
  final bool isAnyFilterActive;
  final int filteredCount;
  final int totalCount;
  final bool isDark;
  final VoidCallback onToggleExpand;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final iconColor = isAnyFilterActive
        ? AppColors.warmAmber
        : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.sm,
        vertical: Spacing.xs,
      ),
      child: Row(
        children: [
          // Filter toggle button
          InkWell(
            borderRadius: BorderRadius.circular(Spacing.sm),
            onTap: onToggleExpand,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.xs,
                vertical: Spacing.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.tune_rounded,
                    size: 18,
                    color: iconColor,
                  ),
                  const SizedBox(width: Spacing.xs),
                  Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(width: 2),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.expand_more_rounded,
                      size: 16,
                      color: iconColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          // Counter + Show all (when filters active)
          if (isAnyFilterActive) ...[
            _FilterCounter(
              filteredCount: filteredCount,
              totalCount: totalCount,
            ),
            const SizedBox(width: Spacing.sm),
            _ShowAllButton(onPressed: onShowAll),
          ],
        ],
      ),
    );
  }
}

// ── _NarrowFilterBody ──────────────────────────────────────────────

/// Shown in expanded state below 480px — opens a dialog for full controls.
class _NarrowFilterBody extends ConsumerWidget {
  const _NarrowFilterBody({
    required this.totalTaskCount,
    required this.filteredTaskCount,
  });

  final int totalTaskCount;
  final int filteredTaskCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final hintColor = isDark ? AppColors.darkTextHint : AppColors.textHint;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.lg,
        vertical: Spacing.sm,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => _showFilterDialog(context),
          icon: Icon(Icons.tune_rounded, size: 16, color: hintColor),
          label: Text(
            'Open filter controls',
            style: TextStyle(fontSize: 12, color: hintColor),
          ),
        ),
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => _FilterPopoverDialog(
        totalTaskCount: totalTaskCount,
        filteredTaskCount: filteredTaskCount,
      ),
    );
  }
}

// ── _EnergyFilterSection ───────────────────────────────────────────

class _EnergyFilterSection extends StatelessWidget {
  const _EnergyFilterSection({
    required this.selectedEnergy,
    required this.isDark,
    required this.onSelectEnergy,
  });

  final String? selectedEnergy;
  final bool isDark;
  final ValueChanged<String?> onSelectEnergy;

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
        // Energy chips row: High / Med / Low / None
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final level in EnergyLevel.values)
              Padding(
                padding: const EdgeInsets.only(right: Spacing.xs),
                child: _EnergyFilterChip(
                  level: level,
                  isSelected: selectedEnergy == level.dbValue,
                  isDark: isDark,
                  onTap: () => onSelectEnergy(level.dbValue),
                ),
              ),
            // "None" chip for tasks with no energy set
            _NoneEnergyChip(
              isSelected: selectedEnergy == 'none',
              isDark: isDark,
              onTap: () => onSelectEnergy('none'),
            ),
          ],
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

// ── _NoneEnergyChip ────────────────────────────────────────────────

/// Chip for filtering to tasks with no energy level set.
class _NoneEnergyChip extends StatelessWidget {
  const _NoneEnergyChip({
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hintColor = isDark ? AppColors.darkTextHint : AppColors.textHint;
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
              ? hintColor.withValues(alpha: 0.15)
              : Colors.transparent,
          border: Border.all(
            color: isSelected
                ? hintColor.withValues(alpha: 0.5)
                : dividerColor,
          ),
          borderRadius: BorderRadius.circular(Spacing.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.remove_circle_outline_rounded,
              size: 14,
              color: hintColor,
            ),
            const SizedBox(width: Spacing.xs),
            Text(
              'None',
              style: TextStyle(
                fontSize: 12,
                color: isSelected
                    ? (isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary)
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
    required this.isDark,
    required this.onSelectMinutes,
  });

  final int? selectedMinutes;
  final bool isDark;
  final ValueChanged<int?> onSelectMinutes;

  /// Snap stop definitions: (minutes, label).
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

    final isDark = AppColors.isDark(context);

    final isAnyFilterActive = selectedEnergy != null ||
        selectedMinutes != null;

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
              isDark: isDark,
              onSelectEnergy: (dbValue) {
                ref
                    .read(selectedEnergyFilterProvider.notifier)
                    .select(dbValue);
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
              isDark: isDark,
              onSelectMinutes: (minutes) {
                ref
                    .read(selectedTimeFilterProvider.notifier)
                    .select(minutes);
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
