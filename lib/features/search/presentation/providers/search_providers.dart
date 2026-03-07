import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/search/data/search_repository.dart';
import 'package:task_gtd/features/search/domain/search_result_model.dart';

part 'search_providers.g.dart';

/// Notifier for triggering search bar focus from global shortcuts.
///
/// Incrementing the counter triggers a listener in [SearchBarWidget]
/// to request focus. This avoids passing GlobalKeys across the tree.
@riverpod
class SearchFocusTrigger extends _$SearchFocusTrigger {
  @override
  int build() => 0;

  /// Triggers focus on the search bar.
  void trigger() {
    state++;
  }
}

/// Notifier holding the current search query string.
///
/// The UI updates this on each keystroke; the searchResults provider
/// watches it to trigger reactive search.
@riverpod
class SearchQuery extends _$SearchQuery {
  @override
  String build() => '';

  /// Updates the search query.
  void update(String query) {
    state = query;
  }

  /// Clears the search query.
  void clear() {
    state = '';
  }
}

/// Provides reactive search results based on the current [searchQuery].
///
/// Watches `searchQueryProvider` and calls `repository.search()`.
/// Returns an empty list for queries shorter than 2 characters.
@riverpod
Future<List<SearchResultModel>> searchResults(Ref ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.length < 2) return [];

  final repo = ref.watch(searchRepositoryProvider);
  return repo.search(query);
}
