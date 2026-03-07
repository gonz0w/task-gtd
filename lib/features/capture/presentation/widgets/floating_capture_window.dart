import 'dart:developer';

import 'package:window_manager/window_manager.dart';

/// Manages floating capture window behavior.
///
/// For v1, "floating capture" means bringing the app window to front
/// when the system-wide hotkey fires, showing the capture dialog,
/// and optionally sending the app back to the background after capture.
///
/// True floating window (separate OS window above other apps) requires
/// platform-specific code beyond window_manager's scope. This is
/// documented as a v2 enhancement.
class FloatingCaptureManager {
  FloatingCaptureManager._();

  static bool _wasMinimized = false;

  /// Brings the app window to front for capture.
  ///
  /// Tracks whether the window was minimized so it can be restored
  /// to its previous state after capture completes.
  static Future<void> bringToFront() async {
    try {
      _wasMinimized = await windowManager.isMinimized();
      if (_wasMinimized) {
        await windowManager.restore();
      }
      await windowManager.focus();
    } on Exception catch (e) {
      log('FloatingCaptureManager: failed to bring to front: $e');
    }
  }

  /// Sends the app window back if it was previously minimized.
  ///
  /// Called after capture dialog closes if the app was brought to front
  /// from a minimized state.
  static Future<void> restorePreviousState() async {
    try {
      if (_wasMinimized) {
        await windowManager.minimize();
        _wasMinimized = false;
      }
    } on Exception catch (e) {
      log('FloatingCaptureManager: failed to restore state: $e');
    }
  }
}
