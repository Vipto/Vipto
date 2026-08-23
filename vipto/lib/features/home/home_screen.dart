import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/tokens.dart';
import '../../core/routes/app_routes.dart';
import '../../models/product_with_shop.dart';
import '../../services/firestore_service.dart';
import '../../services/location_service.dart';
import 'widgets/category_filter.dart';
import 'widgets/home_discovery_modules.dart';
import 'widgets/home_header.dart';
import 'widgets/home_motion.dart';
import 'widgets/home_pinned_header.dart';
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
  bool _searchFocused = false;
  String? _error;
  String _selectedCategory = 'All';
  String _locationLabel = 'Discovering near you';

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  static final List<String> _categories = kHomeCategories
      .map((item) => item.label)
      .toList();

  static const SliverGridDelegate _gridDelegate =
      SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.62,
      );

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_applyFilters);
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
          ? 'Showing products near Pune'
          : 'Showing products near you';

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
    final query = _searchController.text.trim().toLowerCase();

    setState(() {
      _filtered = _allProducts.where((product) {
        final productCategory = product.product.category.trim().isEmpty
            ? 'Other'
            : product.product.category.trim();

        final matchCategory =
            _selectedCategory == 'All' ||
            productCategory.toLowerCase() == _selectedCategory.toLowerCase();

        final matchSearch =
            query.isEmpty ||
            product.product.name.toLowerCase().contains(query) ||
            product.shop.shopName.toLowerCase().contains(query) ||
            productCategory.toLowerCase().contains(query);

        return matchCategory && matchSearch;
      }).toList();
    });
  }

  void _onCategoryChanged(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  Future<void> _onSearchSubmitted(String query) async {
    await SearchHistoryStore.add(query);
    setState(() => _searchFocused = false);
    _applyFilters();
  }

  Future<void> _onRecentSearchSelected(String query) async {
    _searchController.text = query;
    _searchController.selection = TextSelection.collapsed(offset: query.length);
    await _onSearchSubmitted(query);
  }

  void _clearSearch() {
    _searchController.clear();
    _applyFilters();
  }

  void _clearFilters() {
    _searchController.clear();
    _onCategoryChanged('All');
  }

  void _dismissKeyboard() {
    if (_searchFocusNode.hasFocus) {
      _searchFocusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasSearchQuery = _searchController.text.trim().isNotEmpty;

    return GestureDetector(
      onTap: _dismissKeyboard,
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        backgroundColor: AppColorPalette.neutral50,
        body: RefreshIndicator(
          color: AppColorPalette.primary500,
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
                child: HomeHeader(
                  isRefreshing: _refreshing,
                  onRefresh: () => _loadProducts(fromPullToRefresh: true),
                  locationLabel: _locationLabel,
                ),
              ),
              SliverToBoxAdapter(
                child: _RefreshDelight(isVisible: _refreshing),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: HomePinnedHeaderDelegate(
                  searchController: _searchController,
                  searchFocusNode: _searchFocusNode,
                  categories: _categories,
                  selectedCategory: _selectedCategory,
                  onCategorySelected: _onCategoryChanged,
                  onSearchSubmitted: _onSearchSubmitted,
                  onSearchClear: _clearSearch,
                  onSearchFocusChanged: (focused) {
                    setState(() => _searchFocused = focused);
                  },
                ),
              ),
              if (_searchFocused)
                SliverToBoxAdapter(
                  child: HomeStaggerReveal(
                    baseDelay: const Duration(milliseconds: 20),
                    distance: 10,
                    child: HomeRecentSearchesSection(
                      onSelect: _onRecentSearchSelected,
                      onHistoryChanged: () => setState(() {}),
                    ),
                  ),
                ),
              if (_loading)
                _buildLoadingGrid()
              else if (_error != null)
                _buildErrorState()
              else if (_filtered.isEmpty)
                _buildEmptyState()
              else ...[
                SliverToBoxAdapter(
                  child: HomeStaggerReveal(
                    baseDelay: const Duration(milliseconds: 40),
                    distance: 20,
                    child: HomeDiscoveryModules(products: _filtered),
                  ),
                ),
                SliverToBoxAdapter(
                  child: HomeStaggerReveal(
                    baseDelay: const Duration(milliseconds: 120),
                    distance: 14,
                    child: HomeResultsBar(
                      resultCount: _filtered.length,
                      selectedCategory: _selectedCategory,
                      hasSearchQuery: hasSearchQuery,
                      onClearCategory: () => _onCategoryChanged('All'),
                      onClearSearch: _clearSearch,
                    ),
                  ),
                ),
                _buildProductGrid(),
              ],
              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.mega),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingGrid() {
    return const HomeLoadingExperience(gridDelegate: _gridDelegate);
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

  Widget _buildProductGrid() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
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
        gridDelegate: _gridDelegate,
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
          axisAlignment: -1,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: isVisible
          ? const Padding(
              key: ValueKey('refreshing'),
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                0,
              ),
              child: _RefreshStatusPill(),
            )
          : const SizedBox.shrink(key: ValueKey('idle')),
    );
  }
}

class _RefreshStatusPill extends StatefulWidget {
  const _RefreshStatusPill();

  @override
  State<_RefreshStatusPill> createState() => _RefreshStatusPillState();
}

class _RefreshStatusPillState extends State<_RefreshStatusPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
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
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColorPalette.surface,
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(color: AppColorPalette.neutral200),
            boxShadow: [
              BoxShadow(
                color: AppColorPalette.success500.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.rotate(
                angle: _controller.value * 6.28318,
                child: const Icon(
                  Icons.sync_rounded,
                  size: 17,
                  color: AppColorPalette.success500,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Refreshing nearby shelves',
                style: AppTypography.label.copyWith(
                  color: AppColorPalette.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: AppColorPalette.success500,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColorPalette.success500.withValues(
                        alpha: 0.28 + (_controller.value * 0.28),
                      ),
                      blurRadius: 8 + (_controller.value * 8),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
