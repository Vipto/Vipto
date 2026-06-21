import 'package:flutter/material.dart';
import 'tokens.dart';

/// Backward compatibility colors (still exported for use throughout app)
class AppColors {
  AppColors._();

  // Core brand
  static const Color vBlue = Color(0xFF1E3A8A);
  static const Color vBlueLight = Color(0xFF3B5FC0);
  static const Color vBluePale = Color(0xFFDBEAFE);

  // Neutrals
  static const Color vGray = Color(0xFFF8FAFC);
  static const Color vSlate = Color(0xFFF1F5F9);
  static const Color vText = Color(0xFF0F172A);
  static const Color vSub = Color(0xFF64748B);
  static const Color vBorderLight = Color(0xFFE2E8F0);

  // Status
  static const Color vGreen = Color(0xFF10B981);
  static const Color vGreenLight = Color(0xFFD1FAE5);
  static const Color vGreenDark = Color(0xFF065F46);
  static const Color vOrange = Color(0xFFF59E0B);
  static const Color vRed = Color(0xFFEF4444);
  static const Color vWhite = Colors.white;
}

class AppTheme {
  AppTheme._();

  static ThemeData get theme {
    const Color primaryColor = Color(0xFF2563EB);

    return ThemeData(
      useMaterial3: true,
      fontFamily: AppTypography.fontFamily,

      // ── COLOR SCHEME ───────────────────────────────────────────────────
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: AppColorPalette.primary500,
        tertiary: AppColorPalette.success500,
        error: AppColorPalette.error500,
        errorContainer: AppColorPalette.error50,
        onError: Colors.white,
        surface: AppColorPalette.surface,
        onSurface: AppColorPalette.textPrimary,
        brightness: Brightness.light,
      ),

      scaffoldBackgroundColor: AppColorPalette.neutral50,
      canvasColor: AppColorPalette.surface,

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
            width: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.lg,
            horizontal: AppSpacing.lg,
          ),
          textStyle: AppTypography.labelLarge,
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
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: AppTypography.labelLarge,
        ),
      ),

      // ── INPUT DECORATION THEME ────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColorPalette.neutral50,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),

        // Borders
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(
            color: AppColorPalette.neutral200,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(
            color: AppColorPalette.neutral200,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(
            color: primaryColor,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(
            color: AppColorPalette.error500,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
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
          borderRadius: BorderRadius.circular(AppRadius.lg),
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
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        titleTextStyle: AppTypography.h3.copyWith(
          color: AppColorPalette.textPrimary,
        ),
        contentTextStyle: AppTypography.body.copyWith(
          color: AppColorPalette.textSecondary,
        ),
      ),

      // ── BOTTOM SHEET THEME ────────────────────────────────────────────
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColorPalette.surface,
        elevation: 16,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        constraints: const BoxConstraints(maxWidth: double.infinity),
        modalElevation: 16,
        modalBackgroundColor: AppColorPalette.surface,
      ),

      // ── FLOATING ACTION BUTTON ────────────────────────────────────────
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 8,
        focusElevation: 12,
        hoverElevation: 12,
        shape: const CircleBorder(),
      ),

      // ── SNACK BAR THEME ────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColorPalette.neutral900,
        contentTextStyle: AppTypography.body.copyWith(
          color: Colors.white,
        ),
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        behavior: SnackBarBehavior.floating,
      ),

      // ── PROGRESS INDICATOR THEME ───────────────────────────────────────
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primaryColor,
        linearTrackColor: AppColorPalette.neutral200,
        circularTrackColor: AppColorPalette.neutral200,
      ),

      // ── SLIDER THEME ───────────────────────────────────────────────────
      sliderTheme: SliderThemeData(
        activeTrackColor: primaryColor,
        inactiveTrackColor: AppColorPalette.neutral200,
        thumbColor: primaryColor,
        overlayColor: primaryColor.withOpacity(0.1),
        valueIndicatorColor: primaryColor,
        valueIndicatorTextStyle: AppTypography.label.copyWith(
          color: Colors.white,
        ),
      ),

      // ── SWITCH THEME ───────────────────────────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? primaryColor
              : AppColorPalette.neutral300,
        ),
        trackColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? primaryColor.withOpacity(0.5)
              : AppColorPalette.neutral200,
        ),
      ),

      // ── CHECKBOX THEME ────────────────────────────────────────────────
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? primaryColor
              : Colors.transparent,
        ),
        side: const BorderSide(
          color: AppColorPalette.neutral300,
          width: 2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xs),
        ),
      ),

      // ── RADIO THEME ────────────────────────────────────────────────────
      radioTheme: RadioThemeData(
        fillColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? primaryColor
              : Colors.transparent,
        ),
        overlayColor: WidgetStateColor.resolveWith(
          (states) => primaryColor.withOpacity(0.1),
        ),
      ),

      // ── DIVIDER THEME ────────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: AppColorPalette.neutral200,
        thickness: 1,
        space: 1,
      ),

      // ── NAVIGATION BAR THEME ───────────────────────────────────────────
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColorPalette.surface,
        labelTextStyle: WidgetStateTextStyle.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppTypography.labelSmall.copyWith(
                  color: primaryColor,
                  fontWeight: FontWeight.w700,
                )
              : AppTypography.labelSmall.copyWith(
                  color: AppColorPalette.textSecondary,
                ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? primaryColor
                : AppColorPalette.textSecondary,
            size: 24,
          ),
        ),
      ),

      // ── BOTTOM NAVIGATION BAR THEME ────────────────────────────────────
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColorPalette.surface,
        selectedItemColor: primaryColor,
        unselectedItemColor: AppColorPalette.textSecondary,
        selectedLabelStyle: AppTypography.labelSmall.copyWith(
          color: primaryColor,
        ),
        unselectedLabelStyle: AppTypography.labelSmall.copyWith(
          color: AppColorPalette.textSecondary,
        ),
        elevation: 8,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
