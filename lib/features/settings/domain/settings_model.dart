/// Keys used in the settings key-value store.
abstract final class SettingsKeys {
  /// Theme mode preference: 'light', 'dark', or 'system'.
  static const String themeMode = 'theme_mode';

  /// Notification reminder offset: '15m', '30m', '1h', '2h', or 'morning'.
  static const String reminderOffset = 'reminder_offset';

  /// Display density preference: 'comfortable' or 'compact'.
  static const String densityMode = 'density_mode';

  /// Preferred day for weekly review: 'monday' through 'sunday'.
  /// Defaults to 'sunday'.
  static const String reviewDay = 'review_day';

  /// ISO date string of the last time a review notification was shown.
  static const String lastReviewNotified = 'last_review_notified';

  // ── Engage Filter Preferences (Phase 11) ───────────────────

  /// Active energy level filter: 'high', 'medium', 'low', or null (no filter).
  /// Device-local, persists across restarts, does NOT sync between devices.
  static const String energyFilter = 'energy_filter';

  /// Active time filter threshold in minutes: '5', '15', '30', '60', '120',
  /// or null (Any — no time filter). Stored as string for KV consistency.
  static const String timeFilterMinutes = 'time_filter_minutes';

  /// Whether tasks with no energy level pass through the energy filter.
  /// 'true' (default) or 'false'. When ON, null-energy tasks always show.
  static const String includeNoEnergy = 'include_no_energy';

  /// Whether tasks with no time estimate pass through the time filter.
  /// 'true' (default) or 'false'. When ON, unestimated tasks always show.
  static const String includeUnestimated = 'include_unestimated';
}
