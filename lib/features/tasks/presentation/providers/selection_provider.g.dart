// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'selection_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Tracks the set of currently selected task IDs for batch operations.
///
/// Used by TaskRow for multi-select (Ctrl+click, Shift+click) and by
/// BatchActionBar for batch delete/complete/move operations.

@ProviderFor(SelectedTaskIds)
final selectedTaskIdsProvider = SelectedTaskIdsProvider._();

/// Tracks the set of currently selected task IDs for batch operations.
///
/// Used by TaskRow for multi-select (Ctrl+click, Shift+click) and by
/// BatchActionBar for batch delete/complete/move operations.
final class SelectedTaskIdsProvider
    extends $NotifierProvider<SelectedTaskIds, Set<String>> {
  /// Tracks the set of currently selected task IDs for batch operations.
  ///
  /// Used by TaskRow for multi-select (Ctrl+click, Shift+click) and by
  /// BatchActionBar for batch delete/complete/move operations.
  SelectedTaskIdsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedTaskIdsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedTaskIdsHash();

  @$internal
  @override
  SelectedTaskIds create() => SelectedTaskIds();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$selectedTaskIdsHash() => r'98c9eff3105e384865606703fb47a46719fa711b';

/// Tracks the set of currently selected task IDs for batch operations.
///
/// Used by TaskRow for multi-select (Ctrl+click, Shift+click) and by
/// BatchActionBar for batch delete/complete/move operations.

abstract class _$SelectedTaskIds extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Tracks the last-clicked task index for Shift+click range selection.
///
/// When the user clicks a task, the anchor is set to that index.
/// On Shift+click, all tasks between anchor and clicked index are selected.

@ProviderFor(SelectionAnchor)
final selectionAnchorProvider = SelectionAnchorProvider._();

/// Tracks the last-clicked task index for Shift+click range selection.
///
/// When the user clicks a task, the anchor is set to that index.
/// On Shift+click, all tasks between anchor and clicked index are selected.
final class SelectionAnchorProvider
    extends $NotifierProvider<SelectionAnchor, int?> {
  /// Tracks the last-clicked task index for Shift+click range selection.
  ///
  /// When the user clicks a task, the anchor is set to that index.
  /// On Shift+click, all tasks between anchor and clicked index are selected.
  SelectionAnchorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectionAnchorProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectionAnchorHash();

  @$internal
  @override
  SelectionAnchor create() => SelectionAnchor();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$selectionAnchorHash() => r'43fee724ad0c0ca1f2363e9dc4c1248982271fe4';

/// Tracks the last-clicked task index for Shift+click range selection.
///
/// When the user clicks a task, the anchor is set to that index.
/// On Shift+click, all tasks between anchor and clicked index are selected.

abstract class _$SelectionAnchor extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
