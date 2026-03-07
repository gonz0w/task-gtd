import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/database/tables/settings_table.dart';

part 'settings_dao.g.dart';

/// Data access object for device-local settings (key-value store).
///
/// Simple get/set/watch operations on the settings table.
/// No CRDT — settings are device-local.
@DriftAccessor(tables: [Settings])
class SettingsDao extends DatabaseAccessor<TasksDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  /// Gets the value for a given [key], or `null` if not set.
  Future<String?> getValue(String key) async {
    final row = await (select(settings)
          ..where((s) => s.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  /// Sets the [value] for a given [key] (upsert).
  Future<void> setValue(String key, String value) {
    return into(settings).insertOnConflictUpdate(
      SettingsCompanion.insert(key: key, value: value),
    );
  }

  /// Watches the value for a given [key].
  ///
  /// Emits `null` if the key is not set. Emits the current value
  /// immediately and then on every change.
  Stream<String?> watchValue(String key) {
    return (select(settings)..where((s) => s.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.value);
  }
}
