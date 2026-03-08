import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';

/// Returns platform-appropriate scroll physics.
///
/// macOS: [BouncingScrollPhysics] (iOS-like bounce at edges)
/// Linux/other: [ClampingScrollPhysics] (Android-like hard stop at edges)
///
/// Uses [defaultTargetPlatform] instead of dart:io [Platform] to avoid
/// breaking web compilation if the app is ever compiled for web.
/// Applied globally via [AppScrollBehavior] on [MaterialApp.router].
ScrollPhysics get platformScrollPhysics =>
    defaultTargetPlatform == TargetPlatform.macOS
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
