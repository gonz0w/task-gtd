import 'package:flutter/material.dart';

/// Warm Wunderlist-inspired color palette for TaskGTD.
///
/// Colors are warm-toned to evoke the classic Wunderlist aesthetic:
/// warm oranges, creams, soft grays — never pure black or pure white.
///
/// Includes both light and dark mode variants. Use [isDark] helper
/// to pick the correct variant when referencing AppColors directly
/// in widgets.
///
/// ## Migration Note
/// The original blue `primary` is preserved as an alias (`accentBlue`)
/// for backward compatibility with 490+ references. New code should use
/// `warmAmber` and related tokens where an accent color is needed.
abstract final class AppColors {
  // ── Primary (warm amber/orange) ──────────────────────────────
  /// Warm amber primary accent — energetic, GTD-productive.
  static const Color warmAmber = Color(0xFFD4916B);

  /// Lighter warm amber for containers and highlights.
  static const Color warmAmberLight = Color(0xFFE8B89A);

  /// Darker warm amber for hover/pressed states.
  static const Color warmAmberDark = Color(0xFFC47A55);

  // ── Legacy Primary (blue) — preserved for backward compatibility ─
  /// Original warm blue — now secondary informational accent.
  /// Kept as `primary` alias for 490+ existing references.
  static const Color primary = Color(0xFF4A90D9);

  /// Alias for the original warm blue primary.
  static const Color accentBlue = Color(0xFF4A90D9);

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

  /// Sidebar hover background — slightly lighter than selected.
  static const Color sidebarHover = Color(0xFFEDE7E0);

  /// Alternating row background for subtle visual structure.
  static const Color rowAlternate = Color(0xFFF6F3EF);

  // ── Surfaces (Dark) ──────────────────────────────────────────
  /// Dark warm gray background — warm, NOT pure black.
  static const Color darkBackground = Color(0xFF1A1816);

  /// Dark warm surface — slightly lighter than background.
  static const Color darkSurface = Color(0xFF252220);

  /// Dark sidebar background.
  static const Color darkSidebarBackground = Color(0xFF1E1C1A);

  /// Dark sidebar selected item background.
  static const Color darkSidebarSelected = Color(0xFF332F2C);

  /// Dark sidebar hover background — slightly lighter than selected.
  static const Color darkSidebarHover = Color(0xFF2C2926);

  /// Dark alternating row background.
  static const Color darkRowAlternate = Color(0xFF1F1D1B);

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

  // ── Status (warmed functional colors) ────────────────────────
  /// Overdue color — warm tomato (not pure Material red).
  ///
  /// ONLY used for overdue due-date text per CONTEXT.md decision.
  /// The task row itself stays visually unchanged (no background tinting).
  static const Color overdue = Color(0xFFD4654B);

  /// Success/completed color — warm forest green (not pure Material green).
  static const Color success = Color(0xFF6BA87A);

  /// Warning color — warm amber (not pure Material amber).
  static const Color warning = Color(0xFFD4A04B);

  // ── Eisenhower Quadrant Colors ───────────────────────────────
  /// Q1: Urgent + Important — warm coral (do first).
  static const Color eisenhowerQ1 = Color(0xFFD4654B);

  /// Q2: Important, not urgent — warm blue (schedule).
  static const Color eisenhowerQ2 = Color(0xFF4A90D9);

  /// Q3: Urgent, not important — warm amber/gold (delegate).
  static const Color eisenhowerQ3 = Color(0xFFD4A04B);

  /// Q4: Neither — warm muted gray (eliminate).
  static const Color eisenhowerQ4 = Color(0xFF9A9490);

  // ── Dark Eisenhower Quadrant Colors ──────────────────────────
  /// Q1 dark variant — slightly brighter warm coral for dark backgrounds.
  static const Color darkEisenhowerQ1 = Color(0xFFE07A63);

  /// Q2 dark variant — slightly brighter warm blue.
  static const Color darkEisenhowerQ2 = Color(0xFF6BA8E8);

  /// Q3 dark variant — slightly brighter warm amber.
  static const Color darkEisenhowerQ3 = Color(0xFFE0B466);

  /// Q4 dark variant — slightly brighter warm muted gray.
  static const Color darkEisenhowerQ4 = Color(0xFFADA8A4);

  // ── Energy Level Colors ──────────────────────────────────────
  // Warm gradient: hot coral → warm amber → muted tan
  // Designed to NOT clash with Eisenhower colors (which use
  // a different coral tone, blue, amber, and gray).

  /// High energy — hot coral (more saturated/red than Eisenhower Q1).
  static const Color energyHigh = Color(0xFFE06050);

  /// Medium energy — warm amber (warmer/more orange than Eisenhower Q3).
  static const Color energyMedium = Color(0xFFD49A5B);

  /// Low energy — muted tan/sage.
  static const Color energyLow = Color(0xFFB0A590);

  /// High energy dark mode variant.
  static const Color darkEnergyHigh = Color(0xFFE87060);

  /// Medium energy dark mode variant.
  static const Color darkEnergyMedium = Color(0xFFDEA96B);

  /// Low energy dark mode variant.
  static const Color darkEnergyLow = Color(0xFFC0B5A0);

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

  /// Checked checkbox fill — warm amber for warm theme consistency.
  static const Color checkboxChecked = Color(0xFFD4916B);

  // ── Shadow Tints ─────────────────────────────────────────────
  /// Warm shadow tint for light mode (brown at ~5% opacity).
  static const Color shadowTint = Color(0x0D8B7355);

  /// Warm shadow tint for dark mode (brown at ~8% opacity).
  static const Color darkShadowTint = Color(0x148B7355);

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

  /// Returns the appropriate sidebar hover color for current theme.
  static Color sidebarHov(BuildContext context) =>
      isDark(context) ? darkSidebarHover : sidebarHover;

  /// Returns the appropriate row alternate color for current theme.
  static Color rowAlt(BuildContext context) =>
      isDark(context) ? darkRowAlternate : rowAlternate;

  /// Returns the appropriate Eisenhower quadrant color for current theme.
  static Color eisenhower(BuildContext context, int quadrant) {
    final dark = isDark(context);
    switch (quadrant) {
      case 1:
        return dark ? darkEisenhowerQ1 : eisenhowerQ1;
      case 2:
        return dark ? darkEisenhowerQ2 : eisenhowerQ2;
      case 3:
        return dark ? darkEisenhowerQ3 : eisenhowerQ3;
      case 4:
        return dark ? darkEisenhowerQ4 : eisenhowerQ4;
      default:
        return dark ? darkEisenhowerQ4 : eisenhowerQ4;
    }
  }
}
