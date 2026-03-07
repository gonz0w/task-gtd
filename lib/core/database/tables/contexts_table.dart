import 'package:drift/drift.dart';
import 'package:drift_crdt/drift_crdt.dart';

/// GTD Contexts table with CRDT metadata columns.
///
/// Contexts represent situations where tasks can be done
/// (e.g., "@computer", "@home", "@errands").
/// CrdtColumns mixin adds: isDeleted, hlc, nodeId, modified.
/// All primary keys are UUIDv7 text — never auto-increment.
class Contexts extends Table with CrdtColumns {
  /// UUIDv7 primary key.
  TextColumn get id => text()();

  /// Context name (1-100 characters), e.g., "@computer", "@home".
  TextColumn get name => text().withLength(min: 1, max: 100)();

  /// Optional icon name for display.
  TextColumn get icon => text().nullable()();

  /// Sort order within context lists.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Timestamp when the context was created.
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
