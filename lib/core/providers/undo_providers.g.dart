// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'undo_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the singleton [UndoService] for the app.
///
/// Kept alive for the app's lifetime so the undo stack persists
/// across navigation and state changes.

@ProviderFor(undoService)
final undoServiceProvider = UndoServiceProvider._();

/// Provides the singleton [UndoService] for the app.
///
/// Kept alive for the app's lifetime so the undo stack persists
/// across navigation and state changes.

final class UndoServiceProvider
    extends $FunctionalProvider<UndoService, UndoService, UndoService>
    with $Provider<UndoService> {
  /// Provides the singleton [UndoService] for the app.
  ///
  /// Kept alive for the app's lifetime so the undo stack persists
  /// across navigation and state changes.
  UndoServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'undoServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$undoServiceHash();

  @$internal
  @override
  $ProviderElement<UndoService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UndoService create(Ref ref) {
    return undoService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UndoService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UndoService>(value),
    );
  }
}

String _$undoServiceHash() => r'd7685e38bb62d356f7e325cee23e830dfd2900ac';
