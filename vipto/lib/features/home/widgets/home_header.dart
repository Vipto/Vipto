import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/tokens.dart';

/// Premium discovery hero for the home feed matching vipto_home_v3.html.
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
    this.totalProductCount = 36,
    this.onLocationTap,
    this.onProfileTap,
  });

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  bool _countFinished = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onCountComplete() {
    if (!mounted || _countFinished) return;
    setState(() => _countFinished = true);
    _pulseController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final targetCount = widget.totalProductCount > 0 ? widget.totalProductCount : 36;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(AppRadius.sheet),
      ),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-0.8, -1.0),
            end: Alignment(0.8, 1.0),
            colors: [
              AppColorPalette.navy900,
              AppColorPalette.navy800,
              AppColorPalette.navy700,
            ],
            stops: [0.0, 0.55, 1.0],
          ),
          boxShadow: AppShadows.level4,
        ),
        child: Stack(
          children: [
            // Radial mint glow in top right
            Positioned(
              top: -60,
              right: -40,
              child: IgnorePointer(
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColorPalette.mint.withValues(alpha: 0.16),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Background subtle grid line overlay
            Positioned.fill(
              child: CustomPaint(
                painter: _HeroGridPainter(),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                topPadding + AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. BRAND ROW
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Brand Mark + Wordmark
                      Row(
                        children: [
                          const _ViptoBrandMark(),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'vipto',
                            style: AppTypography.displayLarge.copyWith(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              color: AppColorPalette.textInverse,
                            ),
                          ),
                        ],
                      ),
                      // Action Icons
                      Row(
                        children: [
                          _HeroIconButton(
                            icon: Icons.refresh_rounded,
                            isRotating: widget.isRefreshing,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              widget.onRefresh();
                            },
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          _HeroIconButton(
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

                  const SizedBox(height: AppSpacing.lg),

                  // 2. LOCATION ROW
                  InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      if (widget.onLocationTap != null) {
                        widget.onLocationTap!();
                      } else {
                        Navigator.pushNamed(context, AppRoutes.locationPermission);
                      }
                    },
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.0),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 16,
                            color: AppColorPalette.mint,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              widget.locationLabel.isNotEmpty
                                  ? widget.locationLabel
                                  : 'Delivering info to Koregaon Park, Pune',
                              style: AppTypography.labelLarge.copyWith(
                                color: AppColorPalette.textInverse,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Change',
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColorPalette.textInverse.withValues(alpha: 0.65),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 14,
                                color: AppColorPalette.textInverse.withValues(alpha: 0.65),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // 3. HERO HEADING & TAGLINE
                  Text(
                    'Find it nearby before you go.',
                    style: AppTypography.h1.copyWith(
                      color: AppColorPalette.textInverse,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        Text(
                          'Search online',
                          style: AppTypography.label.copyWith(
                            color: AppColorPalette.mint,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '  ·  ',
                          style: TextStyle(
                            color: AppColorPalette.textInverse.withValues(alpha: 0.35),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        Text(
                          'Confirm availability',
                          style: AppTypography.label.copyWith(
                            color: AppColorPalette.mint,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '  ·  ',
                          style: TextStyle(
                            color: AppColorPalette.textInverse.withValues(alpha: 0.35),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        Text(
                          'Buy offline',
                          style: AppTypography.label.copyWith(
                            color: AppColorPalette.mint,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // 4. LIVE COUNT HEADLINE (Mono ~44px count-up)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      TweenAnimationBuilder<int>(
                        tween: IntTween(begin: 0, end: targetCount),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOut,
                        onEnd: _onCountComplete,
                        builder: (context, value, child) {
                          return Text(
                            '$value',
                            style: AppTypography.monoHeroCounter.copyWith(
                              color: AppColorPalette.mint,
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'products confirmed live near you',
                                style: AppTypography.labelLarge.copyWith(
                                  color: AppColorPalette.textInverse,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  AnimatedBuilder(
                                    animation: _pulseController,
                                    builder: (context, child) {
                                      final pulseScale = _countFinished
                                          ? 1.0 + (0.4 * (1.0 - _pulseController.value))
                                          : 1.0;
                                      return Container(
                                        width: 6,
                                        height: 6,
                                        transform: Matrix4.diagonal3Values(
                                          pulseScale,
                                          pulseScale,
                                          1.0,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColorPalette.mint,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColorPalette.mint.withValues(
                                                alpha: (1.0 - _pulseController.value).clamp(0.0, 0.6),
                                              ),
                                              blurRadius: 6,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '142 stores reporting · updated moments ago',
                                      style: AppTypography.captionSmall.copyWith(
                                        color: AppColorPalette.textInverse.withValues(alpha: 0.60),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 11.5,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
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

                  const SizedBox(height: AppSpacing.lg),

                  // 5. SLIM TRUST ROW (Verified only pill)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorPalette.textInverse.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      border: Border.all(
                        color: AppColorPalette.textInverse.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          size: 13,
                          color: AppColorPalette.mint,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Verified only',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColorPalette.textInverse.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w600,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViptoBrandMark extends StatelessWidget {
  const _ViptoBrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/vipto_logo.png',
        width: 28,
        height: 28,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}

class _HeroIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isRotating;

  const _HeroIconButton({
    required this.icon,
    required this.onTap,
    this.isRotating = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColorPalette.textInverse.withValues(alpha: 0.10),
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColorPalette.textInverse.withValues(alpha: 0.14),
          ),
        ),
        child: Center(
          child: isRotating
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColorPalette.textInverse,
                  ),
                )
              : Icon(
                  icon,
                  size: 16,
                  color: AppColorPalette.textInverse,
                ),
        ),
      ),
    );
  }
}

class _HeroGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..strokeWidth = 1;

    for (double y = 0; y < size.height; y += 26) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
