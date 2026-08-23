import 'package:flutter/material.dart';

// ============================================================================
// VIPTO DESIGN TOKENS v1.0
// Complete production-grade design system for premium app experience
// ============================================================================

// ── SPACING SCALE (8px base unit) ─────────────────────────────────────────
class AppSpacing {
  AppSpacing._();

  // Micro spacing
  static const double xs = 4;
  static const double sm = 8;

  // Standard spacing
  static const double md = 12;
  static const double lg = 16;

  // Large spacing
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  // Extra large
  static const double jumbo = 40;
  static const double mega = 48;
}

// ── BORDER RADIUS SCALE ───────────────────────────────────────────────────
class AppRadius {
  AppRadius._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double full = 999;
}

// ── SHADOW ELEVATION SYSTEM ───────────────────────────────────────────────
// Follows Material 3 elevation principles
class AppShadows {
  AppShadows._();

  /// Level 0: No shadow (surface)
  static const List<BoxShadow> none = [];

  /// Level 1: Subtle, for subtle depth (inputs, cards)
  static const List<BoxShadow> level1 = [
    BoxShadow(
      color: Color(0x0D000000), // 5% black
      blurRadius: 4,
      offset: Offset(0, 1),
      spreadRadius: 0,
    ),
  ];

  /// Level 2: Standard elevation (product cards, buttons, dropdowns)
  static const List<BoxShadow> level2 = [
    BoxShadow(
      color: Color(0x1A000000), // 10% black
      blurRadius: 8,
      offset: Offset(0, 2),
      spreadRadius: 0,
    ),
  ];

  /// Level 3: Prominent elevation (modals, bottom sheets, prominent cards)
  static const List<BoxShadow> level3 = [
    BoxShadow(
      color: Color(0x24000000), // 14% black
      blurRadius: 12,
      offset: Offset(0, 4),
      spreadRadius: 0,
    ),
  ];

  /// Level 4: Maximum elevation (floating action buttons, top modals)
  static const List<BoxShadow> level4 = [
    BoxShadow(
      color: Color(0x33000000), // 20% black
      blurRadius: 16,
      offset: Offset(0, 8),
      spreadRadius: 0,
    ),
  ];
}

// ── TYPOGRAPHY HIERARCHY ──────────────────────────────────────────────────
class AppTypography {
  AppTypography._();

  static const String fontFamily = 'SF Pro Display';

  /// Display: Extra large headlines (not used in MVP but kept for scale)
  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.5,
  );

  /// Heading 1: Main page titles (splash, section headers)
  static const TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.3,
  );

  /// Heading 2: Section headers, prominent titles
  static const TextStyle h2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.2,
  );

  /// Heading 3: Card titles, subsection headers
  static const TextStyle h3 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.1,
  );

  /// Title: Prominent text in cards, product names
  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  /// Body Large: Primary body text, descriptions
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  /// Body: Default body text, product descriptions
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.57,
  );

  /// Body Small: Secondary text, metadata
  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.54,
  );

  /// Label Large: Prominent labels, buttons, chips
  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.43,
    letterSpacing: 0.1,
  );

  /// Label: Standard labels, badges, tags
  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.33,
    letterSpacing: 0.05,
  );

  /// Label Small: Small labels, timestamps, secondary info
  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.27,
    letterSpacing: 0.05,
  );

  /// Caption: Small supplementary text, hints, store names
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.33,
  );

  /// Caption Small: Smallest text, timestamps, helper text
  static const TextStyle captionSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: 1.27,
  );

  /// Overline: All-caps labels, rare usage
  static const TextStyle overline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1.45,
    letterSpacing: 0.5,
  );
}

// ── ANIMATION DURATIONS & CURVES ──────────────────────────────────────────
class AppAnimations {
  AppAnimations._();

  /// Ultra-fast: For simple state changes (opacity, color)
  /// Used for: Hover states, button presses, quick feedback
  static const Duration ultraFast = Duration(milliseconds: 100);

  /// Fast: For micro-interactions and quick transitions
  /// Used for: Chip selection, quick toggles
  static const Duration fast = Duration(milliseconds: 150);

  /// Normal: Standard transitions and animations
  /// Used for: Page transitions, modal opens, card animations
  static const Duration normal = Duration(milliseconds: 300);

  /// Slow: Deliberate animations for emphasis
  /// Used for: Hero transitions, complex animations, onboarding
  static const Duration slow = Duration(milliseconds: 500);

  /// Extra slow: For important transitions and focus
  /// Used for: Long-form animations, loading states
  static const Duration extraSlow = Duration(milliseconds: 800);

  // ── CURVES ─────────────────────────────────────────────────────────────
  /// Standard curve: Ease out cubic (most natural for UI)
  static const Curve curveStandard = Curves.easeOutCubic;

  /// Entrance curve: Spring-like entrance animations
  static const Curve curveEntrance = Curves.easeOutBack;

  /// Dismissal curve: Quick exit animation
  static const Curve curveDismissal = Curves.easeInCubic;

