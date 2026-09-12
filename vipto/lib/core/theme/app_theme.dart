import 'package:flutter/material.dart';
import 'tokens.dart';

/// Backward compatibility colors cleanly mapped to AppColorPalette
class AppColors {
  AppColors._();

  // Core brand
  static const Color vBlue = AppColorPalette.primaryDark;
  static const Color vBlueLight = AppColorPalette.primary500;
  static const Color vBluePale = AppColorPalette.primary100;

  // Neutrals
  static const Color vGray = AppColorPalette.neutral50;
  static const Color vSlate = AppColorPalette.neutral100;
  static const Color vText = AppColorPalette.textPrimary;
  static const Color vSub = AppColorPalette.textSecondary;
  static const Color vBorderLight = AppColorPalette.neutral200;

  // Status
  static const Color vGreen = AppColorPalette.success500;
  static const Color vGreenLight = AppColorPalette.success100;
  static const Color vGreenDark = AppColorPalette.successDark;
  static const Color vOrange = AppColorPalette.warning500;
  static const Color vRed = AppColorPalette.error500;
  static const Color vWhite = Colors.white;
}

class AppTheme {
  AppTheme._();

  static ThemeData get theme {
    const Color primaryColor = AppColorPalette.primary500;

    return ThemeData(
      useMaterial3: true,

      // ── COLOR SCHEME ───────────────────────────────────────────────────
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColorPalette.navy800,
        primary: AppColorPalette.navy800,
        secondary: AppColorPalette.primary500,
        tertiary: AppColorPalette.mint,
        error: AppColorPalette.coral,
        errorContainer: AppColorPalette.coralTint,
        onError: Colors.white,
        surface: AppColorPalette.surface,
        onSurface: AppColorPalette.ink,
        brightness: Brightness.light,
      ),

      scaffoldBackgroundColor: AppColorPalette.canvas,
      canvasColor: AppColorPalette.canvas,

      // ── TEXT THEME ─────────────────────────────────────────────────────
      textTheme: TextTheme(
        displayLarge: AppTypography.displayLarge.copyWith(
          color: AppColorPalette.textPrimary,
        ),
        headlineLarge: AppTypography.h1.copyWith(
          color: AppColorPalette.textPrimary,
        ),
        headlineMedium: AppTypography.h2.copyWith(
          color: AppColorPalette.textPrimary,
        ),
        headlineSmall: AppTypography.h3.copyWith(
          color: AppColorPalette.textPrimary,
        ),
        titleLarge: AppTypography.title.copyWith(
          color: AppColorPalette.textPrimary,
        ),
        titleMedium: AppTypography.title.copyWith(
          fontSize: 16,
          color: AppColorPalette.textPrimary,
        ),
        titleSmall: AppTypography.labelLarge.copyWith(
          color: AppColorPalette.textPrimary,
        ),
        bodyLarge: AppTypography.bodyLarge.copyWith(
          color: AppColorPalette.textPrimary,
        ),
        bodyMedium: AppTypography.body.copyWith(
          color: AppColorPalette.textPrimary,
        ),
        bodySmall: AppTypography.bodySmall.copyWith(
          color: AppColorPalette.textSecondary,
        ),
        labelLarge: AppTypography.labelLarge.copyWith(
          color: AppColorPalette.textPrimary,
        ),
        labelMedium: AppTypography.label.copyWith(
          color: AppColorPalette.textPrimary,
        ),
        labelSmall: AppTypography.labelSmall.copyWith(
          color: AppColorPalette.textSecondary,
        ),
      ),

      // ── APP BAR THEME ──────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: AppColorPalette.primaryDark,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 2,
        centerTitle: false,
        titleTextStyle: AppTypography.title.copyWith(
          color: Colors.white,
        ),
        shadowColor: AppShadows.level2.first.color,
      ),

      // ── ELEVATED BUTTON ────────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColorPalette.neutral200,
          disabledForegroundColor: AppColorPalette.textTertiary,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.lg,
            horizontal: AppSpacing.lg,
          ),
          textStyle: AppTypography.labelLarge.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // ── OUTLINED BUTTON ────────────────────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          disabledForegroundColor: AppColorPalette.textTertiary,
          side: const BorderSide(
            color: AppColorPalette.neutral200,
            width: 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.lg,
            horizontal: AppSpacing.lg,
          ),
          textStyle: AppTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // ── TEXT BUTTON ────────────────────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          textStyle: AppTypography.labelLarge,
        ),
      ),

      // ── INPUT DECORATION THEME ────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColorPalette.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),

        // Borders
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(
            color: AppColorPalette.neutral200,
            width: 1.2,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(
            color: AppColorPalette.neutral200,
            width: 1.2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(
            color: primaryColor,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(
            color: AppColorPalette.error500,
            width: 1.2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(
            color: AppColorPalette.error500,
            width: 2,
          ),
        ),

        // Hint & Error text
        hintStyle: AppTypography.body.copyWith(
          color: AppColorPalette.textTertiary,
        ),
        errorStyle: AppTypography.caption.copyWith(
          color: AppColorPalette.error500,
        ),
        helperStyle: AppTypography.caption.copyWith(
          color: AppColorPalette.textSecondary,
        ),

        // Icons
        prefixIconColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? primaryColor
              : AppColorPalette.textSecondary,
        ),
        suffixIconColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? primaryColor
              : AppColorPalette.textSecondary,
        ),
      ),

      // ── CHIP THEME ────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: AppColorPalette.surface,
        selectedColor: primaryColor,
        secondarySelectedColor: primaryColor,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        labelStyle: AppTypography.label.copyWith(
          color: AppColorPalette.textSecondary,
        ),
        secondaryLabelStyle: AppTypography.label.copyWith(
          color: Colors.white,
        ),
        brightness: Brightness.light,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),

      // ── CARD THEME ────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: AppColorPalette.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: const BorderSide(
            color: AppColorPalette.neutral200,
            width: 1,
          ),
        ),
        margin: EdgeInsets.zero,
      ),

      // ── DIALOG THEME ───────────────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: AppColorPalette.surface,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        titleTextStyle: AppTypography.h3.copyWith(
          color: AppColorPalette.textPrimary,
        ),
        contentTextStyle: AppTypography.body.copyWith(
          color: AppColorPalette.textSecondary,
        ),
      ),

      // ── BOTTOM SHEET THEME ────────────────────────────────────────────
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColorPalette.surface,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
        constraints: BoxConstraints(maxWidth: double.infinity),
        modalElevation: 16,
        modalBackgroundColor: AppColorPalette.surface,
      ),

      // ── FLOATING ACTION BUTTON ────────────────────────────────────────
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 8,
        focusElevation: 12,
        hoverElevation: 12,
        shape: CircleBorder(),
      ),

      // ── SNACK BAR THEME ────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColorPalette.neutral900,
        contentTextStyle: AppTypography.body.copyWith(
          color: Colors.white,
        ),
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        behavior: SnackBarBehavior.floating,
      ),

      // ── PROGRESS INDICATOR THEME ───────────────────────────────────────
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryColor,
        linearTrackColor: AppColorPalette.neutral200,
        circularTrackColor: AppColorPalette.neutral200,
      ),

      // ── DIVIDER THEME ────────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: AppColorPalette.neutral200,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
