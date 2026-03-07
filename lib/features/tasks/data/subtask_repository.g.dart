// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subtask_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the [SubtaskRepository] singleton via Riverpod.

@ProviderFor(subtaskRepository)
final subtaskRepositoryProvider = SubtaskRepositoryProvider._();

/// Provides the [SubtaskRepository] singleton via Riverpod.

final class SubtaskRepositoryProvider
    extends
        $FunctionalProvider<
          SubtaskRepository,
          SubtaskRepository,
          SubtaskRepository
        >
    with $Provider<SubtaskRepository> {
  /// Provides the [SubtaskRepository] singleton via Riverpod.
  SubtaskRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subtaskRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subtaskRepositoryHash();

  @$internal
  @override
  $ProviderElement<SubtaskRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SubtaskRepository create(Ref ref) {
    return subtaskRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubtaskRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubtaskRepository>(value),
    );
  }
}

String _$subtaskRepositoryHash() => r'404c154948989805f69d1b54f8139e7f85addd65';
