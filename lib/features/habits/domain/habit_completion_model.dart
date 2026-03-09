import 'package:freezed_annotation/freezed_annotation.dart';

part 'habit_completion_model.freezed.dart';

/// Freezed domain model for a habit completion record.
///
/// Records a single date-level completion or intentional skip for a habit.
@freezed
abstract class HabitCompletionModel with _$HabitCompletionModel {
  const factory HabitCompletionModel({
    required String id,
    required String habitId,
    required DateTime completedDate,
    @Default('completed') String type,
    @Default('') String note,
  }) = _HabitCompletionModel;

  const HabitCompletionModel._();

  /// Whether this record represents an intentional skip.
  bool get isSkip => type == 'skipped';

  /// The completedDate normalized to date-only (midnight).
  DateTime get dateOnly => DateTime(
        completedDate.year,
        completedDate.month,
        completedDate.day,
      );
}
