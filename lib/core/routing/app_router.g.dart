// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the [GoRouter] instance for the entire app.
///
/// Uses [StatefulShellRoute.indexedStack] so each GTD section
/// preserves its own navigation state independently.
///
/// Branch index mapping:
///   0: Inbox, 1: Today, 2: Upcoming, 3: Anytime,
///   4: Someday, 5: Waiting For, 6: Logbook,
///   7: Contexts, 8: Tags

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Provides the [GoRouter] instance for the entire app.
///
/// Uses [StatefulShellRoute.indexedStack] so each GTD section
/// preserves its own navigation state independently.
///
/// Branch index mapping:
///   0: Inbox, 1: Today, 2: Upcoming, 3: Anytime,
///   4: Someday, 5: Waiting For, 6: Logbook,
///   7: Contexts, 8: Tags

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Provides the [GoRouter] instance for the entire app.
  ///
  /// Uses [StatefulShellRoute.indexedStack] so each GTD section
  /// preserves its own navigation state independently.
  ///
  /// Branch index mapping:
  ///   0: Inbox, 1: Today, 2: Upcoming, 3: Anytime,
  ///   4: Someday, 5: Waiting For, 6: Logbook,
  ///   7: Contexts, 8: Tags
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'487656d475d9a9cb94b750b58519c48258be7b08';
