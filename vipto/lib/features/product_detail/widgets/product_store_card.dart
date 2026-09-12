import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    HapticFeedback.lightImpact();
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
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColorPalette.neutral200),
        boxShadow: AppShadows.level1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColorPalette.primary50,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: AppColorPalette.primary500,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColorPalette.success500,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'Open Now · Walk-in Store',
                          style: AppTypography.caption.copyWith(
                            color: AppColorPalette.successDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      shop.shopName,
                      style: AppTypography.title.copyWith(
                        color: AppColorPalette.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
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
            value: shop.category.isEmpty ? 'General Store' : shop.category,
          ),
          if (shop.phone.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _callStore,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: Ink(
                  decoration: BoxDecoration(
                    color: AppColorPalette.primary50,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: AppColorPalette.primary100),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.md,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColorPalette.surface,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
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
                                'Call Store Directly',
                                style: AppTypography.caption.copyWith(
                                  color: AppColorPalette.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                shop.phone,
                                style: AppTypography.labelLarge.copyWith(
                                  color: AppColorPalette.primary500,
                                  fontWeight: FontWeight.w700,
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
        Icon(icon, size: 18, color: AppColorPalette.textTertiary),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: AppColorPalette.textTertiary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTypography.body.copyWith(
                  color: AppColorPalette.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
