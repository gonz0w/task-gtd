import 'package:flutter/widgets.dart';

/// Spacing constants on a strict 4px grid.
///
/// Use these throughout the app instead of hardcoded pixel values
/// to ensure consistent visual rhythm. All values are multiples of 4.
///
/// For Flex layout gaps, consider the `gap` package which provides
/// `Gap(Spacing.md)` as a semantic alternative to `SizedBox`.
///
/// ```dart
/// // In a Column:
/// Gap(Spacing.md) // 12px gap
///
/// // In Padding:
/// EdgeInsets.all(Spacing.lg) // 16px all sides
/// ```
abstract final class Spacing {
  /// 4px — extra-small. Icon-to-text spacing, tight gaps.
  static const double xs = 4;

  /// 8px — small. Compact padding, inner element spacing.
  static const double sm = 8;

  /// 12px — medium. Default content gaps, form field spacing.
  static const double md = 12;

  /// 16px — large. Section padding, card content insets.
  static const double lg = 16;

  /// 24px — extra-large. Group spacing, panel gaps.
  static const double xl = 24;

  /// 32px — 2x extra-large. Major section breaks.
  static const double xxl = 32;

  /// 48px — 3x extra-large. Page-level margins, hero spacing.
  static const double xxxl = 48;

  // ── Common EdgeInsets shortcuts ─────────────────────────────

  /// Symmetric horizontal padding at [lg] (16px).
  static const EdgeInsets horizontalLg =
      EdgeInsets.symmetric(horizontal: lg);

  /// Symmetric horizontal padding at [xl] (24px).
  static const EdgeInsets horizontalXl =
      EdgeInsets.symmetric(horizontal: xl);

  /// All-sides padding at [lg] (16px).
  static const EdgeInsets allLg = EdgeInsets.all(lg);

  /// All-sides padding at [md] (12px).
  static const EdgeInsets allMd = EdgeInsets.all(md);

  /// All-sides padding at [sm] (8px).
  static const EdgeInsets allSm = EdgeInsets.all(sm);
}
