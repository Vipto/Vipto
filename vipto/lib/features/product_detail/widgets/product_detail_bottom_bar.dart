import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/vipto_widgets.dart';

/// Sticky bottom action bar for product detail with animated request states.
class ProductDetailBottomBar extends StatefulWidget {
  final bool requestSent;
  final bool requestLoading;
  final VoidCallback onCheckAvailability;
  final VoidCallback onVisitStore;

  const ProductDetailBottomBar({
    super.key,
    required this.requestSent,
    required this.requestLoading,
    required this.onCheckAvailability,
    required this.onVisitStore,
  });

  @override
  State<ProductDetailBottomBar> createState() => _ProductDetailBottomBarState();
}

class _ProductDetailBottomBarState extends State<ProductDetailBottomBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _successController;
  late Animation<double> _successScale;

  @override
  void initState() {
    super.initState();
    _successController = AnimationController(
      duration: AppAnimations.normal,
      vsync: this,
    );
    _successScale = Tween<double>(begin: 0.85, end: 1).animate(
      CurvedAnimation(
        parent: _successController,
        curve: AppAnimations.curveEntrance,
      ),
    );
    if (widget.requestSent) {
      _successController.forward();
    }
  }

  @override
  void didUpdateWidget(ProductDetailBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.requestSent && !oldWidget.requestSent) {
      HapticFeedback.mediumImpact();
      _successController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _successController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorPalette.surface,
        border: Border(
          top: BorderSide(color: AppColorPalette.neutral200),
        ),
        boxShadow: AppShadows.level3,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: AnimatedSwitcher(
            duration: AppAnimations.fast,
            switchInCurve: AppAnimations.curveEntrance,
            switchOutCurve: AppAnimations.curveDismissal,
            child: widget.requestSent
                ? _SuccessBanner(scaleAnimation: _successScale)
                : _ActionButtons(
                    requestLoading: widget.requestLoading,
                    onCheckAvailability: widget.onCheckAvailability,
                    onVisitStore: widget.onVisitStore,
                  ),
          ),
        ),
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final bool requestLoading;
  final VoidCallback onCheckAvailability;
  final VoidCallback onVisitStore;

  const _ActionButtons({
    required this.requestLoading,
    required this.onCheckAvailability,
    required this.onVisitStore,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('actions'),
      mainAxisSize: MainAxisSize.min,
      children: [
        ViptoPrimaryButton(
          label: requestLoading ? 'Sending...' : 'Check Availability',
          icon: Icons.check_circle_outline_rounded,
          isLoading: requestLoading,
          isFullWidth: true,
          onTap: requestLoading ? null : onCheckAvailability,
        ),
        const SizedBox(height: AppSpacing.sm),
        ViptoSecondaryButton(
          label: 'Visit Store',
          icon: Icons.directions_rounded,
          isFullWidth: true,
          onTap: requestLoading ? null : onVisitStore,
        ),
      ],
    );
  }
}

class _SuccessBanner extends StatelessWidget {
  final Animation<double> scaleAnimation;

  const _SuccessBanner({required this.scaleAnimation});

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: scaleAnimation,
      child: Container(
        key: const ValueKey('success'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              AppColorPalette.success100,
              AppColorPalette.success50,
            ],
          ),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColorPalette.success500.withValues(alpha: 0.25)),
          boxShadow: AppShadows.level1,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColorPalette.surface,
                shape: BoxShape.circle,
                boxShadow: AppShadows.level1,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColorPalette.success500,
                size: 26,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Request sent!',
                    style: AppTypography.title.copyWith(
                      color: AppColorPalette.successDark,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'The store will confirm availability soon.',
                    style: AppTypography.caption.copyWith(
                      color: AppColorPalette.successDark.withValues(alpha: 0.85),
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

/// Price and product summary section below the hero.
class ProductDetailSummary extends StatelessWidget {
  final String price;
  final String description;

  const ProductDetailSummary({
    super.key,
    required this.price,
    this.description = '',
  });

  @override
  Widget build(BuildContext context) {
    final priceLabel = price.isEmpty ? 'Price on request' : '₹$price';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          priceLabel,
          style: AppTypography.h1.copyWith(
            color: AppColorPalette.primaryDark,
            fontSize: 32,
            height: 1.1,
          ),
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            description,
            style: AppTypography.body.copyWith(
              color: AppColorPalette.textPrimary,
              height: 1.5,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Available at a nearby store. Send a request to confirm stock.',
          style: AppTypography.body.copyWith(
            color: AppColorPalette.textSecondary,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}
