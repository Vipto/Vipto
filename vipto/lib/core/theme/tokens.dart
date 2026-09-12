import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ============================================================================
// VIPTO DESIGN TOKENS v2.0
// Production-grade design system: Search Online -> Confirm Availability -> Buy Offline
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

// ── BORDER RADIUS SCALE (Strict System: 10px / 14px / 18-20px / 28px) ─────────────
class AppRadius {
  AppRadius._();

  /// Micro elements / Checkboxes (4px)
  static const double xs = 4;
  static const double sm4 = 4;
  static const double sm8 = 8;

  /// Tier 1 (10px): Small controls, tags, badges, search actions
  static const double sm = 10;
  static const double sm10 = 10;
  static const double md12 = 12;

  /// Tier 2 (14px): Product cards, pills, grid tiles, category items
  static const double md = 14;
  static const double md14 = 14;
  static const double lg18 = 18;

  /// Tier 3 (18–20px): Banners, spotlight, dialogs, modal sheets
  static const double lg = 18;
  static const double xl = 20;
  static const double xxl = 24;

  /// Tier 4 (28px): Bottom navigation caps, hero containers, bottom sheet caps
  static const double sheet = 28;
  static const double jumbo = 28;

  /// Full pill / Circular
  static const double full = 999;
}

// ── SHADOW ELEVATION SYSTEM (Vipto Directional Elevations) ──────────────────
class AppShadows {
  AppShadows._();

  /// Level 0: Rest / Surface
  static const List<BoxShadow> none = [];

  /// Level 1: Rest elevation (0 1px 2px rgba(11,20,64,0.05), 0 8px 20px -12px rgba(11,20,64,0.18))
  static const List<BoxShadow> level1 = [
    BoxShadow(
      color: Color(0x0D0B1440),
      blurRadius: 2,
      offset: Offset(0, 1),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color(0x2E0B1440),
      blurRadius: 20,
      offset: Offset(0, 8),
      spreadRadius: -12,
    ),
  ];

  /// Level 2: Raised card elevation
  static const List<BoxShadow> level2 = [
    BoxShadow(
      color: Color(0x1F0B1440),
      blurRadius: 18,
      offset: Offset(0, 8),
      spreadRadius: -4,
    ),
  ];

  /// Level 3: Prominent pop elevation (Search pop, dropdowns, floating stamps)
  static const List<BoxShadow> level3 = [
    BoxShadow(
      color: Color(0x660B1440),
      blurRadius: 30,
      offset: Offset(0, 12),
      spreadRadius: -10,
    ),
  ];

  /// Level 4: Floating elevation (Modals, hero, navigation dock)
  static const List<BoxShadow> level4 = [
    BoxShadow(
      color: Color(0x52050A22),
      blurRadius: 36,
      offset: Offset(0, 16),
      spreadRadius: -8,
    ),
  ];
}

// ── TYPOGRAPHY HIERARCHY (Plus Jakarta Sans & IBM Plex Mono) ────────────────
class AppTypography {
  AppTypography._();

  /// Display: Extra large headlines
  static TextStyle displayLarge = GoogleFonts.plusJakartaSans(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -0.5,
  );

  /// Display alias for backwards compatibility
  static TextStyle get display => displayLarge;

  /// Heading 1: Main page titles (Hero headers)
  static TextStyle h1 = GoogleFonts.plusJakartaSans(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    height: 1.16,
    letterSpacing: -0.3,
  );

  /// Heading 2: Section headers, prominent titles
  static TextStyle h2 = GoogleFonts.plusJakartaSans(
    fontSize: 17,
    fontWeight: FontWeight.w800,
    height: 1.25,
    letterSpacing: -0.2,
  );

  /// Heading 3: Card titles, modal headers, spotlight titles
  static TextStyle h3 = GoogleFonts.plusJakartaSans(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    height: 1.3,
    letterSpacing: -0.1,
  );

  /// Title: Prominent text in cards, product names
  static TextStyle title = GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  /// Body Large: Primary body text, descriptions
  static TextStyle bodyLarge = GoogleFonts.plusJakartaSans(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );

