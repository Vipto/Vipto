import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../theme/tokens.dart';
import '../../models/product_model.dart';

/// Elite Frosted Glass container with backdrop blur and specular gradient border.
class ViptoGlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blur;
  final Color? backgroundColor;
  final Color? borderColor;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const ViptoGlassCard({
    super.key,
    required this.child,
    this.borderRadius = AppRadius.lg,
    this.blur = 16.0,
    this.backgroundColor,
    this.borderColor,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? Colors.white.withValues(alpha: 0.78);
    final bdrColor = borderColor ?? Colors.white.withValues(alpha: 0.85);

    Widget content = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: bdrColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: AppColorPalette.navy900.withValues(alpha: 0.06),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.4),
                blurRadius: 4,
                offset: const Offset(0, -1),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap!();
        },
        child: content,
      );
    }
    return content;
  }
}

/// Modern Neumorphic Card with gentle dual shadows (embossed look).
class ViptoNeumorphicCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final Color backgroundColor;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool isPressed;

  const ViptoNeumorphicCard({
    super.key,
    required this.child,
    this.borderRadius = AppRadius.md,
    this.backgroundColor = const Color(0xFFF7F7F5),
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.isPressed = false,
  });

  @override
  Widget build(BuildContext context) {
    final shadows = isPressed
        ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              offset: const Offset(2, 2),
              blurRadius: 4,
            ),
          ]
        : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              offset: const Offset(4, 5),
              blurRadius: 12,
            ),
            const BoxShadow(
              color: Colors.white,
              offset: Offset(-3, -3),
              blurRadius: 8,
            ),
          ];

    Widget body = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.8),
          width: 1,
        ),
        boxShadow: shadows,
      ),
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap!();
        },
        child: body,
      );
    }
    return body;
  }
}

/// Pulsing Live Operating Status Badge ("Open Now") with breathing animation.
class ViptoLiveStatusBadge extends StatefulWidget {
  final bool isOpen;
  final String? customText;

  const ViptoLiveStatusBadge({
    super.key,
    this.isOpen = true,
    this.customText,
  });

  @override
  State<ViptoLiveStatusBadge> createState() => _ViptoLiveStatusBadgeState();
}

