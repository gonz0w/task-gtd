/// Supported habit frequencies.
enum HabitFrequency {
  /// Track every day.
  daily,

  /// Track Monday through Friday only.
  weekdays,

  /// Track with a weekly target count.
  weekly;

  /// Parses a frequency string, defaulting to [daily] for unknown values.
  static HabitFrequency fromString(String value) {
    return switch (value) {
      'daily' => HabitFrequency.daily,
      'weekdays' => HabitFrequency.weekdays,
      'weekly' => HabitFrequency.weekly,
      _ => HabitFrequency.daily,
    };
  }

  /// Human-readable label for UI display.
  String get label => switch (this) {
        HabitFrequency.daily => 'Daily',
        HabitFrequency.weekdays => 'Weekdays (Mon\u2013Fri)',
        HabitFrequency.weekly => 'Weekly',
      };
}
