import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../models/product_with_shop.dart';
import '../../../models/shop_model.dart';
import '../../explore/explore_screen.dart';
import '../../product_listing/product_listing_screen.dart';
import '../../shop_detail/shop_detail_screen.dart';

/// Complete discovery modules matching the reference UI:
/// 1. "Explore stores near you" mint promo banner with 3D map illustration
/// 2. "Nearby stores" horizontal cards with storefront photos, distance pills, and operating status
/// 3. "Popular near you" horizontal cards with ratings, stock pills, and "Ask price" CTAs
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),

        // 1. "NEARBY STORES" SECTION (MOVED UP ABOVE THE FOLD!)
        _SectionHeader(
          title: 'Nearby stores',
          onSeeAll: () {
            HapticFeedback.lightImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ExploreScreen(initialSubTab: 1),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        const _NearbyStoresCarousel(),

        const SizedBox(height: 20),

        // 2. "EXPLORE STORES NEAR YOU" PROMO BANNER (MOVED BELOW STORES!)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _ExploreStoresPromoBanner(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ExploreScreen(initialSubTab: 1),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 24),

        // 3. "POPULAR NEAR YOU" SECTION
        _SectionHeader(
          title: 'Popular near you',
          onSeeAll: () {
            HapticFeedback.lightImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProductListingScreen(
                  title: 'Popular near you',
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _PopularNearYouCarousel(products: products),

        const SizedBox(height: 20),
      ],
    );
  }
}

// ── SECTION HEADER (TITLE + "SEE ALL >") ───────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const _SectionHeader({
    required this.title,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: const Text(
                'See all >',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF10B981),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── 1. "EXPLORE STORES NEAR YOU" PROMO BANNER ──────────────────────────────
class _ExploreStoresPromoBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _ExploreStoresPromoBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFD1FAE5),
            Color(0xFFECFDF5),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFA7F3D0),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left Copy & Action Button
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Explore stores near you',
                  style: TextStyle(
                    color: Color(0xFF064E3B),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Shop offline, without the guesswork',
                  style: TextStyle(
                    color: Color(0xFF047857),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: onTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A1432),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'View nearby stores >',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Right Map Icon Badge
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.map_rounded,
              size: 36,
              color: Color(0xFF10B981),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 2. "NEARBY STORES" HORIZONTAL CAROUSEL ─────────────────────────────────
class _NearbyStoresCarousel extends StatelessWidget {
  const _NearbyStoresCarousel();

  static final List<ShopModel> _sampleNearbyStores = [
    ShopModel(
      shopId: 'nearby-stridehouse',
      shopName: 'StrideHouse',
      ownerId: 'owner-stridehouse',
      phone: '+919876543210',
      address: 'Lane 7, Koregaon Park, Pune',
      category: 'Footwear · Sportswear',
      isVerified: 'true',
      createdAt: '2023-01-01',
      lat: '18.5362',
      lng: '73.8940',
      rating: 4.8,
      reviewCount: 142,
      bannerUrl: 'https://images.unsplash.com/photo-1556906781-9a412961c28c?w=500&auto=format&fit=crop',
      logoUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=120&auto=format&fit=crop',
      responseTime: 'Replies in ~5 min',
      openingHours: '10:00 AM - 10:00 PM',
      landmark: 'Opposite Starbucks',
      about: 'Premium athletic footwear and sportswear specialist with authentic local stock.',
    ),
    ShopModel(
      shopId: 'nearby-byteworks',
      shopName: 'ByteWorks',
      ownerId: 'owner-byteworks',
      phone: '+919876543211',
      address: 'North Main Road, Koregaon Park, Pune',
      category: 'Electronics · Accessories',
      isVerified: 'true',
      createdAt: '2023-02-01',
      lat: '18.5380',
      lng: '73.8955',
      rating: 4.7,
      reviewCount: 98,
      bannerUrl: 'https://images.unsplash.com/photo-1550009158-9ebf69173e03?w=500&auto=format&fit=crop',
      logoUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=120&auto=format&fit=crop',
      responseTime: 'Replies in ~8 min',
      openingHours: '10:30 AM - 09:00 PM',
      landmark: 'Next to Cafe Peter',
      about: 'Authorized local electronics store offering laptops, audio devices, and verified peripherals.',
    ),
    ShopModel(
      shopId: 'nearby-wick-willow',
      shopName: 'Wick & Willow',
      ownerId: 'owner-wickwillow',
      phone: '+919876543212',
      address: 'South Main Road, Koregaon Park, Pune',
      category: 'Home · Gifting',
      isVerified: 'true',
      createdAt: '2023-03-01',
      lat: '18.5345',
      lng: '73.8920',
      rating: 4.9,
      reviewCount: 84,
      bannerUrl: 'https://images.unsplash.com/photo-1513519245088-0e12902e5a38?w=500&auto=format&fit=crop',
      logoUrl: 'https://images.unsplash.com/photo-1534349762230-e0cadf78f5da?w=120&auto=format&fit=crop',
      responseTime: 'Replies in ~3 min',
      openingHours: '11:00 AM - 08:00 PM',
      landmark: 'Near German Bakery',
      about: 'Artisanal home decor, handcrafted candles, and personalized gifting boutique.',
    ),
  ];

  static const List<String> _distances = ['0.6 km', '1.2 km', '1.4 km'];
  static const List<String> _closingTimes = ['Open till 10 PM', 'Open till 9 PM', 'Open till 8 PM'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 196,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _sampleNearbyStores.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final shop = _sampleNearbyStores[index];
          final distance = _distances[index];
          final closing = _closingTimes[index];

          return _NearbyStoreCard(
            shop: shop,
            distance: distance,
            closingTime: closing,
          );
        },
      ),
    );
  }
}

