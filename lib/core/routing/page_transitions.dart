import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Fade-through page transition for lateral sidebar navigation.
///
/// Uses [FadeThroughTransition] from the animations package.
/// Current view fades out briefly, new view fades in. ~250ms.
/// Clean, calm, no implied spatial relationship.
class FadeThroughPage<T> extends CustomTransitionPage<T> {
  FadeThroughPage({
    required super.child,
    super.key,
    super.name,
  }) : super(
          transitionDuration: const Duration(milliseconds: 250),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeThroughTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              child: child,
            );
          },
        );
}

/// Shared-axis vertical page transition for drill-down navigation.
///
/// Uses [SharedAxisTransition] with [SharedAxisTransitionType.vertical]
/// from the animations package. Content slides up and slightly scales in,
/// implying depth. Back reverses the motion. ~300ms.
class SharedAxisPage<T> extends CustomTransitionPage<T> {
  SharedAxisPage({
    required super.child,
    super.key,
    super.name,
  }) : super(
          transitionDuration: const Duration(milliseconds: 300),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SharedAxisTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              transitionType: SharedAxisTransitionType.vertical,
              child: child,
            );
          },
        );
}

/// Scale-up + fade transition builder for dialogs.
///
/// Dialog scales from 95% to 100% while fading in. Reverse on close.
/// Subtle, modern. ~200ms with [Curves.easeOut].
Widget dialogScaleTransitionBuilder(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  return ScaleTransition(
    scale: Tween<double>(begin: 0.95, end: 1).animate(
      CurvedAnimation(parent: animation, curve: Curves.easeOut),
    ),
    child: FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
  );
}

/// No-transition page for cases where instant switch is needed.
///
/// Wraps [CustomTransitionPage] with zero-duration transitions.
class NoTransitionPage<T> extends CustomTransitionPage<T> {
  NoTransitionPage({
    required super.child,
    super.key,
    super.name,
  }) : super(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return child;
          },
        );
}
