import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/app.dart';

/// Initializes the app with database and provider scope.
Future<void> bootstrap() async {
  runApp(
    const ProviderScope(
      child: App(),
    ),
  );
}
