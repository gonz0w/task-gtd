/// Time-of-day tags for grouping habits in the list view.
enum TimeOfDayTag {
  /// No specific time — shown at the top of the list.
  anytime,

  /// Morning habits.
  morning,

  /// Afternoon habits.
  afternoon,

  /// Evening habits.
  evening;

  /// Parses a time-of-day string, defaulting to [anytime] for unknown values.
  static TimeOfDayTag fromString(String value) {
    return switch (value) {
      'anytime' => TimeOfDayTag.anytime,
      'morning' => TimeOfDayTag.morning,
      'afternoon' => TimeOfDayTag.afternoon,
      'evening' => TimeOfDayTag.evening,
      _ => TimeOfDayTag.anytime,
    };
  }

  /// Human-readable label for UI display.
  String get label => switch (this) {
        TimeOfDayTag.anytime => 'Anytime',
        TimeOfDayTag.morning => 'Morning',
        TimeOfDayTag.afternoon => 'Afternoon',
        TimeOfDayTag.evening => 'Evening',
      };

  /// Sort index for ordering sections (anytime first).
  int get sortIndex => switch (this) {
        TimeOfDayTag.anytime => 0,
        TimeOfDayTag.morning => 1,
        TimeOfDayTag.afternoon => 2,
        TimeOfDayTag.evening => 3,
      };
}
