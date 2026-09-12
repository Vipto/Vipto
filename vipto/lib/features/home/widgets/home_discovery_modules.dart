import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../models/product_with_shop.dart';
import 'product_card.dart';

/// Complete discovery modules matching vipto_home_v3.html reference.
/// Includes Live Banner, Popular Nearby scroller, 2-column "New this week" photo grid,
/// Localized Spotlight, "Picked for you" scroller, Scale & Trust statement, and Store List.
class HomeDiscoveryModules extends StatelessWidget {
  final List<ProductWithShop> products;
  final ValueChanged<String>? onCategorySelected;
  final VoidCallback? onSpotlightTapped;

  const HomeDiscoveryModules({
    super.key,
    required this.products,
    this.onCategorySelected,
    this.onSpotlightTapped,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    final popularNearby = products.take(6).toList();
    final pickedForYou = products.reversed.take(6).toList();
    final count = products.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. LIVE BANNER
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, 0),
          child: _LiveBanner(totalCount: count),
        ),

        // 2. POPULAR NEARBY
        const SizedBox(height: AppSpacing.xxl),
        _SectionHeader(
          title: 'Popular nearby',
          subtitle: 'Frequently checked at stores around you',
          onSeeAll: () {},
        ),
        const SizedBox(height: AppSpacing.md),
        _ProductScroller(products: popularNearby),

        // 3. NEW THIS WEEK (2-Column Photo Grid)
        const SizedBox(height: AppSpacing.xxl),
        _SectionHeader(
          title: 'New this week',
          subtitle: 'Stores that just went live near Koregaon Park',
        ),
        const SizedBox(height: AppSpacing.md),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: _NewThisWeekPhotoGrid(),
        ),

        // 4. SPOTLIGHT
        const SizedBox(height: AppSpacing.xxl),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: _LocalizedSpotlightBanner(
            onTap: onSpotlightTapped,
          ),
        ),

        // 5. PICKED FOR YOU
        const SizedBox(height: AppSpacing.xxl),
        _SectionHeader(
          title: 'Picked for you',
          subtitle: "Based on what you've searched lately",
          onSeeAll: () {},
        ),
        const SizedBox(height: AppSpacing.md),
        _ProductScroller(products: pickedForYou),

        // 6. TRUSTED STORES NEARBY & SCALE STATEMENT
        const SizedBox(height: AppSpacing.xxl),
        _SectionHeader(
          title: 'Trusted stores nearby',
          subtitle: 'Fast, consistently accurate responses',
        ),
        const SizedBox(height: AppSpacing.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _ScaleTrustLine(locality: 'Koregaon Park', storeCount: 38),
              SizedBox(height: AppSpacing.sm),
              _TrustedStoreList(),
            ],
          ),
        ),

        // 7. RECENTLY VIEWED
        const SizedBox(height: AppSpacing.xxl),
        _SectionHeader(
          title: 'Recently viewed',
          subtitle: '',
        ),
        const SizedBox(height: AppSpacing.sm),
        const _RecentlyViewedRail(),

        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

