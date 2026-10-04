import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/tokens.dart';
import '../../models/product_with_shop.dart';
import '../../models/shop_model.dart';
import '../../services/firestore_service.dart';
import '../../services/location_service.dart';
import '../product_listing/product_listing_screen.dart';
import '../search/search_screen.dart';
import '../shop_detail/shop_detail_screen.dart';

/// Complete Explore Experience combining Categories and Nearby Stores.
class ExploreScreen extends StatefulWidget {
  final int initialSubTab; // 0: Categories, 1: Stores

  const ExploreScreen({super.key, this.initialSubTab = 0});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late int _activeSubTab; // 0 = Categories, 1 = Stores
  List<ShopModel> _shops = [];
  List<ProductWithShop> _products = [];
  bool _loading = true;

  static const List<_CategoryDefinition> _exploreCategories = [
    _CategoryDefinition('Electronics', Icons.laptop_chromebook_rounded, Color(0xFF2563EB), Color(0xFFEFF6FF)),
    _CategoryDefinition('Fashion', Icons.checkroom_rounded, Color(0xFFEC4899), Color(0xFFFDF2F8)),
    _CategoryDefinition('Home', Icons.chair_rounded, Color(0xFF3B82F6), Color(0xFFEFF6FF)),
    _CategoryDefinition('Sports', Icons.directions_run_rounded, Color(0xFF0EA5E9), Color(0xFFF0F9FF)),
    _CategoryDefinition('Beauty', Icons.brush_rounded, Color(0xFFA855F7), Color(0xFFFAF5FF)),
    _CategoryDefinition('Grocery', Icons.shopping_basket_rounded, Color(0xFFF97316), Color(0xFFFFF7ED)),
    _CategoryDefinition('Automotive', Icons.directions_car_rounded, Color(0xFF6366F1), Color(0xFFEEF2FF)),
    _CategoryDefinition('Books', Icons.menu_book_rounded, Color(0xFFEAB308), Color(0xFFFEFCE8)),
    _CategoryDefinition('Toys', Icons.toys_rounded, Color(0xFF14B8A6), Color(0xFFF0FDFA)),
    _CategoryDefinition('Furniture', Icons.weekend_rounded, Color(0xFF8B5CF6), Color(0xFFF5F3FF)),
    _CategoryDefinition('Pharmacy', Icons.local_hospital_rounded, Color(0xFF10B981), Color(0xFFECFDF5)),
    _CategoryDefinition('Stationery', Icons.edit_note_rounded, Color(0xFF64748B), Color(0xFFF8FAFC)),
  ];

