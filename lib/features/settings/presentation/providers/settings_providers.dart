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
