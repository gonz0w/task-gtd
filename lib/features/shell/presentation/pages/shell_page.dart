import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Main shell layout with sidebar and content area.
///
/// Wraps the [StatefulNavigationShell] from go_router, providing
/// the sidebar navigation alongside the routed content.
/// The full sidebar implementation is built in Task 2.
class ShellPage extends StatelessWidget {
  const ShellPage({required this.navigationShell, super.key});

  /// The navigation shell from go_router's [StatefulShellRoute].
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    // Placeholder — Task 2 adds the full sidebar layout.
    return Scaffold(
      body: navigationShell,
    );
  }
}
