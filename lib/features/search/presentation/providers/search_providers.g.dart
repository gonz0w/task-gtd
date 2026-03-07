// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Notifier for triggering search bar focus from global shortcuts.
///
/// Incrementing the counter triggers a listener in [SearchBarWidget]
/// to request focus. This avoids passing GlobalKeys across the tree.

@ProviderFor(SearchFocusTrigger)
final searchFocusTriggerProvider = SearchFocusTriggerProvider._();

/// Notifier for triggering search bar focus from global shortcuts.
///
/// Incrementing the counter triggers a listener in [SearchBarWidget]
/// to request focus. This avoids passing GlobalKeys across the tree.
final class SearchFocusTriggerProvider
    extends $NotifierProvider<SearchFocusTrigger, int> {
  /// Notifier for triggering search bar focus from global shortcuts.
  ///
  /// Incrementing the counter triggers a listener in [SearchBarWidget]
  /// to request focus. This avoids passing GlobalKeys across the tree.
  SearchFocusTriggerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchFocusTriggerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchFocusTriggerHash();

  @$internal
  @override
  SearchFocusTrigger create() => SearchFocusTrigger();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$searchFocusTriggerHash() =>
    r'c7a4920d450fa1ffcc774552b582e5b6654eca17';

/// Notifier for triggering search bar focus from global shortcuts.
///
/// Incrementing the counter triggers a listener in [SearchBarWidget]
/// to request focus. This avoids passing GlobalKeys across the tree.

abstract class _$SearchFocusTrigger extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Notifier holding the current search query string.
///
/// The UI updates this on each keystroke; the searchResults provider
/// watches it to trigger reactive search.

@ProviderFor(SearchQuery)
final searchQueryProvider = SearchQueryProvider._();

/// Notifier holding the current search query string.
///
/// The UI updates this on each keystroke; the searchResults provider
/// watches it to trigger reactive search.
final class SearchQueryProvider extends $NotifierProvider<SearchQuery, String> {
  /// Notifier holding the current search query string.
  ///
  /// The UI updates this on each keystroke; the searchResults provider
  /// watches it to trigger reactive search.
  SearchQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchQueryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchQueryHash();

  @$internal
  @override
  SearchQuery create() => SearchQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$searchQueryHash() => r'b07ebd22fb9cb0db36c8d833cc6e21f4fcbd9b7b';

/// Notifier holding the current search query string.
///
/// The UI updates this on each keystroke; the searchResults provider
/// watches it to trigger reactive search.

abstract class _$SearchQuery extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Provides reactive search results based on the current [searchQuery].
///
/// Watches `searchQueryProvider` and calls `repository.search()`.
/// Returns an empty list for queries shorter than 2 characters.

@ProviderFor(searchResults)
final searchResultsProvider = SearchResultsProvider._();

/// Provides reactive search results based on the current [searchQuery].
///
/// Watches `searchQueryProvider` and calls `repository.search()`.
/// Returns an empty list for queries shorter than 2 characters.

final class SearchResultsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SearchResultModel>>,
          List<SearchResultModel>,
          FutureOr<List<SearchResultModel>>
        >
    with
        $FutureModifier<List<SearchResultModel>>,
        $FutureProvider<List<SearchResultModel>> {
  /// Provides reactive search results based on the current [searchQuery].
  ///
  /// Watches `searchQueryProvider` and calls `repository.search()`.
  /// Returns an empty list for queries shorter than 2 characters.
  SearchResultsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchResultsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchResultsHash();

  @$internal
  @override
  $FutureProviderElement<List<SearchResultModel>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SearchResultModel>> create(Ref ref) {
    return searchResults(ref);
  }
}

String _$searchResultsHash() => r'ab615d1d93b0ee228e3228e89f3aec8ba82e5877';