class _NearbyStoreCard extends StatelessWidget {
  final ShopModel shop;
  final String distance;
  final String closingTime;

  const _NearbyStoreCard({
    required this.shop,
    required this.distance,
    required this.closingTime,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.pushNamed(
          context,
          AppRoutes.shopDetail,
          arguments: ShopDetailArgs(
            shop: shop,
            distanceLabel: distance,
            distanceKm: double.tryParse(distance.replaceAll(' km', '')) ?? 1.0,
          ),
        );
      },
      child: Container(
        width: 216,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Storefront Photo + Bottom Scrim + Frosted Distance Pill
            SizedBox(
              height: 120,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: CachedNetworkImage(
                      imageUrl: shop.bannerImageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: const Color(0xFFF1F5F9)),
                      errorWidget: (context, url, error) => Container(
                        color: const Color(0xFF1E293B),
                        child: const Center(
                          child: Icon(Icons.storefront_rounded, color: Colors.white70, size: 36),
                        ),
                      ),
                    ),
                  ),

                  // Dark Gradient Scrim for crystal clear readability
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.55),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),

                  // Distance Badge
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 12,
                            color: Color(0xFF00E599),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            distance,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Store Title + Verified Badge + Subtitle
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          shop.shopName,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (shop.verified)
                        const Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: Color(0xFF3B82F6),
                          ),
                        ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: Color(0xFF94A3B8),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    shop.category,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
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
    );
  }
}

// ── 3. "POPULAR NEAR YOU" HORIZONTAL CAROUSEL ──────────────────────────────
class _PopularNearYouCarousel extends StatelessWidget {
  final List<ProductWithShop> products;

  const _PopularNearYouCarousel({required this.products});

