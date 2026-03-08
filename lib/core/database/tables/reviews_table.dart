import 'package:drift/drift.dart';

/// Review sessions table — device-local (no CrdtColumns mixin).
///
/// Tracks GTD weekly review sessions through 5 Reflect steps.
/// Each session records progress, start/completion times, and
/// action counts (items processed, tasks created, etc.).
class ReviewSessions extends Table {
  /// UUIDv7 primary key.
  TextColumn get id => text()();

  /// When the review session began.
  DateTimeColumn get startedAt => dateTime()();

  /// When the review session was completed (null while in progress).
  DateTimeColumn get completedAt => dateTime().nullable()();

  /// Current step index into ReviewStep enum (0-4).
  IntColumn get currentStep => integer().withDefault(const Constant(0))();

  /// Comma-separated list of completed step indices, e.g. '0,1,2'.
  TextColumn get stepsCompleted =>
      text().withDefault(const Constant(''))();

  /// Count of items acted on during review.
  IntColumn get itemsProcessed =>
      integer().withDefault(const Constant(0))();

  /// Count of tasks captured during review.
  IntColumn get tasksCreated =>
      integer().withDefault(const Constant(0))();

  /// Count of projects marked reviewed.
  IntColumn get projectsReviewed =>
      integer().withDefault(const Constant(0))();

  /// Count of tasks promoted/deferred.
  IntColumn get tasksMoved =>
      integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
