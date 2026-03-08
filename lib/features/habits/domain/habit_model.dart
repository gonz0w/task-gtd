import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:task_gtd/features/habits/domain/habit_frequency.dart';
import 'package:task_gtd/features/habits/domain/time_of_day_tag.dart';

part 'habit_model.freezed.dart';

/// Freezed domain model for a Habit.
///
/// Maps between the Drift `Habit` data class and application logic.
/// Frequency and timeOfDay are stored as strings for CRDT/DB compatibility
/// with computed enum getters for type-safe access.
@freezed
abstract class HabitModel with _$HabitModel {
  const factory HabitModel({
    required String id,
    required String title,
    required DateTime createdAt,
    @Default('') String emoji,
    @Default('daily') String frequency,
    @Default(1) int weeklyTarget,
    @Default(1) int graceDays,
    @Default(1) int maxSkipsPerWeek,
    @Default('anytime') String timeOfDay,
    String? linkedTaskId,
    @Default(0) int sortOrder,
    @Default(false) bool isArchived,
  }) = _HabitModel;

  const HabitModel._();

  /// Parsed [HabitFrequency] from the stored string.
  HabitFrequency get frequencyEnum => HabitFrequency.fromString(frequency);

  /// Parsed [TimeOfDayTag] from the stored string.
  TimeOfDayTag get timeOfDayEnum => TimeOfDayTag.fromString(timeOfDay);
}
