import 'package:flutter/material.dart';
import 'package:task_gtd/core/database/daos/settings_dao.dart';
import 'package:task_gtd/features/settings/domain/settings_model.dart';

/// Repository wrapping [SettingsDao] with typed accessors.
///
/// Converts between string storage and Flutter types (e.g., [ThemeMode]).
class SettingsRepository {
  SettingsRepository(this._dao);

  final SettingsDao _dao;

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
}
