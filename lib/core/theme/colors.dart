import 'package:flutter/material.dart';

/// Warm Wunderlist-inspired color palette for TaskGTD.
///
/// Colors are warm-toned to evoke the classic Wunderlist aesthetic:
/// warm blues, creams, soft grays — never pure black or pure white.
///
/// Includes both light and dark mode variants. Use [isDark] helper
/// to pick the correct variant when referencing AppColors directly
/// in widgets.
abstract final class AppColors {
  // ── Primary ──────────────────────────────────────────────────
  /// Warm Wunderlist-style blue, used for primary actions and accents.
  static const Color primary = Color(0xFF4A90D9);

  /// Darker variant for hover/pressed states.
  static const Color primaryDark = Color(0xFF3A7BC8);

  /// Lighter variant for backgrounds and highlights.
  static const Color primaryLight = Color(0xFF7FB3E8);

  // ── Warm Accent (coral) ──────────────────────────────────────
  /// Warm coral secondary accent.
  static const Color warmCoral = Color(0xFFD4816B);

  /// Lighter warm coral for containers.
  static const Color warmCoralLight = Color(0xFFE8A894);

  // ── Surfaces (Light) ─────────────────────────────────────────
  /// Warm off-white background (not pure white).
  static const Color background = Color(0xFFFAF8F5);

  /// Card and content surface color — slightly warmer than background.
  static const Color surface = Color(0xFFFFFDF9);

  /// Sidebar background — slightly darker warm gray.
  static const Color sidebarBackground = Color(0xFFF2EDE7);

  /// Sidebar selected item background.
  static const Color sidebarSelected = Color(0xFFE8E1D9);

  // ── Surfaces (Dark) ──────────────────────────────────────────
  /// Dark warm gray background — warm, NOT pure black.
  static const Color darkBackground = Color(0xFF1A1816);

  /// Dark warm surface — slightly lighter than background.
  static const Color darkSurface = Color(0xFF252220);

  /// Dark sidebar background.
  static const Color darkSidebarBackground = Color(0xFF1E1C1A);

  /// Dark sidebar selected item background.
  static const Color darkSidebarSelected = Color(0xFF332F2C);

  // ── Text (Light) ─────────────────────────────────────────────
  /// Primary text color — dark warm gray (not pure black).
  static const Color textPrimary = Color(0xFF2C2C2C);

  /// Secondary/subtitle text color.
  static const Color textSecondary = Color(0xFF6B6560);

  /// Hint/placeholder text color.
  static const Color textHint = Color(0xFFA09A94);

  // ── Text (Dark) ──────────────────────────────────────────────
  /// Dark mode primary text — warm off-white (not pure white).
  static const Color darkTextPrimary = Color(0xFFF0EBE5);

  /// Dark mode secondary text.
  static const Color darkTextSecondary = Color(0xFFB0A99F);

  /// Dark mode hint text.
  static const Color darkTextHint = Color(0xFF807A74);

  // ── Status ───────────────────────────────────────────────────
  /// Overdue color — warm coral.
  ///
  /// ONLY used for overdue due-date text per CONTEXT.md decision.
  /// The task row itself stays visually unchanged (no background tinting).
  static const Color overdue = Color(0xFFE57373);

  /// Success/completed color — warm green.
  static const Color success = Color(0xFF81C784);

  /// Warning color — warm amber.
  static const Color warning = Color(0xFFFFB74D);

  // ── Dividers & Borders ───────────────────────────────────────
  /// Subtle warm divider color.
  static const Color divider = Color(0xFFE0DAD3);

  /// Border color for cards and inputs.
  static const Color border = Color(0xFFD5CFC8);

  /// Dark mode divider.
  static const Color darkDivider = Color(0xFF3A3634);

  /// Dark mode border.
  static const Color darkBorder = Color(0xFF4A4542);

  // ── Checkbox / Completion ────────────────────────────────────
  /// Unchecked checkbox border.
  static const Color checkboxBorder = Color(0xFFB0AAA3);

  /// Checked checkbox fill.
  static const Color checkboxChecked = Color(0xFF4A90D9);

  // ── Helpers ──────────────────────────────────────────────────

  /// Returns `true` when the current theme brightness is dark.
  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  /// Returns the appropriate sidebar background for current theme.
  static Color sidebarBg(BuildContext context) =>
      isDark(context) ? darkSidebarBackground : sidebarBackground;

  /// Returns the appropriate sidebar selected color for current theme.
  static Color sidebarSel(BuildContext context) =>
      isDark(context) ? darkSidebarSelected : sidebarSelected;
}
