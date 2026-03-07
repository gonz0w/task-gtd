import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/warmth_theme_extension.dart';

/// Warm Wunderlist-inspired Material 3 themes for TaskGTD.
///
/// Uses FlexColorScheme for robust theming infrastructure with
/// custom warm color palettes for both light and dark modes.
/// All Material ripple effects are globally disabled — components
/// use hover color shift instead.
///
/// Component radii (from CONTEXT.md):
///   Cards 14px, Buttons 10px, Inputs 8px, Dialogs 18px
///
/// - Light theme: warm Wunderlist aesthetic with warm-tinted shadows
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
  /// FlexColorScheme handles Material 3 component theming automatically;
  /// we override all interactive components with warm styling:
  /// no ripple, hover color shifts, filled inputs, warm shadows.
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
      // ── Global No-Ripple ───────────────────────────────────
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,

      // ── Warm Focus Color ───────────────────────────────────
      focusColor: AppColors.warmAmber.withValues(alpha: 0.2),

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
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),

      // ── Card ───────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        margin: EdgeInsets.zero,
      ),

      // ── Dialog ─────────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),

      // ── ListTile ───────────────────────────────────────────
      // ListTile focus color uses ThemeData.focusColor (warm amber 20%)
      listTileTheme: ListTileThemeData(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        minVerticalPadding: 10,
        dense: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),

      // ── Checkbox — rounded, warm fill, no ripple ───────────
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
        checkColor: WidgetStateProperty.all(AppColors.surface),
        overlayColor: WidgetStateProperty.all(Colors.transparent),
      ),

      // ── Divider ────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),

      // ── Input — filled, no border unfocused, warm focus ring ─
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.sidebarBackground,
        hintStyle: const TextStyle(color: AppColors.textHint),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.5),
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),

      // ── SnackBar — warm radius ─────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: const TextStyle(
          color: AppColors.surface,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: AppColors.primaryLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 0,
      ),

      // ── FloatingActionButton ───────────────────────────────
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // ── ElevatedButton — hover darkens, no ripple, warm focus ─
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return AppColors.primaryDark;
            }
            return AppColors.primary;
          }),
          foregroundColor: WidgetStateProperty.all(AppColors.surface),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return BorderSide(
                color: AppColors.warmAmber.withValues(alpha: 0.6),
                width: 2,
              );
            }
            return BorderSide.none;
          }),
          elevation: WidgetStateProperty.all(0),
          overlayColor: WidgetStateProperty.all(Colors.transparent),
          animationDuration: const Duration(milliseconds: 150),
        ),
      ),

      // ── TextButton — hover shifts background, warm focus ───
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.all(AppColors.primary),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return AppColors.primary.withValues(alpha: 0.08);
            }
            return Colors.transparent;
          }),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return BorderSide(
                color: AppColors.warmAmber.withValues(alpha: 0.6),
                width: 2,
              );
            }
            return BorderSide.none;
          }),
        ),
      ),

      // ── OutlinedButton — hover shifts background, warm focus ─
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.all(AppColors.primary),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return AppColors.primary.withValues(alpha: 0.08);
            }
            return Colors.transparent;
          }),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return BorderSide(
                color: AppColors.warmAmber.withValues(alpha: 0.6),
                width: 2,
              );
            }
            return const BorderSide(color: AppColors.border);
          }),
        ),
      ),

      // ── IconButton — hover shifts background, warm focus ───
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return AppColors.primary.withValues(alpha: 0.08);
            }
            if (states.contains(WidgetState.focused)) {
              return AppColors.warmAmber.withValues(alpha: 0.12);
            }
            return Colors.transparent;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return BorderSide(
                color: AppColors.warmAmber.withValues(alpha: 0.6),
                width: 2,
              );
            }
            return BorderSide.none;
          }),
        ),
      ),

      // ── SegmentedButton — warm with no ripple ──────────────
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          overlayColor: WidgetStateProperty.all(Colors.transparent),
        ),
      ),

      // ── Popup Menu — warm, rounded ─────────────────────────
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(color: AppColors.textPrimary),
      ),

      // ── Dropdown Menu — warm, rounded ──────────────────────
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: const TextStyle(color: AppColors.textPrimary),
        menuStyle: MenuStyle(
          backgroundColor:
              const WidgetStatePropertyAll(AppColors.surface),
          elevation: const WidgetStatePropertyAll(0),
          shadowColor:
              const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),

      // ── Tooltip — warm contrast ────────────────────────────
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.textPrimary,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(color: AppColors.surface),
      ),
    );
  }

  /// The dark theme — warm dark grays/browns with preserved accents.
  ///
  /// Scaffold uses dark warm gray (~0xFF1A1816), NOT pure black.
  /// Text uses warm off-white (0xFFF0EBE5), not pure white.
  /// Accent colors (blue, coral) carry over from light theme.
  /// All ripple effects globally disabled.
  static ThemeData get dark {
    /// Slightly lighter dark surface for input fill — creates subtle
    /// differentiation between input background and surrounding surface.
    const darkInputFill = Color(0xFF2C2926);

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
      // ── Global No-Ripple ───────────────────────────────────
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,

      // ── Warm Focus Color ───────────────────────────────────
      focusColor: AppColors.warmAmber.withValues(alpha: 0.25),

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

      // ── AppBar — flat, no scroll shadow ────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.darkTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          color: AppColors.darkTextPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),

      // ── Card — zero elevation, warm shadow at view level ───
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        margin: EdgeInsets.zero,
      ),

      // ── Dialog — 18px radius, no elevation ─────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),

      // ── ListTile — generous padding ────────────────────────
      // ListTile focus color uses ThemeData.focusColor (warm amber 25%)
      listTileTheme: ListTileThemeData(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        minVerticalPadding: 10,
        dense: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),

      // ── Checkbox — rounded, warm fill, no ripple ───────────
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
        checkColor: WidgetStateProperty.all(AppColors.darkBackground),
        overlayColor: WidgetStateProperty.all(Colors.transparent),
      ),

      // ── Divider ────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: AppColors.darkDivider,
        thickness: 1,
        space: 1,
      ),

      // ── Input — filled, no border unfocused, warm focus ring ─
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkInputFill,
        hintStyle: const TextStyle(color: AppColors.darkTextHint),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.5),
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),

      // ── SnackBar — warm radius ─────────────────────────────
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
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 0,
      ),

      // ── FloatingActionButton ───────────────────────────────
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.darkTextPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // ── ElevatedButton — hover lightens, no ripple, warm focus ─
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return AppColors.primaryLight;
            }
            return AppColors.primary;
          }),
          foregroundColor:
              WidgetStateProperty.all(AppColors.darkTextPrimary),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return BorderSide(
                color: AppColors.warmAmber.withValues(alpha: 0.6),
                width: 2,
              );
            }
            return BorderSide.none;
          }),
          elevation: WidgetStateProperty.all(0),
          overlayColor: WidgetStateProperty.all(Colors.transparent),
          animationDuration: const Duration(milliseconds: 150),
        ),
      ),

      // ── TextButton — hover shifts background, warm focus ───
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor:
              WidgetStateProperty.all(AppColors.primaryLight),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return AppColors.primaryLight.withValues(alpha: 0.08);
            }
            return Colors.transparent;
          }),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return BorderSide(
                color: AppColors.warmAmber.withValues(alpha: 0.6),
                width: 2,
              );
            }
            return BorderSide.none;
          }),
        ),
      ),

      // ── OutlinedButton — hover shifts background, warm focus ─
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor:
              WidgetStateProperty.all(AppColors.primaryLight),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return AppColors.primaryLight.withValues(alpha: 0.08);
            }
            return Colors.transparent;
          }),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return BorderSide(
                color: AppColors.warmAmber.withValues(alpha: 0.6),
                width: 2,
              );
            }
            return const BorderSide(color: AppColors.darkBorder);
          }),
        ),
      ),

      // ── IconButton — hover shifts background, warm focus ───
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return AppColors.primaryLight.withValues(alpha: 0.08);
            }
            if (states.contains(WidgetState.focused)) {
              return AppColors.warmAmber.withValues(alpha: 0.12);
            }
            return Colors.transparent;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return BorderSide(
                color: AppColors.warmAmber.withValues(alpha: 0.6),
                width: 2,
              );
            }
            return BorderSide.none;
          }),
        ),
      ),

      // ── SegmentedButton — warm with no ripple ──────────────
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          overlayColor: WidgetStateProperty.all(Colors.transparent),
        ),
      ),

      // ── Popup Menu — warm, rounded ─────────────────────────
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(color: AppColors.darkTextPrimary),
      ),

      // ── Dropdown Menu — warm, rounded ──────────────────────
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: const TextStyle(color: AppColors.darkTextPrimary),
        menuStyle: MenuStyle(
          backgroundColor:
              const WidgetStatePropertyAll(AppColors.darkSurface),
          elevation: const WidgetStatePropertyAll(0),
          shadowColor:
              const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),

      // ── Tooltip — warm contrast ────────────────────────────
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.darkTextPrimary,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(color: AppColors.darkBackground),
      ),
    );
  }
}