  static final List<_PopularItemData> _referencePopularItems = [
    const _PopularItemData(
      name: 'Wireless Earbuds',
      storeName: 'ByteWorks',
      distance: '1.2 km',
      price: '₹2,999',
      rating: '4.7',
      imageUrl: 'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=400&auto=format&fit=crop',
    ),
    const _PopularItemData(
      name: 'Running Shoes',
      storeName: 'StrideHouse',
      distance: '0.6 km',
      price: '₹4,499',
      rating: '4.6',
      imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400&auto=format&fit=crop',
    ),
    const _PopularItemData(
      name: 'Smart Watch',
      storeName: 'Gadgets Hub',
      distance: '1.8 km',
      price: '₹4,999',
      rating: '4.8',
      imageUrl: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400&auto=format&fit=crop',
    ),
    const _PopularItemData(
      name: 'Home Decor Planter',
      storeName: 'Wick & Willow',
      distance: '1.4 km',
      price: '₹1,299',
      rating: '4.5',
      imageUrl: 'https://images.unsplash.com/photo-1485955900006-10f4d324d411?w=400&auto=format&fit=crop',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 254,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _referencePopularItems.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = _referencePopularItems[index];
          // Match with actual database product if available
          final matchingPws = products.isNotEmpty ? products[index % products.length] : null;

          return _PopularProductCard(
            data: item,
            matchingPws: matchingPws,
          );
        },
      ),
    );
  }
}

class _PopularItemData {
  final String name;
  final String storeName;
  final String distance;
  final String price;
  final String rating;
  final String imageUrl;

  const _PopularItemData({
    required this.name,
    required this.storeName,
    required this.distance,
    required this.price,
    required this.rating,
    required this.imageUrl,
  });
}

class _PopularProductCard extends StatefulWidget {
  final _PopularItemData data;
  final ProductWithShop? matchingPws;

  const _PopularProductCard({
    required this.data,
    this.matchingPws,
  });

  @override
  State<_PopularProductCard> createState() => _PopularProductCardState();
}

class _PopularProductCardState extends State<_PopularProductCard> {
  bool _isFavorite = false;

  void _openDetails() {
    HapticFeedback.lightImpact();
    if (widget.matchingPws != null) {
      Navigator.pushNamed(
        context,
        AppRoutes.productDetail,
        arguments: widget.matchingPws,
      );
    }
  }

  void _askPrice() {
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Checking live in-store price for ${widget.data.name} at ${widget.data.storeName}...'),
        backgroundColor: const Color(0xFF0F172A),
        duration: const Duration(seconds: 2),
      ),
    );
    if (widget.matchingPws != null) {
      Navigator.pushNamed(
        context,
        AppRoutes.productDetail,
        arguments: widget.matchingPws,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    return GestureDetector(
      onTap: _openDetails,
      child: Container(
        width: 156,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE2E8F0),
            width: 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image with Heart, Rating Badge and "In stock" Badge
            SizedBox(
              height: 114,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: data.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(color: const Color(0xFFF8FAFC)),
                    errorWidget: (context, url, error) => Container(
                      color: const Color(0xFFF1F5F9),
                      child: const Center(
                        child: Icon(Icons.inventory_2_outlined, color: Colors.black38, size: 30),
                      ),
                    ),
                  ),

                  // Floating Circular Heart Favorite Button (Top-Right)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        setState(() => _isFavorite = !_isFavorite);
                      },
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Icon(
                          _isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          size: 15,
                          color: _isFavorite ? const Color(0xFFEF4444) : const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ),

                  // Bottom Rating Badge (Left) and In Stock Badge (Right)
                  Positioned(
                    left: 6,
                    right: 6,
                    bottom: 6,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Rating Pill
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, size: 12, color: Color(0xFFF59E0B)),
                              const SizedBox(width: 2),
                              Text(
                                data.rating,
                                style: const TextStyle(
                                  color: Color(0xFF0F172A),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // In stock pill
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF059669),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: const Text(
                            'In stock',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Product Details
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    data.name,
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),

                  // Store & Distance
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 11,
                        color: Color(0xFF10B981),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          '${data.storeName} · ${data.distance}',
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Price
                  Text(
                    data.price,
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // "Ask price" Pill Button
                  GestureDetector(
                    onTap: _askPrice,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1FAE5),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 12,
                            color: Color(0xFF059669),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Ask price',
                            style: TextStyle(
                              color: Color(0xFF059669),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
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
