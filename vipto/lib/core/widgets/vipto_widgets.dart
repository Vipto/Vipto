import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/tokens.dart';

// ─── Snackbar ────────────────────────────────────────────────────────────────
/// Premium toast notification with semantic color support
class ViptoSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    bool isSuccess = true,
    bool isError = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    final backgroundColor = isError
        ? AppColorPalette.error500
        : isSuccess
            ? AppColorPalette.success500
            : AppColorPalette.neutral500;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTypography.body.copyWith(color: Colors.white),
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        margin: const EdgeInsets.all(AppSpacing.lg),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        elevation: 16,
        duration: duration,
      ),
    );
  }
}

// ─── Primary Button ──────────────────────────────────────────────────────────
/// Premium primary CTA button with loading and icon support
class ViptoPrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isLoading;
  final IconData? icon;
  final bool isFullWidth;

  const ViptoPrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.isLoading = false,
    this.icon,
    this.isFullWidth = true,
  });

  @override
  State<ViptoPrimaryButton> createState() => _ViptoPrimaryButtonState();
}

class _ViptoPrimaryButtonState extends State<ViptoPrimaryButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: AppAnimations.ultraFast,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _onTapDown(_) => _scaleController.forward();
  void _onTapUp(_) => _scaleController.reverse();
  void _onTapCancel() => _scaleController.reverse();

  @override
  Widget build(BuildContext context) {
    final buttonChild = widget.isLoading
        ? SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColorPalette.surface,
              ),
            ),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 18),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(widget.label),
            ],
          );

    final button = ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTapDown: widget.isLoading ? null : _onTapDown,
        onTapUp: widget.isLoading ? null : _onTapUp,
        onTapCancel: widget.isLoading ? null : _onTapCancel,
        child: ElevatedButton(
          onPressed: widget.isLoading ? null : widget.onTap,
          child: buttonChild,
        ),
      ),
    );

    return widget.isFullWidth
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }
}

// ─── Secondary Button ────────────────────────────────────────────────────────
/// Outlined secondary button with customizable styling
class ViptoSecondaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? borderColor;
  final bool isFullWidth;

  const ViptoSecondaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.borderColor,
    this.isFullWidth = true,
  });

  @override
  State<ViptoSecondaryButton> createState() => _ViptoSecondaryButtonState();
}

class _ViptoSecondaryButtonState extends State<ViptoSecondaryButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: AppAnimations.ultraFast,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _onTapDown(_) => _scaleController.forward();
  void _onTapUp(_) => _scaleController.reverse();
  void _onTapCancel() => _scaleController.reverse();

  @override
  Widget build(BuildContext context) {
    final borderColor =
        widget.borderColor ?? AppColorPalette.neutral200;

    final button = ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: OutlinedButton(
          onPressed: widget.onTap,
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: borderColor, width: 1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.lg,
              horizontal: AppSpacing.lg,
            ),
            foregroundColor: AppColorPalette.textPrimary,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 18),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(
                widget.label,
                style: AppTypography.labelLarge,
              ),
            ],
          ),
        ),
      ),
    );

    return widget.isFullWidth
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }
}

