import 'dart:convert';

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

  // ── Default Energy Level ──────────────────────────────────

  /// Watches the default energy level for new tasks.
  ///
  /// Emits `null` when no default is set (none).
  /// Valid values: 'high', 'medium', 'low'.
  Stream<String?> watchDefaultEnergyLevel() {
    return _dao
        .watchValue(SettingsKeys.defaultEnergyLevel)
        .map(_parseDefaultEnergyLevel);
  }

  /// Gets the default energy level (one-shot).
  Future<String?> getDefaultEnergyLevel() async {
    final value = await _dao.getValue(SettingsKeys.defaultEnergyLevel);
    return _parseDefaultEnergyLevel(value);
  }

  /// Persists the default energy level. Pass `null` to clear (none).
  Future<void> setDefaultEnergyLevel(String? level) {
    return _dao.setValue(
      SettingsKeys.defaultEnergyLevel,
      level ?? '',
    );
  }

  String? _parseDefaultEnergyLevel(String? value) {
    if (value == null || value.isEmpty) return null;
    const valid = {'high', 'medium', 'low'};
    return valid.contains(value) ? value : null;
  }

  // ── Default Time Estimate ─────────────────────────────────

  /// Watches the default time estimate for new tasks in minutes.
  ///
  /// Emits `null` when no default is set (none).
  /// Valid values: 15, 30, 45, 60, 90, 120.
  Stream<int?> watchDefaultTimeEstimate() {
    return _dao
        .watchValue(SettingsKeys.defaultTimeEstimate)
        .map(_parseDefaultTimeEstimate);
  }

  /// Gets the default time estimate (one-shot).
  Future<int?> getDefaultTimeEstimate() async {
    final value = await _dao.getValue(SettingsKeys.defaultTimeEstimate);
    return _parseDefaultTimeEstimate(value);
  }

  /// Persists the default time estimate. Pass `null` to clear (none).
  Future<void> setDefaultTimeEstimate(int? minutes) {
    return _dao.setValue(
      SettingsKeys.defaultTimeEstimate,
      minutes?.toString() ?? '',
    );
  }

  int? _parseDefaultTimeEstimate(String? value) {
    if (value == null || value.isEmpty) return null;
    final parsed = int.tryParse(value);
    if (parsed == null) return null;
    const valid = {15, 30, 45, 60, 90, 120};
    return valid.contains(parsed) ? parsed : null;
  }

  // ── Default Habit Grace Days ──────────────────────────────

  /// Watches the default habit grace days.
  ///
  /// Emits `1` as default. Valid values: 0, 1, 2.
  Stream<int> watchDefaultHabitGraceDays() {
    return _dao
        .watchValue(SettingsKeys.defaultHabitGraceDays)
        .map(_parseDefaultHabitGraceDays);
  }

  /// Gets the default habit grace days (one-shot).
  Future<int> getDefaultHabitGraceDays() async {
    final value = await _dao.getValue(SettingsKeys.defaultHabitGraceDays);
    return _parseDefaultHabitGraceDays(value);
  }

  /// Persists the default habit grace days.
  ///
  /// Clamps to valid range [0, 2] before persisting.
  Future<void> setDefaultHabitGraceDays(int days) {
    final clamped = (days >= 0 && days <= 2) ? days : 1;
    return _dao.setValue(
      SettingsKeys.defaultHabitGraceDays,
      clamped.toString(),
    );
  }

  int _parseDefaultHabitGraceDays(String? value) {
    if (value == null || value.isEmpty) return 1; // Default: 1
    final parsed = int.tryParse(value);
    if (parsed == null) return 1;
    return (parsed >= 0 && parsed <= 2) ? parsed : 1;
  }

  // ── Default Focus Duration ────────────────────────────────

  /// Watches the default focus session duration in minutes.
  ///
  /// Emits `25` as default. Valid values: 15, 25, 45, 60, 120.
  Stream<int> watchDefaultFocusDuration() {
    return _dao
        .watchValue(SettingsKeys.defaultFocusDuration)
        .map(_parseDefaultFocusDuration);
  }

  /// Gets the default focus duration (one-shot).
  Future<int> getDefaultFocusDuration() async {
    final value = await _dao.getValue(SettingsKeys.defaultFocusDuration);
    return _parseDefaultFocusDuration(value);
  }

  /// Persists the default focus session duration.
  ///
  /// Validates against allowed presets; falls back to 25 if invalid.
  Future<void> setDefaultFocusDuration(int minutes) {
    const valid = {15, 25, 45, 60, 120};
    final toStore = valid.contains(minutes) ? minutes : 25;
    return _dao.setValue(
      SettingsKeys.defaultFocusDuration,
      toStore.toString(),
    );
  }

  int _parseDefaultFocusDuration(String? value) {
    if (value == null || value.isEmpty) return 25; // Default: 25
    final parsed = int.tryParse(value);
    if (parsed == null) return 25;
    const valid = {15, 25, 45, 60, 120};
    return valid.contains(parsed) ? parsed : 25;
  }

  // ── Focus Energy-Aware Filtering ──────────────────────────

  /// Watches whether focus mode suggests tasks matching energy level.
  ///
  /// Default: `true` (energy-aware filtering enabled).
  Stream<bool> watchFocusEnergyAwareFiltering() {
    return _dao
        .watchValue(SettingsKeys.focusEnergyAwareFiltering)
        .map(_parseBoolTrue);
  }

  /// Gets the focus energy-aware filtering setting (one-shot).
  Future<bool> getFocusEnergyAwareFiltering() async {
    final value =
        await _dao.getValue(SettingsKeys.focusEnergyAwareFiltering);
    return _parseBoolTrue(value);
  }

  /// Persists the focus energy-aware filtering toggle.
  Future<void> setFocusEnergyAwareFiltering({required bool enabled}) {
    return _dao.setValue(
      SettingsKeys.focusEnergyAwareFiltering,
      enabled.toString(),
    );
  }

  // ── Last Settings Tab ─────────────────────────────────────

  /// Gets the last visited settings tab index (one-shot).
  ///
  /// Returns `null` if no tab has been stored yet.
  /// No watch needed — UI state only, read once on page open.
  Future<int?> getLastSettingsTab() async {
    final value = await _dao.getValue(SettingsKeys.lastSettingsTab);
    if (value == null || value.isEmpty) return null;
    final parsed = int.tryParse(value);
    if (parsed == null) return null;
    return (parsed >= 0 && parsed <= 3) ? parsed : null;
  }

  /// Persists the last visited settings tab index.
  Future<void> setLastSettingsTab(int index) {
    return _dao.setValue(
      SettingsKeys.lastSettingsTab,
      index.toString(),
    );
  }

  // ── Sync Enabled ──────────────────────────────────────────

  /// Watches whether sync is enabled.
  ///
  /// Default: `false` (sync must be explicitly enabled).
  Stream<bool> watchSyncEnabled() {
    return _dao
        .watchValue(SettingsKeys.syncEnabled)
        .map(_parseBoolFalse);
  }

  /// Gets whether sync is enabled (one-shot).
  Future<bool> getSyncEnabled() async {
    final value = await _dao.getValue(SettingsKeys.syncEnabled);
    return _parseBoolFalse(value);
  }

  /// Persists the sync enabled toggle.
  Future<void> setSyncEnabled({required bool enabled}) {
    return _dao.setValue(
      SettingsKeys.syncEnabled,
      enabled.toString(),
    );
  }

  // ── Sync Directory Path ───────────────────────────────────

  /// Gets the user-selected sync directory path (one-shot).
  ///
  /// Returns `null` if no path is set (auto-detect).
  Future<String?> getSyncDirectoryPath() async {
    final value = await _dao.getValue(SettingsKeys.syncDirectoryPath);
    if (value == null || value.isEmpty) return null;
    return value;
  }

  /// Persists the user-selected sync directory path.
  Future<void> setSyncDirectoryPath(String path) {
    return _dao.setValue(SettingsKeys.syncDirectoryPath, path);
  }

  // ── Sync History ──────────────────────────────────────────

  /// Gets the sync history entries (one-shot).
  ///
  /// Returns an empty list if no history is stored.
  Future<List<SyncHistoryEntry>> getSyncHistory() async {
    final value = await _dao.getValue(SettingsKeys.syncHistory);
    if (value == null || value.isEmpty || value == '[]') return [];
    try {
      final list = jsonDecode(value) as List<dynamic>;
      return list
          .map((e) => SyncHistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Adds a sync history entry, keeping only the last 5.
  Future<void> addSyncHistoryEntry(SyncHistoryEntry entry) async {
    final entries = await getSyncHistory();
    entries.insert(0, entry);
    final capped = entries.take(5).toList();
    final json = jsonEncode(capped.map((e) => e.toJson()).toList());
    return _dao.setValue(SettingsKeys.syncHistory, json);
  }

  /// Shared parser for boolean settings that default to `false`.
  bool _parseBoolFalse(String? value) {
    if (value == null || value.isEmpty) return false; // Default: false
    return value == 'true'; // Only explicit 'true' turns it on
  }
}
