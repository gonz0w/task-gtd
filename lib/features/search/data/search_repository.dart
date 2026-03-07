import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/database/daos/search_dao.dart';
import 'package:task_gtd/core/providers/database_provider.dart';
import 'package:task_gtd/features/search/domain/search_result_model.dart';

part 'search_repository.g.dart';

/// Provides the [SearchRepository] singleton via Riverpod.
@riverpod
SearchRepository searchRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  return SearchRepository(db.searchDao);
}

/// Repository bridging [SearchResultModel] domain objects and [SearchDao].
///
/// Converts raw DAO query results to typed domain models and computes
/// match position data for highlighted rendering.
class SearchRepository {
  SearchRepository(this._searchDao);

  final SearchDao _searchDao;

  /// Searches all entities for the given [query].
  ///
  /// Returns empty list for queries shorter than 2 characters.
  /// Maps raw DAO results to [SearchResultModel] with computed
  /// matchStart/matchLength for highlight rendering.
  Future<List<SearchResultModel>> search(String query) async {
    if (query.length < 2) return [];

    final rawResults = await _searchDao.searchAll(query);
    final lowerQuery = query.toLowerCase();

    return rawResults.map((row) {
      final title = row['title'] as String;
      final snippet = row['snippet'] as String;
      final entityTypeStr = row['entityType'] as String;

      // Compute match position in title (prefer title match over snippet)
      final titleLower = title.toLowerCase();
      var matchStart = titleLower.indexOf(lowerQuery);
      final matchLength = query.length;

      // If no title match, check snippet
      if (matchStart < 0 && snippet.isNotEmpty) {
        final snippetLower = snippet.toLowerCase();
        matchStart = snippetLower.indexOf(lowerQuery);
        if (matchStart < 0) matchStart = 0;
      } else if (matchStart < 0) {
        matchStart = 0;
      }

      return SearchResultModel(
        id: row['entityId'] as String,
        entityType: _parseEntityType(entityTypeStr),
        title: title,
        snippet: snippet,
        parentId: row['parentId'] as String?,
        matchStart: matchStart,
        matchLength: matchLength,
      );
    }).toList();
  }

  /// Parses entity type string from the DAO to the enum value.
  static SearchEntityType _parseEntityType(String type) {
    switch (type) {
      case 'task':
        return SearchEntityType.task;
      case 'subtask':
        return SearchEntityType.subtask;
      case 'project':
        return SearchEntityType.project;
      case 'context':
        return SearchEntityType.context;
      case 'tag':
        return SearchEntityType.tag;
      default:
        return SearchEntityType.task;
    }
  }
}