// ─── Cached Image ─────────────────────────────────────────────────────────────
/// Premium cached network image with fade-in animation and semantic placeholders
class ViptoImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;
  final String? semanticLabel;

  const ViptoImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.borderRadius = AppRadius.md,
    this.fit = BoxFit.cover,
    this.semanticLabel,
  });

  static int? _safeCacheDimension(double? value) {
    if (value == null || !value.isFinite || value <= 0) return null;
    return value.round();
  }

  bool _dimensionIsExpanding(double? value) =>
      value != null && !value.isFinite;

  Widget _loadingPlaceholder() {
    if (_dimensionIsExpanding(width) || _dimensionIsExpanding(height)) {
      return const ColoredBox(
        color: AppColorPalette.neutral100,
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              AppColorPalette.neutral300,
            ),
          ),
        ),
      );
    }

    return Container(
      width: width,
      height: height,
      color: AppColorPalette.neutral100,
      child: Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            AppColorPalette.neutral300,
          ),
        ),
      ),
    );
  }

  Widget _errorPlaceholder() {
    if (_dimensionIsExpanding(width) || _dimensionIsExpanding(height)) {
      return const ColoredBox(
        color: AppColorPalette.neutral100,
        child: Center(
          child: Icon(
            Icons.image_not_supported_rounded,
            color: AppColorPalette.neutral400,
            size: 28,
          ),
        ),
      );
    }

    return Container(
      width: width,
      height: height,
      color: AppColorPalette.neutral100,
      child: Center(
        child: Icon(
          Icons.image_not_supported_rounded,
          color: AppColorPalette.neutral400,
          size: 28,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedWidth = _dimensionIsExpanding(width) ? null : width;
    final resolvedHeight = _dimensionIsExpanding(height) ? null : height;

    final image = CachedNetworkImage(
      imageUrl: url,
      width: resolvedWidth,
      height: resolvedHeight,
      fit: fit,
      fadeInDuration: AppAnimations.normal,
      fadeOutDuration: AppAnimations.fast,
      placeholder: (context, url) => _loadingPlaceholder(),
      errorWidget: (context, url, error) => _errorPlaceholder(),
      memCacheHeight: _safeCacheDimension(resolvedHeight),
      memCacheWidth: _safeCacheDimension(resolvedWidth),
    );

    final child = (_dimensionIsExpanding(width) || _dimensionIsExpanding(height))
        ? SizedBox(
            width: width,
            height: height,
            child: image,
          )
        : image;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: child,
    );
  }
}

// ─── Shimmer Card ─────────────────────────────────────────────────────────────
/// Premium loading skeleton with smooth pulsing animation
class ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = AppRadius.sm,
  });

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat(reverse: true);
    _animation =
        Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) => Opacity(
        opacity: _animation.value,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: AppColorPalette.neutral200,
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        ),
      ),
    );
  }
}

// ─── Product Shimmer Card ─────────────────────────────────────────────────────
/// Loading skeleton for product grid items
class ProductShimmerCard extends StatelessWidget {
  const ProductShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorPalette.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: AppColorPalette.neutral200,
          width: 1,
        ),
        boxShadow: AppShadows.level2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image skeleton
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.lg),
            ),
            child: ShimmerBox(
              width: double.infinity,
              height: 140,
              borderRadius: AppRadius.lg,
            ),
          ),
          // Content skeleton
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(
                  width: 120,
                  height: 14,
                  borderRadius: AppRadius.sm,
                ),
                const SizedBox(height: AppSpacing.md),
                ShimmerBox(
                  width: 90,
                  height: 12,
                  borderRadius: AppRadius.sm,
                ),
                const SizedBox(height: AppSpacing.sm),
                ShimmerBox(
                  width: 70,
                  height: 12,
                  borderRadius: AppRadius.sm,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Status Badge ─────────────────────────────────────────────────────────────
/// Request status indicator with semantic coloring
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    late Map<String, Color> colors;
    late String label;

    switch (status.toLowerCase()) {
      case 'confirmed':
        colors = AppComponentColors.statusConfirmed;
        label = 'Confirmed';
        break;
      case 'rejected':
        colors = AppComponentColors.statusRejected;
        label = 'Rejected';
        break;
      default:
        colors = AppComponentColors.statusPending;
        label = 'Pending';
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors['background'],
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: colors['background']!.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: colors['text'],
        ),
      ),
    );
  }
}

// ─── Verified Badge ───────────────────────────────────────────────────────────
/// Modern verified store indicator
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppComponentColors.badgeSuccess['background'],
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: AppComponentColors.badgeSuccess['border']!,
          width: 1,
        ),
        boxShadow: AppShadows.level1,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 14,
            color: AppComponentColors.badgeSuccess['text'],
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            'Verified',
            style: AppTypography.labelSmall.copyWith(
              color: AppComponentColors.badgeSuccess['text'],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────
/// Premium empty state placeholder with icon, messaging, and CTA
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? buttonLabel;
  final VoidCallback? onButton;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.buttonLabel,
    this.onButton,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon container
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColorPalette.neutral100,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                boxShadow: AppShadows.level1,
              ),
              child: Icon(
                icon,
                size: 40,
                color: AppColorPalette.neutral400,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Title
            Text(
              title,
              style: AppTypography.h3.copyWith(
                color: AppColorPalette.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),

            // Subtitle
            Text(
              subtitle,
              style: AppTypography.body.copyWith(
                color: AppColorPalette.textSecondary,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),

            // CTA Button
            if (buttonLabel != null && onButton != null) ...[
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                width: double.infinity,
                child: ViptoPrimaryButton(
                  label: buttonLabel!,
                  onTap: onButton,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
