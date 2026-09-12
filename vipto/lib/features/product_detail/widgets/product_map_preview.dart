import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../models/shop_model.dart';

/// Tappable map preview that opens external maps. Uses a styled preview
/// instead of an embedded Google Map so the screen works without a Maps API key.
class ProductMapPreview extends StatelessWidget {
  final ShopModel shop;
  final String distanceLabel;
  final VoidCallback onTap;

  const ProductMapPreview({
    super.key,
    required this.shop,
    required this.distanceLabel,
    required this.onTap,
  });

  bool get _hasValidCoordinates {
    final lat = shop.latDouble;
    final lng = shop.lngDouble;
    return lat != 0 && lng != 0;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Open store location on map',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColorPalette.neutral200),
              boxShadow: AppShadows.level1,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox(
                height: 172,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _StyledMapPreview(
                      address: shop.address,
                      hasCoordinates: _hasValidCoordinates,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.32),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.md,
                      bottom: AppSpacing.md,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorPalette.surface.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          boxShadow: AppShadows.level1,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.near_me_rounded,
                              size: 14,
                              color: AppColorPalette.primary500,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              distanceLabel,
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColorPalette.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      right: AppSpacing.md,
                      bottom: AppSpacing.md,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorPalette.primary500,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          boxShadow: AppShadows.level2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Get Directions',
                              style: AppTypography.labelSmall.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            const Icon(
                              Icons.directions_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StyledMapPreview extends StatelessWidget {
  final String address;
  final bool hasCoordinates;

  const _StyledMapPreview({
    required this.address,
    required this.hasCoordinates,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColorPalette.primary50,
            AppColorPalette.neutral100,
          ],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.infinite,
            painter: _MapGridPainter(),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: AppColorPalette.surface,
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.level2,
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  color: AppColorPalette.primary500,
                  size: 30,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (address.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl,
                  ),
                  child: Text(
                    address,
                    style: AppTypography.caption.copyWith(
                      color: AppColorPalette.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              else if (hasCoordinates)
                Text(
                  'Store location coordinates available',
                  style: AppTypography.caption.copyWith(
                    color: AppColorPalette.textSecondary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColorPalette.neutral200.withValues(alpha: 0.65)
      ..strokeWidth = 1;

    const spacing = 28.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
