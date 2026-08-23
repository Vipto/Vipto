import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'home_motion.dart';

/// Premium discovery hero for the home feed.
class HomeHeader extends StatefulWidget {
  final bool isRefreshing;
  final VoidCallback onRefresh;
  final String locationLabel;

  const HomeHeader({
    super.key,
    required this.isRefreshing,
    required this.onRefresh,
    required this.locationLabel,
  });

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(AppRadius.xxl),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-1 + (_controller.value * 0.18), -1),
                end: Alignment(1, 1 - (_controller.value * 0.16)),
                colors: const [
                  Color(0xFF071629),
                  Color(0xFF123A73),
                  Color(0xFF2563EB),
                ],
              ),
              boxShadow: AppShadows.level4,
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _HeroTexturePainter(progress: _controller.value),
                  ),
                ),
                _BlurOrb(
                  size: 168,
                  top: topPadding - 58,
                  right: -52 + (_controller.value * 12),
                  color: const Color(0xFF60A5FA).withValues(alpha: 0.28),
                ),
                _BlurOrb(
                  size: 132,
                  bottom: -48,
                  left: -36 - (_controller.value * 10),
                  color: const Color(0xFF10B981).withValues(alpha: 0.16),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    topPadding + AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.xxl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _BrandMark(),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _greeting,
                                  style: AppTypography.label.copyWith(
                                    color: AppColorPalette.textInverse
                                        .withValues(alpha: 0.72),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Discover products nearby',
                                  style: AppTypography.h2.copyWith(
                                    color: AppColorPalette.textInverse,
                                    fontWeight: FontWeight.w900,
                                    height: 1.08,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _RefreshButton(
                            isRefreshing: widget.isRefreshing,
                            onRefresh: widget.onRefresh,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        'Find what local stores have before you step out.',
                        style: AppTypography.body.copyWith(
                          color: AppColorPalette.textInverse.withValues(
                            alpha: 0.82,
                          ),
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          _LocationPill(label: widget.locationLabel),
                          const _TrustPill(
                            icon: Icons.verified_rounded,
                            label: 'Verified stores',
                          ),
                          _LivePill(isRefreshing: widget.isRefreshing),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HeroTexturePainter extends CustomPainter {
  final double progress;

  const _HeroTexturePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.055)
      ..strokeWidth = 1;
    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.12);

    for (double y = 24; y < size.height; y += 34) {
      final offset = (progress * 18) % 18;
      canvas.drawLine(
        Offset(-20 + offset, y),
        Offset(size.width + 20, y - 26),
        linePaint,
      );
    }

    final points = <Offset>[
      Offset(size.width * 0.18, size.height * 0.32),
      Offset(size.width * 0.48, size.height * 0.18),
      Offset(size.width * 0.76, size.height * 0.44),
      Offset(size.width * 0.34, size.height * 0.78),
    ];

    for (var i = 0; i < points.length; i++) {
      final pulse = 1 + (progress * 2 + i * 0.4) % 1;
      canvas.drawCircle(points[i], 2.2 * pulse, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HeroTexturePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _BlurOrb extends StatelessWidget {
  final double size;
  final double? top;
  final double? right;
  final double? bottom;
  final double? left;
  final Color color;

  const _BlurOrb({
    required this.size,
    required this.color,
    this.top,
    this.right,
    this.bottom,
    this.left,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      right: right,
      bottom: bottom,
      left: left,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [color, color.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: AppColorPalette.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: AppColorPalette.textInverse.withValues(alpha: 0.18),
        ),
        boxShadow: AppShadows.level3,
      ),
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: AppColorPalette.primary100,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
          ),
          Text(
            'V',
            style: AppTypography.h3.copyWith(
              color: AppColorPalette.primaryDark,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _RefreshButton extends StatelessWidget {
  final bool isRefreshing;
  final VoidCallback onRefresh;

  const _RefreshButton({required this.isRefreshing, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Refresh products',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: HomeMotion.emphasized,
        decoration: BoxDecoration(
          color: AppColorPalette.textInverse.withValues(
            alpha: isRefreshing ? 0.2 : 0.12,
          ),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: AppColorPalette.textInverse.withValues(alpha: 0.16),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: InkWell(
            onTap: isRefreshing ? null : onRefresh,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: SizedBox(
              width: 42,
              height: 42,
              child: AnimatedSwitcher(
                duration: AppAnimations.fast,
                switchInCurve: HomeMotion.entrance,
                child: isRefreshing
                    ? Padding(
                        key: const ValueKey('loading'),
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColorPalette.textInverse.withValues(
                            alpha: 0.9,
                          ),
                        ),
                      )
                    : TweenAnimationBuilder<double>(
                        key: const ValueKey('refresh'),
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 520),
                        curve: HomeMotion.entrance,
                        builder: (context, value, child) {
                          return Transform.rotate(
                            angle: (1 - value) * -0.7,
                            child: Transform.scale(scale: value, child: child),
                          );
                        },
                        child: const Icon(
                          Icons.refresh_rounded,
                          color: AppColorPalette.textInverse,
                          size: 20,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TrustPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TrustPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColorPalette.textInverse.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: AppColorPalette.textInverse.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: AppColorPalette.textInverse.withValues(alpha: 0.92),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColorPalette.textInverse.withValues(alpha: 0.92),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LivePill extends StatelessWidget {
  final bool isRefreshing;

  const _LivePill({required this.isRefreshing});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColorPalette.success500.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: AppColorPalette.success100.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: AppAnimations.fast,
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: isRefreshing
                  ? AppColorPalette.warning500
                  : AppColorPalette.success500,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color:
                      (isRefreshing
                              ? AppColorPalette.warning500
                              : AppColorPalette.success500)
                          .withValues(alpha: 0.45),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            isRefreshing ? 'Updating nearby' : 'Live nearby',
            style: AppTypography.labelSmall.copyWith(
              color: AppColorPalette.textInverse.withValues(alpha: 0.94),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationPill extends StatelessWidget {
  final String label;

  const _LocationPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return _TrustPill(icon: Icons.near_me_rounded, label: label);
  }
}
