// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tag_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides a reactive stream of all tags.
///
/// Watches the tag repository stream and automatically updates
/// the UI when tags change in the database.

@ProviderFor(tagList)
final tagListProvider = TagListProvider._();

/// Provides a reactive stream of all tags.
///
/// Watches the tag repository stream and automatically updates
/// the UI when tags change in the database.

final class TagListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TagModel>>,
          List<TagModel>,
          Stream<List<TagModel>>
        >
    with $FutureModifier<List<TagModel>>, $StreamProvider<List<TagModel>> {
  /// Provides a reactive stream of all tags.
  ///
  /// Watches the tag repository stream and automatically updates
  /// the UI when tags change in the database.
  TagListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tagListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tagListHash();

  @$internal
  @override
  $StreamProviderElement<List<TagModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TagModel>> create(Ref ref) {
    return tagList(ref);
  }
}

String _$tagListHash() => r'78bccf0f195c8a881d3d63167b2bc0250443fcbc';

/// Notifier for tag mutations (create, update, delete, task association).
///
/// Named [TagMutations] to avoid Riverpod codegen name collision
/// with the [tagList] stream provider.

@ProviderFor(TagMutations)
final tagMutationsProvider = TagMutationsProvider._();

/// Notifier for tag mutations (create, update, delete, task association).
///
/// Named [TagMutations] to avoid Riverpod codegen name collision
/// with the [tagList] stream provider.
final class TagMutationsProvider
    extends $AsyncNotifierProvider<TagMutations, void> {
  /// Notifier for tag mutations (create, update, delete, task association).
  ///
  /// Named [TagMutations] to avoid Riverpod codegen name collision
  /// with the [tagList] stream provider.
  TagMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tagMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tagMutationsHash();

  @$internal
  @override
  TagMutations create() => TagMutations();
}

String _$tagMutationsHash() => r'd677785b70cf4971c7593f3346404f313b8d18df';

/// Notifier for tag mutations (create, update, delete, task association).
///
/// Named [TagMutations] to avoid Riverpod codegen name collision
/// with the [tagList] stream provider.

abstract class _$TagMutations extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
