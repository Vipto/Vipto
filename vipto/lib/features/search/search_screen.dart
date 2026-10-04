import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/tokens.dart';
import '../../models/product_with_shop.dart';
import '../../models/shop_model.dart';
import '../../services/firestore_service.dart';
import '../../services/location_service.dart';
import '../home/widgets/search_history_store.dart';
import '../shop_detail/shop_detail_screen.dart';

/// Full-screen Search Experience matching Screen 2 in the reference design.
class SearchScreen extends StatefulWidget {
  final String? initialQuery;

  const SearchScreen({super.key, this.initialQuery});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  List<String> _recentSearches = [];
  String _selectedTab = 'All'; // 'All', 'Products', 'Stores', 'Brands'

  List<ProductWithShop> _allProducts = [];
  List<ProductWithShop> _matchingProducts = [];
  List<ShopModel> _allShops = [];
  List<ShopModel> _matchingShops = [];
  bool _loading = false;

  static const List<String> _popularQueries = [
    'iPhone',
    'Laptop',
    'Wireless earbuds',
    'Shoes',
    'Watch',
    'Backpack',
    'Perfume',
    'Headphones',
  ];

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
    _loadDataset();

    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _searchController.text = widget.initialQuery!;
      _searchController.selection = TextSelection.collapsed(
        offset: widget.initialQuery!.length,
      );
      _performSearch(widget.initialQuery!);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _focusNode.requestFocus();
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _focusNode.requestFocus();
      });
    }

    _searchController.addListener(() {
      _performSearch(_searchController.text);
    });
  }

  Future<void> _loadRecentSearches() async {
    final history = await SearchHistoryStore.load();
    if (mounted) {
      setState(() {
        _recentSearches = history.isNotEmpty
            ? history
            : ['wireless earbuds', 'laptop charger', 'running shoes', 'smart watch'];
      });
    }
  }

  Future<void> _loadDataset() async {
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
      final shops = shopMap.values.toList();
      if (mounted) {
        setState(() {
          _allProducts = products;
          _allShops = shops;
          _loading = false;
        });
        if (_searchController.text.isNotEmpty) {
          _performSearch(_searchController.text);
        }
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _performSearch(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() {
        _matchingProducts = [];
        _matchingShops = [];
      });
      return;
    }

    final matchedProds = _allProducts.where((pws) {
      final name = pws.product.name.toLowerCase();
      final cat = pws.product.category.toLowerCase();
      final shop = pws.shop.shopName.toLowerCase();
      return name.contains(q) || cat.contains(q) || shop.contains(q);
    }).toList();

    final matchedShops = _allShops.where((s) {
      final name = s.shopName.toLowerCase();
      final cat = s.category.toLowerCase();
      final addr = s.address.toLowerCase();
      return name.contains(q) || cat.contains(q) || addr.contains(q);
    }).toList();

    setState(() {
      _matchingProducts = matchedProds;
      _matchingShops = matchedShops;
    });
  }

  void _submitSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    HapticFeedback.selectionClick();
    await SearchHistoryStore.add(trimmed);
    _searchController.text = trimmed;
    _performSearch(trimmed);
    _focusNode.unfocus();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _matchingProducts = [];
      _matchingShops = [];
    });
  }

  void _clearHistory() async {
    HapticFeedback.mediumImpact();
    await SearchHistoryStore.clear();
    setState(() => _recentSearches = []);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = _searchController.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Container(
          height: 44,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(14),
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _focusNode,
            textInputAction: TextInputAction.search,
            onSubmitted: _submitSearch,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F172A),
            ),
            decoration: InputDecoration(
              isDense: true,
              hintText: 'Search products, stores or brands...',
              hintStyle: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
              prefixIcon: const Icon(Icons.search_rounded, size: 20, color: Color(0xFF64748B)),
              suffixIcon: hasQuery
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF64748B)),
                      onPressed: _clearSearch,
                    )
                  : IconButton(
                      icon: const Icon(Icons.qr_code_scanner_rounded, size: 18, color: Color(0xFF0F172A)),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Scanner ready to scan nearby store QR codes.')),
                        );
                      },
                    ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter Tabs (All, Products, Stores, Brands)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
            ),
            child: Row(
              children: [
                _buildTab('All'),
                const SizedBox(width: 8),
                _buildTab('Products'),
                const SizedBox(width: 8),
                _buildTab('Stores'),
                const SizedBox(width: 8),
                _buildTab('Brands'),
              ],
            ),
          ),

          // Main Body: Search Results or Recents/Popular
          Expanded(
            child: hasQuery ? _buildResultsView() : _buildRecentsAndPopularView(),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label) {
    final isSelected = _selectedTab == label;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedTab = label);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF071743) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: isSelected ? const Color(0xFF071743) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentsAndPopularView() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        // Recent Searches Section
        if (_recentSearches.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent searches',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              GestureDetector(
                onTap: _clearHistory,
                child: const Text(
                  'Clear all',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFEF4444),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._recentSearches.map((query) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.history_rounded, size: 20, color: Color(0xFF94A3B8)),
                title: Text(
                  query,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF334155),
                  ),
                ),
                trailing: const Icon(Icons.north_west_rounded, size: 16, color: Color(0xFF94A3B8)),
                onTap: () => _submitSearch(query),
              )),
          const SizedBox(height: 24),
        ],

        // Popular Right Now Section
        const Text(
          'Popular right now',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: _popularQueries.map((query) {
            return GestureDetector(
              onTap: () => _submitSearch(query),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  query,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF334155),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildResultsView() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF071743)));
    }

    final showProducts = _selectedTab == 'All' || _selectedTab == 'Products' || _selectedTab == 'Brands';
    final showStores = _selectedTab == 'All' || _selectedTab == 'Stores' || _selectedTab == 'Brands';

    final filteredShops = _selectedTab == 'Brands'
        ? _matchingShops.where((s) => s.verified).toList()
        : _matchingShops;

    final hasAny = (_matchingProducts.isNotEmpty && showProducts) ||
        (filteredShops.isNotEmpty && showStores);

    if (!hasAny) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.search_off_rounded, size: 56, color: Color(0xFF94A3B8)),
              const SizedBox(height: 12),
              Text(
                'No results for "${_searchController.text}"',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              const Text(
                'Try searching for electronics, sneakers, or nearby store names.',
                style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        if (showStores && filteredShops.isNotEmpty) ...[
          Text(
            _selectedTab == 'Brands'
                ? 'Brand Stores (${filteredShops.length})'
                : 'Stores (${filteredShops.length})',
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          ...filteredShops.map((shop) => _SearchStoreItem(shop: shop)),
          const SizedBox(height: 16),
        ],
        if (showProducts && _matchingProducts.isNotEmpty) ...[
          Text(
            _selectedTab == 'Brands'
                ? 'Branded Products (${_matchingProducts.length})'
                : 'Products (${_matchingProducts.length})',
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          ..._matchingProducts.map((pws) => _SearchProductItem(pws: pws)),
        ],
      ],
    );
  }
}

class _SearchStoreItem extends StatelessWidget {
  final ShopModel shop;

  const _SearchStoreItem({required this.shop});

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
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 50,
                height: 50,
                child: CachedNetworkImage(
                  imageUrl: shop.bannerImageUrl,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => Container(
                    color: const Color(0xFF071743),
                    child: const Icon(Icons.storefront_rounded, color: Colors.white70, size: 24),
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
                      Text(
                        shop.shopName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.verified_rounded, size: 14, color: Color(0xFF2563EB)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${shop.category} · ${shop.address}',
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 18, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }
}

class _SearchProductItem extends StatelessWidget {
  final ProductWithShop pws;

  const _SearchProductItem({required this.pws});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.pushNamed(
          context,
          AppRoutes.productDetail,
          arguments: pws,
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 50,
                height: 50,
                child: CachedNetworkImage(
                  imageUrl: pws.product.imageUrl,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => Container(
                    color: const Color(0xFFF1F5F9),
                    child: const Icon(Icons.inventory_2_outlined, color: Colors.black38, size: 24),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pws.product.name,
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
                    '${pws.shop.shopName} · ${pws.distanceLabel}',
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              pws.product.price.startsWith('₹') ? pws.product.price : '₹${pws.product.price}',
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
