// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'area_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides a reactive stream of all areas.
///
/// Watches the area repository stream and automatically updates
/// the UI when areas change in the database.

@ProviderFor(areaList)
final areaListProvider = AreaListProvider._();

/// Provides a reactive stream of all areas.
///
/// Watches the area repository stream and automatically updates
/// the UI when areas change in the database.

final class AreaListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AreaModel>>,
          List<AreaModel>,
          Stream<List<AreaModel>>
        >
    with $FutureModifier<List<AreaModel>>, $StreamProvider<List<AreaModel>> {
  /// Provides a reactive stream of all areas.
  ///
  /// Watches the area repository stream and automatically updates
  /// the UI when areas change in the database.
  AreaListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'areaListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$areaListHash();

  @$internal
  @override
  $StreamProviderElement<List<AreaModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<AreaModel>> create(Ref ref) {
    return areaList(ref);
  }
}

String _$areaListHash() => r'9e3eb3033cd2df742e9cdb9256c8894dadf37ba7';

/// Notifier for area mutations (create, update, delete).
///
/// Named [AreaMutations] to avoid Riverpod codegen name collision
/// with the [areaList] stream provider.

@ProviderFor(AreaMutations)
final areaMutationsProvider = AreaMutationsProvider._();

/// Notifier for area mutations (create, update, delete).
///
/// Named [AreaMutations] to avoid Riverpod codegen name collision
/// with the [areaList] stream provider.
final class AreaMutationsProvider
    extends $AsyncNotifierProvider<AreaMutations, void> {
  /// Notifier for area mutations (create, update, delete).
  ///
  /// Named [AreaMutations] to avoid Riverpod codegen name collision
  /// with the [areaList] stream provider.
  AreaMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'areaMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$areaMutationsHash();

  @$internal
  @override
  AreaMutations create() => AreaMutations();
}

String _$areaMutationsHash() => r'485a300b1e53ddc716e1cb7bd5372d31face50e7';

/// Notifier for area mutations (create, update, delete).
///
/// Named [AreaMutations] to avoid Riverpod codegen name collision
/// with the [areaList] stream provider.

abstract class _$AreaMutations extends $AsyncNotifier<void> {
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
