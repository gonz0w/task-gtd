import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/app.dart';
import 'package:task_gtd/core/providers/sync_providers.dart';
import 'package:task_gtd/core/sync/node_identity.dart';

/// Initializes the app with database and provider scope.
///
/// Resolves the persistent device node ID before creating the
/// provider scope so that [HlcService] can be provided synchronously.
///
/// After first frame, initializes the sync lifecycle (non-blocking).
/// If sync initialization fails, the app continues without sync.
Future<void> bootstrap() async {
  // Resolve persistent device node ID (creates on first run).
  await NodeIdentity.resolve();

  final container = ProviderContainer();

  // Initialize sync after first frame (non-blocking).
  WidgetsFlutterBinding.ensureInitialized();
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      final lifecycle = container.read(syncLifecycleProvider);
      await lifecycle.initialize();
    } catch (e) {
      debugPrint('Bootstrap: Sync initialization failed — $e');
      // App works without sync
    }
  });

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const App(),
    ),
  );
}
