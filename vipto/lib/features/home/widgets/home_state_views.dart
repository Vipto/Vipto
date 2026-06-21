import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/tokens.dart';
import 'home_motion.dart';

class HomeLoadingExperience extends StatelessWidget {
  final SliverGridDelegate gridDelegate;

  const HomeLoadingExperience({
    super.key,
    required this.gridDelegate,
  });

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: _LoadingPulseBanner(),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) => HomeStaggerReveal(
                index: index,
                distance: 12,
                startScale: 0.98,
                child: _PremiumProductSkeleton(index: index),
              ),
              childCount: 6,
            ),
            gridDelegate: gridDelegate,
          ),
        ),
      ],
    );
  }
}

class HomeEmptyStateView extends StatelessWidget {
  final bool hasSearchQuery;
  final String selectedCategory;
  final VoidCallback onClearFilters;
  final VoidCallback onRefresh;

  const HomeEmptyStateView({
    super.key,
    required this.hasSearchQuery,
    required this.selectedCategory,
    required this.onClearFilters,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final scopedCategory = selectedCategory != 'All';
    final title = hasSearchQuery
        ? 'Nothing nearby matches that yet'
        : scopedCategory
            ? 'No $selectedCategory nearby right now'
            : 'No products nearby right now';
    final subtitle = hasSearchQuery || scopedCategory
        ? 'Try a wider category, clear your search, or explore what local stores have available today.'
        : 'We could not find active local inventory here yet. Refresh or check broader discovery suggestions.';

    return SliverFillRemaining(
      hasScrollBody: false,
      child: HomeStaggerReveal(
        distance: 18,
        child: _PremiumStateShell(
          accent: AppColorPalette.primary500,
          illustration: const _EmptyDiscoveryIllustration(),
          eyebrow: 'Discovery paused',
          title: title,
          subtitle: subtitle,
          primaryLabel: 'Clear filters',
          primaryIcon: Icons.tune_rounded,
          onPrimary: onClearFilters,
          secondaryLabel: 'Refresh nearby',
          secondaryIcon: Icons.refresh_rounded,
          onSecondary: onRefresh,
          suggestions: const [
            _StateSuggestion(
              icon: Icons.search_rounded,
              label: 'Search broader terms',
            ),
            _StateSuggestion(
              icon: Icons.near_me_rounded,
              label: 'Check nearby stores',
            ),
            _StateSuggestion(
              icon: Icons.bolt_rounded,
              label: 'Try trending categories',
            ),
          ],
        ),
      ),
    );
  }
}

class HomeErrorStateView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const HomeErrorStateView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: HomeStaggerReveal(
        distance: 18,
        child: _PremiumStateShell(
          accent: AppColorPalette.error500,
          illustration: const _ConnectionIllustration(),
          eyebrow: 'Connection interrupted',
          title: 'Could not refresh nearby shelves',
          subtitle: message,
          primaryLabel: 'Try again',
          primaryIcon: Icons.refresh_rounded,
          onPrimary: onRetry,
          secondaryLabel: null,
          secondaryIcon: null,
          onSecondary: null,
          suggestions: const [
            _StateSuggestion(
              icon: Icons.wifi_rounded,
              label: 'Check connection',
            ),
            _StateSuggestion(
              icon: Icons.location_on_rounded,
              label: 'Allow location',
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingPulseBanner extends StatefulWidget {
  const _LoadingPulseBanner();

  @override
  State<_LoadingPulseBanner> createState() => _LoadingPulseBannerState();
}

class _LoadingPulseBannerState extends State<_LoadingPulseBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColorPalette.neutral900,
                Color.lerp(
                      AppColorPalette.primaryDark,
                      AppColorPalette.successDark,
                      _controller.value * 0.34,
                    ) ??
                    AppColorPalette.primaryDark,
              ],
            ),
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            boxShadow: [
              BoxShadow(
                color: AppColorPalette.primaryDark.withValues(alpha: 0.18),
                blurRadius: 28,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Row(
            children: [
              _LoadingRadar(progress: _controller.value),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Scanning nearby stores',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title.copyWith(
                        color: AppColorPalette.textInverse,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Building your local product feed',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: AppColorPalette.textInverse.withValues(
                          alpha: 0.72,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              _LiveLoadingPill(progress: _controller.value),
            ],
          ),
        );
      },
    );
  }
}

class _LoadingRadar extends StatelessWidget {
  final double progress;

  const _LoadingRadar({required this.progress});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(48, 48),
      painter: _LoadingRadarPainter(progress: progress),
    );
  }
}

class _LoadingRadarPainter extends CustomPainter {
  final double progress;

  const _LoadingRadarPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = AppColorPalette.textInverse.withValues(alpha: 0.18);
    final sweep = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..color = AppColorPalette.success500.withValues(alpha: 0.92);
    final dot = Paint()
      ..color = AppColorPalette.textInverse.withValues(alpha: 0.92);

