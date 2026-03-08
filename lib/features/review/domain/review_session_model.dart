import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:task_gtd/features/review/domain/review_step.dart';

part 'review_session_model.freezed.dart';

/// Freezed domain model for a weekly review session.
///
/// Maps between the Drift `ReviewSession` data class and application logic.
/// Provides computed getters for progress tracking and step completion.
@freezed
abstract class ReviewSessionModel with _$ReviewSessionModel {
  const factory ReviewSessionModel({
    required String id,
    required DateTime startedAt,
    DateTime? completedAt,
    @Default(0) int currentStep,
    @Default('') String stepsCompleted,
    @Default(0) int itemsProcessed,
    @Default(0) int tasksCreated,
    @Default(0) int projectsReviewed,
    @Default(0) int tasksMoved,
  }) = _ReviewSessionModel;

  const ReviewSessionModel._();

  /// Whether this review session has been completed.
  bool get isComplete => completedAt != null;

  /// Parses the comma-separated stepsCompleted string into a Set of indices.
  Set<int> get completedSteps {
    if (stepsCompleted.isEmpty) return {};
    return stepsCompleted
        .split(',')
        .where((s) => s.isNotEmpty)
        .map(int.parse)
        .toSet();
  }

  /// Fraction of steps completed (0.0 to 1.0).
  double get progress =>
      completedSteps.length / ReviewStep.values.length;

  /// The current [ReviewStep] based on the currentStep index.
  ReviewStep get currentReviewStep => ReviewStep.fromIndex(currentStep);

  /// Whether a specific [step] has been marked complete.
  bool isStepComplete(ReviewStep step) =>
      completedSteps.contains(step.index);

  /// Duration of the review session. Returns Duration.zero if not completed.
  Duration get duration {
    if (completedAt == null) return Duration.zero;
    return completedAt!.difference(startedAt);
  }
}
