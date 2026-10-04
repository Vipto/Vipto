import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/vipto_glassmorphic.dart';
import '../../../core/widgets/vipto_widgets.dart';
import '../../../models/product_model.dart';
import '../../../models/product_with_shop.dart';

/// Full-bleed interactive hero gallery with multi-image carousel, pinch-to-zoom & modal zoom viewer.
class ProductDetailHero extends StatefulWidget {
  final ProductWithShop item;
  final VoidCallback? onFavoriteToggle;
  final bool isFavorite;

  const ProductDetailHero({
    super.key,
    required this.item,
    this.onFavoriteToggle,
    this.isFavorite = false,
  });

  @override
  State<ProductDetailHero> createState() => _ProductDetailHeroState();
}

class _ProductDetailHeroState extends State<ProductDetailHero> {
  late PageController _pageController;
  int _activeImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openFullScreenZoom(List<String> images) {
    ViptoImageZoomModal.show(
      context,
      imageUrls: images,
      initialIndex: _activeImageIndex,
    );
  }

  void _shareProduct() {
    HapticFeedback.selectionClick();
    final p = widget.item.product;
    final s = widget.item.shop;
    final text = 'Check out ${p.name} (${p.formattedPrice}) at ${s.shopName} on Vipto! '
        'Verified in-store stock, ${widget.item.distanceLabel}.';
    Clipboard.setData(ClipboardData(text: text));
    ViptoSnackbar.show(
      context,
      message: 'Product link & store info copied to clipboard!',
      isSuccess: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final product = item.product;
    final images = product.galleryImages;

    return SliverAppBar(
      expandedHeight: 400,
      pinned: true,
      stretch: true,
      backgroundColor: AppColorPalette.navy900,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Multi-image PageView with pinch zoom
            PageView.builder(
              controller: _pageController,
              physics: const BouncingScrollPhysics(),
              itemCount: images.length,
              onPageChanged: (i) => setState(() => _activeImageIndex = i),
              itemBuilder: (context, index) {
                final url = images[index];
                return GestureDetector(
                  onTap: () => _openFullScreenZoom(images),
                  child: Hero(
                    tag: index == 0 ? 'product_image_${product.productId}' : 'gallery_${product.productId}_$index',
                    child: CachedNetworkImage(
                      imageUrl: url,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: AppColorPalette.neutral100,
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColorPalette.navy600,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppColorPalette.neutral100,
                        child: const Center(
                          child: Icon(
                            Icons.inventory_2_rounded,
                            size: 64,
                            color: AppColorPalette.neutral300,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

            // Subtle Vignette Gradient
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.45),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.75),
                  ],
                  stops: const [0, 0.4, 1],
                ),
              ),
            ),

            // Top floating Action Row (Back, Zoom, Share, Favorite)
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              child: Row(
                children: [
                  _HeroActionButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  _HeroActionButton(
                    icon: Icons.zoom_in_rounded,
                    onTap: () => _openFullScreenZoom(images),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _HeroActionButton(
                    icon: Icons.share_outlined,
                    onTap: _shareProduct,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _HeroActionButton(
                    icon: widget.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    iconColor: widget.isFavorite ? AppColorPalette.coral : Colors.white,
                    onTap: widget.onFavoriteToggle ?? () {},
                  ),
                ],
              ),
            ),

            // Bottom Carousel Dots & Meta Info
            Positioned(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: AppSpacing.lg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Dot Indicators
                  if (images.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Row(
                        children: List.generate(images.length, (idx) {
                          final isSel = idx == _activeImageIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 5),
                            width: isSel ? 18 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isSel ? Colors.white : Colors.white.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(AppRadius.full),
                            ),
                          );
                        }),
                      ),
                    ),
                  _HeroMeta(product: product, distanceLabel: item.distanceLabel),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  const _HeroActionButton({
    required this.icon,
    required this.onTap,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.38),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.35),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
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
        Row(
          children: [
            if (product.category.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(right: AppSpacing.sm),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColorPalette.surface.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  boxShadow: AppShadows.level1,
                ),
                child: Text(
                  product.category,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColorPalette.primaryDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            const ViptoLiveStatusBadge(isOpen: true, customText: 'Verified Stock'),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          product.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.h1.copyWith(
            color: Colors.white,
            fontSize: 22,
            height: 1.2,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            const Icon(
              Icons.near_me_rounded,
              size: 13,
              color: AppColorPalette.mint,
            ),
            const SizedBox(width: 4),
            Text(
              distanceLabel,
              style: AppTypography.caption.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'SKU: ${product.sku}',
              style: AppTypography.captionSmall.copyWith(
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Kept for backwards compatibility
class ProductDetailBackButton extends StatelessWidget {
  const ProductDetailBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
