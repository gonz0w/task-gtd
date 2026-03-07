// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the [HlcService] singleton for generating HLC timestamps.
///
/// Uses [NodeIdentity.cachedNodeId] which must be resolved during
/// app bootstrap (before ProviderScope is created).

@ProviderFor(hlcService)
final hlcServiceProvider = HlcServiceProvider._();

/// Provides the [HlcService] singleton for generating HLC timestamps.
///
/// Uses [NodeIdentity.cachedNodeId] which must be resolved during
/// app bootstrap (before ProviderScope is created).

final class HlcServiceProvider
    extends $FunctionalProvider<HlcService, HlcService, HlcService>
    with $Provider<HlcService> {
  /// Provides the [HlcService] singleton for generating HLC timestamps.
  ///
  /// Uses [NodeIdentity.cachedNodeId] which must be resolved during
  /// app bootstrap (before ProviderScope is created).
  HlcServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hlcServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hlcServiceHash();

  @$internal
  @override
  $ProviderElement<HlcService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HlcService create(Ref ref) {
    return hlcService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HlcService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HlcService>(value),
    );
  }
}

String _$hlcServiceHash() => r'b11cfa09829e12aa5275f795d614229dfc9f5a9d';
