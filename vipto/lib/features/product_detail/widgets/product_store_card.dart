import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/vipto_widgets.dart';
import '../../../models/shop_model.dart';

/// Premium store information card for the product detail screen.
class ProductStoreCard extends StatelessWidget {
  final ShopModel shop;

  const ProductStoreCard({
    super.key,
    required this.shop,
  });

  Future<void> _callStore() async {
    final phone = shop.phone.trim();
    if (phone.isEmpty) return;

    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColorPalette.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColorPalette.neutral200),
        boxShadow: AppShadows.level1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColorPalette.primary50,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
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
                      'Store details',
                      style: AppTypography.label.copyWith(
                        color: AppColorPalette.textSecondary,
                      ),
                    ),
                    Text(
                      shop.shopName,
                      style: AppTypography.title.copyWith(
                        color: AppColorPalette.textPrimary,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              if (shop.verified) const VerifiedBadge(),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _StoreDetailRow(
            icon: Icons.location_on_rounded,
            label: 'Address',
            value: shop.address.isEmpty ? 'Address not available' : shop.address,
          ),
          const SizedBox(height: AppSpacing.md),
          _StoreDetailRow(
            icon: Icons.category_rounded,
            label: 'Category',
            value: shop.category.isEmpty ? 'General' : shop.category,
          ),
          if (shop.phone.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _callStore,
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Ink(
                  decoration: BoxDecoration(
                    color: AppColorPalette.primary50,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColorPalette.primary100),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColorPalette.surface,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: const Icon(
                            Icons.phone_in_talk_rounded,
                            size: 18,
                            color: AppColorPalette.primary500,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Call store',
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColorPalette.textSecondary,
                                ),
                              ),
                              Text(
                                shop.phone,
                                style: AppTypography.labelLarge.copyWith(
                                  color: AppColorPalette.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: AppColorPalette.primary500,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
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
        Icon(icon, size: 18, color: AppColorPalette.textSecondary),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColorPalette.textTertiary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                value,
                style: AppTypography.body.copyWith(
                  color: AppColorPalette.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
