// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shell_page.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for the currently selected task ID.
///
/// When non-null, the detail panel is shown on the right side.
/// When null, only the task list is shown (2-column layout).

@ProviderFor(SelectedTaskId)
final selectedTaskIdProvider = SelectedTaskIdProvider._();

/// Provider for the currently selected task ID.
///
/// When non-null, the detail panel is shown on the right side.
/// When null, only the task list is shown (2-column layout).
final class SelectedTaskIdProvider
    extends $NotifierProvider<SelectedTaskId, String?> {
  /// Provider for the currently selected task ID.
  ///
  /// When non-null, the detail panel is shown on the right side.
  /// When null, only the task list is shown (2-column layout).
  SelectedTaskIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedTaskIdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedTaskIdHash();

  @$internal
  @override
  SelectedTaskId create() => SelectedTaskId();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$selectedTaskIdHash() => r'6006544d7fcf79e62829bbf329e86bf6aa59a835';

/// Provider for the currently selected task ID.
///
/// When non-null, the detail panel is shown on the right side.
/// When null, only the task list is shown (2-column layout).

abstract class _$SelectedTaskId extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
