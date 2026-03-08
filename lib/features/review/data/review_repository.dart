import 'dart:math';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/database/daos/review_dao.dart';
import 'package:task_gtd/core/providers/database_provider.dart';
import 'package:task_gtd/features/review/domain/review_session_model.dart';
import 'package:task_gtd/features/review/domain/review_step.dart';
import 'package:uuid/uuid.dart';

part 'review_repository.g.dart';

/// Provides the [ReviewRepository] singleton via Riverpod.
@riverpod
ReviewRepository reviewRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  return ReviewRepository(db.reviewDao);
}

/// Repository bridging [ReviewSessionModel] domain objects and the [ReviewDao].
///
/// Manages review session lifecycle: creation, step navigation,
/// step completion, counter tracking, and session completion.
class ReviewRepository {
  ReviewRepository(this._dao);

  final ReviewDao _dao;

  static const _uuid = Uuid();

  /// Watches the most recent active (incomplete) review session.
  Stream<ReviewSessionModel?> watchActiveSession() {
    return _dao.watchActiveSession();
  }

  /// Watches recent completed sessions.
  Stream<List<ReviewSessionModel>> watchRecentSessions({int limit = 10}) {
    return _dao.watchRecentSessions(limit: limit);
  }

  /// Creates a new review session and returns its ID.
  Future<String> startNewSession() async {
    final id = _uuid.v7();
    await _dao.createSession(id, DateTime.now());
    return id;
  }

  /// Advances to a specific step in the review.
  Future<void> advanceToStep(String sessionId, int stepIndex) {
    return _dao.updateCurrentStep(sessionId, stepIndex);
  }

  /// Marks a step as complete in the review session.
  ///
  /// Reads the current stepsCompleted, adds the step index, and persists.
  Future<void> markStepComplete(
    String sessionId,
    ReviewStep step,
  ) async {
    final session = await _dao.getSession(sessionId);
    if (session == null) return;

    final completed = session.completedSteps..add(step.index);
    final stepsString = completed.toList()..sort();
    await _dao.markStepComplete(
      sessionId,
      stepsString.join(','),
    );
  }

  /// Marks a review session as completed.
  Future<void> completeSession(String sessionId) {
    return _dao.completeSession(sessionId, DateTime.now());
  }

  /// Increments the items processed counter.
  ///
  /// Note: Uses read-modify-write pattern. Safe in single-user desktop
  /// context. If concurrent writes become possible, wrap in a transaction.
  Future<void> incrementItemsProcessed(String sessionId) async {
    final session = await _dao.getSession(sessionId);
    if (session == null) return;
    await _dao.incrementCounter(
      sessionId,
      itemsProcessed: session.itemsProcessed + 1,
    );
  }

  /// Increments the tasks created counter.
  Future<void> incrementTasksCreated(String sessionId) async {
    final session = await _dao.getSession(sessionId);
    if (session == null) return;
    await _dao.incrementCounter(
      sessionId,
      tasksCreated: session.tasksCreated + 1,
    );
  }

  /// Increments the projects reviewed counter.
  Future<void> incrementProjectsReviewed(String sessionId) async {
    final session = await _dao.getSession(sessionId);
    if (session == null) return;
    await _dao.incrementCounter(
      sessionId,
      projectsReviewed: session.projectsReviewed + 1,
    );
  }

  /// Increments the tasks moved counter.
  Future<void> incrementTasksMoved(String sessionId) async {
    final session = await _dao.getSession(sessionId);
    if (session == null) return;
    await _dao.incrementCounter(
      sessionId,
      tasksMoved: session.tasksMoved + 1,
    );
  }

  /// Gets the most recently completed review session.
  Future<ReviewSessionModel?> getLastCompletedSession() {
    return _dao.getLastCompletedSession();
  }

  /// Computes the current and best review streak.
  ///
  /// A streak holds as long as reviews are completed within 7-day windows
  /// of each other. Iterates completed sessions in reverse chronological
  /// order. Returns (currentStreak, bestStreak).
  Future<({int current, int best})> computeStreak() async {
    final sessions = await _dao.getAllCompletedSessions();
    if (sessions.isEmpty) return (current: 0, best: 0);

    // Check if the most recent review is within 7 days of now.
    // If not, the current streak is broken (reset to 0).
    final now = DateTime.now();
    final daysSinceLastReview =
        now.difference(sessions.first.completedAt!).inDays;
    final isCurrentStreakActive = daysSinceLastReview <= 7;

    if (sessions.length == 1) {
      return (
        current: isCurrentStreakActive ? 1 : 0,
        best: 1,
      );
    }

    var currentStreak = isCurrentStreakActive ? 1 : 0;
    var bestStreak = 1;
    var runningStreak = 1;
    var streakBroken = !isCurrentStreakActive;

    for (var i = 0; i < sessions.length - 1; i++) {
      final current = sessions[i].completedAt!;
      final previous = sessions[i + 1].completedAt!;
      final gap = current.difference(previous).inDays;

      if (gap <= 7) {
        runningStreak++;
        if (!streakBroken) {
          currentStreak = runningStreak;
        }
        bestStreak = max(bestStreak, runningStreak);
      } else {
        streakBroken = true;
        runningStreak = 1;
      }
    }

    return (current: currentStreak, best: bestStreak);
  }

  /// Determines whether a weekly review is due.
  ///
  /// Returns `true` if the preferred review day has passed since the last
  /// completed review, or if no review has ever been completed.
  Future<bool> isReviewDue(String preferredDay) async {
    final lastSession = await _dao.getLastCompletedSession();
    if (lastSession == null) return true;

    final now = DateTime.now();
    final lastCompleted = lastSession.completedAt;
    if (lastCompleted == null) return true;

    // Find the most recent occurrence of the preferred day
    final targetWeekday = _weekdayFromString(preferredDay);
    final today = DateTime(now.year, now.month, now.day);
    final lastCompletedDay = DateTime(
      lastCompleted.year,
      lastCompleted.month,
      lastCompleted.day,
    );

    // Find the most recent preferred day (today or before)
    var mostRecentReviewDay = today;
    while (mostRecentReviewDay.weekday != targetWeekday) {
      mostRecentReviewDay =
          mostRecentReviewDay.subtract(const Duration(days: 1));
    }

    // Review is due if the last completed review was before the most recent
    // preferred day
    return lastCompletedDay.isBefore(mostRecentReviewDay);
  }

  /// Converts a day name string to a Dart weekday int (1=Monday, 7=Sunday).
  int _weekdayFromString(String day) {
    return switch (day.toLowerCase()) {
      'monday' => DateTime.monday,
      'tuesday' => DateTime.tuesday,
      'wednesday' => DateTime.wednesday,
      'thursday' => DateTime.thursday,
      'friday' => DateTime.friday,
      'saturday' => DateTime.saturday,
      'sunday' => DateTime.sunday,
      _ => DateTime.sunday, // Default to Sunday
    };
  }
}
