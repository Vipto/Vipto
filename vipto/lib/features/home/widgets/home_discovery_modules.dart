import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/vipto_widgets.dart';
import '../../../models/product_with_shop.dart';
import 'category_filter.dart';
import 'home_motion.dart';

class HomeDiscoveryModules extends StatelessWidget {
  final List<ProductWithShop> products;

  const HomeDiscoveryModules({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    final popularNearby = _popularNearby(products);
    final recentlyAdded = _recentlyAdded(products);
    final trendingCategories = _trendingCategories(products);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        0,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeStaggerReveal(
            index: 0,
            distance: 16,
            child: _DiscoveryPulse(totalCount: products.length),
          ),
          const SizedBox(height: AppSpacing.xl),
          HomeStaggerReveal(
            index: 1,
            distance: 14,
            child: _SectionHeader(
              eyebrow: 'Local demand',
              title: 'Popular nearby',
              subtitle: 'High-confidence picks from stores around you',
              icon: Icons.local_fire_department_rounded,
              accent: AppColorPalette.warning500,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          HomeStaggerReveal(
            index: 2,
            distance: 18,
            child: _PopularNearbyStage(products: popularNearby),
          ),
          const SizedBox(height: AppSpacing.xxl),
          HomeStaggerReveal(
            index: 3,
            distance: 14,
            child: _SectionHeader(
              eyebrow: 'New shelves',
              title: 'Recently added',
              subtitle: 'Fresh products that just appeared nearby',
              icon: Icons.bolt_rounded,
              accent: AppColorPalette.success500,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          HomeStaggerReveal(
            index: 4,
            distance: 18,
            child: _HorizontalProductRail(
              products: recentlyAdded,
              accent: AppColorPalette.success500,
            ),
          ),
          if (trendingCategories.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxl),
            HomeStaggerReveal(
              index: 5,
              distance: 14,
              child: _SectionHeader(
                eyebrow: 'This week',
                title: 'Trending searches',
                subtitle: 'Categories gaining momentum in your area',
                icon: Icons.trending_up_rounded,
                accent: AppColorPalette.primary500,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            HomeStaggerReveal(
              index: 6,
              distance: 18,
              child: _TrendingCategoryRail(categories: trendingCategories),
            ),
          ],
        ],
      ),
    );
  }

  static List<ProductWithShop> _popularNearby(List<ProductWithShop> source) {
    final sorted = [...source]
      ..sort((a, b) {
        final verifiedScore = b.shop.verified.toString().compareTo(
          a.shop.verified.toString(),
        );
        if (verifiedScore != 0) return verifiedScore;
        return a.distanceKm.compareTo(b.distanceKm);
      });
    return sorted.take(6).toList();
  }

  static List<ProductWithShop> _recentlyAdded(List<ProductWithShop> source) {
    final sorted = [...source]
      ..sort((a, b) {
        final aDate = DateTime.tryParse(a.product.createdAt);
        final bDate = DateTime.tryParse(b.product.createdAt);
        if (aDate == null && bDate == null) return 0;
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        return bDate.compareTo(aDate);
      });
    return sorted.take(8).toList();
  }

  static List<_TrendingCategory> _trendingCategories(
    List<ProductWithShop> source,
  ) {
    final counts = <String, int>{};
    final verifiedCounts = <String, int>{};
    for (final item in source) {
      final category = item.product.category.trim().isEmpty
          ? 'Other'
          : item.product.category.trim();
      counts[category] = (counts[category] ?? 0) + 1;
      if (item.shop.verified) {
        verifiedCounts[category] = (verifiedCounts[category] ?? 0) + 1;
      }
    }

    final entries = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        if (byCount != 0) return byCount;
        return a.key.compareTo(b.key);
      });

    return entries
        .take(5)
        .map(
          (entry) => _TrendingCategory(
            entry.key,
            entry.value,
            verifiedCounts[entry.key] ?? 0,
          ),
        )
        .toList();
  }
}

class _DiscoveryPulse extends StatelessWidget {
  final int totalCount;

