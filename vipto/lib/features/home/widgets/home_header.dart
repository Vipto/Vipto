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
            Color(0xFF071229),
            Color(0xFF0B193D),
            Color(0xFF10275C),
          ],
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
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. TOP BRAND ROW
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Brand Mark + "vipto" wordmark
                      Row(
                        children: [
                          const _ViptoBrandMark(),
                          const SizedBox(width: 8),
                          Text(
                            'vipto',
                            style: AppTypography.displayLarge.copyWith(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),

                      // Notification with red dot & Profile Circular Icons
                      Row(
                        children: [
                          _HeaderCircleButton(
                            icon: Icons.notifications_none_rounded,
                            hasNotification: true,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              Navigator.pushNamed(context, AppRoutes.home);
                            },
                          ),
                          const SizedBox(width: 10),
                          _HeaderCircleButton(
                            icon: Icons.person_outline_rounded,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              if (widget.onProfileTap != null) {
                                widget.onProfileTap!();
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 2. LOCATION PILL CARD
                  InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      if (widget.onLocationTap != null) {
                        widget.onLocationTap!();
                      } else {
                        Navigator.pushNamed(context, AppRoutes.locationPermission);
                      }
                    },
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF132448).withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(
                          color: const Color(0xFF263D70),
                          width: 1.1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: Color(0xFF00C853),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Delivering near you',
                                  style: AppTypography.captionSmall.copyWith(
                                    color: const Color(0xFF94A3B8),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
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
                                  style: AppTypography.labelLarge.copyWith(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Text(
                                'Change',
                                style: TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 2),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 16,
                                color: Color(0xFF94A3B8),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 3. TITLE BOARD (Hero Headline + Animated 3D Isometric Shop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // LEFT COLUMN: Headline, Tagline, and Live count pill
                      Expanded(
                        flex: 7,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Headline with vibrant mint "nearby"
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: RichText(
                                text: TextSpan(
                                  children: [
                                    const TextSpan(
                                      text: 'Find it ',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 27,
                                        fontWeight: FontWeight.w900,
                                        height: 1.15,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'nearby\n',
                                      style: TextStyle(
                                        color: const Color(0xFF00E699),
                                        fontSize: 27,
                                        fontWeight: FontWeight.w900,
                                        height: 1.15,
                                        letterSpacing: -0.5,
                                        shadows: [
                                          Shadow(
                                            color: const Color(0xFF00E699).withValues(alpha: 0.4),
                                            blurRadius: 12,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const TextSpan(
                                      text: 'before you go.',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 27,
                                        fontWeight: FontWeight.w900,
                                        height: 1.15,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 8),

                            // Subtitle Tagline
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Search online  ·  Confirm availability  ·  Buy offline',
                                style: TextStyle(
                                  color: const Color(0xFF94A3B8).withValues(alpha: 0.9),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            // Live Product Count Pill with repeating micro-glow
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: AnimatedBuilder(
                                animation: _glowPulseAnimation,
                                builder: (context, child) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0E234D).withValues(alpha: 0.95),
                                      borderRadius: BorderRadius.circular(AppRadius.full),
                                      border: Border.all(
                                        color: const Color(0xFF00E699).withValues(
                                          alpha: 0.35 + (_glowPulseAnimation.value * 0.25),
                                        ),
                                        width: 1.2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF00E699).withValues(
                                            alpha: 0.15 * _glowPulseAnimation.value,
                                          ),
                                          blurRadius: 10,
                                          spreadRadius: 1,
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // 3D Isometric green package/cube icon
                                        const _IsometricCubeIcon(),
                                        const SizedBox(width: 7),
                                        Text(
                                          '$liveCount',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Text(
                                          'products live near you',
                                          style: TextStyle(
                                            color: Color(0xFFD1D5DB),
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.chevron_right_rounded,
                                          size: 14,
                                          color: Color(0xFF9CA3AF),
                                        ),
                                      ],
                                    ),
                                  );
                                },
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
                              height: 148,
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
                                    top: 10 + _pinBobAnimation.value,
                                    left: 4,
                                    child: _FloatingMapPin(
                                      bobValue: _pinBobAnimation.value,
                                    ),
                                  ),

                                  // Animated Floating "In stock near you" Badge
                                  Positioned(
                                    top: 14 + _badgeFloatAnimation.value,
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

// ── 3D GREEN ISOMETRIC CUBE ICON ──────────────────────────────────────────
class _IsometricCubeIcon extends StatelessWidget {
  const _IsometricCubeIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 18,
      child: CustomPaint(
        painter: _IsometricCubePainter(),
      ),
    );
  }
}

class _IsometricCubePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Top face
    final topPath = Path()
      ..moveTo(w * 0.5, 0)
      ..lineTo(w * 0.95, h * 0.26)
      ..lineTo(w * 0.5, h * 0.52)
      ..lineTo(w * 0.05, h * 0.26)
      ..close();
    final topPaint = Paint()..color = const Color(0xFF34D399);
    canvas.drawPath(topPath, topPaint);

    // Left face
    final leftPath = Path()
      ..moveTo(w * 0.05, h * 0.26)
      ..lineTo(w * 0.5, h * 0.52)
      ..lineTo(w * 0.5, h)
      ..lineTo(w * 0.05, h * 0.74)
      ..close();
    final leftPaint = Paint()..color = const Color(0xFF059669);
    canvas.drawPath(leftPath, leftPaint);

    // Right face
    final rightPath = Path()
      ..moveTo(w * 0.5, h * 0.52)
      ..lineTo(w * 0.95, h * 0.26)
      ..lineTo(w * 0.95, h * 0.74)
      ..lineTo(w * 0.5, h)
      ..close();
    final rightPaint = Paint()..color = const Color(0xFF10B981);
    canvas.drawPath(rightPath, rightPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
