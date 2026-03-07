import 'package:freezed_annotation/freezed_annotation.dart';

part 'search_result_model.freezed.dart';

/// The type of entity matched by a search.
enum SearchEntityType {
  task,
  subtask,
  project,
  context,
  tag,
}

/// Freezed domain model for a search result.
///
/// Represents a single match from the cross-entity keyword search.
/// [matchStart] and [matchLength] enable highlighted rendering of the
/// matched substring within [title].
@freezed
abstract class SearchResultModel with _$SearchResultModel {
  const factory SearchResultModel({
    required String id,
    required SearchEntityType entityType,
    required String title,
    required String snippet,
    required int matchStart,
    required int matchLength,
    String? parentId,
  }) = _SearchResultModel;
}
