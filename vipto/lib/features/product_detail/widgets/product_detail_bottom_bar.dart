import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/vipto_widgets.dart';

/// Sticky bottom action bar for product detail with animated morphing request states.
class ProductDetailBottomBar extends StatefulWidget {
  final bool requestSent;
  final bool requestLoading;
  final VoidCallback onCheckAvailability;
  final VoidCallback onVisitStore;
  final VoidCallback? onReserveForPickup;

  const ProductDetailBottomBar({
    super.key,
    required this.requestSent,
    required this.requestLoading,
    required this.onCheckAvailability,
    required this.onVisitStore,
    this.onReserveForPickup,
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
    _successScale = Tween<double>(begin: 0.88, end: 1.0).animate(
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
        color: Colors.white.withValues(alpha: 0.88),
        border: const Border(
          top: BorderSide(color: AppColorPalette.line, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColorPalette.primaryDark.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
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
                duration: AppAnimations.normal,
                switchInCurve: AppAnimations.curveEmphasis,
                switchOutCurve: AppAnimations.curveDismissal,
                child: widget.requestSent
                    ? _SuccessBanner(
                        scaleAnimation: _successScale,
                        onVisitStore: widget.onVisitStore,
                      )
                    : _ActionButtons(
                        requestLoading: widget.requestLoading,
                        onCheckAvailability: widget.onCheckAvailability,
                        onVisitStore: widget.onVisitStore,
                        onReserveForPickup: widget.onReserveForPickup,
                      ),
              ),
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
  final VoidCallback? onReserveForPickup;

  const _ActionButtons({
    required this.requestLoading,
    required this.onCheckAvailability,
    required this.onVisitStore,
    this.onReserveForPickup,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('actions'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (onReserveForPickup != null) ...[
              Expanded(
                child: ElevatedButton(
                  onPressed: onReserveForPickup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF071743),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Reserve Pickup', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: ViptoPrimaryButton(
                label: requestLoading ? 'Checking...' : 'Check Stock',
                icon: Icons.check_circle_outline_rounded,
                isLoading: requestLoading,
                isFullWidth: true,
                onTap: requestLoading ? null : onCheckAvailability,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '⚡ Store typically responds in 3–5 minutes during hours',
          style: AppTypography.captionSmall.copyWith(
            color: AppColorPalette.textTertiary,
            fontSize: 11,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        ViptoSecondaryButton(
          label: 'Visit Store (Get Directions)',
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
  final VoidCallback onVisitStore;

  const _SuccessBanner({
    required this.scaleAnimation,
    required this.onVisitStore,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: scaleAnimation,
      child: Column(
        key: const ValueKey('success'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppColorPalette.success100,
                  AppColorPalette.success50,
                ],
              ),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: AppColorPalette.success500.withValues(alpha: 0.4),
                width: 1.2,
              ),
              boxShadow: AppShadows.level1,
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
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
                        'Request Sent to Store!',
                        style: AppTypography.title.copyWith(
                          color: AppColorPalette.successDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'The store owner will confirm stock. You can track this in My Requests.',
                        style: AppTypography.caption.copyWith(
                          color: AppColorPalette.successDark.withValues(alpha: 0.85),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ViptoSecondaryButton(
            label: 'Get Directions to Store',
            icon: Icons.directions_rounded,
            isFullWidth: true,
            onTap: onVisitStore,
          ),
        ],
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
    final priceLabel = price.isEmpty ? 'Ask in Store' : '₹$price';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          priceLabel,
          style: AppTypography.displayLarge.copyWith(
            color: AppColorPalette.primaryDark,
            fontSize: 32,
            fontWeight: FontWeight.w900,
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
              fontSize: 14,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColorPalette.primary50,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: AppColorPalette.primary100),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.storefront_rounded,
                size: 16,
                color: AppColorPalette.primary500,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Physical Store Stock · Tap Check Availability or visit directly.',
                  style: AppTypography.caption.copyWith(
                    color: AppColorPalette.primary500,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
