import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/app.dart';
import 'package:task_gtd/core/sync/node_identity.dart';

/// Initializes the app with database and provider scope.
///
/// Resolves the persistent device node ID before creating the
/// provider scope so that [HlcService] can be provided synchronously.
Future<void> bootstrap() async {
  // Resolve persistent device node ID (creates on first run).
  await NodeIdentity.resolve();

  runApp(
    const ProviderScope(
      child: App(),
    ),
  );
}
