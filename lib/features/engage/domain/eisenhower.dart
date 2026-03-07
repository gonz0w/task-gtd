import 'package:flutter/material.dart';

/// Eisenhower quadrant enum with GTD-friendly labels.
///
/// Maps to the four quadrants of the Eisenhower matrix:
///   - Q1: Important + Urgent → "Do First"
///   - Q2: Important + Not Urgent → "Schedule" (default)
///   - Q3: Not Important + Urgent → "Delegate"
///   - Q4: Not Important + Not Urgent → "Drop"
///
/// Progressive disclosure: Eisenhower ranking appears as sort order
/// in lists, NOT as a visible 2×2 matrix (UX-1 cognitive overload).
enum Eisenhower {
  doFirst(
    label: 'Do First',
    dbValue: 'q1',
    sortPriority: 0,
    icon: Icons.priority_high,
    color: Color(0xFFD4816B), // warm coral
  ),
  schedule(
    label: 'Schedule',
    dbValue: 'q2',
    sortPriority: 1,
    icon: Icons.event,
    color: Color(0xFF4A90D9), // warm blue (matches primary)
  ),
  delegate(
    label: 'Delegate',
    dbValue: 'q3',
    sortPriority: 2,
    icon: Icons.people_outline,
    color: Color(0xFFD4A76A), // warm amber/gold
  ),
  drop(
    label: 'Drop',
    dbValue: 'q4',
    sortPriority: 3,
    icon: Icons.delete_outline,
    color: Color(0xFFA09A94), // muted warm gray
  );

  const Eisenhower({
    required this.label,
    required this.dbValue,
    required this.sortPriority,
    required this.icon,
    required this.color,
  });

  /// GTD-friendly display label ("Do First", "Schedule", etc.).
  final String label;

  /// Database string value ("q1", "q2", "q3", "q4").
  final String dbValue;

  /// Sort priority (0 = highest, 3 = lowest).
  final int sortPriority;

  /// Material icon for this quadrant.
  final IconData icon;

  /// Subtle warm color for the quadrant indicator.
  final Color color;

  /// Returns the next quadrant in cycle order.
  ///
  /// doFirst → schedule → delegate → drop → doFirst
  Eisenhower get next {
    const values = Eisenhower.values;
    return values[(index + 1) % values.length];
  }

  /// Parses a DB value string to an [Eisenhower] quadrant.
  ///
  /// Returns [schedule] (Q2) when [value] is null or unrecognized,
  /// per the roadmap default: "Default quadrant assignment should be
  /// Q2 (Important, Not Urgent) to reduce decision fatigue."
  static Eisenhower fromString(String? value) {
    if (value == null) return Eisenhower.schedule;
    for (final q in Eisenhower.values) {
      if (q.dbValue == value) return q;
    }
    return Eisenhower.schedule;
  }
}
