/// Keys used in the settings key-value store.
abstract final class SettingsKeys {
  /// Theme mode preference: 'light', 'dark', or 'system'.
  static const String themeMode = 'theme_mode';

  /// Notification reminder offset: '15m', '30m', '1h', '2h', or 'morning'.
  static const String reminderOffset = 'reminder_offset';

  /// Display density preference: 'comfortable' or 'compact'.
  static const String densityMode = 'density_mode';
}
