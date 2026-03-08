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
///   0: Inbox, 1: Today, 2: Upcoming, 3: Next Actions,
///   4: Someday, 5: Waiting For, 6: Logbook,
///   7: Contexts, 8: Tags, 9: Clarify, 10: Dashboard, 11: Review,
///   12: Projects, 13: Areas, 14: Settings

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Provides the [GoRouter] instance for the entire app.
///
/// Uses [StatefulShellRoute.indexedStack] so each GTD section
/// preserves its own navigation state independently.
///
/// Branch index mapping:
///   0: Inbox, 1: Today, 2: Upcoming, 3: Next Actions,
///   4: Someday, 5: Waiting For, 6: Logbook,
///   7: Contexts, 8: Tags, 9: Clarify, 10: Dashboard, 11: Review,
///   12: Projects, 13: Areas, 14: Settings

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Provides the [GoRouter] instance for the entire app.
  ///
  /// Uses [StatefulShellRoute.indexedStack] so each GTD section
  /// preserves its own navigation state independently.
  ///
  /// Branch index mapping:
  ///   0: Inbox, 1: Today, 2: Upcoming, 3: Next Actions,
  ///   4: Someday, 5: Waiting For, 6: Logbook,
  ///   7: Contexts, 8: Tags, 9: Clarify, 10: Dashboard, 11: Review,
  ///   12: Projects, 13: Areas, 14: Settings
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

String _$appRouterHash() => r'e60e91af89550f5faaa28b092f00d819cd921a21';
