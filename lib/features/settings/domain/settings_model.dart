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

  // ── v1.2 Feature Defaults (Phase 14) ───────────────────────

  /// Default energy level for new tasks: 'high', 'medium', 'low', or ''
  /// (none — no pre-set). Default: '' (none).
  static const String defaultEnergyLevel = 'default_energy_level';

  /// Default time estimate for new tasks in minutes: '15', '30', '45',
  /// '60', '90', '120', or '' (none). Default: '' (none).
  static const String defaultTimeEstimate = 'default_time_estimate';

  /// Default habit grace days: '0', '1', or '2'. Default: '1'.
  static const String defaultHabitGraceDays = 'default_habit_grace_days';

  /// Default focus session duration in minutes: '15', '25', '45', '60',
  /// '120'. Default: '25'.
  static const String defaultFocusDuration = 'default_focus_duration';

  /// Whether focus mode suggests tasks matching current energy level.
  /// 'true' (default) or 'false'.
  static const String focusEnergyAwareFiltering =
      'focus_energy_aware_filtering';

  /// Last visited settings tab index: '0' through '3'. Default: '0'.
  /// UI state only — no watch needed.
  static const String lastSettingsTab = 'last_settings_tab';

  // ── Sync Settings (Phase 14-02) ────────────────────────────

  /// Whether sync is enabled: 'true' or 'false'.
  /// Default: 'false' (sync must be explicitly enabled).
  static const String syncEnabled = 'sync_enabled';

  /// User-selected sync directory path, or '' for auto-detect.
  /// Default: '' (platform auto-detection: iCloud Drive / XDG).
  static const String syncDirectoryPath = 'sync_directory_path';

  /// JSON string storing last 5 sync events for history display.
  /// Default: '[]'.
  static const String syncHistory = 'sync_history';
}

/// A single sync history entry for display in the Sync tab.
class SyncHistoryEntry {
  SyncHistoryEntry({
    required this.time,
    required this.outcome,
    required this.itemCount,
  });

  factory SyncHistoryEntry.fromJson(Map<String, dynamic> json) {
    // Safely parse time, tolerating missing or malformed values.
    final dynamic rawTime = json['time'];
    DateTime parsedTime;
    if (rawTime is String) {
      try {
        parsedTime = DateTime.parse(rawTime);
      } on FormatException {
        parsedTime = DateTime.fromMillisecondsSinceEpoch(0);
      }
    } else if (rawTime is int) {
      parsedTime = DateTime.fromMillisecondsSinceEpoch(rawTime);
    } else {
      parsedTime = DateTime.fromMillisecondsSinceEpoch(0);
    }

    return SyncHistoryEntry(
      time: parsedTime,
      outcome: json['outcome'] as String? ?? '',
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
    );
  }

  final DateTime time;
  final String outcome;
  final int itemCount;

  Map<String, dynamic> toJson() => {
        'time': time.toIso8601String(),
        'outcome': outcome,
        'itemCount': itemCount,
      };
}
