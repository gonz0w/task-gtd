// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'area_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the [AreaRepository] singleton via Riverpod.

@ProviderFor(areaRepository)
final areaRepositoryProvider = AreaRepositoryProvider._();

/// Provides the [AreaRepository] singleton via Riverpod.

final class AreaRepositoryProvider
    extends $FunctionalProvider<AreaRepository, AreaRepository, AreaRepository>
    with $Provider<AreaRepository> {
  /// Provides the [AreaRepository] singleton via Riverpod.
  AreaRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'areaRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$areaRepositoryHash();

  @$internal
  @override
  $ProviderElement<AreaRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AreaRepository create(Ref ref) {
    return areaRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AreaRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AreaRepository>(value),
    );
  }
}

String _$areaRepositoryHash() => r'4a3c43f4510248b59865a089cd3337847167bef8';
