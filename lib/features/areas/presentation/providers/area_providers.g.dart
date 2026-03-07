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

/// Provides a reactive stream of an area with its child projects.

@ProviderFor(areaWithProjects)
final areaWithProjectsProvider = AreaWithProjectsFamily._();

/// Provides a reactive stream of an area with its child projects.

final class AreaWithProjectsProvider
    extends
        $FunctionalProvider<
          AsyncValue<AreaWithProjects>,
          AreaWithProjects,
          Stream<AreaWithProjects>
        >
    with $FutureModifier<AreaWithProjects>, $StreamProvider<AreaWithProjects> {
  /// Provides a reactive stream of an area with its child projects.
  AreaWithProjectsProvider._({
    required AreaWithProjectsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'areaWithProjectsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$areaWithProjectsHash();

  @override
  String toString() {
    return r'areaWithProjectsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<AreaWithProjects> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<AreaWithProjects> create(Ref ref) {
    final argument = this.argument as String;
    return areaWithProjects(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AreaWithProjectsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$areaWithProjectsHash() => r'3bbf3e49393493b20bcebef91c32eec85e27f9fd';

/// Provides a reactive stream of an area with its child projects.

final class AreaWithProjectsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<AreaWithProjects>, String> {
  AreaWithProjectsFamily._()
    : super(
        retry: null,
        name: r'areaWithProjectsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provides a reactive stream of an area with its child projects.

  AreaWithProjectsProvider call(String areaId) =>
      AreaWithProjectsProvider._(argument: areaId, from: this);

  @override
  String toString() => r'areaWithProjectsProvider';
}
