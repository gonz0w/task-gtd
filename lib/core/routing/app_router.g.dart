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
///   0: Inbox, 1: Review, 2: Today, 3: Upcoming, 4: Next Actions,
///   5: Someday, 6: Waiting For, 7: Logbook,
///   8: Contexts (hidden from sidebar), 9: Tags (hidden from sidebar),
///   10: Clarify, 11: Dashboard,
///   12: Projects, 13: Areas, 14: Settings, 15: Habits, 16: Focus

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Provides the [GoRouter] instance for the entire app.
///
/// Uses [StatefulShellRoute.indexedStack] so each GTD section
/// preserves its own navigation state independently.
///
/// Branch index mapping:
///   0: Inbox, 1: Review, 2: Today, 3: Upcoming, 4: Next Actions,
///   5: Someday, 6: Waiting For, 7: Logbook,
///   8: Contexts (hidden from sidebar), 9: Tags (hidden from sidebar),
///   10: Clarify, 11: Dashboard,
///   12: Projects, 13: Areas, 14: Settings, 15: Habits, 16: Focus

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Provides the [GoRouter] instance for the entire app.
  ///
  /// Uses [StatefulShellRoute.indexedStack] so each GTD section
  /// preserves its own navigation state independently.
  ///
  /// Branch index mapping:
  ///   0: Inbox, 1: Review, 2: Today, 3: Upcoming, 4: Next Actions,
  ///   5: Someday, 6: Waiting For, 7: Logbook,
  ///   8: Contexts (hidden from sidebar), 9: Tags (hidden from sidebar),
  ///   10: Clarify, 11: Dashboard,
  ///   12: Projects, 13: Areas, 14: Settings, 15: Habits, 16: Focus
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

String _$appRouterHash() => r'6eaa50795630e059c3cc2c3dde2ddc4a329304e4';
