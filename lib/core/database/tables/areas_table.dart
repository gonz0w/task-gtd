import 'package:drift/drift.dart';
import 'package:drift_crdt/drift_crdt.dart';

/// Areas of Responsibility table with CRDT metadata columns.
///
/// Areas group projects into broad categories (e.g., "Work", "Personal").
/// CrdtColumns mixin adds: isDeleted, hlc, nodeId, modified.
/// All primary keys are UUIDv7 text — never auto-increment.
class Areas extends Table with CrdtColumns {
  /// UUIDv7 primary key.
  TextColumn get id => text()();

  /// Area name (1-200 characters).
  TextColumn get name => text().withLength(min: 1, max: 200)();

  /// Sort order within the sidebar.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Timestamp when the area was created.
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
