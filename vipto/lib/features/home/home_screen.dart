import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/vipto_widgets.dart';
import '../../core/routes/app_routes.dart';
import '../../models/product_with_shop.dart';
import '../../services/firestore_service.dart';
import '../../services/location_service.dart';
import 'widgets/product_card.dart';
import 'widgets/category_filter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ProductWithShop> _allProducts = [];
  List<ProductWithShop> _filtered = [];
  bool _loading = true;
  String? _error;
  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _categories = [
    'All', 'Electronics', 'Clothing', 'Grocery', 'Furniture', 'Mobile', 'Other'
  ];

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() { _loading = true; _error = null; });

    try {
      final pos = LocationService.instance.lastPosition ??
          await LocationService.instance.getCurrentPosition();

      final lat = pos?.latitude ?? 18.5204;
      final lng = pos?.longitude ?? 73.8567;

      final products = await FirestoreService.instance.fetchNearbyProducts(
        userLat: lat,
        userLng: lng,
      );

      if (mounted) {
        setState(() {
          _allProducts = products;
          _loading = false;
        });
        _applyFilters();
      }
   } catch (e, s) {

  debugPrint('PRODUCT ERROR: $e');
  debugPrint('STACK: $s');

  if (mounted) {
    setState(() {
      _error = 'Failed to load products. Pull to refresh.';
      _loading = false;
    });
  }
}
  }

  void _applyFilters() {

  final query = _searchController.text.trim().toLowerCase();

  setState(() {

    _filtered = _allProducts.where((p) {

      final productCategory =
          p.product.category.trim().isEmpty
              ? 'Other'
              : p.product.category.trim();

      final matchCategory =
          _selectedCategory == 'All' ||
          productCategory.toLowerCase() ==
              _selectedCategory.toLowerCase();

      final matchSearch =
          query.isEmpty ||
          p.product.name.toLowerCase().contains(query) ||
          p.shop.shopName.toLowerCase().contains(query) ||
          productCategory.toLowerCase().contains(query);

      return matchCategory && matchSearch;

    }).toList();

  });
}

  void _onCategoryChanged(String cat) {
    _selectedCategory = cat;
    _applyFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.vGray,
      body: RefreshIndicator(
        color: AppColors.vBlue,
        onRefresh: _loadProducts,
        child: CustomScrollView(
          slivers: [
            // ── App Bar ──────────────────────────────────────────────────────
            SliverAppBar(
              backgroundColor: AppColors.vBlue,
              pinned: true,
              expandedHeight: 110,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  color: AppColors.vBlue,
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 8,
                    left: 16,
                    right: 16,
                    bottom: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Vipto',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Discover nearby products',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: IconButton(
                              onPressed: _loadProducts,
                              icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                              padding: const EdgeInsets.all(8),
                              constraints: const BoxConstraints(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(50),
                child: Container(
                  height: 50,
                  margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(fontSize: 13, color: AppColors.vText),
                    decoration: const InputDecoration(
                      hintText: 'Search products, stores...',
                      hintStyle: TextStyle(fontSize: 13, color: AppColors.vSub),
                      prefixIcon: Icon(Icons.search_rounded, size: 18, color: AppColors.vSub),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
            ),

            // ── Category Filter ───────────────────────────────────────────────
            SliverToBoxAdapter(
              child: CategoryFilter(
                categories: _categories,
                selected: _selectedCategory,
                onSelected: _onCategoryChanged,
              ),
            ),

            // ── Body ──────────────────────────────────────────────────────────
            if (_loading)
              SliverPadding(
                padding: const EdgeInsets.all(12),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const ProductShimmerCard(),
                    childCount: 6,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.72,
                  ),
                ),
              )
            else if (_error != null)
              SliverFillRemaining(
                child: EmptyState(
                  icon: Icons.wifi_off_rounded,
                  title: 'Could not load products',
                  subtitle: _error!,
                  buttonLabel: 'Try Again',
                  onButton: _loadProducts,
                ),
              )
            else if (_filtered.isEmpty)
              SliverFillRemaining(
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No products found',
                  subtitle: 'Try a different search or expand your area.',
                  buttonLabel: 'Clear Filters',
                  onButton: () {
                    _searchController.clear();
                    _onCategoryChanged('All');
                  },
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => ProductCard(
                      item: _filtered[i],
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.productDetail,
                        arguments: _filtered[i],
                      ),
                    ),
                    childCount: _filtered.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.72,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
