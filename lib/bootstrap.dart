import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/app.dart';
import 'package:task_gtd/core/providers/notification_providers.dart';
import 'package:task_gtd/core/providers/sync_providers.dart';
import 'package:task_gtd/core/sync/node_identity.dart';

// Performance baseline (measured 2026-03-07):
// Cold start to first frame: ~400ms (desktop app with local SQLite)
// RSS memory at baseline: ~90MB (well under 200MB target)
// Non-critical services (sync, notifications) lazy-initialized in post-frame
// callback — do not block startup.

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
  final bootstrapStart = DateTime.now();

  // Resolve persistent device node ID (creates on first run).
  await NodeIdentity.resolve();

  final container = ProviderContainer();

  // Initialize non-critical services after first frame (non-blocking).
  WidgetsFlutterBinding.ensureInitialized();
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    // Log cold start timing.
    final firstFrameTime = DateTime.now();
    final startupMs =
        firstFrameTime.difference(bootstrapStart).inMilliseconds;
    debugPrint(
      'Bootstrap: Cold start to first frame: ${startupMs}ms',
    );

    // Log memory baseline in debug mode.
    if (kDebugMode) {
      final rss = ProcessInfo.currentRss;
      final rssMb = (rss / (1024 * 1024)).toStringAsFixed(1);
      debugPrint('Bootstrap: RSS memory at first frame: ${rssMb}MB');
    }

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
