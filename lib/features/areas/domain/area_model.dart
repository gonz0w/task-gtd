import 'package:freezed_annotation/freezed_annotation.dart';

part 'area_model.freezed.dart';

/// Freezed domain model for an Area of Responsibility.
///
/// Maps between the Drift `Area` data class and application logic.
/// Areas group projects into broad categories (e.g., "Work", "Personal").
@freezed
abstract class AreaModel with _$AreaModel {
  const factory AreaModel({
    required String id,
    required String name,
    @Default(0) int sortOrder,
    required DateTime createdAt,
  }) = _AreaModel;
}
