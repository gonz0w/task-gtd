import 'package:drift/drift.dart';

/// Device-local settings key-value store.
///
/// Simple key-value table for app preferences (theme mode, etc.).
/// No CRDT columns — settings are device-local and don't sync.
class Settings extends Table {
  /// Setting key (e.g., 'theme_mode').
  TextColumn get key => text()();

  /// Setting value as string (e.g., 'dark', 'light', 'system').
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