  /// Body: Default body text, descriptions
  static TextStyle body = GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.45,
  );

  /// Body Small: Secondary text, metadata
  static TextStyle bodySmall = GoogleFonts.plusJakartaSans(
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );

  /// Label Large: Buttons, chips, prominent tags
  static TextStyle labelLarge = GoogleFonts.plusJakartaSans(
    fontSize: 13.5,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 0.1,
  );

  /// Label: Standard labels, badges
  static TextStyle label = GoogleFonts.plusJakartaSans(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 0.05,
  );

  /// Label Small: Timestamps, secondary info pills
  static TextStyle labelSmall = GoogleFonts.plusJakartaSans(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: 0.05,
  );

  /// Caption: Small supplementary text, store names
  static TextStyle caption = GoogleFonts.plusJakartaSans(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.3,
  );

  /// Caption Small: Smallest text, helper hints
  static TextStyle captionSmall = GoogleFonts.plusJakartaSans(
    fontSize: 10.5,
    fontWeight: FontWeight.w500,
    height: 1.25,
  );

  /// Overline: All-caps eyebrow labels
  static TextStyle overline = GoogleFonts.plusJakartaSans(
    fontSize: 10.5,
    fontWeight: FontWeight.w800,
    height: 1.4,
    letterSpacing: 0.6,
  );

  // ── MONOSPACE FOR ALL NUMERIC DATA (IBM Plex Mono w600) ───────────────────
  /// Hero live counter numeral (~44px, mono, w600)
  static TextStyle monoHeroCounter = GoogleFonts.ibmPlexMono(
    fontSize: 44,
    fontWeight: FontWeight.w600,
    height: 0.9,
    letterSpacing: -1.0,
  );

  /// Product price stamp (~12.5px - 14px, mono, w600)
  static TextStyle monoPrice = GoogleFonts.ibmPlexMono(
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );

  /// Large price display (~16px - 18px, mono, w600)
  static TextStyle monoPriceLarge = GoogleFonts.ibmPlexMono(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
  );

  /// Numeric data counts, live badges, metrics
  static TextStyle monoData = GoogleFonts.ibmPlexMono(
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );
}

// ── ANIMATION DURATIONS & CURVES ──────────────────────────────────────────
class AppAnimations {
  AppAnimations._();

  /// Ultra-fast: 100ms for quick touch/press feedback
  static const Duration ultraFast = Duration(milliseconds: 100);

  /// Fast: 160ms for chips, toggles, micro-interactions
  static const Duration fast = Duration(milliseconds: 160);

  /// Normal: 260ms for sheet entries, card transitions
  static const Duration normal = Duration(milliseconds: 260);

  /// Slow: 420ms for hero expansions, launch animations
  static const Duration slow = Duration(milliseconds: 420);

  /// Extra slow: 800ms for pulse/radar loops
  static const Duration extraSlow = Duration(milliseconds: 800);

  // ── CURVES ─────────────────────────────────────────────────────────────
  /// Standard production curve: cubic-bezier(.3,.7,.3,1)
  static const Curve curveStandard = Cubic(0.3, 0.7, 0.3, 1.0);

  /// Entrance curve: Natural bounce entrance
  static const Curve curveEntrance = Curves.easeOutBack;

  /// Dismissal curve: Quick exit
  static const Curve curveDismissal = Curves.easeInCubic;

  /// Emphasis curve: Smooth state morphing
  static const Curve curveEmphasis = Cubic(0.2, 0.8, 0.2, 1.0);

  /// Price stamp pop curve: cubic-bezier(.34, 1.4, .64, 1)
  static const Curve stampPop = Cubic(0.34, 1.4, 0.64, 1.0);
}

// ── SEMANTIC BRAND COLOR PALETTE (From vipto_home_v3.html) ──────────────────
class AppColorPalette {
  AppColorPalette._();

  // Core Brand Navy Scale
  static const Color navy900 = Color(0xFF050A22); // --navy-900 (Deepest brand)
  static const Color navy800 = Color(0xFF0B1440); // --navy-800 (Primary brand)
  static const Color navy700 = Color(0xFF132057); // --navy-700 (Accent navy)
  static const Color navy600 = Color(0xFF1C2E78); // --navy-600 (Store tags)

  // Primary Brand Aliases
  static const Color primaryDark = navy800;
  static const Color primary500 = Color(0xFF2A4FD6); // Brand cobalt
  static const Color primary400 = Color(0xFF4368EE);
  static const Color primary300 = Color(0xFF93ACFD);
  static const Color primary100 = Color(0xFFEEF2FF);
  static const Color primary50 = Color(0xFFF6F8FF);
  static const Color brandPrimary = primary500;
  static const Color brandSecondary = mint;

  // Ink / Typography Scale
  static const Color ink = Color(0xFF12151C);     // --ink (Primary dark text)
  static const Color inkSoft = Color(0xFF5A5F6B); // --ink-soft (Secondary text)

  // Surfaces & Lines
  static const Color canvas = Color(0xFFF4F3EF);  // --canvas (App background)
  static const Color surface = Color(0xFFFFFFFF); // --surface (Pure white)
  static const Color line = Color(0xFFE6E4DD);    // --line (Delicate borders)

