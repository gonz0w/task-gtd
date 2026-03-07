import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/app.dart';
import 'package:task_gtd/core/providers/notification_providers.dart';
import 'package:task_gtd/core/providers/sync_providers.dart';
import 'package:task_gtd/core/sync/node_identity.dart';

/// Initializes the app with database and provider scope.
///
/// Resolves the persistent device node ID before creating the
/// provider scope so that [HlcService] can be provided synchronously.
///
/// After first frame, initializes non-critical services (non-blocking):
/// - Sync lifecycle
/// - Notification service
///
/// If any non-critical initialization fails, the app continues without it.
Future<void> bootstrap() async {
  // Resolve persistent device node ID (creates on first run).
  await NodeIdentity.resolve();

  final container = ProviderContainer();

  // Initialize non-critical services after first frame (non-blocking).
  WidgetsFlutterBinding.ensureInitialized();
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    // Sync lifecycle.
    try {
      final lifecycle = container.read(syncLifecycleProvider);
      await lifecycle.initialize();
    } catch (e) {
      debugPrint('Bootstrap: Sync initialization failed — $e');
      // App works without sync
    }

    // Notification service.
    try {
      final notificationService =
          container.read(notificationServiceProvider);
      await notificationService.initialize();
      // Trigger the scheduler to reschedule all reminders.
      container.read(notificationSchedulerProvider);
    } catch (e) {
      debugPrint('Bootstrap: Notification initialization failed — $e');
      // App works without notifications
    }
  });

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const App(),
    ),
  );
}