    canvas.drawCircle(center, 22, ring);
    canvas.drawCircle(center, 13, ring);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 22),
      -1.57 + (progress * 1.2),
      1.55,
      false,
      sweep,
    );
    canvas.drawCircle(center, 4, dot);
    canvas.drawCircle(
      Offset(center.dx + 14, center.dy - 7),
      2.4 + (progress * 1.4),
      Paint()..color = AppColorPalette.success500.withValues(alpha: 0.72),
    );
  }

  @override
  bool shouldRepaint(covariant _LoadingRadarPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _LiveLoadingPill extends StatelessWidget {
  final double progress;

  const _LiveLoadingPill({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColorPalette.surface.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: AppColorPalette.surface.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: AppColorPalette.success500,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColorPalette.success500.withValues(
                    alpha: 0.32 + (progress * 0.30),
                  ),
                  blurRadius: 8 + (progress * 7),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            'Live',
            style: AppTypography.labelSmall.copyWith(
              color: AppColorPalette.textInverse,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _PremiumProductSkeleton extends StatelessWidget {
  final int index;

  const _PremiumProductSkeleton({required this.index});

  @override
  Widget build(BuildContext context) {
    final accent = _accentFor(index);

    return Container(
      decoration: BoxDecoration(
        color: AppColorPalette.surface,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(color: AppColorPalette.neutral200),
        boxShadow: [
          BoxShadow(
            color: AppColorPalette.neutral900.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 11),
          ),
          BoxShadow(
            color: accent.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 14,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _ShimmerSurface(
                  borderRadius: 0,
                  baseColor:
                      Color.lerp(accent, AppColorPalette.neutral100, 0.90) ??
                          AppColorPalette.neutral100,
                ),
                Positioned(
                  left: AppSpacing.sm,
                  bottom: AppSpacing.sm,
                  child: _ShimmerSurface(
                    width: 74,
                    height: 26,
                    borderRadius: AppRadius.full,
                    baseColor: AppColorPalette.surface.withValues(alpha: 0.70),
                  ),
                ),
                Positioned(
                  right: AppSpacing.sm,
                  bottom: AppSpacing.sm,
                  child: _ShimmerSurface(
                    width: 30,
                    height: 30,
                    borderRadius: AppRadius.full,
                    baseColor: AppColorPalette.surface.withValues(alpha: 0.74),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 12,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: _ShimmerSurface(
                          height: 20,
                          borderRadius: AppRadius.sm,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _ShimmerSurface(
                        width: 28,
                        height: 28,
                        borderRadius: AppRadius.full,
                        baseColor:
                            Color.lerp(accent, AppColorPalette.surface, 0.88) ??
                                AppColorPalette.neutral100,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const _ShimmerSurface(
                    width: double.infinity,
                    height: 13,
                    borderRadius: AppRadius.sm,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const _ShimmerSurface(
                    width: 108,
                    height: 13,
                    borderRadius: AppRadius.sm,
                  ),
                  const Spacer(),
                  const _ShimmerSurface(
                    width: 126,
                    height: 18,
                    borderRadius: AppRadius.full,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const _ShimmerSurface(
                    width: double.infinity,
                    height: 28,
                    borderRadius: AppRadius.full,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _accentFor(int index) {
    const accents = [
      Color(0xFF2563EB),
      Color(0xFF10B981),
      Color(0xFFDB2777),
      Color(0xFFF59E0B),
      Color(0xFF0891B2),
      Color(0xFF7C3AED),
    ];
    return accents[index % accents.length];
  }
}

class _ShimmerSurface extends StatefulWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final Color? baseColor;

  const _ShimmerSurface({
    this.width,
    this.height,
    required this.borderRadius,
    this.baseColor,
  });

  @override
  State<_ShimmerSurface> createState() => _ShimmerSurfaceState();
}

class _ShimmerSurfaceState extends State<_ShimmerSurface>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.baseColor ?? AppColorPalette.neutral100;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-1.4 + (_controller.value * 2.8), -0.7),
              end: Alignment(-0.2 + (_controller.value * 2.8), 0.8),
              colors: [
                base,
                Color.lerp(base, AppColorPalette.surface, 0.72) ?? base,
                base,
              ],
              stops: const [0.22, 0.5, 0.78],
            ),
          ),
        );
      },
    );
  }
}

class _PremiumStateShell extends StatelessWidget {
  final Color accent;
  final Widget illustration;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String primaryLabel;
  final IconData primaryIcon;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final IconData? secondaryIcon;
  final VoidCallback? onSecondary;
  final List<_StateSuggestion> suggestions;

  const _PremiumStateShell({
    required this.accent,
    required this.illustration,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.secondaryIcon,
    required this.onSecondary,
    required this.suggestions,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xxxl,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: AppColorPalette.surface,
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            border: Border.all(color: AppColorPalette.neutral200),
            boxShadow: [
              BoxShadow(
                color: AppColorPalette.neutral900.withValues(alpha: 0.08),
                blurRadius: 28,
                offset: const Offset(0, 16),
              ),
              BoxShadow(
                color: accent.withValues(alpha: 0.07),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              illustration,
              const SizedBox(height: AppSpacing.xl),
              Text(
                eyebrow.toUpperCase(),
                textAlign: TextAlign.center,
                style: AppTypography.overline.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.h3.copyWith(
                  color: AppColorPalette.textPrimary,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(
                  color: AppColorPalette.textSecondary,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: suggestions
                    .map((suggestion) => _SuggestionPill(item: suggestion))
                    .toList(),
              ),
              const SizedBox(height: AppSpacing.xl),
              _StateActionButton(
                label: primaryLabel,
                icon: primaryIcon,
                accent: accent,
                onTap: onPrimary,
                primary: true,
              ),
              if (secondaryLabel != null &&
                  secondaryIcon != null &&
                  onSecondary != null) ...[
                const SizedBox(height: AppSpacing.sm),
                _StateActionButton(
                  label: secondaryLabel!,
                  icon: secondaryIcon!,
                  accent: accent,
                  onTap: onSecondary!,
                  primary: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StateActionButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;
  final bool primary;

  const _StateActionButton({
    required this.label,
    required this.icon,
    required this.accent,
    required this.onTap,
    required this.primary,
  });

  @override
  State<_StateActionButton> createState() => _StateActionButtonState();
}

class _StateActionButtonState extends State<_StateActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.975 : 1,
      duration: const Duration(milliseconds: 170),
      curve: HomeMotion.press,
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: Material(
          color: widget.primary ? widget.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              widget.onTap();
            },
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(
                  color: widget.primary
                      ? widget.accent
                      : AppColorPalette.neutral200,
                ),
                color: widget.primary ? widget.accent : AppColorPalette.surface,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    widget.icon,
                    size: 18,
                    color: widget.primary
                        ? AppColorPalette.textInverse
                        : widget.accent,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    widget.label,
                    style: AppTypography.labelLarge.copyWith(
                      color: widget.primary
                          ? AppColorPalette.textInverse
                          : AppColorPalette.textPrimary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StateSuggestion {
  final IconData icon;
  final String label;

  const _StateSuggestion({
    required this.icon,
    required this.label,
  });
}

class _SuggestionPill extends StatelessWidget {
  final _StateSuggestion item;

  const _SuggestionPill({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColorPalette.neutral50,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColorPalette.neutral200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(item.icon, size: 14, color: AppColorPalette.textSecondary),
          const SizedBox(width: AppSpacing.xs),
          Text(
            item.label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColorPalette.textSecondary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDiscoveryIllustration extends StatelessWidget {
  const _EmptyDiscoveryIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 164,
      height: 132,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    AppColorPalette.primary100.withValues(alpha: 0.62),
                    AppColorPalette.primary50.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 18,
            child: Container(
              width: 96,
              height: 76,
              decoration: BoxDecoration(
                color: AppColorPalette.surface,
                borderRadius: BorderRadius.circular(AppRadius.xxl),
                border: Border.all(color: AppColorPalette.neutral200),
                boxShadow: AppShadows.level3,
              ),
              child: const Icon(
                Icons.storefront_rounded,
                size: 42,
                color: AppColorPalette.primary500,
              ),
            ),
          ),
          Positioned(
            left: 14,
            bottom: 18,
            child: _IllustrationBubble(
              icon: Icons.search_rounded,
              color: AppColorPalette.primary500,
            ),
          ),
          Positioned(
            right: 12,
            bottom: 20,
            child: _IllustrationBubble(
              icon: Icons.near_me_rounded,
              color: AppColorPalette.success500,
            ),
          ),
          Positioned(
            bottom: 8,
            child: Container(
              width: 112,
              height: 10,
              decoration: BoxDecoration(
                color: AppColorPalette.neutral200.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConnectionIllustration extends StatelessWidget {
  const _ConnectionIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 164,
      height: 132,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    AppColorPalette.error100.withValues(alpha: 0.54),
                    AppColorPalette.error50.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Container(
            width: 94,
            height: 94,
            decoration: BoxDecoration(
              color: AppColorPalette.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColorPalette.error100),
              boxShadow: AppShadows.level3,
            ),
            child: const Icon(
              Icons.wifi_off_rounded,
              size: 42,
              color: AppColorPalette.error500,
            ),
          ),
          Positioned(
            right: 26,
            top: 28,
            child: _IllustrationBubble(
              icon: Icons.refresh_rounded,
              color: AppColorPalette.warning500,
            ),
          ),
        ],
      ),
    );
  }
}

class _IllustrationBubble extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _IllustrationBubble({
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: AppColorPalette.surface,
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.16)),
        boxShadow: AppShadows.level2,
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}
