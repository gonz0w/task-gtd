import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/review/data/review_repository.dart';
import 'package:task_gtd/features/review/domain/review_session_model.dart';
import 'package:task_gtd/features/review/domain/review_step.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart';

part 'review_providers.g.dart';

/// Watches the active (incomplete) review session.
///
/// Uses `ref.keepAlive()` so review state survives navigation
/// between sidebar sections — the user can leave mid-review
/// and return without losing progress.
@riverpod
Stream<ReviewSessionModel?> activeReview(Ref ref) {
  ref.keepAlive();
  final repo = ref.watch(reviewRepositoryProvider);
  return repo.watchActiveSession();
}

/// Notifier providing review session lifecycle actions.
///
/// Drives the review wizard: start, navigate steps, complete steps,
/// record actions, and finish the review.
@riverpod
class ReviewSession extends _$ReviewSession {
  @override
  FutureOr<void> build() {
    // No state — mutations are fire-and-forget.
  }

  ReviewRepository get _repo => ref.read(reviewRepositoryProvider);

  /// Starts a new review session. Returns the session ID.
  Future<String> startReview() async {
    return _repo.startNewSession();
  }

  /// Advances to a specific step index.
  Future<void> advanceStep(String sessionId, int stepIndex) async {
    await _repo.advanceToStep(sessionId, stepIndex);
  }

  /// Marks a review step as complete.
  Future<void> completeStep(
    String sessionId,
    ReviewStep step,
  ) async {
    await _repo.markStepComplete(sessionId, step);
  }

  /// Advances to the next step (clamped to max).
  Future<void> nextStep(String sessionId, int currentStep) async {
    final nextIndex = (currentStep + 1).clamp(0, 4);
    await _repo.advanceToStep(sessionId, nextIndex);
  }

  /// Goes back to the previous step (clamped to min).
  Future<void> previousStep(String sessionId, int currentStep) async {
    final prevIndex = (currentStep - 1).clamp(0, 4);
    await _repo.advanceToStep(sessionId, prevIndex);
  }

  /// Finishes the review session.
  Future<void> finishReview(String sessionId) async {
    await _repo.completeSession(sessionId);
  }

  /// Records an item processed during review.
  Future<void> recordItemProcessed(String sessionId) async {
    await _repo.incrementItemsProcessed(sessionId);
  }

  /// Records a task created during review.
  Future<void> recordTaskCreated(String sessionId) async {
    await _repo.incrementTasksCreated(sessionId);
  }

  /// Records a project reviewed during review.
  Future<void> recordProjectReviewed(String sessionId) async {
    await _repo.incrementProjectsReviewed(sessionId);
  }

  /// Records a task moved (promoted/deferred) during review.
  Future<void> recordTaskMoved(String sessionId) async {
    await _repo.incrementTasksMoved(sessionId);
  }
}

/// Returns whether a weekly review is currently due.
///
/// Combines the user's preferred review day from settings with
/// the last completed session date. Re-evaluates when the active
/// review session or review day setting changes.
@riverpod
Future<bool> isReviewDue(Ref ref) async {
  // Re-watch activeReview so this invalidates when a review completes.
  ref.watch(activeReviewProvider);
  final repo = ref.watch(reviewRepositoryProvider);
  final reviewDay = await ref.watch(reviewDayProvider.future);
  return repo.isReviewDue(reviewDay);
}

/// Watches the user's preferred review day from settings.
@riverpod
Stream<String> reviewDay(Ref ref) {
  final settingsRepo = ref.watch(settingsRepositoryProvider);
  return settingsRepo.watchReviewDay();
}

/// Provides the current and best review streak.
///
/// Watches the review repository for completed session changes.
/// Returns a record with `current` and `best` streak counts.
@riverpod
Future<({int current, int best})> reviewStreak(Ref ref) async {
  // Re-watch activeReview to invalidate when a review completes
  ref.watch(activeReviewProvider);
  final repo = ref.watch(reviewRepositoryProvider);
  return repo.computeStreak();
}

/// Provides the most recently completed review session.
///
/// Used by the dashboard to display the post-review summary card
/// with items processed, tasks created, projects reviewed, tasks moved,
/// and duration.
@riverpod
Future<ReviewSessionModel?> lastCompletedReview(Ref ref) async {
  // Re-watch activeReview to invalidate when a review completes
  ref.watch(activeReviewProvider);
  final repo = ref.watch(reviewRepositoryProvider);
  return repo.getLastCompletedSession();
}