  @override
  void initState() {
    super.initState();
    _activeSubTab = widget.initialSubTab;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final pos = LocationService.instance.lastPosition ??
          await LocationService.instance.getCurrentPosition();
      final lat = pos?.latitude ?? 18.5204;
      final lng = pos?.longitude ?? 73.8567;
      final products = await FirestoreService.instance.fetchNearbyProducts(
        userLat: lat,
        userLng: lng,
      );
      final shopMap = <String, ShopModel>{};
      for (final p in products) {
        shopMap[p.shop.shopId] = p.shop;
      }
      final fetchedShops = shopMap.values.toList();
      if (mounted) {
        setState(() {
          _shops = fetchedShops.isNotEmpty ? fetchedShops : _defaultDemoShops;
          _products = products;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _shops = _defaultDemoShops;
          _loading = false;
        });
      }
    }
  }

  static final List<ShopModel> _defaultDemoShops = [
    ShopModel(
      shopId: 'demo-byteworks',
      shopName: 'ByteWorks',
      ownerId: 'owner-1',
      phone: '+919876543210',
      address: 'North Main Road, Koregaon Park, Pune',
      category: 'Electronics · Accessories',
      isVerified: 'true',
      createdAt: '2023-01-01',
      lat: '18.5380',
      lng: '73.8955',
      rating: 4.5,
      reviewCount: 120,
      bannerUrl: 'https://images.unsplash.com/photo-1550009158-9ebf69173e03?w=500&auto=format&fit=crop',
      responseTime: 'Responds in ~3 min',
      openingHours: 'Open till 9 PM',
    ),
    ShopModel(
      shopId: 'demo-stridehouse',
      shopName: 'StrideHouse',
      ownerId: 'owner-2',
      phone: '+919876543211',
      address: 'Lane 7, Koregaon Park, Pune',
      category: 'Footwear · Sportswear',
      isVerified: 'true',
      createdAt: '2023-01-01',
      lat: '18.5362',
      lng: '73.8940',
      rating: 4.6,
      reviewCount: 58,
      bannerUrl: 'https://images.unsplash.com/photo-1556906781-9a412961c28c?w=500&auto=format&fit=crop',
      responseTime: 'Responds in ~5 min',
      openingHours: 'Open till 10 PM',
    ),
    ShopModel(
      shopId: 'demo-wickwillow',
      shopName: 'Wick & Willow',
      ownerId: 'owner-3',
      phone: '+919876543212',
      address: 'South Main Road, Koregaon Park, Pune',
      category: 'Home · Gifting',
      isVerified: 'true',
      createdAt: '2023-01-01',
      lat: '18.5345',
      lng: '73.8920',
      rating: 4.4,
      reviewCount: 76,
      bannerUrl: 'https://images.unsplash.com/photo-1513519245088-0e12902e5a38?w=500&auto=format&fit=crop',
      responseTime: 'Responds in ~8 min',
      openingHours: 'Open till 8 PM',
    ),
    ShopModel(
      shopId: 'demo-fitstop',
      shopName: 'FitStop Sports',
      ownerId: 'owner-4',
      phone: '+919876543213',
      address: 'Kalyani Nagar, Pune',
      category: 'Sportswear · 2.0 km',
      isVerified: 'true',
      createdAt: '2023-01-01',
      lat: '18.5470',
      lng: '73.9030',
      rating: 4.3,
      reviewCount: 64,
      bannerUrl: 'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=500&auto=format&fit=crop',
      responseTime: 'Responds in ~10 min',
      openingHours: 'Open till 9 PM',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F4),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(6),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/vipto_logo.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Center(
                  child: Text('V', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'vipto',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Color(0xFF071743),
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: Color(0xFF0F172A), size: 22),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Sub-Tab Segmented Selector matching Screens 3, 4, 5
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Container(
              height: 38,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Row(
                children: [
                  Expanded(child: _buildSubTabButton('Categories', 0)),
                  Expanded(child: _buildSubTabButton('Nearby Stores', 1)),
                ],
              ),
            ),
          ),

          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // View Content based on active sub-tab
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF071743)))
                : _activeSubTab == 0
                    ? _buildCategoriesView()
                    : _buildStoresListView(),
          ),
        ],
      ),
    );
  }

  Widget _buildSubTabButton(String label, int index) {
    final isSelected = _activeSubTab == index;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _activeSubTab = index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF071743) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.full),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  // ── SCREEN 3: ALL CATEGORIES VIEW ─────────────────────────────────────────
  Widget _buildCategoriesView() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'All Categories',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 12),

        // 12-Item Categories Grid matching Screen 3
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            childAspectRatio: 0.88,
            crossAxisSpacing: 10,
            mainAxisSpacing: 12,
          ),
          itemCount: _exploreCategories.length,
          itemBuilder: (context, index) {
            final cat = _exploreCategories[index];
            return GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductListingScreen(
                      title: cat.name,
                      initialCategory: cat.name,
                    ),
                  ),
                );
              },
              child: Column(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: cat.bgColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: cat.color.withValues(alpha: 0.15)),
                    ),
                    child: Icon(cat.icon, color: cat.color, size: 26),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cat.name,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 20),

        // "Top picks in Electronics" Promo Banner matching Screen 3
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF7DD3FC)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Top picks in Electronics',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Explore nearby deals',
                      style: TextStyle(fontSize: 12, color: Color(0xFF475569)),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProductListingScreen(
                              title: 'Electronics Deals',
                              initialCategory: 'Electronics',
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.full)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text('View products', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          SizedBox(width: 4),
                          Icon(Icons.chevron_right_rounded, size: 14),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 90,
                  height: 80,
                  child: CachedNetworkImage(
                    imageUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=200&auto=format&fit=crop',
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => const Icon(Icons.laptop_rounded, size: 48, color: Color(0xFF0284C7)),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // "Featured nearby" preview row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text(
              'Featured nearby',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _products.isNotEmpty ? _products.take(6).length : 4,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final pws = _products.isNotEmpty ? _products[index] : null;
              final imgUrl = pws?.product.imageUrl ??
                  'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=200&auto=format&fit=crop';
              return GestureDetector(
                onTap: () {
                  if (pws != null) {
                    Navigator.pushNamed(context, AppRoutes.productDetail, arguments: pws);
                  }
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: CachedNetworkImage(
                      imageUrl: imgUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => Container(color: const Color(0xFFE2E8F0)),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ── SCREEN 4: NEARBY STORES LIST VIEW ─────────────────────────────────────
  Widget _buildStoresListView() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        // Search Bar in list view
        Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: const [
              Icon(Icons.search_rounded, size: 18, color: Color(0xFF64748B)),
              SizedBox(width: 8),
              Text(
                'Search stores or products...',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              ),
              Spacer(),
              Icon(Icons.qr_code_scanner_rounded, size: 18, color: Color(0xFF0F172A)),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Quick Filters Row: [🟢 Open now, Electronics, Within 2 km]
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _buildFilterChip('🟢 Open now', true),
              const SizedBox(width: 8),
              _buildFilterChip('Electronics', false),
              const SizedBox(width: 8),
              _buildFilterChip('Within 2 km', false),
              const SizedBox(width: 8),
              _buildFilterChip('Flea markets', false),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Stores List
        ..._shops.map((shop) => _NearbyStoreListCard(shop: shop)),
      ],
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFD1FAE5) : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: isSelected ? const Color(0xFFA7F3D0) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          color: isSelected ? const Color(0xFF059669) : const Color(0xFF475569),
        ),
      ),
    );
  }

}

