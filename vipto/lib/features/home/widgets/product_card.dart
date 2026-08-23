import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/vipto_widgets.dart';
import '../../../models/product_with_shop.dart';
import 'home_motion.dart';

/// Flagship commerce card for the home product grid.
class ProductCard extends StatefulWidget {
  final ProductWithShop item;
  final VoidCallback onTap;
  final int index;

  const ProductCard({
    super.key,
    required this.item,
    required this.onTap,
    this.index = 0,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard>
    with TickerProviderStateMixin {
  late final AnimationController _pressController;
  late final AnimationController _entranceController;
  late final Animation<double> _pressScale;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  bool _hovered = false;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      duration: const Duration(milliseconds: 170),
      vsync: this,
    );
    _entranceController = AnimationController(
      duration: const Duration(milliseconds: 720),
      vsync: this,
    );
    _pressScale = Tween<double>(begin: 1, end: 0.962).animate(
      CurvedAnimation(parent: _pressController, curve: HomeMotion.press),
    );
    final start = (widget.index * 0.04).clamp(0.0, 0.44);
    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Interval(start, (start + 0.42).clamp(0.0, 1.0)),
      ),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Interval(
          start,
          (start + 0.52).clamp(0.0, 1.0),
          curve: HomeMotion.entrance,
        ),
      ),
    );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _pressController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    widget.onTap();
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
    if (value) {
      _pressController.forward();
    } else {
      _pressController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final product = item.product;
    final priceLabel =
        product.price.trim().isEmpty ? 'Ask price' : 'Rs ${product.price}';
    final accent = _categoryAccent(product.category);

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: AnimatedBuilder(
            animation: _pressScale,
            builder: (context, child) {
              final hoverScale = _hovered ? 1.01 : 1.0;
              return Transform.translate(
                offset: Offset(0, _pressController.value * 2),
                child: Transform.scale(
                  scale: _pressScale.value * hoverScale,
                  child: child,
                ),
              );
            },
            child: RepaintBoundary(
              child: Semantics(
                button: true,
                label:
                    '${product.name}, $priceLabel, ${item.shop.shopName}, ${item.distanceLabel}',
                child: GestureDetector(
                  onTapDown: (_) => _setPressed(true),
                  onTapUp: (_) => _setPressed(false),
                  onTapCancel: () => _setPressed(false),
                  onTap: _handleTap,
                  child: AnimatedContainer(
                    duration: AppAnimations.normal,
                    curve: HomeMotion.emphasized,
                    decoration: BoxDecoration(
                      color: AppColorPalette.surface,
                      borderRadius: BorderRadius.circular(AppRadius.xxl),
                      border: Border.all(
                        color: _hovered
                            ? accent.withValues(alpha: 0.30)
                            : AppColorPalette.neutral200,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColorPalette.neutral900.withValues(
                            alpha: _pressed
                                ? 0.06
                                : (_hovered ? 0.14 : 0.08),
                          ),
                          blurRadius: _pressed ? 14 : (_hovered ? 30 : 20),
                          offset: Offset(
                            0,
                            _pressed ? 7 : (_hovered ? 18 : 11),
                          ),
                        ),
                        BoxShadow(
                          color: accent.withValues(
                            alpha: _pressed
                                ? 0.035
                                : (_hovered ? 0.12 : 0.055),
                          ),
                          blurRadius: _pressed ? 10 : (_hovered ? 24 : 14),
                          offset: Offset(0, _pressed ? 4 : 8),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 14,
                          child: _ProductImageStage(
                            item: item,
                            accent: accent,
                            emphasized: _hovered || _pressed,
                          ),
                        ),
                        Expanded(
                          flex: 12,
                          child: _ProductCardBody(
                            item: item,
                            priceLabel: priceLabel,
                            accent: accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _categoryAccent(String label) {
    switch (label.trim().toLowerCase()) {
      case 'electronics':
        return const Color(0xFF2563EB);
      case 'clothing':
        return const Color(0xFFDB2777);
      case 'grocery':
        return const Color(0xFF10B981);
      case 'furniture':
        return const Color(0xFF7C3AED);
      case 'mobile':
        return const Color(0xFF0891B2);
      default:
        return AppColorPalette.neutral900;
    }
  }
}

class _ProductImageStage extends StatefulWidget {
  final ProductWithShop item;
  final Color accent;
  final bool emphasized;

  const _ProductImageStage({
    required this.item,
    required this.accent,
    required this.emphasized,
  });

  @override
  State<_ProductImageStage> createState() => _ProductImageStageState();
}

class _ProductImageStageState extends State<_ProductImageStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
  }

  @override
  void didUpdateWidget(covariant _ProductImageStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.emphasized && !_glowController.isAnimating) {
      _glowController.repeat(reverse: true);
    }
    if (!widget.emphasized && _glowController.isAnimating) {
      _glowController.stop();
      _glowController.animateTo(0, duration: AppAnimations.fast);
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.item.product;

    return Stack(
      fit: StackFit.expand,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 1, end: widget.emphasized ? 1.055 : 1),
          duration: AppAnimations.normal,
          curve: HomeMotion.emphasized,
          builder: (context, scale, child) {
            return Transform.scale(scale: scale, child: child);
          },
          child: Hero(
            tag: 'product_image_${product.productId}',
            child: product.imageUrl.isNotEmpty
                ? ViptoImage(
                    url: product.imageUrl,
                    width: double.infinity,
                    height: double.infinity,
                    borderRadius: 0,
                    fit: BoxFit.cover,
                    semanticLabel: product.name,
                  )
                : _ImageFallback(accent: widget.accent),
          ),
        ),
        AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return IgnorePointer(
              child: Opacity(
                opacity: widget.emphasized
                    ? 0.10 + (_glowController.value * 0.08)
                    : 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(-1 + (_glowController.value * 1.8), -1),
                      end: Alignment(0.2 + (_glowController.value * 1.8), 1),
                      colors: [
                        Colors.white.withValues(alpha: 0),
                        Colors.white.withValues(alpha: 0.75),
                        Colors.white.withValues(alpha: 0),
                      ],
                      stops: const [0.18, 0.5, 0.82],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.04),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.18),
              ],
              stops: const [0, 0.54, 1],
            ),
          ),
        ),
        Positioned(
          left: AppSpacing.sm,
          right: AppSpacing.sm,
          bottom: AppSpacing.sm,
          child: Row(
            children: [
              _ImageStatusPill(
                icon: Icons.storefront_rounded,
                label: 'Nearby',
                accent: widget.accent,
              ),
              const Spacer(),
              if (widget.item.shop.verified)
                _VerifiedMark(accent: AppColorPalette.success500),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProductCardBody extends StatelessWidget {
  final ProductWithShop item;
  final String priceLabel;
  final Color accent;

  const _ProductCardBody({
    required this.item,
    required this.priceLabel,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  priceLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title.copyWith(
                    color: AppColorPalette.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    height: 1.08,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _MicroDirectionButton(accent: accent),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            item.product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelLarge.copyWith(
              color: AppColorPalette.textPrimary,
              fontWeight: FontWeight.w800,
              height: 1.18,
            ),
          ),
          const Spacer(),
          _StoreTrustLine(item: item),
          const SizedBox(height: AppSpacing.sm),
          _DistancePill(distanceLabel: item.distanceLabel, accent: accent),
        ],
      ),
    );
  }
}

class _ImageStatusPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;

  const _ImageStatusPill({
    required this.icon,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColorPalette.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: accent.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: AppColorPalette.neutral900.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: accent, size: 13),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColorPalette.textPrimary,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerifiedMark extends StatelessWidget {
  final Color accent;

  const _VerifiedMark({required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: AppColorPalette.surface.withValues(alpha: 0.94),
        shape: BoxShape.circle,
        border: Border.all(color: accent.withValues(alpha: 0.20)),
        boxShadow: [
          BoxShadow(
            color: AppColorPalette.neutral900.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(Icons.verified_rounded, color: accent, size: 18),
    );
  }
}

class _MicroDirectionButton extends StatelessWidget {
  final Color accent;

  const _MicroDirectionButton({required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: Color.lerp(accent, AppColorPalette.surface, 0.90),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: accent.withValues(alpha: 0.14)),
      ),
      child: Icon(
        Icons.north_east_rounded,
        color: accent,
        size: 15,
      ),
    );
  }
}

class _StoreTrustLine extends StatelessWidget {
  final ProductWithShop item;

  const _StoreTrustLine({required this.item});

  @override
  Widget build(BuildContext context) {
    final verified = item.shop.verified;

    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: verified
                ? AppColorPalette.success50
                : AppColorPalette.neutral100,
            shape: BoxShape.circle,
          ),
          child: Icon(
            verified ? Icons.verified_rounded : Icons.storefront_rounded,
            size: 12,
            color: verified
                ? AppColorPalette.success500
                : AppColorPalette.textTertiary,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            item.shop.shopName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              color: verified
                  ? AppColorPalette.successDark
                  : AppColorPalette.textSecondary,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
        ),
      ],
    );
  }
}

class _DistancePill extends StatelessWidget {
  final String distanceLabel;
  final Color accent;

  const _DistancePill({
    required this.distanceLabel,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 28),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColorPalette.neutral50,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColorPalette.neutral200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.near_me_rounded, size: 13, color: accent),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              distanceLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSmall.copyWith(
                color: AppColorPalette.textSecondary,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  final Color accent;

  const _ImageFallback({required this.accent});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(accent, AppColorPalette.surface, 0.88) ??
                AppColorPalette.neutral100,
            AppColorPalette.neutral100,
          ],
        ),
      ),
      child: Center(
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: AppColorPalette.surface.withValues(alpha: 0.86),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: accent.withValues(alpha: 0.12)),
            boxShadow: AppShadows.level1,
          ),
          child: Icon(
            Icons.inventory_2_rounded,
            color: accent.withValues(alpha: 0.62),
            size: 30,
          ),
        ),
      ),
    );
  }
}
