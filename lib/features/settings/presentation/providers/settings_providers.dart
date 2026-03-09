import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/providers/database_provider.dart';
import 'package:task_gtd/features/settings/data/settings_repository.dart';

part 'settings_providers.g.dart';

/// Provides the [SettingsRepository] singleton.
@riverpod
SettingsRepository settingsRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  return SettingsRepository(db.settingsDao);
}

/// Watches the persisted theme mode preference.
///
/// Returns [ThemeMode.system] as default until a preference is stored.
/// Used by the App widget to drive `MaterialApp.themeMode`.
@riverpod
Stream<ThemeMode> themeMode(Ref ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchThemeMode();
}

/// Notifier for theme mode mutations.
///
/// Provides [setThemeMode] to persist the user's choice.
@riverpod
class ThemeModeMutations extends _$ThemeModeMutations {
  @override
  FutureOr<void> build() {
    // No state — mutations are fire-and-forget.
  }

  /// Persists the user's theme mode selection.
  Future<void> setThemeMode(ThemeMode mode) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setThemeMode(mode);
  }
}

/// Watches the persisted reminder offset preference.
///
/// Returns [Duration(minutes: 15)] as default until a preference is stored.
/// Used by the notification scheduler to determine when to fire reminders.
@riverpod
Stream<Duration> reminderOffset(Ref ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchReminderOffset();
}

/// Notifier for reminder offset mutations.
///
/// Provides [setReminderOffset] to persist the user's choice.
@riverpod
class ReminderOffsetMutations extends _$ReminderOffsetMutations {
  @override
  FutureOr<void> build() {
    // No state — mutations are fire-and-forget.
  }

  /// Persists the user's reminder offset selection.
  Future<void> setReminderOffset(Duration offset) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setReminderOffset(offset);
  }
}

/// Watches the persisted density mode preference.
///
/// Returns `'comfortable'` as default until a preference is stored.
/// Used by WarmthTheme to drive density tokens (list padding, gaps).
@riverpod
Stream<String> densityMode(Ref ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchDensityMode();
}

/// Notifier for density mode mutations.
///
/// Provides [setDensityMode] to persist the user's choice.
@riverpod
class DensityModeMutations extends _$DensityModeMutations {
  @override
  FutureOr<void> build() {
    // No state — mutations are fire-and-forget.
  }

  /// Persists the user's density mode selection.
  Future<void> setDensityMode(String mode) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setDensityMode(mode);
  }
}

/// Watches the persisted review day preference.
///
/// Returns `'sunday'` as default until a preference is stored.
/// Used by the Settings page to show/edit the review day.
@riverpod
Stream<String> settingsReviewDay(Ref ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchReviewDay();
}

/// Notifier for review day mutations.
///
/// Provides [setReviewDay] to persist the user's choice.
@riverpod
class ReviewDayMutations extends _$ReviewDayMutations {
  @override
  FutureOr<void> build() {
    // No state — mutations are fire-and-forget.
  }

  /// Persists the user's review day selection.
  Future<void> setReviewDay(String day) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setReviewDay(day);
  }
}

// ── Energy Filter ──────────────────────────────────────────

/// Watches the persisted energy filter preference.
///
/// Returns `null` (no filter active) as default until a preference is stored.
/// Used by engage providers to determine active energy filtering.
@riverpod
Stream<String?> energyFilter(Ref ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchEnergyFilter();
}

/// Notifier for energy filter mutations.
///
/// Provides [setEnergyFilter] to persist the user's selection.
@riverpod
class EnergyFilterMutations extends _$EnergyFilterMutations {
  @override
  FutureOr<void> build() {}

  /// Persists the energy filter. Pass `null` to clear.
  Future<void> setEnergyFilter(String? level) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setEnergyFilter(level);
  }
}

// ── Time Filter ────────────────────────────────────────────

/// Watches the persisted time filter threshold in minutes.
///
/// Returns `null` (no filter / "Any") as default until a preference is stored.
/// Used by engage providers to determine active time filtering.
@riverpod
Stream<int?> timeFilterMinutes(Ref ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchTimeFilterMinutes();
}

/// Notifier for time filter mutations.
///
/// Provides [setTimeFilterMinutes] to persist the user's selection.
@riverpod
class TimeFilterMutations extends _$TimeFilterMutations {
  @override
  FutureOr<void> build() {}

  /// Persists the time filter threshold. Pass `null` for "Any".
  Future<void> setTimeFilterMinutes(int? minutes) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setTimeFilterMinutes(minutes);
  }
}

// ── Include No-Energy Toggle ────────────────────────────────

/// Watches whether null-energy tasks pass through the energy filter.
///
/// Returns `true` (include) as default — tasks without energy always show.
@riverpod
Stream<bool> includeNoEnergy(Ref ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchIncludeNoEnergy();
}

