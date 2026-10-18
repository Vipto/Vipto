import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/tokens.dart';
import '../../models/product_with_shop.dart';
import '../../services/firestore_service.dart';
import '../../services/location_service.dart';
import 'widgets/category_filter.dart';
import 'widgets/home_discovery_modules.dart';
import 'widgets/home_header.dart';
import 'widgets/home_motion.dart';
import 'widgets/home_results_bar.dart';
import 'widgets/home_search_bar.dart';
import 'widgets/home_state_views.dart';
import 'widgets/product_card.dart';
import 'widgets/search_history_store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ProductWithShop> _allProducts = [];
  List<ProductWithShop> _filtered = [];
  bool _loading = true;
  bool _refreshing = false;
  String? _error;
  String _selectedCategory = 'All';
  String _quickFilter = 'all'; // 'all', 'nearest', 'verified', 'under500'
  String _locationLabel = 'Delivering info to Koregaon Park, Pune';

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  static final List<String> _categories = kHomeCategories
      .map((item) => item.label)
      .toList();

  SliverGridDelegate _getResponsiveGridDelegate(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final width = MediaQuery.sizeOf(context).width;

    // Calculate exact available column width in 2-column grid (padding AppSpacing.xl on sides, AppSpacing.md between)
    final double colWidth = (width - (AppSpacing.xl * 2) - AppSpacing.md) / 2;
    final double targetCardHeight = textScale > 1.05 ? 344.0 : 326.0;
    final double ratio = (colWidth / targetCardHeight).clamp(0.44, 0.58);

    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.md,
      childAspectRatio: ratio,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadProducts({bool fromPullToRefresh = false}) async {
    if (fromPullToRefresh) {
      HapticFeedback.mediumImpact();
      setState(() => _refreshing = true);
    } else {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final pos =
          LocationService.instance.lastPosition ??
          await LocationService.instance.getCurrentPosition();

      final lat = pos?.latitude ?? 18.5204;
      final lng = pos?.longitude ?? 73.8567;

      _locationLabel = pos == null
          ? 'Delivering info to Koregaon Park, Pune'
          : 'Delivering info near you';

      final products = await FirestoreService.instance.fetchNearbyProducts(
        userLat: lat,
        userLng: lng,
      );

      if (mounted) {
        if (fromPullToRefresh) {
          HapticFeedback.selectionClick();
        }
        setState(() {
          _allProducts = products;
          _loading = false;
          _refreshing = false;
          _error = null;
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
          _refreshing = false;
        });
      }
    }
  }

  void _applyFilters() {
    setState(() {
      var list = _allProducts.where((product) {
        final productCategory = product.product.category.trim().isEmpty
            ? 'Other'
            : product.product.category.trim();

        final matchCategory =
            _selectedCategory == 'All' ||
            productCategory.toLowerCase() == _selectedCategory.toLowerCase();

        // Quick filter checks
        if (_quickFilter == 'verified' && !product.shop.verified) {
          return false;
        }

        if (_quickFilter == 'under500') {
          final price = double.tryParse(product.product.price) ?? 0;
          if (price > 500) return false;
        }

        return matchCategory;
      }).toList();

      if (_quickFilter == 'nearest') {
        list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      }

      _filtered = list;
    });
  }

  void _onCategoryChanged(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void _onQuickFilterTapped(String filterKey) {
    HapticFeedback.selectionClick();
    setState(() {
      _quickFilter = _quickFilter == filterKey ? 'all' : filterKey;
    });
    _applyFilters();
  }

  void _openSearchPage([String? query]) {
    HapticFeedback.lightImpact();
    Navigator.pushNamed(
      context,
      AppRoutes.search,
      arguments: query,
    );
  }

  Future<void> _onSearchSubmitted(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _openSearchPage();
      return;
    }
    await SearchHistoryStore.add(trimmed);
    if (mounted) {
      _openSearchPage(trimmed);
    }
  }

  void _clearSearch() {
    _searchController.clear();
  }

  void _clearFilters() {
    _searchController.clear();
    _quickFilter = 'all';
    _onCategoryChanged('All');
  }

  void _dismissKeyboard() {
    if (_searchFocusNode.hasFocus) {
      _searchFocusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDiscoveryMode = _selectedCategory == 'All';
    final gridDelegate = _getResponsiveGridDelegate(context);

    return GestureDetector(
      onTap: _dismissKeyboard,
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F9),
        body: RefreshIndicator(
          color: AppColorPalette.navy800,
          backgroundColor: AppColorPalette.surface,
          displacement: 72,
          strokeWidth: 2.5,
          onRefresh: () => _loadProducts(fromPullToRefresh: true),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    HomeHeader(
                      isRefreshing: _refreshing,
                      onRefresh: () => _loadProducts(fromPullToRefresh: true),
                      locationLabel: _locationLabel,
                      totalProductCount: _allProducts.isNotEmpty ? _allProducts.length : 36,
                    ),
                    Positioned(
                      bottom: -24,
                      left: 16,
                      right: 16,
                      child: HomeSearchBar(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        onQuerySubmitted: _onSearchSubmitted,
                        onClear: _clearSearch,
                        onTap: () => _openSearchPage(),
                      ),
                    ),
                  ],
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: 36),
              ),
              SliverToBoxAdapter(
                child: _RefreshDelight(isVisible: _refreshing),
              ),
              SliverToBoxAdapter(
                child: CategoryFilter(
                  categories: _categories,
                  selected: _selectedCategory,
                  onSelected: _onCategoryChanged,
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: 8),
              ),
              if (isDiscoveryMode)
                SliverToBoxAdapter(
                  child: HomeStaggerReveal(
                    baseDelay: const Duration(milliseconds: 40),
                    distance: 20,
                    child: HomeDiscoveryModules(
                      products: _filtered,
                      onCategorySelected: _onCategoryChanged,
                    ),
                  ),
                ),
              // Quick Filter Chips Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.sm,
                    AppSpacing.xl,
                    AppSpacing.xs,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        _QuickFilterBadge(
                          label: '⚡ Nearest (<3km)',
                          isActive: _quickFilter == 'nearest',
                          onTap: () => _onQuickFilterTapped('nearest'),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _QuickFilterBadge(
                          label: '🛡️ Verified Stores',
                          isActive: _quickFilter == 'verified',
                          onTap: () => _onQuickFilterTapped('verified'),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _QuickFilterBadge(
                          label: '🏷️ Under ₹500',
                          isActive: _quickFilter == 'under500',
                          onTap: () => _onQuickFilterTapped('under500'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: HomeStaggerReveal(
                  baseDelay: const Duration(milliseconds: 120),
                  distance: 14,
                  child: HomeResultsBar(
                    resultCount: _filtered.length,
                    selectedCategory: _selectedCategory,
                    hasSearchQuery: false,
                    onClearCategory: () => _onCategoryChanged('All'),
                    onClearSearch: _clearSearch,
                  ),
                ),
              ),
              if (_loading)
                _buildLoadingGrid(gridDelegate)
              else if (_error != null)
                _buildErrorState()
              else if (_filtered.isEmpty)
                _buildEmptyState()
              else
                _buildProductGrid(gridDelegate),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.mega),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingGrid(SliverGridDelegate gridDelegate) {
    return HomeLoadingExperience(gridDelegate: gridDelegate);
  }

  Widget _buildErrorState() {
    return HomeErrorStateView(
      message: _error ?? 'Failed to load products',
      onRetry: () => _loadProducts(),
    );
  }

  Widget _buildEmptyState() {
    return HomeEmptyStateView(
      hasSearchQuery: _searchController.text.trim().isNotEmpty,
      selectedCategory: _selectedCategory,
      onClearFilters: _clearFilters,
      onRefresh: () => _loadProducts(),
    );
  }

  Widget _buildProductGrid(SliverGridDelegate gridDelegate) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (_, index) => ProductCard(
            item: _filtered[index],
            index: index,
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.productDetail,
              arguments: _filtered[index],
            ),
          ),
          childCount: _filtered.length,
        ),
        gridDelegate: gridDelegate,
      ),
    );
  }
}

class _QuickFilterBadge extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _QuickFilterBadge({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppAnimations.fast,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: isActive ? AppColorPalette.navy800 : AppColorPalette.surface,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: isActive ? AppColorPalette.navy800 : AppColorPalette.line,
            width: 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColorPalette.navy800.withValues(alpha: 0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : AppShadows.none,
        ),
        child: Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: isActive ? Colors.white : AppColorPalette.inkSoft,
            fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _RefreshDelight extends StatelessWidget {
  final bool isVisible;

  const _RefreshDelight({required this.isVisible});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 360),
      switchInCurve: HomeMotion.entrance,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return SizeTransition(
          sizeFactor: animation,
          alignment: Alignment.topCenter,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: isVisible
          ? Container(
              key: const ValueKey('delight'),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              color: AppColorPalette.navy800,
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppColorPalette.mint,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Syncing live inventory with verified local stores...',
                    style: AppTypography.captionSmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
