import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/routing/app_router.dart';
import 'package:task_gtd/core/theme/app_theme.dart';

/// Root application widget.
///
/// Uses `MaterialApp.router` with go_router for declarative routing
/// and applies the warm Wunderlist-inspired theme.
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'TaskGTD',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
