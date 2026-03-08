import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';

/// ThemeExtension providing warm design tokens for TaskGTD.
///
/// Provides border radii, warm-tinted shadows, surface tokens, and
/// density values accessible via:
///
/// ```dart
/// final warmth = Theme.of(context).extension<WarmthTheme>()!;
/// warmth.cardRadius   // 14.0
/// warmth.cardShadow   // warm-tinted soft shadow
/// ```
///
/// Registered in both light and dark themes via [WarmthTheme.light]
/// and [WarmthTheme.dark] factory constructors.
@immutable
class WarmthTheme extends ThemeExtension<WarmthTheme> {
  /// Creates a [WarmthTheme] with all required tokens.
  const WarmthTheme({
    // Border radii
    required this.cardRadius,
    required this.buttonRadius,
    required this.inputRadius,
    required this.dialogRadius,
    required this.checkboxRadius,
    // Shadows
    required this.cardShadow,
    required this.dialogShadow,
    required this.hoverShadow,
    // Surfaces
    required this.sidebarSurface,
    required this.contentSurface,
    required this.cardSurface,
    // Density
    required this.listItemVerticalPadding,
    required this.sidebarItemVerticalPadding,
    required this.detailPanelGap,
  });

  /// Light mode warm tokens.
  factory WarmthTheme.light() {
    return const WarmthTheme(
      // Radii per CONTEXT.md
      cardRadius: 14,
      buttonRadius: 10,
      inputRadius: 8,
      dialogRadius: 18,
      checkboxRadius: 10,
      // Warm-tinted soft shadows (brown/amber at ~3-5% opacity)
      cardShadow: [
        BoxShadow(
          color: AppColors.shadowTint,
          blurRadius: 10,
          offset: Offset(0, 2),
        ),
        BoxShadow(
          color: Color(0x088B7355),
          blurRadius: 4,
          offset: Offset(0, 1),
        ),
      ],
      dialogShadow: [
        BoxShadow(
          color: Color(0x1A8B7355),
          blurRadius: 24,
          offset: Offset(0, 8),
        ),
        BoxShadow(
          color: Color(0x0D8B7355),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
      ],
      hoverShadow: [
        BoxShadow(
          color: Color(0x0A8B7355),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
      ],
      // Surfaces
      sidebarSurface: AppColors.sidebarBackground,
      contentSurface: AppColors.background,
      cardSurface: AppColors.surface,
      // Density (comfortable defaults)
      listItemVerticalPadding: 14,
      sidebarItemVerticalPadding: 10,
      detailPanelGap: 10,
    );
  }

  /// Dark mode warm tokens.
  factory WarmthTheme.dark() {
    return const WarmthTheme(
      // Same radii for both modes
      cardRadius: 14,
      buttonRadius: 10,
      inputRadius: 8,
      dialogRadius: 18,
      checkboxRadius: 10,
      // Dark shadows — deeper, less warm tint
      cardShadow: [
        BoxShadow(
          color: AppColors.darkShadowTint,
          blurRadius: 12,
          offset: Offset(0, 3),
        ),
        BoxShadow(
          color: Color(0x0A000000),
          blurRadius: 4,
          offset: Offset(0, 1),
        ),
      ],
      dialogShadow: [
        BoxShadow(
          color: Color(0x40000000),
          blurRadius: 32,
          offset: Offset(0, 12),
        ),
        BoxShadow(
          color: Color(0x20000000),
          blurRadius: 8,
          offset: Offset(0, 4),
        ),
      ],
      hoverShadow: [
        BoxShadow(
          color: Color(0x14000000),
          blurRadius: 10,
          offset: Offset(0, 2),
        ),
      ],
      // Surfaces
      sidebarSurface: AppColors.darkSidebarBackground,
      contentSurface: AppColors.darkBackground,
      cardSurface: AppColors.darkSurface,
      // Same density defaults
      listItemVerticalPadding: 14,
      sidebarItemVerticalPadding: 10,
      detailPanelGap: 10,
    );
  }

  // ── Border Radii ─────────────────────────────────────────────

  /// Card corner radius — noticeably rounded but not bubbly.
  final double cardRadius;

  /// Button corner radius.
  final double buttonRadius;

  /// Input field corner radius.
  final double inputRadius;

  /// Dialog corner radius — most generous.
  final double dialogRadius;

  /// Checkbox corner radius — rounded per Wunderlist style.
  final double checkboxRadius;

  // ── Shadows ──────────────────────────────────────────────────

  /// Soft warm shadow for cards — subtle float above background.
  final List<BoxShadow> cardShadow;

  /// Stronger warm shadow for dialogs and elevated surfaces.
  final List<BoxShadow> dialogShadow;

  /// Subtle hover state shadow for interactive elements.
  final List<BoxShadow> hoverShadow;

  // ── Surfaces ─────────────────────────────────────────────────

  /// Sidebar surface color (mode-aware).
  final Color sidebarSurface;

  /// Main content area surface color (mode-aware).
  final Color contentSurface;

  /// Card/elevated element surface color (mode-aware).
  final Color cardSurface;

  // ── Density ──────────────────────────────────────────────────

  /// Vertical padding for list items (comfortable default: 14px).
  final double listItemVerticalPadding;

  /// Vertical padding for sidebar items (generous: 10px).
  final double sidebarItemVerticalPadding;

  /// Gap between detail panel sections (tighter: 10px).
  final double detailPanelGap;

  // ── BorderRadius helpers ─────────────────────────────────────

  /// Card border radius as [BorderRadius].
  BorderRadius get cardBorderRadius => BorderRadius.circular(cardRadius);

  /// Button border radius as [BorderRadius].
  BorderRadius get buttonBorderRadius => BorderRadius.circular(buttonRadius);

  /// Input border radius as [BorderRadius].
  BorderRadius get inputBorderRadius => BorderRadius.circular(inputRadius);

  /// Dialog border radius as [BorderRadius].
  BorderRadius get dialogBorderRadius => BorderRadius.circular(dialogRadius);

  // ── ThemeExtension overrides ─────────────────────────────────

  @override
  WarmthTheme copyWith({
    double? cardRadius,
    double? buttonRadius,
    double? inputRadius,
    double? dialogRadius,
    double? checkboxRadius,
    List<BoxShadow>? cardShadow,
    List<BoxShadow>? dialogShadow,
    List<BoxShadow>? hoverShadow,
    Color? sidebarSurface,
    Color? contentSurface,
    Color? cardSurface,
    double? listItemVerticalPadding,
    double? sidebarItemVerticalPadding,
    double? detailPanelGap,
  }) {
    return WarmthTheme(
      cardRadius: cardRadius ?? this.cardRadius,
      buttonRadius: buttonRadius ?? this.buttonRadius,
      inputRadius: inputRadius ?? this.inputRadius,
      dialogRadius: dialogRadius ?? this.dialogRadius,
      checkboxRadius: checkboxRadius ?? this.checkboxRadius,
      cardShadow: cardShadow ?? this.cardShadow,
      dialogShadow: dialogShadow ?? this.dialogShadow,
      hoverShadow: hoverShadow ?? this.hoverShadow,
      sidebarSurface: sidebarSurface ?? this.sidebarSurface,
      contentSurface: contentSurface ?? this.contentSurface,
      cardSurface: cardSurface ?? this.cardSurface,
      listItemVerticalPadding:
          listItemVerticalPadding ?? this.listItemVerticalPadding,
      sidebarItemVerticalPadding:
          sidebarItemVerticalPadding ?? this.sidebarItemVerticalPadding,
      detailPanelGap: detailPanelGap ?? this.detailPanelGap,
    );
  }

  @override
  WarmthTheme lerp(WarmthTheme? other, double t) {
    if (other is! WarmthTheme) return this;
    return WarmthTheme(
      cardRadius: lerpDouble(cardRadius, other.cardRadius, t)!,
      buttonRadius: lerpDouble(buttonRadius, other.buttonRadius, t)!,
      inputRadius: lerpDouble(inputRadius, other.inputRadius, t)!,
      dialogRadius: lerpDouble(dialogRadius, other.dialogRadius, t)!,
      checkboxRadius: lerpDouble(checkboxRadius, other.checkboxRadius, t)!,
      cardShadow:
          BoxShadow.lerpList(cardShadow, other.cardShadow, t) ?? cardShadow,
      dialogShadow:
          BoxShadow.lerpList(dialogShadow, other.dialogShadow, t) ??
              dialogShadow,
      hoverShadow:
          BoxShadow.lerpList(hoverShadow, other.hoverShadow, t) ??
              hoverShadow,
      sidebarSurface:
          Color.lerp(sidebarSurface, other.sidebarSurface, t)!,
      contentSurface:
          Color.lerp(contentSurface, other.contentSurface, t)!,
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      listItemVerticalPadding: lerpDouble(
        listItemVerticalPadding,
        other.listItemVerticalPadding,
        t,
      )!,
      sidebarItemVerticalPadding: lerpDouble(
        sidebarItemVerticalPadding,
        other.sidebarItemVerticalPadding,
        t,
      )!,
      detailPanelGap:
          lerpDouble(detailPanelGap, other.detailPanelGap, t)!,
    );
  }
}
