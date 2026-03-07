import 'package:drift/drift.dart';
import 'package:drift_crdt/drift_crdt.dart';

/// Tags table with CRDT metadata columns.
///
/// Tags are user-managed labels with optional colors for filtering.
/// CrdtColumns mixin adds: isDeleted, hlc, nodeId, modified.
/// All primary keys are UUIDv7 text — never auto-increment.
class Tags extends Table with CrdtColumns {
  /// UUIDv7 primary key.
  TextColumn get id => text()();

  /// Tag name (1-100 characters).
  TextColumn get name => text().withLength(min: 1, max: 100)();

  /// Optional hex color string for display (e.g., "#FF5733").
  TextColumn get color => text().nullable()();

  /// Sort order within tag lists.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Timestamp when the tag was created.
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
