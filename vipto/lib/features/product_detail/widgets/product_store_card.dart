import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/vipto_glassmorphic.dart';
import '../../../models/product_model.dart';
import '../../../models/shop_model.dart';
import '../../shop_detail/shop_detail_screen.dart';

/// Premium shop summary card for ProductDetailScreen with direct navigation to full ShopDetailScreen.
class ProductStoreCard extends StatelessWidget {
  final ShopModel shop;
  final String distanceLabel;
  final ProductModel? product;

  const ProductStoreCard({
    super.key,
    required this.shop,
    this.distanceLabel = 'Nearby',
    this.product,
  });

  Future<void> _callStore() async {
    HapticFeedback.lightImpact();
    final phone = shop.phone.trim();
    if (phone.isEmpty) return;

    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _openShopDetails(BuildContext context) {
    HapticFeedback.selectionClick();
    Navigator.pushNamed(
      context,
      AppRoutes.shopDetail,
      arguments: ShopDetailArgs(
        shop: shop,
        distanceLabel: distanceLabel,
        distanceKm: shop.latDouble != 0 ? 1.2 : null,
        highlightedProduct: product,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorPalette.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColorPalette.line, width: 1.2),
        boxShadow: AppShadows.level2,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColorPalette.navy900,
                  AppColorPalette.navy800,
                ],
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_rounded, size: 14, color: AppColorPalette.mint),
                const SizedBox(width: 6),
                Text(
                  'Verified Neighborhood Merchant',
                  style: AppTypography.captionSmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  '⚡ ${shop.responseTime}',
                  style: AppTypography.captionSmall.copyWith(
                    color: AppColorPalette.mint,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Shop Header: Logo + Name + Star Rating + Arrow
                GestureDetector(
                  onTap: () => _openShopDetails(context),
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColorPalette.primary50,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColorPalette.line),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: CachedNetworkImage(
                          imageUrl: shop.logoImageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const Icon(
                            Icons.storefront_rounded,
                            color: AppColorPalette.navy600,
                          ),
                          errorWidget: (context, url, error) => const Icon(
                            Icons.storefront_rounded,
                            color: AppColorPalette.navy600,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    shop.shopName,
                                    style: AppTypography.title.copyWith(
                                      color: AppColorPalette.ink,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColorPalette.inkSoft,
                                  size: 20,
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                ViptoRatingBadge(
                                  rating: shop.rating,
                                  reviewCount: shop.reviewCount,
                                  isCompact: true,
                                ),
                                const SizedBox(width: 8),
                                const ViptoLiveStatusBadge(isOpen: true),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.md),
                const Divider(height: 1, color: AppColorPalette.line),
                const SizedBox(height: AppSpacing.md),

                // Location info
                _StoreDetailRow(
                  icon: Icons.location_on_rounded,
                  label: 'Store Location',
                  value: shop.address.isEmpty ? 'Koregaon Park, Pune' : shop.address,
                ),
                const SizedBox(height: AppSpacing.sm),
                _StoreDetailRow(
                  icon: Icons.access_time_rounded,
                  label: 'Hours Today',
                  value: '${shop.openingHours} (Open for walk-ins)',
                ),

                const SizedBox(height: AppSpacing.lg),

                // Actions: Full Profile CTA + Call Store
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          boxShadow: [
                            BoxShadow(
                              color: AppColorPalette.navy900.withValues(alpha: 0.22),
                              offset: const Offset(0, 4),
                              blurRadius: 10,
                            ),
                            BoxShadow(
                              color: Colors.white.withValues(alpha: 0.2),
                              offset: const Offset(0, -1),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () => _openShopDetails(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColorPalette.navy800,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Text(
                                'View Store Profile & Catalog',
                                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.arrow_forward_rounded, size: 15),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      flex: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColorPalette.primary50,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: Colors.white, width: 1.2),
                          boxShadow: [
                            const BoxShadow(
                              color: Colors.white,
                              offset: Offset(-2, -2),
                              blurRadius: 5,
                            ),
                            BoxShadow(
                              color: AppColorPalette.primary500.withValues(alpha: 0.12),
                              offset: const Offset(2, 3),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            onTap: _callStore,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 11),
                              child: Icon(
                                Icons.phone_in_talk_rounded,
                                size: 18,
                                color: AppColorPalette.primary500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StoreDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColorPalette.inkSoft),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.captionSmall.copyWith(
                  color: AppColorPalette.inkSoft,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColorPalette.ink,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
