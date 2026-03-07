import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/providers/undo_providers.dart';
import 'package:task_gtd/core/routing/app_router.dart';
import 'package:task_gtd/core/theme/app_theme.dart';
import 'package:task_gtd/core/theme/scroll_physics.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart';

/// Root application widget.
///
/// Uses `MaterialApp.router` with go_router for declarative routing
/// and applies the warm Wunderlist-inspired theme.
///
/// Theme mode is driven by the persisted user preference via
/// [themeModeProvider]. Defaults to [ThemeMode.system] until changed.
///
/// [AppScrollBehavior] applies platform-specific scroll physics globally:
/// macOS gets [BouncingScrollPhysics], Linux gets [ClampingScrollPhysics].
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final currentThemeMode =
        ref.watch(themeModeProvider).asData?.value ?? ThemeMode.system;

    return MaterialApp.router(
      title: 'TaskGTD',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      scrollBehavior: AppScrollBehavior(),
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: currentThemeMode,
      routerConfig: router,
    );
  }
}
