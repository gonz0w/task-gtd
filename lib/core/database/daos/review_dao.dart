import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/database/tables/reviews_table.dart';
import 'package:task_gtd/features/review/domain/review_session_model.dart';

part 'review_dao.g.dart';

/// Data access object for review session CRUD operations.
///
/// Provides active session queries, recent session history,
/// and step/counter update methods for the weekly review wizard.
/// No CRDT — review sessions are device-local.
@DriftAccessor(tables: [ReviewSessions])
class ReviewDao extends DatabaseAccessor<TasksDatabase>
    with _$ReviewDaoMixin {
  ReviewDao(super.db);

  /// Watches the most recent active (incomplete) review session.
  ///
  /// Returns `null` if no active session exists.
  Stream<ReviewSessionModel?> watchActiveSession() {
    final query = select(reviewSessions)
      ..where((r) => r.completedAt.isNull())
      ..orderBy([(r) => OrderingTerm.desc(r.startedAt)])
      ..limit(1);
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toModel(row),
    );
  }

  /// Watches the most recent completed review sessions.
  Stream<List<ReviewSessionModel>> watchRecentSessions({int limit = 10}) {
    final query = select(reviewSessions)
      ..where((r) => r.completedAt.isNotNull())
      ..orderBy([(r) => OrderingTerm.desc(r.completedAt)])
      ..limit(limit);
    return query.watch().map(
      (rows) => rows.map(_toModel).toList(),
    );
  }

  /// Creates a new review session.
  Future<void> createSession(String id, DateTime startedAt) {
    return into(reviewSessions).insert(
      ReviewSessionsCompanion.insert(
        id: id,
        startedAt: startedAt,
      ),
    );
  }

  /// Updates the current step index for a session.
  Future<void> updateCurrentStep(String id, int stepIndex) {
    return (update(reviewSessions)..where((r) => r.id.equals(id))).write(
      ReviewSessionsCompanion(currentStep: Value(stepIndex)),
    );
  }

  /// Updates the completed steps string for a session.
  Future<void> markStepComplete(String id, String stepsCompleted) {
    return (update(reviewSessions)..where((r) => r.id.equals(id))).write(
      ReviewSessionsCompanion(stepsCompleted: Value(stepsCompleted)),
    );
  }

  /// Marks a session as completed with the given timestamp.
  Future<void> completeSession(String id, DateTime completedAt) {
    return (update(reviewSessions)..where((r) => r.id.equals(id))).write(
      ReviewSessionsCompanion(completedAt: Value(completedAt)),
    );
  }

  /// Increments one or more counters on a session.
  ///
  /// Pass the new total values for each counter to update.
  Future<void> incrementCounter(
    String id, {
    int? itemsProcessed,
    int? tasksCreated,
    int? projectsReviewed,
    int? tasksMoved,
  }) {
    final companion = ReviewSessionsCompanion(
      itemsProcessed: itemsProcessed != null
          ? Value(itemsProcessed)
          : const Value.absent(),
      tasksCreated: tasksCreated != null
          ? Value(tasksCreated)
          : const Value.absent(),
      projectsReviewed: projectsReviewed != null
          ? Value(projectsReviewed)
          : const Value.absent(),
      tasksMoved: tasksMoved != null
          ? Value(tasksMoved)
          : const Value.absent(),
    );
    return (update(reviewSessions)..where((r) => r.id.equals(id)))
        .write(companion);
  }

  /// Gets the most recent completed session (one-shot).
  Future<ReviewSessionModel?> getLastCompletedSession() {
    final query = select(reviewSessions)
      ..where((r) => r.completedAt.isNotNull())
      ..orderBy([(r) => OrderingTerm.desc(r.completedAt)])
      ..limit(1);
    return query.getSingleOrNull().then(
      (row) => row == null ? null : _toModel(row),
    );
  }

  /// Gets all completed sessions ordered by completion date (newest first).
  Future<List<ReviewSessionModel>> getAllCompletedSessions() {
    final query = select(reviewSessions)
      ..where((r) => r.completedAt.isNotNull())
      ..orderBy([(r) => OrderingTerm.desc(r.completedAt)]);
    return query.get().then(
      (rows) => rows.map(_toModel).toList(),
    );
  }

  /// Gets a single session by ID (one-shot).
  Future<ReviewSessionModel?> getSession(String id) {
    final query = select(reviewSessions)
      ..where((r) => r.id.equals(id));
    return query.getSingleOrNull().then(
      (row) => row == null ? null : _toModel(row),
    );
  }

  /// Converts a Drift row to a [ReviewSessionModel].
  ReviewSessionModel _toModel(ReviewSession row) {
    return ReviewSessionModel(
      id: row.id,
      startedAt: row.startedAt,
      completedAt: row.completedAt,
      currentStep: row.currentStep,
      stepsCompleted: row.stepsCompleted,
      itemsProcessed: row.itemsProcessed,
      tasksCreated: row.tasksCreated,
      projectsReviewed: row.projectsReviewed,
      tasksMoved: row.tasksMoved,
    );
  }
}
