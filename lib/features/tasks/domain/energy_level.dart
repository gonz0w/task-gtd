import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';

/// Energy level enum for GTD engage-time task filtering.
///
/// Represents the mental/physical energy required for a task:
///   - High: Deep work, creative tasks, complex problem solving
///   - Medium: Routine work, meetings, standard tasks
///   - Low: Administrative, filing, mindless tasks
///
/// Uses lightning bolt icon with warm gradient color coding:
/// hot coral (high) → warm amber (medium) → muted tan (low).
enum EnergyLevel {
  high(
    label: 'High Energy',
    shortLabel: 'High',
    dbValue: 'high',
    sortPriority: 0,
    icon: Icons.bolt_rounded,
    color: AppColors.energyHigh,
    darkColor: AppColors.darkEnergyHigh,
  ),
  medium(
    label: 'Medium',
    shortLabel: 'Med',
    dbValue: 'medium',
    sortPriority: 1,
    icon: Icons.bolt_rounded,
    color: AppColors.energyMedium,
    darkColor: AppColors.darkEnergyMedium,
  ),
  low(
    label: 'Low Energy',
    shortLabel: 'Low',
    dbValue: 'low',
    sortPriority: 2,
    icon: Icons.bolt_rounded,
    color: AppColors.energyLow,
    darkColor: AppColors.darkEnergyLow,
  );

  const EnergyLevel({
    required this.label,
    required this.shortLabel,
    required this.dbValue,
    required this.sortPriority,
    required this.icon,
    required this.color,
    required this.darkColor,
  });

  /// Full display label ("High Energy", "Medium", "Low Energy").
  final String label;

  /// Short display label for compact contexts ("High", "Med", "Low").
  final String shortLabel;

  /// Database string value ("high", "medium", "low").
  final String dbValue;

  /// Sort priority (0 = highest energy, 2 = lowest).
  final int sortPriority;

  /// Lightning bolt icon for all levels (color differentiates).
  final IconData icon;

  /// Light mode color.
  final Color color;

  /// Dark mode color.
  final Color darkColor;

  /// Returns the next energy level in cycle order.
  ///
  /// high → medium → low → null (cycles back via nullable wrapper).
  /// The task row inline cycling wraps around via nullable logic.
  EnergyLevel get next {
    const values = EnergyLevel.values;
    return values[(index + 1) % values.length];
  }

  /// Returns the effective color for the current brightness.
  Color effectiveColor(BuildContext context) {
    return AppColors.isDark(context) ? darkColor : color;
  }

  /// Parses a DB value string to an [EnergyLevel].
  ///
  /// Returns null when [value] is null or unrecognized —
  /// unlike Eisenhower which defaults to Q2, energy is truly optional.
  static EnergyLevel? fromString(String? value) {
    if (value == null) return null;
    for (final level in EnergyLevel.values) {
      if (level.dbValue == value) return level;
    }
    return null;
  }
}
