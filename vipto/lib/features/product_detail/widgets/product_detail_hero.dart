import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/vipto_widgets.dart';
import '../../../models/product_model.dart';
import '../../../models/product_with_shop.dart';

/// Full-bleed hero image section with shared-element transition.
class ProductDetailHero extends StatelessWidget {
  final ProductWithShop item;

  const ProductDetailHero({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    final hasImage = product.imageUrl.isNotEmpty;

    return SliverAppBar(
      expandedHeight: 360,
      pinned: true,
      stretch: true,
      backgroundColor: AppColorPalette.primaryDark,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'product_image_${product.productId}',
              child: hasImage
                  ? ViptoImage(
                      url: product.imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      borderRadius: 0,
                      fit: BoxFit.cover,
                      semanticLabel: product.name,
                    )
                  : Container(
                      color: AppColorPalette.neutral100,
                      child: Center(
                        child: Icon(
                          Icons.inventory_2_rounded,
                          size: 72,
                          color: AppColorPalette.neutral300,
                        ),
                      ),
                    ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.35),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.55),
                  ],
                  stops: const [0, 0.35, 1],
                ),
              ),
            ),
            Positioned(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: AppSpacing.xl,
              child: _HeroMeta(product: product, distanceLabel: item.distanceLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroMeta extends StatelessWidget {
  final ProductModel product;
  final String distanceLabel;

  const _HeroMeta({
    required this.product,
    required this.distanceLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (product.category.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColorPalette.surface.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(AppRadius.full),
              boxShadow: AppShadows.level1,
            ),
            child: Text(
              product.category,
              style: AppTypography.labelSmall.copyWith(
                color: AppColorPalette.primaryDark,
              ),
            ),
          ),
        Text(
          product.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.h2.copyWith(
            color: AppColorPalette.textInverse,
            fontSize: 22,
            height: 1.2,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Icon(
              Icons.near_me_rounded,
              size: 14,
              color: AppColorPalette.textInverse.withValues(alpha: 0.9),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              distanceLabel,
              style: AppTypography.caption.copyWith(
                color: AppColorPalette.textInverse.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Floating back button overlay for the product detail hero.
class ProductDetailBackButton extends StatelessWidget {
  const ProductDetailBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;

    return Positioned(
      top: top + AppSpacing.sm,
      left: AppSpacing.lg,
      child: Semantics(
        button: true,
        label: 'Go back',
        child: Material(
          color: AppColorPalette.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(AppRadius.md),
          elevation: 2,
          shadowColor: AppShadows.level2.first.color,
          child: InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                Icons.arrow_back_rounded,
                size: 20,
                color: AppColorPalette.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