class _ViptoLiveStatusBadgeState extends State<ViptoLiveStatusBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.25).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = widget.isOpen;
    final dotColor = isOnline ? AppColorPalette.mint : AppColorPalette.coral;
    final text = widget.customText ?? (isOnline ? 'Open Now' : 'Closed');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isOnline
            ? AppColorPalette.mint.withValues(alpha: 0.12)
            : AppColorPalette.coral.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: isOnline
              ? AppColorPalette.mint.withValues(alpha: 0.35)
              : AppColorPalette.coral.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: dotColor.withValues(alpha: 0.5),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: AppTypography.labelSmall.copyWith(
              color: isOnline ? AppColorPalette.mintDark : AppColorPalette.error700,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Star Rating Badge with reviews count and optional gold gradient
class ViptoRatingBadge extends StatelessWidget {
  final double rating;
  final int? reviewCount;
  final bool isCompact;

  const ViptoRatingBadge({
    super.key,
    required this.rating,
    this.reviewCount,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 6 : 8,
        vertical: isCompact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFFF9EB),
            const Color(0xFFFEF3C7),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            size: 14,
            color: Color(0xFFD97706),
          ),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: AppTypography.labelSmall.copyWith(
              color: const Color(0xFF92400E),
              fontWeight: FontWeight.w800,
              fontSize: isCompact ? 10.5 : 11.5,
            ),
          ),
          if (reviewCount != null && !isCompact) ...[
            const SizedBox(width: 3),
            Text(
              '($reviewCount)',
              style: AppTypography.captionSmall.copyWith(
                color: const Color(0xFFB45309),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Full screen high-res Image Zoom Modal with interactive pinch, double-tap zoom, and pan
class ViptoImageZoomModal extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;
  final String heroTagPrefix;

  const ViptoImageZoomModal({
    super.key,
    required this.imageUrls,
    this.initialIndex = 0,
    this.heroTagPrefix = 'zoom_img',
  });

  static Future<void> show(
    BuildContext context, {
    required List<String> imageUrls,
    int initialIndex = 0,
    String heroTagPrefix = 'zoom_img',
  }) {
    HapticFeedback.mediumImpact();
    return Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black.withValues(alpha: 0.92),
        pageBuilder: (context, anim, secondaryAnim) => FadeTransition(
          opacity: anim,
          child: ViptoImageZoomModal(
            imageUrls: imageUrls,
            initialIndex: initialIndex,
            heroTagPrefix: heroTagPrefix,
          ),
        ),
      ),
    );
  }

  @override
  State<ViptoImageZoomModal> createState() => _ViptoImageZoomModalState();
}

class _ViptoImageZoomModalState extends State<ViptoImageZoomModal> {
  late PageController _pageController;
  late int _currentIndex;
  final TransformationController _transformController = TransformationController();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _transformController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Interactive PageView
          PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            itemCount: widget.imageUrls.length,
            onPageChanged: (i) {
              _resetZoom();
              setState(() => _currentIndex = i);
            },
            itemBuilder: (context, index) {
              final url = widget.imageUrls[index];
              return Center(
                child: InteractiveViewer(
                  transformationController: _transformController,
                  minScale: 0.8,
                  maxScale: 4.5,
                  child: CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.contain,
                    placeholder: (context, url) => const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                    errorWidget: (context, url, error) => const Icon(
                      Icons.broken_image_rounded,
                      color: Colors.white54,
                      size: 64,
                    ),
                  ),
                ),
              );
            },
          ),

          // Top Action Bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Close button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),

                  // Image counter pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      '${_currentIndex + 1} / ${widget.imageUrls.length}',
                      style: AppTypography.monoData.copyWith(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  // Reset zoom action
                  GestureDetector(
                    onTap: _resetZoom,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                      ),
                      child: const Icon(
                        Icons.zoom_out_map_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Hint
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.pinch_rounded, size: 14, color: Colors.white70),
                    const SizedBox(width: 6),
                    Text(
                      'Pinch or double tap to zoom',
                      style: AppTypography.captionSmall.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Quick View Bottom Sheet for previewing any product without leaving current view
class ViptoQuickViewSheet {
  static Future<void> show(
    BuildContext context, {
    required ProductModel product,
    required String shopName,
    required String distanceLabel,
    required VoidCallback onFullDetails,
    required VoidCallback onInquire,
  }) {
    HapticFeedback.selectionClick();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: AppColorPalette.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
          boxShadow: AppShadows.level4,
        ),
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColorPalette.neutral300,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Top Header: Image + Name + Price
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: CachedNetworkImage(
                    imageUrl: product.imageUrl.isNotEmpty
                        ? product.imageUrl
                        : 'https://picsum.photos/seed/vipto-${product.productId}/200/200',
                    width: 90,
                    height: 90,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(color: AppColorPalette.neutral100),
                    errorWidget: (context, url, error) => const Icon(Icons.inventory_2_rounded),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.storefront_rounded, size: 12, color: AppColorPalette.navy600),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              shopName,
                              style: AppTypography.caption.copyWith(
                                color: AppColorPalette.navy600,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.name,
                        style: AppTypography.title.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        product.formattedPrice,
                        style: AppTypography.monoPriceLarge.copyWith(
                          color: AppColorPalette.primaryDark,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Distance & Quick stock badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColorPalette.canvas,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: AppColorPalette.line),
              ),
              child: Row(
                children: [
                  const Icon(Icons.near_me_rounded, size: 14, color: AppColorPalette.mintDark),
                  const SizedBox(width: 6),
                  Text(
                    distanceLabel,
                    style: AppTypography.caption.copyWith(
                      color: AppColorPalette.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  const ViptoLiveStatusBadge(isOpen: true, customText: 'In Stock In Store'),
                ],
              ),
            ),

            if (product.description.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                product.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColorPalette.inkSoft,
                  height: 1.4,
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.xl),

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      onFullDetails();
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      side: const BorderSide(color: AppColorPalette.line, width: 1.2),
                    ),
                    child: Text(
                      'Full Details',
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColorPalette.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      onInquire();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColorPalette.navy800,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Check Availability',
                      style: AppTypography.labelLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