class _CategoryDefinition {
  final String name;
  final IconData icon;
  final Color color;
  final Color bgColor;

  const _CategoryDefinition(this.name, this.icon, this.color, this.bgColor);
}

class _NearbyStoreListCard extends StatelessWidget {
  final ShopModel shop;

  const _NearbyStoreListCard({required this.shop});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.pushNamed(
          context,
          AppRoutes.shopDetail,
          arguments: ShopDetailArgs(shop: shop),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 90,
                height: 90,
                child: CachedNetworkImage(
                  imageUrl: shop.bannerImageUrl,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => Container(
                    color: const Color(0xFF071743),
                    child: const Icon(Icons.storefront_rounded, color: Colors.white70, size: 36),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                shop.shopName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: Color(0xFF0F172A),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.verified_rounded, size: 14, color: Color(0xFF2563EB)),
                          ],
                        ),
                      ),
                      const Icon(Icons.favorite_border_rounded, size: 18, color: Color(0xFF94A3B8)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    shop.category,
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '★ ${shop.rating}',
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFFF59E0B)),
                      ),
                      Text(' (${shop.reviewCount})', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      const SizedBox(width: 6),
                      Text('· ${shop.openingHours}', style: const TextStyle(fontSize: 11, color: Color(0xFF059669), fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Response badge: "⚡ Responds in ~3 min"
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.bolt_rounded, size: 12, color: Color(0xFF4F46E5)),
                        const SizedBox(width: 2),
                        Text(
                          shop.responseTime.isNotEmpty ? shop.responseTime : 'Responds in ~3 min',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF4F46E5),
                          ),
                        ),
                      ],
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
