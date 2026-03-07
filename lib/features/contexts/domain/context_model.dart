import 'package:freezed_annotation/freezed_annotation.dart';

part 'context_model.freezed.dart';

/// Freezed domain model for a GTD Context.
///
/// Maps between the Drift `Context` data class and application logic.
/// Contexts represent situations where tasks can be done
/// (e.g., "@computer", "@home", "@errands").
@freezed
abstract class ContextModel with _$ContextModel {
  const factory ContextModel({
    required String id,
    required String name,
    String? icon,
    @Default(0) int sortOrder,
    required DateTime createdAt,
  }) = _ContextModel;
}