// ── SECTION HEADER ────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onSeeAll;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.h2.copyWith(
                    color: AppColorPalette.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColorPalette.inkSoft,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onSeeAll != null)
            InkWell(
              onTap: onSeeAll,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'See all',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColorPalette.navy700,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(width: 3),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 14,
                      color: AppColorPalette.navy700,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── 1. LIVE BANNER ─────────────────────────────────────────────────────────
class _LiveBanner extends StatelessWidget {
  final int totalCount;

  const _LiveBanner({required this.totalCount});

  @override
  Widget build(BuildContext context) {
    final count = totalCount > 0 ? totalCount : 36;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColorPalette.navy900,
            AppColorPalette.navy700,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppShadows.level2,
      ),
      child: Row(
        children: [
          // Glyph icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
            child: const Icon(
              Icons.star_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          // Copy
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$count',
                      style: AppTypography.monoData.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColorPalette.mint,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'products live near you',
                        style: AppTypography.body.copyWith(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Updated 4 minutes ago from local stores',
                  style: AppTypography.captionSmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.60),
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Live badge
          Container(
            padding: const EdgeInsets.fromLTRB(8, 5, 10, 5),
            decoration: BoxDecoration(
              color: AppColorPalette.mint.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(
                color: AppColorPalette.mint.withValues(alpha: 0.40),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColorPalette.mint,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  'Live',
                  style: AppTypography.labelSmall.copyWith(
                    color: const Color(0xFFBFF3E1),
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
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

// ── HORIZONTAL PRODUCT SCROLLER ────────────────────────────────────────────
class _ProductScroller extends StatelessWidget {
  final List<ProductWithShop> products;

  const _ProductScroller({required this.products});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 318,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        itemCount: products.length,
        separatorBuilder: (context, index) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final item = products[index];
          return ProductCard(
            item: item,
            index: index,
            isHorizontal: true,
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.productDetail,
                arguments: item,
              );
            },
          );
        },
      ),
    );
  }
}

// ── 3. NEW THIS WEEK PHOTO GRID ────────────────────────────────────────────
class _NewThisWeekPhotoGrid extends StatelessWidget {
  const _NewThisWeekPhotoGrid();

  static const List<_NewStoreTileData> _tiles = [
    _NewStoreTileData(
      name: 'Wick & Willow',
      sub: 'Home fragrance · 1.4 km',
      // Real asset placeholder seed - swap with cloud store exterior photo
      photoUrl: 'https://picsum.photos/seed/vipto-store-fashion/400/300',
    ),
    _NewStoreTileData(
      name: 'CircuitBox',
      sub: 'Electronics · 0.8 km',
      // Real asset placeholder seed - swap with cloud store exterior photo
      photoUrl: 'https://picsum.photos/seed/vipto-store-electronics/400/300',
    ),
    _NewStoreTileData(
      name: 'Green Basket',
      sub: 'Grocery · 1.1 km',
      // Real asset placeholder seed - swap with cloud store exterior photo
      photoUrl: 'https://picsum.photos/seed/vipto-store-grocery/400/300',
    ),
    _NewStoreTileData(
      name: 'FitStop Sports',
      sub: 'Sportswear · 2.0 km',
      // Real asset placeholder seed - swap with cloud store exterior photo
      photoUrl: 'https://picsum.photos/seed/vipto-store-sports/400/300',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              _StorePhotoTile(data: _tiles[0]),
              const SizedBox(height: 10),
              _StorePhotoTile(data: _tiles[2]),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            children: [
              _StorePhotoTile(data: _tiles[1]),
              const SizedBox(height: 10),
              _StorePhotoTile(data: _tiles[3]),
            ],
          ),
        ),
      ],
    );
  }
}

class _NewStoreTileData {
  final String name;
  final String sub;
  final String photoUrl;

  const _NewStoreTileData({
    required this.name,
    required this.sub,
    required this.photoUrl,
  });
}

class _StorePhotoTile extends StatefulWidget {
  final _NewStoreTileData data;

  const _StorePhotoTile({required this.data});

  @override
  State<_StorePhotoTile> createState() => _StorePhotoTileState();
}

