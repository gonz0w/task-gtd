import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/undo/undo_service.dart';

part 'undo_providers.g.dart';

/// Provides the singleton [UndoService] for the app.
///
/// Kept alive for the app's lifetime so the undo stack persists
/// across navigation and state changes.
@Riverpod(keepAlive: true)
UndoService undoService(Ref ref) {
  return UndoService();
}

/// Global key for accessing the root [ScaffoldMessengerState].
///
/// Used by mutation providers to show undo snackbars without
/// needing a BuildContext. Set on [MaterialApp.scaffoldMessengerKey].
final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Shows a floating undo snackbar with the action description.
///
/// The "Undo" button calls [UndoService.undo] to reverse the action.
/// Duration: 5 seconds. Behavior: floating for modern look.
void showUndoSnackBar(String description, UndoService undoService) {
  final messenger = rootScaffoldMessengerKey.currentState;
  if (messenger == null) return;

  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Text(description),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          undoService.undo();
        },
      ),
      duration: const Duration(seconds: 5),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
