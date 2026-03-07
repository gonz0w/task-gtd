import 'package:freezed_annotation/freezed_annotation.dart';

part 'tag_model.freezed.dart';

/// Freezed domain model for a Tag.
///
/// Maps between the Drift `Tag` data class and application logic.
/// Tags are user-managed labels with optional colors for filtering.
@freezed
abstract class TagModel with _$TagModel {
  const factory TagModel({
    required String id,
    required String name,
    String? color,
    @Default(0) int sortOrder,
    required DateTime createdAt,
  }) = _TagModel;
}
