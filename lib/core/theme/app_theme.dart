import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/warmth_theme_extension.dart';

/// Warm Wunderlist-inspired Material 3 themes for TaskGTD.
///
/// Uses FlexColorScheme for robust theming infrastructure with
/// custom warm color palettes for both light and dark modes.
///
/// - Light theme: preserves existing warm Wunderlist aesthetic
/// - Dark theme: warm dark grays/browns with preserved accent colors
abstract final class AppTheme {
  /// Custom warm color scheme shared by light and dark themes.
  static const FlexSchemeColor _warmColors = FlexSchemeColor(
    primary: AppColors.primary, // 0xFF4A90D9 — warm blue
    primaryContainer: AppColors.primaryLight, // 0xFF7FB3E8
    secondary: AppColors.warmCoral, // 0xFFD4816B — warm coral
    secondaryContainer: AppColors.warmCoralLight, // 0xFFE8A894
  );

  /// The primary light theme — warm Wunderlist-inspired.
  ///
  /// Visually identical to the previous hand-rolled theme.
  /// FlexColorScheme handles Material 3 component theming automatically;
  /// we only override where the existing custom styling diverges.
  static ThemeData get light {
    final base = FlexThemeData.light(
      colors: _warmColors,
      surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
      blendLevel: 8,
      appBarElevation: 0,
      scaffoldBackground: AppColors.background,
      surface: AppColors.surface,
      subThemesData: const FlexSubThemesData(
        defaultRadius: 10,
        fabUseShape: true,
        fabSchemeColor: SchemeColor.primary,
        elevatedButtonSchemeColor: SchemeColor.primary,
      ),
    );

    return base.copyWith(
      // ── WarmthTheme Extension ──────────────────────────────
      extensions: <ThemeExtension<dynamic>>[WarmthTheme.light()],

      // ── Typography ─────────────────────────────────────────
      textTheme: base.textTheme.copyWith(
        titleLarge: base.textTheme.titleLarge?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        bodySmall: base.textTheme.bodySmall?.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        labelSmall: base.textTheme.labelSmall?.copyWith(
          color: AppColors.textHint,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
          height: 1.3,
        ),
        labelMedium: base.textTheme.labelMedium?.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
          height: 1.3,
        ),
      ),

      // ── AppBar ─────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),

      // ── Card ───────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 1,
        shadowColor: AppColors.divider.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),

      // ── ListTile ───────────────────────────────────────────
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        minVerticalPadding: 8,
        dense: false,
      ),

      // ── Checkbox — rounded (borderRadius 10) per Phase 1 ──
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        side: const BorderSide(
          color: AppColors.checkboxBorder,
          width: 1.5,
        ),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.checkboxChecked;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
      ),

      // ── Divider ────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),

      // ── Input ──────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: const TextStyle(color: AppColors.textHint),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),

      // ── SnackBar ──────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: AppColors.primaryLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        elevation: 2,
      ),

      // ── FloatingActionButton ───────────────────────────────
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // ── ElevatedButton ─────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),

      // ── TextButton ─────────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
        ),
      ),
    );
  }

  /// The dark theme — warm dark grays/browns with preserved accents.
  ///
  /// Scaffold uses dark warm gray (~0xFF1A1816), NOT pure black.
  /// Text uses warm off-white (0xFFF0EBE5), not pure white.
  /// Accent colors (blue, coral) carry over from light theme.
  static ThemeData get dark {
    final base = FlexThemeData.dark(
      colors: _warmColors,
      surfaceMode: FlexSurfaceMode.highScaffoldLowSurfaces,
      blendLevel: 15,
      appBarElevation: 0,
      scaffoldBackground: AppColors.darkBackground,
      surface: AppColors.darkSurface,
      subThemesData: const FlexSubThemesData(
        defaultRadius: 10,
        fabUseShape: true,
        fabSchemeColor: SchemeColor.primary,
        elevatedButtonSchemeColor: SchemeColor.primary,
      ),
    );

    return base.copyWith(
      // ── WarmthTheme Extension ──────────────────────────────
      extensions: <ThemeExtension<dynamic>>[WarmthTheme.dark()],

      // ── Typography ─────────────────────────────────────────
      textTheme: base.textTheme.copyWith(
        titleLarge: base.textTheme.titleLarge?.copyWith(
          color: AppColors.darkTextPrimary,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          color: AppColors.darkTextPrimary,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(
          color: AppColors.darkTextPrimary,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(
          color: AppColors.darkTextPrimary,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        bodySmall: base.textTheme.bodySmall?.copyWith(
          color: AppColors.darkTextSecondary,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        labelSmall: base.textTheme.labelSmall?.copyWith(
          color: AppColors.darkTextHint,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
          height: 1.3,
        ),
        labelMedium: base.textTheme.labelMedium?.copyWith(
          color: AppColors.darkTextSecondary,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
          height: 1.3,
        ),
      ),

      // ── AppBar ─────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.darkTextPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          color: AppColors.darkTextPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),

      // ── Card ───────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 1,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),

      // ── ListTile ───────────────────────────────────────────
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        minVerticalPadding: 8,
        dense: false,
      ),

      // ── Checkbox — rounded (borderRadius 10) per Phase 1 ──
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        side: const BorderSide(
          color: AppColors.darkTextHint,
          width: 1.5,
        ),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.checkboxChecked;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
      ),

      // ── Divider ────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: AppColors.darkDivider,
        thickness: 1,
        space: 1,
      ),

      // ── Input ──────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface,
        hintStyle: const TextStyle(color: AppColors.darkTextHint),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),

      // ── SnackBar ──────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF3A3634),
        contentTextStyle: const TextStyle(
          color: AppColors.darkTextPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: AppColors.primaryLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        elevation: 2,
      ),

      // ── FloatingActionButton ───────────────────────────────
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // ── ElevatedButton ─────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),

      // ── TextButton ─────────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryLight,
        ),
      ),

      // ── Dropdown Menu ──────────────────────────────────────
      dropdownMenuTheme: const DropdownMenuThemeData(
        textStyle: TextStyle(color: AppColors.darkTextPrimary),
        menuStyle: MenuStyle(
          backgroundColor:
              WidgetStatePropertyAll(AppColors.darkSurface),
        ),
      ),

      // ── Popup Menu ─────────────────────────────────────────
      popupMenuTheme: const PopupMenuThemeData(
        color: AppColors.darkSurface,
        textStyle: TextStyle(color: AppColors.darkTextPrimary),
      ),
    );
  }
}
