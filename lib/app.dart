import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/app_theme.dart';

/// Root application widget.
///
/// Applies the warm Wunderlist-inspired theme and sets up
/// MaterialApp with routing (placeholder for now).
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'TaskGTD',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const Scaffold(
        body: Center(
          child: Text('TaskGTD'),
        ),
      ),
    );
  }
}
