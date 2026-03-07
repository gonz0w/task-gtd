// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'context_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides a reactive stream of all GTD contexts.
///
/// Watches the context repository stream and automatically updates
/// the UI when contexts change in the database.

@ProviderFor(contextList)
final contextListProvider = ContextListProvider._();

/// Provides a reactive stream of all GTD contexts.
///
/// Watches the context repository stream and automatically updates
/// the UI when contexts change in the database.

final class ContextListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ContextModel>>,
          List<ContextModel>,
          Stream<List<ContextModel>>
        >
    with
        $FutureModifier<List<ContextModel>>,
        $StreamProvider<List<ContextModel>> {
  /// Provides a reactive stream of all GTD contexts.
  ///
  /// Watches the context repository stream and automatically updates
  /// the UI when contexts change in the database.
  ContextListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contextListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contextListHash();

  @$internal
  @override
  $StreamProviderElement<List<ContextModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ContextModel>> create(Ref ref) {
    return contextList(ref);
  }
}

String _$contextListHash() => r'134597961ba654534e664baedc6447c6ae68382a';

/// Notifier for context mutations (create, update, delete).
///
/// Named [ContextMutations] to avoid Riverpod codegen name collision
/// with the [contextList] stream provider.

@ProviderFor(ContextMutations)
final contextMutationsProvider = ContextMutationsProvider._();

/// Notifier for context mutations (create, update, delete).
///
/// Named [ContextMutations] to avoid Riverpod codegen name collision
/// with the [contextList] stream provider.
final class ContextMutationsProvider
    extends $AsyncNotifierProvider<ContextMutations, void> {
  /// Notifier for context mutations (create, update, delete).
  ///
  /// Named [ContextMutations] to avoid Riverpod codegen name collision
  /// with the [contextList] stream provider.
  ContextMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contextMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contextMutationsHash();

  @$internal
  @override
  ContextMutations create() => ContextMutations();
}

String _$contextMutationsHash() => r'35fe1c85ce31fe2af2b474ed307205472af20d01';

/// Notifier for context mutations (create, update, delete).
///
/// Named [ContextMutations] to avoid Riverpod codegen name collision
/// with the [contextList] stream provider.

abstract class _$ContextMutations extends $AsyncNotifier<void> {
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
