// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'focus_session_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Manages the complete focus session lifecycle.
///
/// State is `FocusSessionState?` — null means no active session.
/// Uses `keepAlive: true` to prevent auto-dispose during navigation so the
/// session survives sidebar switching.

@ProviderFor(FocusSession)
final focusSessionProvider = FocusSessionProvider._();

/// Manages the complete focus session lifecycle.
///
/// State is `FocusSessionState?` — null means no active session.
/// Uses `keepAlive: true` to prevent auto-dispose during navigation so the
/// session survives sidebar switching.
final class FocusSessionProvider
    extends $NotifierProvider<FocusSession, FocusSessionState?> {
  /// Manages the complete focus session lifecycle.
  ///
  /// State is `FocusSessionState?` — null means no active session.
  /// Uses `keepAlive: true` to prevent auto-dispose during navigation so the
  /// session survives sidebar switching.
  FocusSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'focusSessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$focusSessionHash();

  @$internal
  @override
  FocusSession create() => FocusSession();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FocusSessionState? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FocusSessionState?>(value),
    );
  }
}

String _$focusSessionHash() => r'bc8dad988c347537c9b109ee901972a1ffbd26b8';

/// Manages the complete focus session lifecycle.
///
/// State is `FocusSessionState?` — null means no active session.
/// Uses `keepAlive: true` to prevent auto-dispose during navigation so the
/// session survives sidebar switching.

abstract class _$FocusSession extends $Notifier<FocusSessionState?> {
  FocusSessionState? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<FocusSessionState?, FocusSessionState?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FocusSessionState?, FocusSessionState?>,
              FocusSessionState?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Whether a focus session is currently active.
///
/// Useful for navigation guards and conditional UI elements.

@ProviderFor(isSessionActive)
final isSessionActiveProvider = IsSessionActiveProvider._();

/// Whether a focus session is currently active.
///
/// Useful for navigation guards and conditional UI elements.

final class IsSessionActiveProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether a focus session is currently active.
  ///
  /// Useful for navigation guards and conditional UI elements.
  IsSessionActiveProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isSessionActiveProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isSessionActiveHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return isSessionActive(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isSessionActiveHash() => r'3a7226eac7d7e283be94618f1e7fee6465f1a37e';

/// Provides task suggestions for the active focus session.
///
/// Watches the session state for energy level and remaining time,
/// and the next-action task list. Re-filters as time decreases so
/// tasks with estimates exceeding remaining time drop off dynamically.
///
/// Respects the energy-aware filtering toggle from settings. When
/// disabled, the energy filter is bypassed and all energy levels are shown.
///
/// Returns empty list if no session is active.

@ProviderFor(focusSuggestions)
final focusSuggestionsProvider = FocusSuggestionsProvider._();

/// Provides task suggestions for the active focus session.
///
/// Watches the session state for energy level and remaining time,
/// and the next-action task list. Re-filters as time decreases so
/// tasks with estimates exceeding remaining time drop off dynamically.
///
/// Respects the energy-aware filtering toggle from settings. When
/// disabled, the energy filter is bypassed and all energy levels are shown.
///
/// Returns empty list if no session is active.

final class FocusSuggestionsProvider
    extends
        $FunctionalProvider<
          List<SuggestedTask>,
          List<SuggestedTask>,
          List<SuggestedTask>
        >
    with $Provider<List<SuggestedTask>> {
  /// Provides task suggestions for the active focus session.
  ///
  /// Watches the session state for energy level and remaining time,
  /// and the next-action task list. Re-filters as time decreases so
  /// tasks with estimates exceeding remaining time drop off dynamically.
  ///
  /// Respects the energy-aware filtering toggle from settings. When
  /// disabled, the energy filter is bypassed and all energy levels are shown.
  ///
  /// Returns empty list if no session is active.
  FocusSuggestionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'focusSuggestionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$focusSuggestionsHash();

  @$internal
  @override
  $ProviderElement<List<SuggestedTask>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<SuggestedTask> create(Ref ref) {
    return focusSuggestions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<SuggestedTask> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<SuggestedTask>>(value),
    );
  }
}

String _$focusSuggestionsHash() => r'c7b1487ae0b8e109bd18179fad497576094bbd63';