/// Notifier for include-no-energy toggle mutations.
@riverpod
class IncludeNoEnergyMutations extends _$IncludeNoEnergyMutations {
  @override
  FutureOr<void> build() {}

  /// Persists the include-no-energy toggle value.
  Future<void> setIncludeNoEnergy({required bool include}) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setIncludeNoEnergy(include: include);
  }
}

// ── Include Unestimated Toggle ──────────────────────────────

/// Watches whether unestimated tasks pass through the time filter.
///
/// Returns `true` (include) as default — tasks without estimates always show.
@riverpod
Stream<bool> includeUnestimated(Ref ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchIncludeUnestimated();
}

/// Notifier for include-unestimated toggle mutations.
@riverpod
class IncludeUnestimatedMutations extends _$IncludeUnestimatedMutations {
  @override
  FutureOr<void> build() {}

  /// Persists the include-unestimated toggle value.
  Future<void> setIncludeUnestimated({required bool include}) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setIncludeUnestimated(include: include);
  }
}

// ── Default Energy Level ──────────────────────────────────

/// Watches the default energy level for new tasks.
///
/// Returns `null` (no default) until a preference is stored.
@riverpod
Stream<String?> defaultEnergyLevel(Ref ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchDefaultEnergyLevel();
}

/// Notifier for default energy level mutations.
@riverpod
class DefaultEnergyLevelMutations extends _$DefaultEnergyLevelMutations {
  @override
  FutureOr<void> build() {}

  /// Persists the default energy level. Pass `null` to clear.
  Future<void> setDefaultEnergyLevel(String? level) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setDefaultEnergyLevel(level);
  }
}

// ── Default Time Estimate ─────────────────────────────────

/// Watches the default time estimate for new tasks in minutes.
///
/// Returns `null` (no default) until a preference is stored.
@riverpod
Stream<int?> defaultTimeEstimate(Ref ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchDefaultTimeEstimate();
}

/// Notifier for default time estimate mutations.
@riverpod
class DefaultTimeEstimateMutations extends _$DefaultTimeEstimateMutations {
  @override
  FutureOr<void> build() {}

  /// Persists the default time estimate. Pass `null` for none.
  Future<void> setDefaultTimeEstimate(int? minutes) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setDefaultTimeEstimate(minutes);
  }
}

// ── Default Habit Grace Days ──────────────────────────────

/// Watches the default habit grace days.
///
/// Returns `1` as default until a preference is stored.
@riverpod
Stream<int> defaultHabitGraceDays(Ref ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchDefaultHabitGraceDays();
}

/// Notifier for default habit grace days mutations.
@riverpod
class DefaultHabitGraceDaysMutations
    extends _$DefaultHabitGraceDaysMutations {
  @override
  FutureOr<void> build() {}

  /// Persists the default habit grace days.
  Future<void> setDefaultHabitGraceDays(int days) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setDefaultHabitGraceDays(days);
  }
}

// ── Default Focus Duration ────────────────────────────────

/// Watches the default focus session duration in minutes.
///
/// Returns `25` as default until a preference is stored.
@riverpod
Stream<int> defaultFocusDuration(Ref ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchDefaultFocusDuration();
}

/// Notifier for default focus duration mutations.
@riverpod
class DefaultFocusDurationMutations
    extends _$DefaultFocusDurationMutations {
  @override
  FutureOr<void> build() {}

  /// Persists the default focus session duration.
  Future<void> setDefaultFocusDuration(int minutes) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setDefaultFocusDuration(minutes);
  }
}

// ── Focus Energy-Aware Filtering ──────────────────────────

/// Watches whether focus mode suggests tasks matching energy level.
///
/// Returns `true` (enabled) as default.
@riverpod
Stream<bool> focusEnergyAwareFiltering(Ref ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchFocusEnergyAwareFiltering();
}

/// Notifier for focus energy-aware filtering mutations.
@riverpod
class FocusEnergyAwareFilteringMutations
    extends _$FocusEnergyAwareFilteringMutations {
  @override
  FutureOr<void> build() {}

  /// Persists the focus energy-aware filtering toggle.
  Future<void> setFocusEnergyAwareFiltering({required bool enabled}) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setFocusEnergyAwareFiltering(enabled: enabled);
  }
}

// ── Sync Enabled (Settings) ─────────────────────────────────

/// Watches whether sync is enabled from settings store.
///
/// Returns `false` (disabled) as default.
@riverpod
Stream<bool> settingsSyncEnabled(Ref ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchSyncEnabled();
}

/// Notifier for sync enabled mutations.
@riverpod
class SyncEnabledMutations extends _$SyncEnabledMutations {
  @override
  FutureOr<void> build() {}

  /// Persists the sync enabled toggle.
  Future<void> setSyncEnabled({required bool enabled}) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setSyncEnabled(enabled: enabled);
  }
}
