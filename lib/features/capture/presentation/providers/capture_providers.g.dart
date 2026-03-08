// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capture_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Notifier for quick-capture task mutations.
///
/// Wraps [TaskRepository.createTask] with capture-specific defaults:
/// all captured tasks land in Inbox with status='inbox'.
/// Falls back to settings defaults for energy/time when not specified.

@ProviderFor(CaptureMutations)
final captureMutationsProvider = CaptureMutationsProvider._();

/// Notifier for quick-capture task mutations.
///
/// Wraps [TaskRepository.createTask] with capture-specific defaults:
/// all captured tasks land in Inbox with status='inbox'.
/// Falls back to settings defaults for energy/time when not specified.
final class CaptureMutationsProvider
    extends $AsyncNotifierProvider<CaptureMutations, void> {
  /// Notifier for quick-capture task mutations.
  ///
  /// Wraps [TaskRepository.createTask] with capture-specific defaults:
  /// all captured tasks land in Inbox with status='inbox'.
  /// Falls back to settings defaults for energy/time when not specified.
  CaptureMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'captureMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$captureMutationsHash();

  @$internal
  @override
  CaptureMutations create() => CaptureMutations();
}

String _$captureMutationsHash() => r'ddce8d16eb5f3516d7665c926a56ab1449d13802';

/// Notifier for quick-capture task mutations.
///
/// Wraps [TaskRepository.createTask] with capture-specific defaults:
/// all captured tasks land in Inbox with status='inbox'.
/// Falls back to settings defaults for energy/time when not specified.

abstract class _$CaptureMutations extends $AsyncNotifier<void> {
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