  // Mint Scale (Available / Live / Positive ONLY)
  static const Color mint = Color(0xFF2FCF9A);       // --mint (#2FCF9A)
  static const Color mintDark = Color(0xFF189A72);   // --mint-dark (#189A72)
  static const Color mintTint = Color(0xFFE6F9F1);   // --mint-tint (#E6F9F1)
  static const Color success500 = mint;
  static const Color success700 = mintDark;
  static const Color successDark = mintDark;
  static const Color success100 = mintTint;
  static const Color success50 = Color(0xFFF0FDF8);
  static const Color success200 = Color(0xFFA7F3D0);

  // Coral Scale (Unavailable / Negative ONLY)
  static const Color coral = Color(0xFFE2665A);      // --coral (#E2665A)
  static const Color coralTint = Color(0xFFFBEAE8);  // --coral-tint (#FBEAE8)
  static const Color error500 = coral;
  static const Color error700 = Color(0xFFB91C1C);
  static const Color errorDark = Color(0xFF991B1B);
  static const Color error600 = Color(0xFFDC2626);
  static const Color error100 = coralTint;
  static const Color error50 = Color(0xFFFEF2F2);
  static const Color error200 = Color(0xFFFECACA);

  // Amber Scale (Time-limited / Featured ONLY)
  static const Color amber = Color(0xFFF6A73B);      // --amber (#F6A73B)
  static const Color warning500 = amber;
  static const Color warning700 = Color(0xFFB45309);
  static const Color warningDark = Color(0xFF92400E);
  static const Color warning200 = Color(0xFFFDE68A);
  static const Color warning100 = Color(0xFFFFF4D9);
  static const Color warning50 = Color(0xFFFFFDF5);

  // Neutral Scales (Backwards compatibility)
  static const Color neutral900 = ink;
  static const Color neutral800 = Color(0xFF1F2440);
  static const Color neutral700 = Color(0xFF353C62);
  static const Color neutral600 = Color(0xFF4E567D);
  static const Color neutral500 = inkSoft;
  static const Color neutral400 = Color(0xFF9DA2BE);
  static const Color neutral300 = Color(0xFFCBD5E1);
  static const Color neutral200 = line;
  static const Color neutral100 = Color(0xFFECEAE3);
  static const Color neutral50 = canvas;

  // Surface Aliases
  static const Color surfaceVariant = Color(0xFFF8FAFC);
  static const Color surfaceOverlay = Color(0x0A0B1440);

  // Text Semantic Aliases
  static const Color textPrimary = ink;
  static const Color textSecondary = inkSoft;
  static const Color textTertiary = Color(0xFF9DA2BE);
  static const Color textInverse = Color(0xFFFFFFFF);
}

// ── COMPONENT-SPECIFIC COLOR STATES ────────────────────────────────────────
class AppComponentColors {
  AppComponentColors._();

  // Button States
  static const Map<String, Color> buttonPrimary = {
    'default': Color(0xFF2A4FD6),
    'hover': Color(0xFF2042C0),
    'pressed': Color(0xFF16329B),
    'disabled': Color(0xFFCBD5E1),
    'focus': Color(0xFF2A4FD6),
  };

  static const Map<String, Color> buttonSecondary = {
    'default': Color(0xFFFFFFFF),
    'hover': Color(0xFFF6F8FF),
    'pressed': Color(0xFFEEF2FF),
    'disabled': Color(0xFFF1F5F9),
    'border': Color(0xFFE2E8F0),
  };

  static const Map<String, Color> buttonDanger = {
    'default': Color(0xFFEF4444),
    'hover': Color(0xFFDC2626),
    'pressed': Color(0xFFB91C1C),
    'disabled': Color(0xFFFEE2E2),
  };

  // Badge/Pill States
  static const Map<String, Color> badgeSuccess = {
    'background': Color(0xFFD4FAEC),
    'text': Color(0xFF0D6E4B),
    'border': Color(0xFF2FD9A0),
  };

  static const Map<String, Color> badgeWarning = {
    'background': Color(0xFFFFF4D9),
    'text': Color(0xFF92400E),
    'border': Color(0xFFFFB020),
  };

  static const Map<String, Color> badgeError = {
    'background': Color(0xFFFEE2E2),
    'text': Color(0xFF991B1B),
    'border': Color(0xFFFCA5A5),
  };

  // Status Badge Colors
  static const Map<String, Color> statusPending = {
    'background': Color(0xFFFFF4D9),
    'text': Color(0xFF92400E),
    'border': Color(0xFFFFB020),
  };

  static const Map<String, Color> statusConfirmed = {
    'background': Color(0xFFD4FAEC),
    'text': Color(0xFF0D6E4B),
    'border': Color(0xFF2FD9A0),
  };

  static const Map<String, Color> statusRejected = {
    'background': Color(0xFFFEE2E2),
    'text': Color(0xFF991B1B),
    'border': Color(0xFFFCA5A5),
  };
}