class _StorePhotoTileState extends State<_StorePhotoTile> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        HapticFeedback.lightImpact();
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.storefront_rounded, color: AppColorPalette.mint, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${data.name} just went live nearby',
                    style: AppTypography.bodySmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColorPalette.navy800,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 2),
          ),
        );
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: Container(
          height: 118,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            boxShadow: AppShadows.level1,
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background photo
              CachedNetworkImage(
                imageUrl: data.photoUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: AppColorPalette.neutral100),
                errorWidget: (context, url, error) => Container(color: AppColorPalette.navy800),
              ),
              // Gradient overlay
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        AppColorPalette.navy900.withValues(alpha: 0.76),
                      ],
                      stops: const [0.4, 1.0],
                    ),
                  ),
                ),
              ),
              // NEW badge (Top-Left)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColorPalette.mint.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'NEW',
                    style: AppTypography.labelSmall.copyWith(
                      color: const Color(0xFF08281D),
                      fontWeight: FontWeight.w800,
                      fontSize: 9.5,
                    ),
                  ),
                ),
              ),
              // Tile copy (Bottom-Left)
              Positioned(
                left: 10,
                right: 10,
                bottom: 9,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      data.name,
                      style: AppTypography.title.copyWith(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data.sub,
                      style: AppTypography.captionSmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

// ── 4. LOCALIZED SPOTLIGHT BANNER ──────────────────────────────────────────
class _LocalizedSpotlightBanner extends StatelessWidget {
  final VoidCallback? onTap;

  const _LocalizedSpotlightBanner({this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColorPalette.navy800,
            AppColorPalette.navy600,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppShadows.level2,
      ),
      child: Stack(
        children: [
          // Background decorative circle
          Positioned(
            right: -30,
            top: -30,
            child: IgnorePointer(
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColorPalette.mint.withValues(alpha: 0.14),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tag
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColorPalette.mint.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: AppColorPalette.mint.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  'Koregaon Park · Today',
                  style: AppTypography.labelSmall.copyWith(
                    color: const Color(0xFFBFF3E1),
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Heading
              Text(
                'Sunday market on North Main Road — 12 stores extending hours till 10 PM',
                style: AppTypography.h3.copyWith(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 6),
              // Subtitle
              Text(
                "Confirm what's in stock before you walk over.",
                style: AppTypography.bodySmall.copyWith(
                  color: Colors.white.withValues(alpha: 0.70),
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 14),
              // Button
              ElevatedButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  if (onTap != null) {
                    onTap!();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Showing extended-hours stores in Koregaon Park'),
                        backgroundColor: AppColorPalette.navy800,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColorPalette.navy800,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                child: Text(
                  'See extended-hours stores',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColorPalette.navy800,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── 6. SCALE & TRUST STATEMENT ─────────────────────────────────────────────
class _ScaleTrustLine extends StatelessWidget {
  final String locality;
  final int storeCount;

  const _ScaleTrustLine({
    required this.locality,
    required this.storeCount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 15,
            color: AppColorPalette.mintDark,
          ),
          const SizedBox(width: 8),
          Text(
            '$storeCount verified stores within 2 km of $locality',
            style: AppTypography.labelLarge.copyWith(
              color: AppColorPalette.navy700,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ── TRUSTED STORE LIST ─────────────────────────────────────────────────────
class _TrustedStoreList extends StatelessWidget {
  const _TrustedStoreList();

  static const List<_TrustedStoreData> _stores = [
    _TrustedStoreData(
      initials: 'SH',
      name: 'StrideHouse',
      tags: 'Footwear · Sportswear',
      replyTime: 'Replies in ~5 min',
      distanceInfo: '0.6 km · Open till 10 PM',
      gradientColors: [Color(0xFF1C2E78), Color(0xFF0B1440)],
    ),
    _TrustedStoreData(
      initials: 'BW',
      name: 'ByteWorks',
      tags: 'Laptops · Accessories · Repairs',
      replyTime: 'Replies in ~12 min',
      distanceInfo: '1.2 km · Open till 9 PM',
      gradientColors: [Color(0xFFC4791F), Color(0xFF7A4A0E)],
    ),
    _TrustedStoreData(
      initials: 'WW',
      name: 'Wick & Willow',
      tags: 'Home fragrance · Gifting',
      replyTime: 'Replies in ~3 min',
      distanceInfo: '1.4 km · Open till 8 PM',
      gradientColors: [Color(0xFF8A3FC4), Color(0xFF4C1F72)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _stores.map((store) => _TrustedStoreCard(store: store)).toList(),
    );
  }
}

class _TrustedStoreData {
  final String initials;
  final String name;
  final String tags;
  final String replyTime;
  final String distanceInfo;
  final List<Color> gradientColors;

  const _TrustedStoreData({
    required this.initials,
    required this.name,
    required this.tags,
    required this.replyTime,
    required this.distanceInfo,
    required this.gradientColors,
  });
}

class _TrustedStoreCard extends StatelessWidget {
  final _TrustedStoreData store;

  const _TrustedStoreCard({required this.store});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
        },
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColorPalette.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColorPalette.line),
            boxShadow: AppShadows.level1,
          ),
          child: Row(
            children: [
              // Store Avatar
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: store.gradientColors,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  store.initials,
                  style: AppTypography.title.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Store Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          store.name,
                          style: AppTypography.title.copyWith(
                            color: AppColorPalette.ink,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.verified_rounded,
                          size: 14,
                          color: AppColorPalette.navy600,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      store.tags,
                      style: AppTypography.captionSmall.copyWith(
                        color: AppColorPalette.inkSoft,
                        fontSize: 11.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        // Reply Chip
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColorPalette.mintTint,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                size: 10,
                                color: AppColorPalette.mintDark,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                store.replyTime,
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColorPalette.mintDark,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            store.distanceInfo,
                            style: AppTypography.captionSmall.copyWith(
                              color: AppColorPalette.inkSoft,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: Color(0xFFC7C4B9),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── 7. RECENTLY VIEWED RAIL ────────────────────────────────────────────────
class _RecentlyViewedRail extends StatelessWidget {
  const _RecentlyViewedRail();

  static const List<_RecentItemData> _items = [
    _RecentItemData('Aero Runner', Icons.directions_run_rounded),
    _RecentItemData('Slim Pro Laptop', Icons.laptop_mac_rounded),
    _RecentItemData('Chrono Watch', Icons.watch_rounded),
    _RecentItemData('Bass+ Earbuds', Icons.headphones_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 98,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        itemCount: _items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = _items[index];
          return SizedBox(
            width: 78,
            child: Column(
              children: [
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    color: AppColorPalette.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColorPalette.line),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    item.icon,
                    size: 24,
                    color: const Color(0xFFB7B3A6),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.label,
                  style: AppTypography.captionSmall.copyWith(
                    color: AppColorPalette.inkSoft,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RecentItemData {
  final String label;
  final IconData icon;

  const _RecentItemData(this.label, this.icon);
}
