import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/vipto_glassmorphic.dart';
import '../../../models/product_model.dart';
import '../../../models/product_with_shop.dart';

/// Rich product metadata display with specs, guarantees, and pricing.
class ProductDetailMetadata extends StatelessWidget {
  final ProductModel product;
  final String distanceLabel;

  const ProductDetailMetadata({
    super.key,
    required this.product,
    required this.distanceLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Price Row + Guarantee Badge
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              product.formattedPrice,
              style: AppTypography.displayLarge.copyWith(
                color: AppColorPalette.primaryDark,
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColorPalette.mintTint,
                borderRadius: BorderRadius.circular(AppRadius.xs),
                border: Border.all(color: AppColorPalette.mint.withValues(alpha: 0.3)),
              ),
              child: Text(
                'In-Store Retail Price',
                style: AppTypography.captionSmall.copyWith(
                  color: AppColorPalette.mintDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.md),

        // Offline Stock Guarantee Banner (Neumorphic Soft Embossed)
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F9FC),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: [
              const BoxShadow(
                color: Colors.white,
                offset: Offset(-3, -3),
                blurRadius: 7,
              ),
              BoxShadow(
                color: AppColorPalette.primary500.withValues(alpha: 0.08),
                offset: const Offset(3, 4),
                blurRadius: 10,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColorPalette.primary100, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: AppColorPalette.primary500.withValues(alpha: 0.1),
                      offset: const Offset(0, 2),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.verified_user_rounded,
                  color: AppColorPalette.primary500,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '100% Verified Physical Store Stock',
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColorPalette.primary500,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Inspect before you pay. Instant handover directly at the counter.',
                      style: AppTypography.captionSmall.copyWith(
                        color: AppColorPalette.inkSoft,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Product Description
        if (product.description.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Product Details',
            style: AppTypography.title.copyWith(
              color: AppColorPalette.ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            product.description,
            style: AppTypography.body.copyWith(
              color: AppColorPalette.inkSoft,
              height: 1.5,
              fontSize: 14,
            ),
          ),
        ],

        const SizedBox(height: AppSpacing.lg),

        // Specifications Grid Table
        Text(
          'Product Specifications',
          style: AppTypography.title.copyWith(
            color: AppColorPalette.ink,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        Container(
          decoration: BoxDecoration(
            color: AppColorPalette.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColorPalette.line),
          ),
          child: Column(
            children: [
              _SpecRow(
                label: 'Category',
                value: product.category.isNotEmpty ? product.category : 'General',
                isEven: false,
              ),
              const Divider(height: 1, color: AppColorPalette.line),
              _SpecRow(
                label: 'Item Code (SKU)',
                value: product.sku,
                isEven: true,
              ),
              const Divider(height: 1, color: AppColorPalette.line),
              _SpecRow(
                label: 'Proximity',
                value: distanceLabel,
                isEven: false,
              ),
              const Divider(height: 1, color: AppColorPalette.line),
              const _SpecRow(
                label: 'Return / Exchange',
                value: 'Applicable in store with receipt',
                isEven: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SpecRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isEven;

  const _SpecRow({
    required this.label,
    required this.value,
    required this.isEven,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isEven ? AppColorPalette.canvas.withValues(alpha: 0.4) : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 11),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColorPalette.inkSoft,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              color: AppColorPalette.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal carousel of related products from nearby stores or same category
class ProductRelatedCarousel extends StatelessWidget {
  final List<ProductWithShop> relatedItems;
  final ValueChanged<ProductWithShop> onItemTap;

  const ProductRelatedCarousel({
    super.key,
    required this.relatedItems,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    if (relatedItems.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Related Products Nearby',
              style: AppTypography.title.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColorPalette.ink,
              ),
            ),
            Text(
              '${relatedItems.length} available',
              style: AppTypography.captionSmall.copyWith(
                color: AppColorPalette.inkSoft,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: relatedItems.length,
            separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final item = relatedItems[index];
              return _RelatedProductCard(
                item: item,
                onTap: () => onItemTap(item),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RelatedProductCard extends StatelessWidget {
  final ProductWithShop item;
  final VoidCallback onTap;

  const _RelatedProductCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = item.product;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        width: 154,
        decoration: BoxDecoration(
          color: AppColorPalette.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColorPalette.line),
          boxShadow: AppShadows.level1,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: p.imageUrl.isNotEmpty
                        ? p.imageUrl
                        : 'https://picsum.photos/seed/vipto-${p.productId}/300/300',
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(color: AppColorPalette.neutral100),
                    errorWidget: (context, url, error) => const Center(
                      child: Icon(Icons.inventory_2_rounded, color: AppColorPalette.neutral300),
                    ),
                  ),
                  Positioned(
                    bottom: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        p.formattedPrice,
                        style: AppTypography.monoPrice.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColorPalette.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.shop.shopName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.captionSmall.copyWith(
                      color: AppColorPalette.navy600,
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.title.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.distanceLabel,
                    style: AppTypography.captionSmall.copyWith(
                      color: AppColorPalette.inkSoft,
                      fontSize: 9.5,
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

/// Ratings & Buyer trust section for the product detail screen
class ProductReviewsSection extends StatelessWidget {
  final double rating;
  final int reviewCount;

  const ProductReviewsSection({
    super.key,
    this.rating = 4.8,
    this.reviewCount = 36,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Ratings & In-Store Experience',
              style: AppTypography.title.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColorPalette.ink,
              ),
            ),
            ViptoRatingBadge(rating: rating, reviewCount: reviewCount),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColorPalette.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColorPalette.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColorPalette.mintTint,
                    child: Icon(Icons.check_rounded, color: AppColorPalette.mintDark, size: 16),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Verified Local In-Person Purchase',
                          style: AppTypography.labelLarge.copyWith(fontSize: 12.5),
                        ),
                        Text(
                          'Stock matched inquiry accurately · 2 days ago',
                          style: AppTypography.captionSmall.copyWith(color: AppColorPalette.inkSoft),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '"Sent an inquiry through Vipto, got a confirmation in 4 minutes, went to the shop and picked it up immediately. Packaging was completely sealed."',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColorPalette.ink,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