  const _DiscoveryPulse({required this.totalCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColorPalette.neutral900,
              Color(0xFF19345E),
              AppColorPalette.primaryDark,
            ],
          ),
          borderRadius: BorderRadius.circular(AppRadius.xxl),
          boxShadow: [
            BoxShadow(
              color: AppColorPalette.primaryDark.withValues(alpha: 0.22),
              blurRadius: 28,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -16,
              top: -24,
              child: _SoftGlow(
                size: 88,
                color: AppColorPalette.success500.withValues(alpha: 0.20),
              ),
            ),
            Positioned(
              right: 54,
              bottom: -28,
              child: _SoftGlow(
                size: 96,
                color: AppColorPalette.warning500.withValues(alpha: 0.18),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColorPalette.surface.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(
                      color: AppColorPalette.surface.withValues(alpha: 0.14),
                    ),
                  ),
                  child: const Icon(
                    Icons.radar_rounded,
                    color: AppColorPalette.textInverse,
                    size: 23,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$totalCount products live nearby',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.title.copyWith(
                          color: AppColorPalette.textInverse,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Updated from local stores in your discovery feed',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: AppColorPalette.textInverse.withValues(
                            alpha: 0.74,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                const _LivePill(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SoftGlow extends StatelessWidget {
  final double size;
  final Color color;

  const _SoftGlow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

class _LivePill extends StatefulWidget {
  const _LivePill();

  @override
  State<_LivePill> createState() => _LivePillState();
}

class _LivePillState extends State<_LivePill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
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
                  color: Color.lerp(
                    AppColorPalette.success500,
                    AppColorPalette.textInverse,
                    _controller.value * 0.32,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColorPalette.success500.withValues(
                        alpha: 0.38 + (_controller.value * 0.25),
                      ),
                      blurRadius: 8 + (_controller.value * 6),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Live',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColorPalette.textInverse,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;

  const _SectionHeader({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Color.lerp(accent, AppColorPalette.surface, 0.88),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: accent.withValues(alpha: 0.14)),
            ),
            child: Icon(icon, size: 21, color: accent),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow.toUpperCase(),
                  style: AppTypography.overline.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: AppTypography.title.copyWith(
                    color: AppColorPalette.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColorPalette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PopularNearbyStage extends StatelessWidget {
  final List<ProductWithShop> products;

  const _PopularNearbyStage({required this.products});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    final featured = products.first;
    final secondary = products.skip(1).take(2).toList();

    return SizedBox(
      height: 238,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(right: AppSpacing.lg),
        shrinkWrap: true,
        children: [
          _FeaturedDiscoveryCard(item: featured),
          if (secondary.isNotEmpty) ...[
            const SizedBox(width: AppSpacing.md),
            SizedBox(
              width: 156,
              child: Column(
                children: [
                  for (var index = 0; index < secondary.length; index++) ...[
                    Expanded(
                      child: _CompactDiscoveryCard(
                        item: secondary[index],
                        rank: index + 2,
                      ),
                    ),
                    if (index != secondary.length - 1)
                      const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),
          ],
          if (products.length > 3) ...[
            const SizedBox(width: AppSpacing.md),
            for (final item in products.skip(3))
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: _DiscoveryProductTile(
                  item: item,
                  accent: AppColorPalette.warning500,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _FeaturedDiscoveryCard extends StatefulWidget {
  final ProductWithShop item;

  const _FeaturedDiscoveryCard({required this.item});

  @override
  State<_FeaturedDiscoveryCard> createState() => _FeaturedDiscoveryCardState();
}

class _FeaturedDiscoveryCardState extends State<_FeaturedDiscoveryCard> {
  bool _pressed = false;
  bool _hovered = false;

  void _openProduct() {
    HapticFeedback.lightImpact();
    Navigator.pushNamed(
      context,
      AppRoutes.productDetail,
      arguments: widget.item,
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.item.product;
    final priceLabel = product.price.isEmpty ? 'Ask price' : 'Rs ${product.price}';
    final scale = _pressed ? 0.975 : (_hovered ? 1.01 : 1.0);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 170),
        curve: HomeMotion.press,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: _openProduct,
          child: Semantics(
            button: true,
            label:
                '${product.name}, $priceLabel, ${widget.item.shop.shopName}, ${widget.item.distanceLabel}',
            child: Container(
              width: 248,
              decoration: BoxDecoration(
                color: AppColorPalette.surface,
                borderRadius: BorderRadius.circular(AppRadius.xxl),
                border: Border.all(color: AppColorPalette.neutral200),
                boxShadow: [
                  BoxShadow(
                    color: AppColorPalette.neutral900.withValues(alpha: 0.10),
                    blurRadius: 26,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  product.imageUrl.isNotEmpty
                      ? ViptoImage(
                          url: product.imageUrl,
                          width: double.infinity,
                          height: double.infinity,
                          borderRadius: 0,
                          fit: BoxFit.cover,
                          semanticLabel: product.name,
                        )
                      : const _ImageFallback(iconSize: 46),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.02),
                          Colors.black.withValues(alpha: 0.08),
                          Colors.black.withValues(alpha: 0.70),
                        ],
                        stops: const [0, 0.42, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.md,
                    top: AppSpacing.md,
                    child: _GlassBadge(
                      icon: Icons.star_rounded,
                      label: 'Top nearby',
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.md,
                    right: AppSpacing.md,
                    bottom: AppSpacing.md,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          priceLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.h3.copyWith(
                            color: AppColorPalette.textInverse,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColorPalette.textInverse,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Icon(
                              widget.item.shop.verified
                                  ? Icons.verified_rounded
                                  : Icons.storefront_rounded,
                              size: 15,
                              color: widget.item.shop.verified
                                  ? AppColorPalette.success500
                                  : AppColorPalette.textInverse.withValues(
                                      alpha: 0.78,
                                    ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                widget.item.shop.shopName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption.copyWith(
                                  color: AppColorPalette.textInverse
                                      .withValues(alpha: 0.82),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              widget.item.distanceLabel,
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColorPalette.textInverse,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],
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

class _CompactDiscoveryCard extends StatelessWidget {
  final ProductWithShop item;
  final int rank;

  const _CompactDiscoveryCard({required this.item, required this.rank});

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    final priceLabel = product.price.isEmpty ? 'Ask price' : 'Rs ${product.price}';

    return _TapScale(
      onTap: () {
        HapticFeedback.selectionClick();
        Navigator.pushNamed(context, AppRoutes.productDetail, arguments: item);
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColorPalette.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColorPalette.neutral200),
          boxShadow: AppShadows.level1,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox(
                width: 56,
                height: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    product.imageUrl.isNotEmpty
                        ? ViptoImage(
                            url: product.imageUrl,
                            width: double.infinity,
                            height: double.infinity,
                            borderRadius: 0,
                            fit: BoxFit.cover,
                            semanticLabel: product.name,
                          )
                        : const _ImageFallback(iconSize: 24),
                    Positioned(
                      left: AppSpacing.xs,
                      top: AppSpacing.xs,
                      child: Container(
                        width: 20,
                        height: 20,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColorPalette.neutral900.withValues(
                            alpha: 0.74,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$rank',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColorPalette.textInverse,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    priceLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColorPalette.textPrimary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: AppColorPalette.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.distanceLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.captionSmall.copyWith(
                      color: AppColorPalette.textSecondary,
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

class _HorizontalProductRail extends StatelessWidget {
  final List<ProductWithShop> products;
  final Color accent;

  const _HorizontalProductRail({required this.products, required this.accent});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 188,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(right: AppSpacing.lg),
        shrinkWrap: true,
        itemCount: products.length,
        separatorBuilder: (_, index) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          return HomeStaggerReveal(
            index: index,
            distance: 12,
            startScale: 0.97,
            child: _DiscoveryProductTile(item: products[index], accent: accent),
          );
        },
      ),
    );
  }
}

class _DiscoveryProductTile extends StatelessWidget {
  final ProductWithShop item;
  final Color accent;

  const _DiscoveryProductTile({required this.item, required this.accent});

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    final priceLabel = product.price.isEmpty ? 'Ask price' : 'Rs ${product.price}';

    return _TapScale(
      onTap: () {
        HapticFeedback.selectionClick();
        Navigator.pushNamed(context, AppRoutes.productDetail, arguments: item);
      },
      child: Semantics(
        button: true,
        label: '${product.name}, $priceLabel, ${item.shop.shopName}',
        child: Container(
          width: 154,
          decoration: BoxDecoration(
            color: AppColorPalette.surface,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: AppColorPalette.neutral200),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.09),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    product.imageUrl.isNotEmpty
                        ? ViptoImage(
                            url: product.imageUrl,
                            width: double.infinity,
                            height: double.infinity,
                            borderRadius: 0,
                            fit: BoxFit.cover,
                            semanticLabel: product.name,
                          )
                        : const _ImageFallback(iconSize: 32),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.40),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.sm,
                      bottom: AppSpacing.sm,
                      child: _PriceChip(label: priceLabel),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColorPalette.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Icon(
                          item.shop.verified
                              ? Icons.verified_rounded
                              : Icons.storefront_rounded,
                          size: 13,
                          color: item.shop.verified
                              ? AppColorPalette.success500
                              : AppColorPalette.textTertiary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            item.distanceLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.captionSmall.copyWith(
                              color: AppColorPalette.textSecondary,
                              fontWeight: FontWeight.w600,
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
        ),
      ),
    );
  }
}

class _TapScale extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _TapScale({required this.child, required this.onTap});

  @override
  State<_TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<_TapScale> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scale = _pressed ? 0.97 : (_hovered ? 1.015 : 1.0);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: scale,
        duration: AppAnimations.fast,
        curve: HomeMotion.press,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: widget.child,
        ),
      ),
    );
  }
}

class _PriceChip extends StatelessWidget {
  final String label;

  const _PriceChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColorPalette.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(AppRadius.full),
        boxShadow: [
          BoxShadow(
            color: AppColorPalette.neutral900.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.labelSmall.copyWith(
          color: AppColorPalette.textPrimary,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _GlassBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _GlassBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColorPalette.surface.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: AppColorPalette.surface.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColorPalette.textInverse, size: 14),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColorPalette.textInverse,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  final double iconSize;

  const _ImageFallback({required this.iconSize});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColorPalette.neutral100,
      child: Center(
        child: Icon(
          Icons.inventory_2_rounded,
          color: AppColorPalette.neutral300,
          size: iconSize,
        ),
      ),
    );
  }
}

class _TrendingCategory {
  final String label;
  final int count;
  final int verifiedCount;

  const _TrendingCategory(this.label, this.count, this.verifiedCount);
}

class _TrendingCategoryRail extends StatelessWidget {
  final List<_TrendingCategory> categories;

  const _TrendingCategoryRail({required this.categories});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(right: AppSpacing.lg),
        shrinkWrap: true,
        itemCount: categories.length,
        separatorBuilder: (_, index) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          final category = categories[index];
          return HomeStaggerReveal(
            index: index,
            distance: 12,
            startScale: 0.97,
            child: _TrendingCategoryCard(category: category, rank: index + 1),
          );
        },
      ),
    );
  }
}

class _TrendingCategoryCard extends StatelessWidget {
  final _TrendingCategory category;
  final int rank;

  const _TrendingCategoryCard({required this.category, required this.rank});

  @override
  Widget build(BuildContext context) {
    final accent = _categoryAccent(category.label);

    return Container(
      width: 178,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColorPalette.surface,
            Color.lerp(accent, AppColorPalette.surface, 0.91) ??
                AppColorPalette.primary50,
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: accent.withValues(alpha: 0.14)),
        boxShadow: AppShadows.level1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.24),
                      blurRadius: 14,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  categoryIconFor(category.label),
                  color: AppColorPalette.textInverse,
                  size: 20,
                ),
              ),
              const Spacer(),
              Text(
                '#$rank',
                style: AppTypography.labelLarge.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            category.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelLarge.copyWith(
              color: AppColorPalette.textPrimary,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${category.count} nearby',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.captionSmall.copyWith(
                    color: AppColorPalette.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (category.verifiedCount > 0) ...[
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  Icons.verified_rounded,
                  color: AppColorPalette.success500,
                  size: 14,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Color _categoryAccent(String label) {
    switch (label.toLowerCase()) {
      case 'electronics':
        return const Color(0xFF2563EB);
      case 'clothing':
        return const Color(0xFFDB2777);
      case 'grocery':
        return const Color(0xFF10B981);
      case 'furniture':
        return const Color(0xFF7C3AED);
      case 'mobile':
        return const Color(0xFF0891B2);
      case 'other':
        return const Color(0xFF475569);
      default:
        return AppColorPalette.neutral900;
    }
  }
}