  /// Emphasis curve: For important transitions
  static const Curve curveEmphasis = Curves.easeInOutCubic;
}

// ── SEMANTIC COLOR SYSTEM ──────────────────────────────────────────────────
class AppColorPalette {
  AppColorPalette._();

  // Primary Brand Colors
  static const Color primaryDark = Color(0xFF1E3A8A); // vBlue, used in current
  static const Color primary500 = Color(0xFF2563EB); // Standard primary
  static const Color primary400 = Color(0xFF3B5FC0); // Lighter primary
  static const Color primary300 = Color(0xFF93C5FD); // Light primary
  static const Color primary100 = Color(0xFFDBEAFE); // Pale primary
  static const Color primary50 = Color(0xFFF0F9FF); // Very light primary

  // Success/Green
  static const Color successDark = Color(0xFF065F46);
  static const Color success500 = Color(0xFF10B981);
  static const Color success100 = Color(0xFFD1FAE5);
  static const Color success50 = Color(0xFFF0FDF4);

  // Error/Red
  static const Color errorDark = Color(0xFF991B1B);
  static const Color error500 = Color(0xFFEF4444);
  static const Color error100 = Color(0xFFFEE2E2);
  static const Color error50 = Color(0xFFFEF2F2);

  // Warning/Orange
  static const Color warningDark = Color(0xFF92400E);
  static const Color warning500 = Color(0xFFF59E0B);
  static const Color warning100 = Color(0xFFFEF3C7);
  static const Color warning50 = Color(0xFFFEFCE8);

  // Neutral/Gray Scale
  static const Color neutral900 = Color(0xFF0F172A); // Deep text
  static const Color neutral800 = Color(0xFF1E293B);
  static const Color neutral700 = Color(0xFF334155);
  static const Color neutral600 = Color(0xFF475569);
  static const Color neutral500 = Color(0xFF64748B); // Secondary text
  static const Color neutral400 = Color(0xFF94A3B8);
  static const Color neutral300 = Color(0xFFCBD5E1);
  static const Color neutral200 = Color(0xFFE2E8F0); // Borders
  static const Color neutral100 = Color(0xFFF1F5F9); // Light background
  static const Color neutral50 = Color(0xFFF8FAFC); // Very light background

  // Surface
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF8FAFC);
  static const Color surfaceOverlay = Color(0x0A000000); // 4% black overlay

  // Text Colors
  static const Color textPrimary = Color(0xFF0F172A); // neutral900
  static const Color textSecondary = Color(0xFF64748B); // neutral500
  static const Color textTertiary = Color(0xFF94A3B8); // neutral400
  static const Color textInverse = Color(0xFFFFFFFF);
}

// ── COMPONENT-SPECIFIC COLOR STATES ────────────────────────────────────────
class AppComponentColors {
  AppComponentColors._();

  // Button States
  static const Map<String, Color> buttonPrimary = {
    'default': Color(0xFF2563EB),
    'hover': Color(0xFF1D4ED8),
    'pressed': Color(0xFF1E40AF),
    'disabled': Color(0xFFCBD5E1),
    'focus': Color(0xFF2563EB),
  };

  static const Map<String, Color> buttonSecondary = {
    'default': Color(0xFFFFFFFF),
    'hover': Color(0xFFF8FAFC),
    'pressed': Color(0xFFF1F5F9),
    'disabled': Color(0xFFF1F5F9),
    'border': Color(0xFFE2E8F0),
  };

  static const Map<String, Color> buttonDanger = {
    'default': Color(0xFFEF4444),
    'hover': Color(0xFFDC2626),
    'pressed': Color(0xFFB91C1C),
    'disabled': Color(0xFFFEE2E2),
  };

  // Input States
  static const Map<String, Color> inputField = {
    'default': Color(0xFFF8FAFC),
    'hover': Color(0xFFF1F5F9),
    'focused': Color(0xFFFFFFFF),
    'disabled': Color(0xFFF1F5F9),
    'border': Color(0xFFE2E8F0),
    'error': Color(0xFFEF4444),
  };

  // Badge/Pill States
  static const Map<String, Color> badgeSuccess = {
    'background': Color(0xFFD1FAE5),
    'text': Color(0xFF065F46),
    'border': Color(0xFFA7F3D0),
  };

  static const Map<String, Color> badgeWarning = {
    'background': Color(0xFFFEF3C7),
    'text': Color(0xFF92400E),
    'border': Color(0xFFFCD34D),
  };

  static const Map<String, Color> badgeError = {
    'background': Color(0xFFFEE2E2),
    'text': Color(0xFF991B1B),
    'border': Color(0xFFFCA5A5),
  };

  // Status Badge Colors
  static const Map<String, Color> statusPending = {
    'background': Color(0xFFFEF3C7),
    'text': Color(0xFF92400E),
  };

  static const Map<String, Color> statusConfirmed = {
    'background': Color(0xFFD1FAE5),
    'text': Color(0xFF065F46),
  };

  static const Map<String, Color> statusRejected = {
    'background': Color(0xFFFEE2E2),
    'text': Color(0xFF991B1B),
  };
}
