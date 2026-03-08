import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/theme/colors.dart';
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

/// Shows a compact, subtle floating toast with an undo action.
///
/// Positioned above the bottom input bar with a warm aesthetic that
/// matches the Wunderlist-inspired design. Auto-dismisses in 3 seconds.
void showUndoSnackBar(String description, UndoService undoService) {
  final messenger = rootScaffoldMessengerKey.currentState;
  if (messenger == null) return;

  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        description,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
      action: SnackBarAction(
        label: 'Undo',
        textColor: AppColors.primaryLight,
        onPressed: () {
          undoService.undo();
        },
      ),
      duration: const Duration(seconds: 3),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 2,
      // Sit above the InlineAddTask bar (~52px) with breathing room.
      // Use symmetric horizontal margins so the snackbar stays on-screen
      // regardless of window width or sidebar state.
      margin: const EdgeInsets.symmetric(horizontal: 16).copyWith(bottom: 64),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      dismissDirection: DismissDirection.horizontal,
    ),
  );
}
