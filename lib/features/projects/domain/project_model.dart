import 'package:freezed_annotation/freezed_annotation.dart';

part 'project_model.freezed.dart';

/// Freezed domain model for a Project.
///
/// Maps between the Drift `Project` data class and application logic.
/// Task counts are computed via left-join in ProjectDao, not stored on the row.
@freezed
abstract class ProjectModel with _$ProjectModel {
  const factory ProjectModel({
    required String id,
    required String name,
    @Default('') String notes,
    String? areaId,
    @Default(0) int sortOrder,
    required DateTime createdAt,

    /// Optional pinned Next Action task ID.
    /// When set and the task is still incomplete, overrides auto-detection.
    String? pinnedNextActionId,

    /// Computed total task count (from DAO join).
    @Default(0) int taskCount,

    /// Computed completed task count (from DAO join).
    @Default(0) int completedCount,
  }) = _ProjectModel;
}
