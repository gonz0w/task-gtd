import 'package:freezed_annotation/freezed_annotation.dart';

part 'project_health.freezed.dart';

/// Freezed domain model for per-project health status.
///
/// Computed from existing Riverpod providers (no new DB queries).
/// Used by the review wizard's project step and project detail page
/// health badges.
@freezed
abstract class ProjectHealth with _$ProjectHealth {
  const factory ProjectHealth({
    required String projectId,
    required String projectName,

    /// Whether the project has at least one active next action.
    required bool hasNextAction,

    /// Total task count in the project.
    @Default(0) int totalTasks,

    /// Completed task count in the project.
    @Default(0) int completedTasks,

    /// Days since any task in the project was last modified/completed.
    /// 0 if active (modified today).
    @Default(0) int stalledDays,

    /// Whether any task was modified in the last 7 days.
    @Default(true) bool isRecentlyActive,
  }) = _ProjectHealth;

  const ProjectHealth._();

  /// Health status derived from project state.
  ///
  /// - `'needs_action'` if no next action exists
  /// - `'stalled'` if stalled for more than 7 days
  /// - `'healthy'` otherwise
  String get healthStatus {
    if (!hasNextAction) return 'needs_action';
    if (stalledDays > 7) return 'stalled';
    return 'healthy';
  }

  /// Progress ratio (0.0 to 1.0). Returns 0.0 if no tasks.
  double get progress =>
      totalTasks > 0 ? completedTasks / totalTasks : 0.0;
}
