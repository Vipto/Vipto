import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/vipto_glassmorphic.dart';
import '../../../models/product_with_shop.dart';
import '../../shop_detail/shop_detail_screen.dart';

/// Product card matching vipto_home_v3.html reference.
/// Features photographic media, animated price stamp over image, and offline confirmation CTAs.
class ProductCard extends StatefulWidget {
  final ProductWithShop item;
  final VoidCallback onTap;
  final int index;
  final bool isHorizontal;

  const ProductCard({
    super.key,
    required this.item,
    required this.onTap,
    this.index = 0,
    this.isHorizontal = false,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _imageLoaded = false;
  bool _isSaved = false;
  bool _isPressed = false;

  String _formatPrice(String rawPrice) {
    if (rawPrice.trim().isEmpty) return 'Ask price';
    final cleaned = rawPrice.replaceAll(RegExp(r'[^0-9.]'), '');
    final num = double.tryParse(cleaned);
    if (num == null) return rawPrice.startsWith('₹') ? rawPrice : '₹$rawPrice';
    if (num == num.toInt()) {
      return '₹${num.toInt()}';
    }
    return '₹${num.toStringAsFixed(2)}';
  }

  String _getPhotoUrl(ProductWithShop item) {
    if (item.product.imageUrl.isNotEmpty && item.product.imageUrl.startsWith('http')) {
      return item.product.imageUrl;
    }
    // Real asset placeholder seed - swap with cloud storage product photo URL
    final cat = item.product.category.trim().toLowerCase();
    final seed = cat.isEmpty ? 'product' : cat;
    return 'https://picsum.photos/seed/vipto-$seed-${item.product.productId}/400/300';
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final product = item.product;
    final priceLabel = _formatPrice(product.price);
    final photoUrl = _getPhotoUrl(item);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        HapticFeedback.lightImpact();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.975 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: Container(
          width: widget.isHorizontal ? 196 : null,
          decoration: BoxDecoration(
            color: AppColorPalette.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColorPalette.line),
            boxShadow: AppShadows.level1,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. PHOTOGRAPHIC MEDIA CONTAINER (~147px tall)
              SizedBox(
                height: 147,
                width: double.infinity,
                child: Stack(
                fit: StackFit.expand,
                children: [
                  // Photo with graceful shimmer placeholder
                  CachedNetworkImage(
                    imageUrl: photoUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: AppColorPalette.neutral100,
                      child: const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColorPalette.navy600,
                          ),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppColorPalette.neutral100,
                      child: const Icon(
                        Icons.image_outlined,
                        size: 32,
                        color: AppColorPalette.inkSoft,
                      ),
                    ),
                    imageBuilder: (context, imageProvider) {
                      if (!_imageLoaded) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) setState(() => _imageLoaded = true);
                        });
                      }
                      return Image(
                        image: imageProvider,
                        fit: BoxFit.cover,
                      );
                    },
                  ),

                  // Bottom dark subtle gradient over image
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            AppColorPalette.navy900.withValues(alpha: 0.38),
                          ],
                          stops: const [0.55, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // Star Rating Pill (Top-Left over image)
                  Positioned(
                    top: 7,
                    left: 7,
                    child: ViptoRatingBadge(
                      rating: item.shop.rating,
                      isCompact: true,
                    ),
                  ),

                  // Favorite heart button (Top-Right)
                  Positioned(
                    top: 7,
                    right: 7,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        setState(() => _isSaved = !_isSaved);
                      },
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColorPalette.surface.withValues(alpha: 0.88),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          size: 14,
                          color: _isSaved ? AppColorPalette.coral : AppColorPalette.inkSoft,
                        ),
                      ),
                    ),
                  ),

                  // Stock Tag (Bottom-Left over image)
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColorPalette.navy900.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 10,
                            color: AppColorPalette.mint,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'In stock',
                            style: AppTypography.labelSmall.copyWith(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Price Stamp (Bottom-Right over image with pop animation)
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.88, end: _imageLoaded ? 1.0 : 0.92),
                      duration: const Duration(milliseconds: 220),
                      curve: AppAnimations.stampPop,
                      builder: (context, scale, child) {
                        return Transform.scale(
                          scale: scale,
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 200),
                            opacity: _imageLoaded ? 1.0 : 0.0,
                            child: child,
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: AppColorPalette.navy900.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                              spreadRadius: -3,
                            ),
                          ],
                        ),
                        child: Text(
                          priceLabel,
                          style: AppTypography.monoPrice.copyWith(
                            color: AppColorPalette.ink,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. CARD BODY
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Store name row (Tappable to directly view comprehensive shop profile)
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.pushNamed(
                        context,
                        AppRoutes.shopDetail,
                        arguments: ShopDetailArgs(
                          shop: item.shop,
                          distanceLabel: item.distanceLabel,
                          distanceKm: item.distanceKm,
                          highlightedProduct: item.product,
                        ),
                      );
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.storefront_rounded,
                          size: 11,
                          color: AppColorPalette.navy600,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.shop.shopName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.captionSmall.copyWith(
                              color: AppColorPalette.navy600,
                              fontWeight: FontWeight.w700,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 13,
                          color: AppColorPalette.navy600,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Product name (2 lines max, Plus Jakarta Sans)
                  SizedBox(
                    height: 34,
                    child: Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title.copyWith(
                        color: AppColorPalette.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Confirmation timestamp row
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 11,
                        color: AppColorPalette.inkSoft,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Confirmed recently',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.captionSmall.copyWith(
                            color: AppColorPalette.inkSoft,
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 2),

                  // Distance row
                  Row(
                    children: [
                      const Icon(
                        Icons.near_me_rounded,
                        size: 11,
                        color: AppColorPalette.inkSoft,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.distanceLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.captionSmall.copyWith(
                            color: AppColorPalette.inkSoft,
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Check availability button
                  SizedBox(
                    width: double.infinity,
                    height: 38,
                    child: ElevatedButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.pushNamed(
                          context,
                          AppRoutes.productDetail,
                          arguments: item,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColorPalette.navy800,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 13,
                              color: AppColorPalette.mint,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                'Check availability',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.labelLarge.copyWith(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
}
