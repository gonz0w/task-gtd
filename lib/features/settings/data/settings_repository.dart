import 'package:flutter/material.dart';
import 'package:task_gtd/core/database/daos/settings_dao.dart';
import 'package:task_gtd/features/settings/domain/settings_model.dart';

/// Repository wrapping [SettingsDao] with typed accessors.
///
/// Converts between string storage and Flutter types (e.g., [ThemeMode]).
class SettingsRepository {
  SettingsRepository(this._dao);

  final SettingsDao _dao;

  // ── Theme Mode ─────────────────────────────────────────────

  /// Watches the current theme mode preference.
  ///
  /// Emits [ThemeMode.system] if no preference is stored yet.
  Stream<ThemeMode> watchThemeMode() {
    return _dao.watchValue(SettingsKeys.themeMode).map(_parseThemeMode);
  }

  /// Gets the current theme mode (one-shot).
  Future<ThemeMode> getThemeMode() async {
    final value = await _dao.getValue(SettingsKeys.themeMode);
    return _parseThemeMode(value);
  }

  /// Persists the selected [mode] to the settings store.
  Future<void> setThemeMode(ThemeMode mode) {
    return _dao.setValue(SettingsKeys.themeMode, _themeModeToString(mode));
  }

  ThemeMode _parseThemeMode(String? value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  String _themeModeToString(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }

  // ── Reminder Offset ────────────────────────────────────────

  /// Watches the user-configured reminder offset for due task notifications.
  ///
  /// Returns the stored offset duration, defaulting to 15 minutes.
  /// Possible values: 15m, 30m, 1h, 2h, or "morning" (8:00 AM on due date).
  Stream<Duration> watchReminderOffset() {
    return _dao
        .watchValue(SettingsKeys.reminderOffset)
        .map(_parseReminderOffset);
  }

  /// Gets the current reminder offset (one-shot).
  Future<Duration> getReminderOffset() async {
    final value = await _dao.getValue(SettingsKeys.reminderOffset);
    return _parseReminderOffset(value);
  }

  /// Persists the user's reminder offset selection.
  Future<void> setReminderOffset(Duration offset) {
    return _dao.setValue(
      SettingsKeys.reminderOffset,
      _reminderOffsetToString(offset),
    );
  }

  Duration _parseReminderOffset(String? value) {
    return switch (value) {
      '15m' => const Duration(minutes: 15),
      '30m' => const Duration(minutes: 30),
      '1h' => const Duration(hours: 1),
      '2h' => const Duration(hours: 2),
      'morning' => const Duration(hours: 8), // 8:00 AM offset from midnight
      _ => const Duration(minutes: 15), // Default
    };
  }

  String _reminderOffsetToString(Duration offset) {
    if (offset.inMinutes == 15) return '15m';
    if (offset.inMinutes == 30) return '30m';
    if (offset.inHours == 1) return '1h';
    if (offset.inHours == 2) return '2h';
    if (offset.inHours == 8) return 'morning';
    return '15m'; // Fallback
  }

  // ── Density Mode ─────────────────────────────────────────

  /// Watches the current density mode preference.
  ///
  /// Emits `'comfortable'` if no preference is stored yet.
  Stream<String> watchDensityMode() {
    return _dao.watchValue(SettingsKeys.densityMode).map(_parseDensityMode);
  }

  /// Gets the current density mode (one-shot).
  Future<String> getDensityMode() async {
    final value = await _dao.getValue(SettingsKeys.densityMode);
    return _parseDensityMode(value);
  }

  /// Persists the selected density [mode] to the settings store.
  Future<void> setDensityMode(String mode) {
    return _dao.setValue(SettingsKeys.densityMode, mode);
  }

  String _parseDensityMode(String? value) {
    return (value == 'compact') ? 'compact' : 'comfortable'; // Default comfortable
  }

  // ── Review Day ──────────────────────────────────────────────

  /// Watches the user's preferred review day.
  ///
  /// Emits `'sunday'` if no preference is stored yet.
  Stream<String> watchReviewDay() {
    return _dao
        .watchValue(SettingsKeys.reviewDay)
        .map(_parseReviewDay);
  }

  /// Gets the current review day (one-shot).
  Future<String> getReviewDay() async {
    final value = await _dao.getValue(SettingsKeys.reviewDay);
    return _parseReviewDay(value);
  }

  /// Persists the user's preferred review day.
  Future<void> setReviewDay(String day) {
    return _dao.setValue(SettingsKeys.reviewDay, day);
  }

  String _parseReviewDay(String? value) {
    const validDays = {
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    };
    return (value != null && validDays.contains(value)) ? value : 'sunday';
  }

  // ── Last Review Notified ────────────────────────────────────

  /// Gets the last date a review notification was shown.
  ///
  /// Returns `null` if no notification has been recorded.
  Future<DateTime?> getLastReviewNotified() async {
    final value = await _dao.getValue(SettingsKeys.lastReviewNotified);
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }

  /// Persists the date when a review notification was shown.
  Future<void> setLastReviewNotified(DateTime date) {
    return _dao.setValue(
      SettingsKeys.lastReviewNotified,
      date.toIso8601String(),
    );
  }

  // ── Energy Filter ──────────────────────────────────────────

  /// Watches the active energy level filter.
  ///
  /// Emits `null` when no filter is active (show all energy levels).
  /// Valid values: 'high', 'medium', 'low'.
  Stream<String?> watchEnergyFilter() {
    return _dao.watchValue(SettingsKeys.energyFilter).map(_parseEnergyFilter);
  }

  /// Gets the active energy level filter (one-shot).
  Future<String?> getEnergyFilter() async {
    final value = await _dao.getValue(SettingsKeys.energyFilter);
    return _parseEnergyFilter(value);
  }

  /// Persists the energy filter selection. Pass `null` to clear.
  Future<void> setEnergyFilter(String? level) {
    if (level == null) {
      return _dao.setValue(SettingsKeys.energyFilter, '');
    }
    return _dao.setValue(SettingsKeys.energyFilter, level);
  }

  String? _parseEnergyFilter(String? value) {
    if (value == null || value.isEmpty) return null;
    const valid = {'high', 'medium', 'low', 'none'};
    return valid.contains(value) ? value : null;
  }

  // ── Time Filter ────────────────────────────────────────────

  /// Watches the active time filter threshold in minutes.
  ///
  /// Emits `null` when no time filter is active ("Any").
  /// Valid values: 5, 15, 30, 60, 120.
  Stream<int?> watchTimeFilterMinutes() {
    return _dao
        .watchValue(SettingsKeys.timeFilterMinutes)
        .map(_parseTimeFilterMinutes);
  }

  /// Gets the active time filter threshold (one-shot).
  Future<int?> getTimeFilterMinutes() async {
    final value = await _dao.getValue(SettingsKeys.timeFilterMinutes);
    return _parseTimeFilterMinutes(value);
  }

  /// Persists the time filter threshold. Pass `null` to clear ("Any").
  Future<void> setTimeFilterMinutes(int? minutes) {
    if (minutes == null) {
      return _dao.setValue(SettingsKeys.timeFilterMinutes, '');
    }
    return _dao.setValue(SettingsKeys.timeFilterMinutes, minutes.toString());
  }

  int? _parseTimeFilterMinutes(String? value) {
    if (value == null || value.isEmpty) return null;
    final parsed = int.tryParse(value);
    if (parsed == null) return null;
    const valid = {5, 15, 30, 60, 120};
    return valid.contains(parsed) ? parsed : null;
  }

  // ── Include No-Energy Toggle ────────────────────────────────

  /// Watches whether null-energy tasks pass through the energy filter.
  ///
  /// Default: `true` (null-energy tasks always shown).
  Stream<bool> watchIncludeNoEnergy() {
    return _dao
        .watchValue(SettingsKeys.includeNoEnergy)
        .map(_parseBoolTrue);
  }

  /// Gets the include-no-energy setting (one-shot).
  Future<bool> getIncludeNoEnergy() async {
    final value = await _dao.getValue(SettingsKeys.includeNoEnergy);
    return _parseBoolTrue(value);
  }

  /// Persists the include-no-energy toggle.
  Future<void> setIncludeNoEnergy({required bool include}) {
    return _dao.setValue(
      SettingsKeys.includeNoEnergy,
      include.toString(),
    );
  }

  // ── Include Unestimated Toggle ──────────────────────────────

  /// Watches whether null-time tasks pass through the time filter.
  ///
  /// Default: `true` (unestimated tasks always shown).
  Stream<bool> watchIncludeUnestimated() {
    return _dao
        .watchValue(SettingsKeys.includeUnestimated)
        .map(_parseBoolTrue);
  }

  /// Gets the include-unestimated setting (one-shot).
  Future<bool> getIncludeUnestimated() async {
    final value = await _dao.getValue(SettingsKeys.includeUnestimated);
    return _parseBoolTrue(value);
  }

  /// Persists the include-unestimated toggle.
  Future<void> setIncludeUnestimated({required bool include}) {
    return _dao.setValue(
      SettingsKeys.includeUnestimated,
      include.toString(),
    );
  }

  /// Shared parser for boolean settings that default to `true`.
  bool _parseBoolTrue(String? value) {
    if (value == null || value.isEmpty) return true; // Default: true
    return value != 'false'; // Only explicit 'false' turns it off
  }
}
