import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/tokens.dart';

/// Premium discovery hero matching the reference UI with continuous repeating micro-animation on the title board.
class HomeHeader extends StatefulWidget {
  final bool isRefreshing;
  final VoidCallback onRefresh;
  final String locationLabel;
  final int totalProductCount;
  final VoidCallback? onLocationTap;
  final VoidCallback? onProfileTap;

  const HomeHeader({
    super.key,
    required this.isRefreshing,
    required this.onRefresh,
    required this.locationLabel,
    this.totalProductCount = 11,
    this.onLocationTap,
    this.onProfileTap,
  });

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _titleBoardAnimController;
  late final Animation<double> _pinBobAnimation;
  late final Animation<double> _glowPulseAnimation;
  late final Animation<double> _badgeFloatAnimation;

  @override
  void initState() {
    super.initState();
    // Continuous repeating smooth micro-animation for the title board
    _titleBoardAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _pinBobAnimation = Tween<double>(begin: -5.0, end: 5.0).animate(
      CurvedAnimation(
        parent: _titleBoardAnimController,
        curve: Curves.easeInOutSine,
      ),
    );

    _badgeFloatAnimation = Tween<double>(begin: 2.0, end: -3.0).animate(
      CurvedAnimation(
        parent: _titleBoardAnimController,
        curve: Curves.easeInOutSine,
      ),
    );

    _glowPulseAnimation = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(
        parent: _titleBoardAnimController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _titleBoardAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final liveCount = widget.totalProductCount > 0 ? widget.totalProductCount : 11;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF071026),
            Color(0xFF0C193E),
            Color(0xFF10234E),
          ],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
      ),
      child: Stack(
        children: [
          // Background ambient radial lights
          Positioned(
            top: -40,
            right: -30,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF1D4ED8).withValues(alpha: 0.35),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 60,
            left: -40,
            child: IgnorePointer(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF00E699).withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. TOP ROW: Brand + Sleek Swiggy-style Location Selector + Bell
                  Row(
                    children: [
                      // Brand Mark + "vipto" wordmark
                      const _ViptoBrandMark(),
                      const SizedBox(width: 8),
                      Text(
                        'vipto',
                        style: AppTypography.displayLarge.copyWith(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Sleek Swiggy/Instamart-style Location Selector
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            if (widget.onLocationTap != null) {
                              widget.onLocationTap!();
                            } else {
                              Navigator.pushNamed(context, AppRoutes.locationPermission);
                            }
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  color: Color(0xFF00E599),
                                  size: 15,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    () {
                                      final cleaned = widget.locationLabel
                                          .replaceAll('Delivering to ', '')
                                          .replaceAll('Delivering near you', '')
                                          .replaceAll('Delivering info to ', '')
                                          .replaceAll('Delivering info ', '')
                                          .replaceAll('near you', '')
                                          .trim();
                                      return cleaned.isNotEmpty ? cleaned : 'Koregaon Park, Pune';
                                    }(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: Colors.white.withValues(alpha: 0.7),
                                  size: 17,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Notification Bell with red badge
                      _HeaderCircleButton(
                        icon: Icons.notifications_none_rounded,
                        hasNotification: true,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Navigator.pushNamed(context, AppRoutes.home);
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // 2. COMPACT BENTO HERO BANNER
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // LEFT COLUMN: Headline, Tagline, and Glowing Live count pill
                      Expanded(
                        flex: 7,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  height: 1.15,
                                  color: Colors.white,
                                  letterSpacing: -0.3,
                                ),
                                children: [
                                  TextSpan(text: 'Find it '),
                                  TextSpan(
                                    text: 'nearby\n',
                                    style: TextStyle(
                                      color: Color(0xFF00E599),
                                    ),
                                  ),
                                  TextSpan(text: 'before you go.'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Search online · Confirm availability · Buy offline',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Zepto-style Glowing Live Pill
                            InkWell(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                widget.onRefresh();
                              },
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF00E599).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF00E599).withValues(alpha: 0.5),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF00E599).withValues(alpha: 0.2),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.inventory_2_rounded,
                                      color: Color(0xFF00E599),
                                      size: 14,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '$liveCount products live near you >',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 6),

                      // RIGHT COLUMN: 3D Isometric Miniature Storefront with repeating animations
                      Expanded(
                        flex: 5,
                        child: AnimatedBuilder(
                          animation: _titleBoardAnimController,
                          builder: (context, child) {
                            return SizedBox(
                              height: 110,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  // Base 3D Storefront Illustration
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    left: 0,
                                    child: _IsometricStorePainterWidget(
                                      glowOpacity: _glowPulseAnimation.value,
                                    ),
                                  ),

                                  // Animated Bobbing Red Map Pin above the store
                                  Positioned(
                                    top: 4 + _pinBobAnimation.value,
                                    left: 4,
                                    child: _FloatingMapPin(
                                      bobValue: _pinBobAnimation.value,
                                    ),
                                  ),

                                  // Animated Floating "In stock near you" Badge
                                  Positioned(
                                    top: 8 + _badgeFloatAnimation.value,
                                    right: -2,
                                    child: const _InStockFloatingBadge(),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── VIPTO LOGO BRAND MARK ──────────────────────────────────────────────────
class _ViptoBrandMark extends StatelessWidget {
  const _ViptoBrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/vipto_logo.png',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: const Color(0xFF1E3A8A),
          child: const Center(
            child: Text(
              'V',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── CIRCLE ICON BUTTON WITH NOTIFICATION BADGE ─────────────────────────────
class _HeaderCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool hasNotification;

  const _HeaderCircleButton({
    required this.icon,
    required this.onTap,
    this.hasNotification = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
                width: 1.1,
              ),
            ),
            child: Icon(
              icon,
              size: 20,
              color: Colors.white,
            ),
          ),
          if (hasNotification)
            Positioned(
              top: 7,
              right: 8,
              child: Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFFEF4444),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── FLOATING RED MAP PIN WITH 3D SHADOW ────────────────────────────────────
class _FloatingMapPin extends StatelessWidget {
  final double bobValue;

  const _FloatingMapPin({required this.bobValue});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 32,
          decoration: BoxDecoration(
            color: const Color(0xFFEF4444),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
              bottomLeft: Radius.circular(12),
              bottomRight: Radius.circular(1),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFEF4444).withValues(alpha: 0.5),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.circle,
              size: 8,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

// ── FLOATING "IN STOCK NEAR YOU" SPEECH PILL ──────────────────────────────
class _InStockFloatingBadge extends StatelessWidget {
  const _InStockFloatingBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.full),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: Color(0xFF10B981),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          const Text(
            'In stock\nnear you',
            style: TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

// ── 3D ISOMETRIC STOREFRONT PAINTER WIDGET ────────────────────────────────
class _IsometricStorePainterWidget extends StatelessWidget {
  final double glowOpacity;

  const _IsometricStorePainterWidget({required this.glowOpacity});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      width: double.infinity,
      child: CustomPaint(
        painter: _IsometricShopPainter(glowOpacity: glowOpacity),
      ),
    );
  }
}

class _IsometricShopPainter extends CustomPainter {
  final double glowOpacity;

  _IsometricShopPainter({required this.glowOpacity});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Ground platform shadow
    final groundPaint = Paint()..color = const Color(0xFF0B1736);
    final groundPath = Path()
      ..moveTo(w * 0.1, h * 0.72)
      ..lineTo(w * 0.65, h * 0.45)
      ..lineTo(w * 0.95, h * 0.65)
      ..lineTo(w * 0.45, h * 0.98)
      ..close();
    canvas.drawPath(groundPath, groundPaint);

    // Front sidewalk pavement
    final sidewalkPaint = Paint()..color = const Color(0xFF1E293B);
    final sidewalkPath = Path()
      ..moveTo(w * 0.15, h * 0.74)
      ..lineTo(w * 0.6, h * 0.48)
      ..lineTo(w * 0.9, h * 0.66)
      ..lineTo(w * 0.48, h * 0.95)
      ..close();
    canvas.drawPath(sidewalkPath, sidewalkPaint);

    // Main Store Building Back/Side Wall (Dark Navy blue)
    final wallPaint = Paint()..color = const Color(0xFF1E2F52);
    final wallPath = Path()
      ..moveTo(w * 0.28, h * 0.38)
      ..lineTo(w * 0.68, h * 0.20)
      ..lineTo(w * 0.68, h * 0.60)
      ..lineTo(w * 0.28, h * 0.76)
      ..close();
    canvas.drawPath(wallPath, wallPaint);

    // Store Right Side Wall
    final rightWallPaint = Paint()..color = const Color(0xFF15223E);
    final rightWallPath = Path()
      ..moveTo(w * 0.68, h * 0.20)
      ..lineTo(w * 0.88, h * 0.32)
      ..lineTo(w * 0.88, h * 0.68)
      ..lineTo(w * 0.68, h * 0.60)
      ..close();
    canvas.drawPath(rightWallPath, rightWallPaint);

    // Store Roof Sign Board
    final signPaint = Paint()..color = const Color(0xFF0F1E3D);
    final signBorderPaint = Paint()
      ..color = const Color(0xFF263D70)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final signPath = Path()
      ..moveTo(w * 0.30, h * 0.24)
      ..lineTo(w * 0.70, h * 0.08)
      ..lineTo(w * 0.70, h * 0.24)
      ..lineTo(w * 0.30, h * 0.38)
      ..close();
    canvas.drawPath(signPath, signPaint);
    canvas.drawPath(signPath, signBorderPaint);

    // Store Logo on sign (clean 'V' logo glyph with 'vipto' removed)
    final tp = TextPainter(
      text: const TextSpan(
        text: 'V',
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    canvas.save();
    canvas.translate(w * 0.47, h * 0.18);
    canvas.rotate(-math.pi / 16);
    tp.paint(canvas, Offset.zero);
    canvas.restore();

    // Warm glowing shop interior windows with breathing glow
    final glowPaint = Paint()
      ..color = const Color(0xFFFBBF24).withValues(alpha: 0.45 * glowOpacity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.33, h * 0.50, w * 0.32, h * 0.24),
      glowPaint,
    );

    // Warm Interior Window Glass
    final windowPaint = Paint()..color = const Color(0xFFFDE68A);
    final windowPath = Path()
      ..moveTo(w * 0.34, h * 0.52)
      ..lineTo(w * 0.64, h * 0.38)
      ..lineTo(w * 0.64, h * 0.70)
      ..lineTo(w * 0.34, h * 0.80)
      ..close();
    canvas.drawPath(windowPath, windowPaint);

    // Window mullions (frames)
    final framePaint = Paint()
      ..color = const Color(0xFFB45309)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(w * 0.49, h * 0.45), Offset(w * 0.49, h * 0.75), framePaint);
    canvas.drawLine(Offset(w * 0.34, h * 0.66), Offset(w * 0.64, h * 0.54), framePaint);

    // Striped Awning (Orange/Red and White Stripes)
    final stripeColors = [
      const Color(0xFFEF4444),
      Colors.white,
      const Color(0xFFEF4444),
      Colors.white,
      const Color(0xFFEF4444),
      Colors.white,
      const Color(0xFFEF4444),
    ];

    const numStripes = 7;
    for (int i = 0; i < numStripes; i++) {
      final t1 = i / numStripes;
      final t2 = (i + 1) / numStripes;

      final p1 = Offset(w * (0.24 + t1 * 0.48), h * (0.42 - t1 * 0.18));
      final p2 = Offset(w * (0.24 + t2 * 0.48), h * (0.42 - t2 * 0.18));
      final p3 = Offset(w * (0.28 + t2 * 0.46), h * (0.58 - t2 * 0.16));
      final p4 = Offset(w * (0.28 + t1 * 0.46), h * (0.58 - t1 * 0.16));

      final stripePath = Path()
        ..moveTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..lineTo(p3.dx, p3.dy)
        ..lineTo(p4.dx, p4.dy)
        ..close();

      final sPaint = Paint()..color = stripeColors[i];
      canvas.drawPath(stripePath, sPaint);
    }

    // Awning side triangular flap
    final flapPaint = Paint()..color = const Color(0xFFB91C1C);
    final flapPath = Path()
      ..moveTo(w * 0.72, h * 0.24)
      ..lineTo(w * 0.74, h * 0.42)
      ..lineTo(w * 0.82, h * 0.47)
      ..close();
    canvas.drawPath(flapPath, flapPaint);

    // Decorative miniature 3D green plants on the sidewalk
    final plantPaint = Paint()..color = const Color(0xFF10B981);
    canvas.drawCircle(Offset(w * 0.22, h * 0.72), 7, plantPaint);
    canvas.drawCircle(Offset(w * 0.26, h * 0.70), 5, Paint()..color = const Color(0xFF34D399));
    canvas.drawCircle(Offset(w * 0.78, h * 0.62), 6, plantPaint);
  }

  @override
  bool shouldRepaint(covariant _IsometricShopPainter oldDelegate) {
    return oldDelegate.glowOpacity != glowOpacity;
  }
}
