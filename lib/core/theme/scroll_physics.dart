import 'dart:io' show Platform;

import 'package:flutter/material.dart';

/// Returns platform-appropriate scroll physics.
///
/// macOS: [BouncingScrollPhysics] (iOS-like bounce at edges)
/// Linux: [ClampingScrollPhysics] (Android-like hard stop at edges)
///
/// Applied globally via [AppScrollBehavior] on [MaterialApp.router].
ScrollPhysics get platformScrollPhysics =>
    Platform.isMacOS
        ? const BouncingScrollPhysics()
        : const ClampingScrollPhysics();

/// Custom scroll behavior that applies [platformScrollPhysics] globally.
///
/// Set on `MaterialApp.router(scrollBehavior: AppScrollBehavior())` to
/// ensure all scrollable widgets use platform-appropriate physics without
/// individual `physics:` overrides.
class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return platformScrollPhysics;
  }
}
