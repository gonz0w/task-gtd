import 'package:flutter/widgets.dart';

/// Returns `true` when the OS accessibility setting to reduce motion is active.
///
/// When true, animations should be toned down or skipped:
/// - Page transitions should use [Duration.zero] or very short duration
/// - Stagger animations should be skipped (instant render)
/// - Celebrations should show static content only
///
/// Checks [MediaQueryData.disableAnimations] which maps to:
/// - macOS: System Preferences > Accessibility > Display > Reduce motion
/// - Linux: GTK `gtk-enable-animations` setting (GNOME, etc.)
bool shouldReduceMotion(BuildContext context) =>
    MediaQuery.of(context).disableAnimations;
