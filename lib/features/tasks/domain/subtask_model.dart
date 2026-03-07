import 'package:freezed_annotation/freezed_annotation.dart';

part 'subtask_model.freezed.dart';

/// Freezed domain model for a Subtask.
///
/// Maps between the Drift `Subtask` data class and application logic.
/// Each subtask belongs to a parent task via [taskId].
/// Subtasks support their own due dates and can be completed independently.
@freezed
abstract class SubtaskModel with _$SubtaskModel {
  const factory SubtaskModel({
    required String id,
    required String taskId,
    required String title,
    DateTime? dueDate,
    @Default(false) bool isCompleted,
    @Default(0) int sortOrder,
    required DateTime createdAt,
  }) = _SubtaskModel;
}
