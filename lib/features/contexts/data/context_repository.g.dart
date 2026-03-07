// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'context_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the [ContextRepository] singleton via Riverpod.

@ProviderFor(contextRepository)
final contextRepositoryProvider = ContextRepositoryProvider._();

/// Provides the [ContextRepository] singleton via Riverpod.

final class ContextRepositoryProvider
    extends
        $FunctionalProvider<
          ContextRepository,
          ContextRepository,
          ContextRepository
        >
    with $Provider<ContextRepository> {
  /// Provides the [ContextRepository] singleton via Riverpod.
  ContextRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contextRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contextRepositoryHash();

  @$internal
  @override
  $ProviderElement<ContextRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ContextRepository create(Ref ref) {
    return contextRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ContextRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ContextRepository>(value),
    );
  }
}

String _$contextRepositoryHash() => r'96c0a4aebb26ade5496f1a317bb0310731fc3aac';
