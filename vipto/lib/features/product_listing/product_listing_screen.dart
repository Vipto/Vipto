import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/tokens.dart';
import '../../models/product_with_shop.dart';
import '../../services/firestore_service.dart';
import '../../services/location_service.dart';
import '../filters/filters_bottom_sheet.dart';

/// Product Listing Screen matching Screen 6 in the reference board.
class ProductListingScreen extends StatefulWidget {
  final String title;
  final String? initialCategory;
  final String? initialQuery;

  const ProductListingScreen({
    super.key,
    required this.title,
    this.initialCategory,
    this.initialQuery,
  });

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<ProductWithShop> _allProducts = [];
  List<ProductWithShop> _filtered = [];
  bool _loading = true;

  ProductFilterOptions _filterOptions = ProductFilterOptions();
  final Set<String> _wishlistIds = {};

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialQuery ?? widget.title;
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _loading = true);
    try {
      final pos = LocationService.instance.lastPosition ??
          await LocationService.instance.getCurrentPosition();
      final lat = pos?.latitude ?? 18.5204;
      final lng = pos?.longitude ?? 73.8567;
      final list = await FirestoreService.instance.fetchNearbyProducts(
        userLat: lat,
        userLng: lng,
      );
      if (mounted) {
        setState(() {
          _allProducts = list;
          _loading = false;
        });
        _applyFilters();
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    final query = _searchController.text.trim().toLowerCase();
    final cat = widget.initialCategory?.toLowerCase();

    var results = _allProducts.where((pws) {
      final name = pws.product.name.toLowerCase();
      final category = pws.product.category.toLowerCase();
      final shop = pws.shop.shopName.toLowerCase();

      // Category check
      if (cat != null && cat != 'all' && !category.contains(cat) && !name.contains(cat)) {
        return false;
      }

      // Query check
      if (query.isNotEmpty && !name.contains(query) && !category.contains(query) && !shop.contains(query)) {
        return false;
      }

      // Price filter
      final priceNum = double.tryParse(pws.product.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
      if (priceNum < _filterOptions.minPrice || priceNum > _filterOptions.maxPrice) {
        return false;
      }

      // Distance filter
      final maxKm = _filterOptions.distance == '500m'
          ? 0.5
          : _filterOptions.distance == '1km'
              ? 1.0
              : _filterOptions.distance == '2km'
                  ? 2.0
                  : 5.0;
      if (pws.distanceKm > maxKm) return false;

      return true;
    }).toList();

    // Sorting
    if (_filterOptions.sortBy == 'price_asc') {
      results.sort((a, b) {
        final pa = double.tryParse(a.product.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
        final pb = double.tryParse(b.product.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
        return pa.compareTo(pb);
      });
    } else if (_filterOptions.sortBy == 'price_desc') {
      results.sort((a, b) {
        final pa = double.tryParse(a.product.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
        final pb = double.tryParse(b.product.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
        return pb.compareTo(pa);
      });
    } else if (_filterOptions.sortBy == 'rating') {
      results.sort((a, b) => b.shop.rating.compareTo(a.shop.rating));
    } else {
      results.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }

    setState(() => _filtered = results);
  }

  void _openFilters() async {
    final updated = await showViptoFilterSheet(context, initialFilters: _filterOptions);
    if (updated != null && mounted) {
      setState(() => _filterOptions = updated);
      _applyFilters();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F4),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Container(
          height: 42,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _applyFilters(),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F172A),
            ),
            decoration: const InputDecoration(
              isDense: true,
              hintText: 'Search in results...',
              prefixIcon: Icon(Icons.search_rounded, size: 18, color: Color(0xFF64748B)),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 11),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter & Sort Quick Bar matching Screen 6
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  // Filter Button with Badge
                  GestureDetector(
                    onTap: _openFilters,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _filterOptions.activeFilterCount > 0
                            ? const Color(0xFF071743)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(
                          color: _filterOptions.activeFilterCount > 0
                              ? const Color(0xFF071743)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.tune_rounded,
                            size: 14,
                            color: _filterOptions.activeFilterCount > 0
                                ? Colors.white
                                : const Color(0xFF0F172A),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Filters',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _filterOptions.activeFilterCount > 0
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                            ),
                          ),
                          if (_filterOptions.activeFilterCount > 0) ...[
                            const SizedBox(width: 4),
                            CircleAvatar(
                              radius: 8,
                              backgroundColor: const Color(0xFF13B981),
                              child: Text(
                                '${_filterOptions.activeFilterCount}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Sort Button
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _filterOptions.sortBy = _filterOptions.sortBy == 'nearest'
                            ? 'price_asc'
                            : _filterOptions.sortBy == 'price_asc'
                                ? 'rating'
                                : 'nearest';
                      });
                      _applyFilters();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.sort_rounded, size: 14, color: Color(0xFF0F172A)),
                          const SizedBox(width: 4),
                          Text(
                            _filterOptions.sortBy == 'price_asc'
                                ? 'Price: Low'
                                : _filterOptions.sortBy == 'rating'
                                    ? 'Top Rated'
                                    : 'Nearest',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // In Stock Filter
                  GestureDetector(
                    onTap: () {
                      setState(() => _filterOptions.inStockOnly = !_filterOptions.inStockOnly);
                      _applyFilters();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _filterOptions.inStockOnly ? const Color(0xFFD1FAE5) : Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(
                          color: _filterOptions.inStockOnly
                              ? const Color(0xFFA7F3D0)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 14,
                            color: _filterOptions.inStockOnly
                                ? const Color(0xFF059669)
                                : const Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'In stock',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF059669),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Distance Filter Quick Pill
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _filterOptions.distance = _filterOptions.distance == '2km' ? '5km' : '2km';
                      });
                      _applyFilters();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        'Within ${_filterOptions.distance}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // 2-Column Product Grid matching Screen 6
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF071743)))
                : _filtered.isEmpty
                    ? _buildEmptyState()
                    : GridView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.52,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 14,
                        ),
                        itemCount: _filtered.length,
                        itemBuilder: (context, index) {
                          final item = _filtered[index];
                          final isFav = _wishlistIds.contains(item.product.productId);

                          return _ListingProductCard(
                            item: item,
                            isFavorite: isFav,
                            onFavoriteToggle: () {
                              HapticFeedback.lightImpact();
                              setState(() {
                                if (isFav) {
                                  _wishlistIds.remove(item.product.productId);
                                } else {
                                  _wishlistIds.add(item.product.productId);
                                }
                              });
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inventory_2_outlined, size: 64, color: Color(0xFF94A3B8)),
            const SizedBox(height: 12),
            const Text(
              'No products found nearby',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try relaxing your distance or price filters to explore more neighborhood shops.',
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() => _filterOptions = ProductFilterOptions());
                _applyFilters();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF071743),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Reset Filters'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListingProductCard extends StatelessWidget {
  final ProductWithShop item;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  const _ListingProductCard({
    required this.item,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    final shop = item.shop;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.pushNamed(context, AppRoutes.productDetail, arguments: item);
      },
      child: Container(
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
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with Wishlist Heart, Rating Pill and In stock tag
            SizedBox(
              height: 140,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: product.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Container(color: const Color(0xFFF1F5F9)),
                    errorWidget: (_, _, _) => Container(
                      color: const Color(0xFFF8FAFC),
                      child: const Icon(Icons.inventory_2_outlined, color: Colors.black26, size: 36),
                    ),
                  ),

                  // Top-Right Wishlist Heart
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: onFavoriteToggle,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Icon(
                          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          size: 16,
                          color: isFavorite ? const Color(0xFFEF4444) : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),

                  // Bottom Rating (Left) and In Stock (Right)
                  Positioned(
                    left: 8,
                    right: 8,
                    bottom: 8,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, size: 12, color: Color(0xFFF59E0B)),
                              const SizedBox(width: 2),
                              Text(
                                '${shop.rating}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: const Text(
                            'In stock',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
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
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${shop.shopName} · ${item.distanceLabel}',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.price.startsWith('₹') ? product.price : '₹${product.price}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // "View at store" CTA Button matching Screen 6
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1FAE5),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'View at store',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF059669),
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
