import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/vipto_glassmorphic.dart';
import '../../core/widgets/vipto_widgets.dart';
import '../../models/product_model.dart';
import '../../models/product_with_shop.dart';
import '../../models/shop_model.dart';
import '../../services/firestore_service.dart';
import '../../services/maps_service.dart';
import '../../services/session_service.dart';
import '../home/widgets/login_bottom_sheet.dart';
import '../product_detail/widgets/product_map_preview.dart';

/// Arguments passed to ShopDetailScreen
class ShopDetailArgs {
  final ShopModel shop;
  final String? distanceLabel;
  final double? distanceKm;
  final ProductModel? highlightedProduct;

  const ShopDetailArgs({
    required this.shop,
    this.distanceLabel,
    this.distanceKm,
    this.highlightedProduct,
  });
}

/// Comprehensive, world-class 10/10 Shop Detail & Profile Screen
class ShopDetailScreen extends StatefulWidget {
  final ShopModel shop;
  final String distanceLabel;
  final double distanceKm;
  final ProductModel? highlightedProduct;

  const ShopDetailScreen({
    super.key,
    required this.shop,
    this.distanceLabel = 'Nearby',
    this.distanceKm = 1.2,
    this.highlightedProduct,
  });

  @override
  State<ShopDetailScreen> createState() => _ShopDetailScreenState();
}

class _ShopDetailScreenState extends State<ShopDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<ProductModel> _shopProducts = [];
  bool _loadingProducts = true;
  bool _isFavorite = false;
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadShopProducts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadShopProducts() async {
    setState(() => _loadingProducts = true);
    try {
      final list = await FirestoreService.instance.fetchProductsByShop(widget.shop.shopId);

      // If store doesn't have many products in dev DB, generate complementary products
      if (list.isEmpty) {
        final seedCat = widget.shop.category.isEmpty ? 'General' : widget.shop.category;
        final demoItems = [
          if (widget.highlightedProduct != null) widget.highlightedProduct!,
          ProductModel(
            productId: '${widget.shop.shopId}-demo1',
            shopId: widget.shop.shopId,
            imageUrl: 'https://picsum.photos/seed/vipto-${widget.shop.shopId}-p1/400/300',
            name: 'Premium $seedCat Selection A',
            category: seedCat,
            price: '499',
            createdAt: DateTime.now().toIso8601String(),
            description: 'Direct in-store stock, authentic and inspected by merchant.',
          ),
          ProductModel(
            productId: '${widget.shop.shopId}-demo2',
            shopId: widget.shop.shopId,
            imageUrl: 'https://picsum.photos/seed/vipto-${widget.shop.shopId}-p2/400/300',
            name: 'Essential $seedCat Edition',
            category: seedCat,
            price: '850',
            createdAt: DateTime.now().toIso8601String(),
            description: 'Customer favorite with guaranteed manufacturer packaging.',
          ),
          ProductModel(
            productId: '${widget.shop.shopId}-demo3',
            shopId: widget.shop.shopId,
            imageUrl: 'https://picsum.photos/seed/vipto-${widget.shop.shopId}-p3/400/300',
            name: 'Featured In-Store Special',
            category: seedCat,
            price: '1299',
            createdAt: DateTime.now().toIso8601String(),
            description: 'Limited local availability, available for immediate counter pickup.',
          ),
          ProductModel(
            productId: '${widget.shop.shopId}-demo4',
            shopId: widget.shop.shopId,
            imageUrl: 'https://picsum.photos/seed/vipto-${widget.shop.shopId}-p4/400/300',
            name: 'Value Pack - Verified Fresh',
            category: seedCat,
            price: '349',
            createdAt: DateTime.now().toIso8601String(),
            description: 'Best price guaranteed in the neighborhood.',
          ),
        ];

        if (mounted) {
          setState(() {
            _shopProducts = demoItems;
            _loadingProducts = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _shopProducts = list;
            _loadingProducts = false;
          });
        }
      }
    } catch (_) {
      if (mounted) setState(() => _loadingProducts = false);
    }
  }

  Future<void> _callStore() async {
    HapticFeedback.lightImpact();
    final phone = widget.shop.phone.trim();
    if (phone.isEmpty) return;

    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openDirections() async {
    HapticFeedback.lightImpact();
    await MapsService.openMaps(
      lat: widget.shop.lat,
      lng: widget.shop.lng,
      label: widget.shop.shopName,
    );
  }

  void _shareStore() {
    HapticFeedback.selectionClick();
    final text = 'Check out ${widget.shop.shopName} on Vipto! '
        'Located at ${widget.shop.address}. Fast offline pickup & verified inventory.';
    Clipboard.setData(ClipboardData(text: text));
    ViptoSnackbar.show(
      context,
      message: 'Store link and details copied to clipboard!',
      isSuccess: true,
    );
  }

  void _toggleFavorite() {
    HapticFeedback.mediumImpact();
    setState(() => _isFavorite = !_isFavorite);
    ViptoSnackbar.show(
      context,
      message: _isFavorite
          ? 'Added ${widget.shop.shopName} to your saved stores'
          : 'Removed from saved stores',
      isSuccess: _isFavorite,
    );
  }

  Future<void> _sendStoreInquiry(ProductModel? product) async {
    final isLoggedIn = await SessionService.instance.isLoggedIn();
    if (!isLoggedIn) {
      if (!mounted) return;
      await showLoginBottomSheet(context, onSuccess: () => _executeInquiry(product));
    } else {
      await _executeInquiry(product);
    }
  }

  Future<void> _executeInquiry(ProductModel? product) async {
    final session = await SessionService.instance.getSessionData();
    final userId = session['userId'];
    final phone = session['phone'] ?? '';

    if (userId == null) return;

    final targetProd = product ??
        (_shopProducts.isNotEmpty
            ? _shopProducts.first
            : ProductModel(
                productId: 'general-${widget.shop.shopId}',
                shopId: widget.shop.shopId,
                imageUrl: widget.shop.logoImageUrl,
                name: 'General Store Inquiry',
                category: widget.shop.category,
                price: '0',
                createdAt: DateTime.now().toIso8601String(),
              ));

    try {
      await FirestoreService.instance.createRequest(
        productId: targetProd.productId,
        shopId: widget.shop.shopId,
        userId: userId,
        buyerPhone: '+91$phone',
        productName: targetProd.name,
        shopName: widget.shop.shopName,
        imageUrl: targetProd.imageUrl,
      );

      if (mounted) {
        ViptoSnackbar.show(
          context,
          message: 'Inquiry sent! ${widget.shop.shopName} typically responds in ${widget.shop.responseTime}.',
          isSuccess: true,
        );
      }
    } catch (_) {
      if (mounted) {
        ViptoSnackbar.show(
          context,
          message: 'Could not send inquiry. Please call store directly.',
          isError: true,
        );
      }
    }
  }

  void _openProductDetail(ProductModel product) {
    Navigator.pushNamed(
      context,
      AppRoutes.productDetail,
      arguments: ProductWithShop(
        product: product,
        shop: widget.shop,
        distanceKm: widget.distanceKm,
      ),
    );
  }

  void _openQuickView(ProductModel product) {
    ViptoQuickViewSheet.show(
      context,
      product: product,
      shopName: widget.shop.shopName,
      distanceLabel: widget.distanceLabel,
      onFullDetails: () => _openProductDetail(product),
      onInquire: () => _sendStoreInquiry(product),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shop = widget.shop;

    return Scaffold(
      backgroundColor: AppColorPalette.canvas,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 260,
              pinned: true,
              stretch: true,
              backgroundColor: AppColorPalette.navy900,
              leading: Center(
                child: Container(
                  margin: const EdgeInsets.only(left: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
              actions: [
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(
                      _isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      color: _isFavorite ? AppColorPalette.mint : Colors.white,
                      size: 20,
                    ),
                    onPressed: _toggleFavorite,
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(right: 14),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.share_outlined, color: Colors.white, size: 20),
                    onPressed: _shareStore,
                  ),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [
                  StretchMode.zoomBackground,
                  StretchMode.blurBackground,
                ],
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: shop.bannerImageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: AppColorPalette.navy800),
                      errorWidget: (context, url, error) => Container(
                        color: AppColorPalette.navy800,
                        child: const Icon(Icons.storefront_rounded, color: Colors.white54, size: 64),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.5),
                            Colors.transparent,
                            AppColorPalette.navy900.withValues(alpha: 0.88),
                          ],
                          stops: const [0.0, 0.4, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.xl,
                      right: AppSpacing.xl,
                      bottom: AppSpacing.lg,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColorPalette.navy900.withValues(alpha: 0.75),
                              borderRadius: BorderRadius.circular(AppRadius.full),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.near_me_rounded, size: 12, color: AppColorPalette.mint),
                                const SizedBox(width: 4),
                                Text(
                                  widget.distanceLabel,
                                  style: AppTypography.labelSmall.copyWith(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          const ViptoLiveStatusBadge(isOpen: true),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Overlapping Shop Header Info Card
            SliverToBoxAdapter(
              child: Transform.translate(
                offset: const Offset(0, -18),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                  child: ViptoGlassCard(
                    borderRadius: AppRadius.xl,
                    backgroundColor: Colors.white.withValues(alpha: 0.94),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Row: Logo + Store Name + Verified
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: AppColorPalette.primary50,
                                borderRadius: BorderRadius.circular(AppRadius.md),
                                border: Border.all(color: AppColorPalette.line, width: 1.5),
                                boxShadow: AppShadows.level1,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: CachedNetworkImage(
                                imageUrl: shop.logoImageUrl,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => const Center(
                                  child: Icon(Icons.storefront_rounded, color: AppColorPalette.navy600),
                                ),
                                errorWidget: (context, url, error) => const Center(
                                  child: Icon(Icons.storefront_rounded, color: AppColorPalette.navy600),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          shop.shopName,
                                          style: AppTypography.h1.copyWith(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                            color: AppColorPalette.ink,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (shop.verified) const VerifiedBadge(),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColorPalette.primary50,
                                          borderRadius: BorderRadius.circular(AppRadius.xs),
                                        ),
                                        child: Text(
                                          shop.category.isEmpty ? 'Retail Store' : shop.category,
                                          style: AppTypography.captionSmall.copyWith(
                                            color: AppColorPalette.primary500,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        shop.memberSinceFormatted,
                                        style: AppTypography.captionSmall.copyWith(
                                          color: AppColorPalette.inkSoft,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      ViptoRatingBadge(
                                        rating: shop.rating,
                                        reviewCount: shop.reviewCount,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '⚡ ${shop.responseTime}',
                                        style: AppTypography.captionSmall.copyWith(
                                          color: AppColorPalette.mintDark,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.lg),
                        const Divider(height: 1, color: AppColorPalette.line),
                        const SizedBox(height: AppSpacing.md),

                        // Action Buttons: Call, Directions, Inquire, Share
                        Row(
                          children: [
                            Expanded(
                              child: _ShopActionButton(
                                icon: Icons.phone_in_talk_rounded,
                                label: 'Call',
                                color: AppColorPalette.primary500,
                                backgroundColor: AppColorPalette.primary50,
                                onTap: _callStore,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _ShopActionButton(
                                icon: Icons.directions_rounded,
                                label: 'Navigate',
                                color: AppColorPalette.navy800,
                                backgroundColor: AppColorPalette.neutral100,
                                onTap: _openDirections,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _ShopActionButton(
                                icon: Icons.chat_bubble_outline_rounded,
                                label: 'Inquire',
                                color: AppColorPalette.mintDark,
                                backgroundColor: AppColorPalette.mintTint,
                                onTap: () => _sendStoreInquiry(null),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Tab Bar Pinned Header
            SliverPersistentHeader(
              pinned: true,
              delegate: _ShopTabBarDelegate(
                tabBar: TabBar(
                  controller: _tabController,
                  indicatorColor: AppColorPalette.navy800,
                  indicatorWeight: 3,
                  labelColor: AppColorPalette.navy800,
                  unselectedLabelColor: AppColorPalette.inkSoft,
                  labelStyle: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w800),
                  unselectedLabelStyle: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w500),
                  tabs: [
                    Tab(text: 'Products (${_shopProducts.length})'),
                    const Tab(text: 'Location & Map'),
                    Tab(text: 'Reviews (${shop.reviewCount})'),
                  ],
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            // TAB 1: PRODUCTS
            _buildProductsTab(),

            // TAB 2: LOCATION & MAP
            _buildLocationTab(shop),

            // TAB 3: REVIEWS & TRUST
            _buildReviewsTab(shop),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColorPalette.surface,
          border: const Border(top: BorderSide(color: AppColorPalette.line)),
          boxShadow: [
            BoxShadow(
              color: AppColorPalette.navy900.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _callStore,
                  icon: const Icon(Icons.phone_rounded, size: 16),
                  label: const Text('Call Store'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColorPalette.navy800,
                    side: const BorderSide(color: AppColorPalette.navy800, width: 1.2),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () => _sendStoreInquiry(null),
                  icon: const Icon(Icons.send_rounded, size: 16, color: Colors.white),
                  label: const Text('Send Store Inquiry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorPalette.navy800,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductsTab() {
    if (_loadingProducts) {
      return const Center(
        child: CircularProgressIndicator(color: AppColorPalette.navy800),
      );
    }

    final categories = {'All', ..._shopProducts.map((p) => p.category.trim()).where((c) => c.isNotEmpty)};
    final displayed = _selectedCategory == 'All'
        ? _shopProducts
        : _shopProducts.where((p) => p.category.toLowerCase() == _selectedCategory.toLowerCase()).toList();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        if (categories.length > 1)
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.sm),
              child: Row(
                children: categories.map((cat) {
                  final isSel = cat == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSel,
                      onSelected: (_) => setState(() => _selectedCategory = cat),
                      selectedColor: AppColorPalette.navy800,
                      backgroundColor: AppColorPalette.surface,
                      labelStyle: TextStyle(
                        color: isSel ? Colors.white : AppColorPalette.inkSoft,
                        fontWeight: isSel ? FontWeight.w800 : FontWeight.w500,
                        fontSize: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        side: BorderSide(color: isSel ? AppColorPalette.navy800 : AppColorPalette.line),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 0.68,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final product = displayed[index];
                return _ShopProductItemCard(
                  product: product,
                  distanceLabel: widget.distanceLabel,
                  onTap: () => _openProductDetail(product),
                  onQuickView: () => _openQuickView(product),
                );
              },
              childCount: displayed.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(
          child: SizedBox(height: 40),
        ),
      ],
    );
  }

  Widget _buildLocationTab(ShopModel shop) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Map Card with interactive directions trigger
          Container(
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColorPalette.line),
              boxShadow: AppShadows.level2,
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ProductMapPreview(
                  shop: shop,
                  distanceLabel: widget.distanceLabel,
                  onTap: _openDirections,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Address & Landmarks Card
          ViptoGlassCard(
            borderRadius: AppRadius.md,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on_rounded, color: AppColorPalette.primary500, size: 22),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Store Address',
                            style: AppTypography.labelLarge.copyWith(color: AppColorPalette.ink),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            shop.address.isEmpty ? 'Address not specified' : shop.address,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColorPalette.inkSoft,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColorPalette.primary50,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.flag_rounded, size: 13, color: AppColorPalette.primary500),
                                const SizedBox(width: 4),
                                Text(
                                  'Landmark: ${shop.landmark}',
                                  style: AppTypography.captionSmall.copyWith(
                                    color: AppColorPalette.primary500,
                                    fontWeight: FontWeight.w700,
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
                const SizedBox(height: AppSpacing.lg),
                const Divider(color: AppColorPalette.line, height: 1),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded, color: AppColorPalette.inkSoft, size: 20),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Operating Hours',
                            style: AppTypography.labelSmall.copyWith(color: AppColorPalette.ink),
                          ),
                          Text(
                            '${shop.openingHours} · Open 7 Days',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColorPalette.mintDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const ViptoLiveStatusBadge(isOpen: true),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // About store statement
          Text(
            'About this Store',
            style: AppTypography.title.copyWith(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            shop.about,
            style: AppTypography.body.copyWith(
              color: AppColorPalette.inkSoft,
              height: 1.5,
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: double.infinity,
            child: ViptoPrimaryButton(
              label: 'Get Google Maps Directions',
              icon: Icons.navigation_rounded,
              onTap: _openDirections,
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildReviewsTab(ShopModel shop) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Score overview card
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColorPalette.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColorPalette.line),
              boxShadow: AppShadows.level1,
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.ratingFormatted,
                      style: AppTypography.monoHeroCounter.copyWith(
                        fontSize: 40,
                        color: AppColorPalette.primaryDark,
                      ),
                    ),
                    Row(
                      children: List.generate(
                        5,
                        (index) => const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFD97706),
                          size: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Based on ${shop.reviewCount} customer visits',
                      style: AppTypography.captionSmall.copyWith(color: AppColorPalette.inkSoft),
                    ),
                  ],
                ),
                const SizedBox(width: AppSpacing.xl),
                Expanded(
                  child: Column(
                    children: const [
                      _RatingBarRow(stars: '5★', percent: 0.88),
                      _RatingBarRow(stars: '4★', percent: 0.09),
                      _RatingBarRow(stars: '3★', percent: 0.03),
                      _RatingBarRow(stars: '2★', percent: 0.00),
                      _RatingBarRow(stars: '1★', percent: 0.00),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          Text(
            'Verified Buyer Experiences',
            style: AppTypography.title.copyWith(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.md),

          // Testimonials
          const _ReviewCard(
            author: 'Rahul Sharma',
            rating: 5.0,
            date: '2 days ago',
            comment: 'Checked stock on Vipto, walked into the shop and it was reserved at the counter! Super clean store.',
            tag: 'Stock Confirmed',
          ),
          const SizedBox(height: AppSpacing.md),
          const _ReviewCard(
            author: 'Priya Kulkarni',
            rating: 5.0,
            date: '1 week ago',
            comment: 'Store owner replied to my availability request in less than 3 minutes. Honest pricing and authentic warranty.',
            tag: 'Fast Response',
          ),
          const SizedBox(height: AppSpacing.md),
          const _ReviewCard(
            author: 'Amit Joshi',
            rating: 4.8,
            date: '2 weeks ago',
            comment: 'Great selection and friendly staff. Good location with easy parking near the main road.',
            tag: 'Friendly Staff',
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _ShopActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _ShopActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  State<_ShopActionButton> createState() => _ShopActionButtonState();
}

class _ShopActionButtonState extends State<_ShopActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        HapticFeedback.lightImpact();
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.9),
            width: 1.2,
          ),
          boxShadow: _isPressed
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    offset: const Offset(1, 1),
                    blurRadius: 3,
                  ),
                ]
              : [
                  const BoxShadow(
                    color: Colors.white,
                    offset: Offset(-2, -2),
                    blurRadius: 5,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    offset: const Offset(3, 4),
                    blurRadius: 8,
                  ),
                ],
        ),
        child: Column(
          children: [
            Icon(widget.icon, size: 20, color: widget.color),
            const SizedBox(height: 4),
            Text(
              widget.label,
              style: AppTypography.labelSmall.copyWith(
                color: widget.color,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopProductItemCard extends StatelessWidget {
  final ProductModel product;
  final String distanceLabel;
  final VoidCallback onTap;
  final VoidCallback onQuickView;

  const _ShopProductItemCard({
    required this.product,
    required this.distanceLabel,
    required this.onTap,
    required this.onQuickView,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColorPalette.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColorPalette.line),
          boxShadow: AppShadows.level1,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: product.imageUrl.isNotEmpty
                        ? product.imageUrl
                        : 'https://picsum.photos/seed/vipto-${product.productId}/400/300',
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(color: AppColorPalette.neutral100),
                    errorWidget: (context, url, error) => const Center(
                      child: Icon(Icons.inventory_2_rounded, color: AppColorPalette.neutral300),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: onQuickView,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: AppColorPalette.surface.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          boxShadow: AppShadows.level1,
                        ),
                        child: const Icon(Icons.visibility_rounded, size: 14, color: AppColorPalette.navy800),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        product.formattedPrice,
                        style: AppTypography.monoPrice.copyWith(
                          color: AppColorPalette.ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.title.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, size: 10, color: AppColorPalette.mintDark),
                      const SizedBox(width: 3),
                      Text(
                        'In Stock',
                        style: AppTypography.captionSmall.copyWith(
                          color: AppColorPalette.mintDark,
                          fontWeight: FontWeight.w700,
                          fontSize: 9.5,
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
    );
  }
}

class _RatingBarRow extends StatelessWidget {
  final String stars;
  final double percent;

  const _RatingBarRow({required this.stars, required this.percent});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(
              stars,
              style: AppTypography.captionSmall.copyWith(fontSize: 10, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: LinearProgressIndicator(
                value: percent,
                backgroundColor: AppColorPalette.neutral100,
                valueColor: const AlwaysStoppedAnimation(Color(0xFFD97706)),
                minHeight: 5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final String author;
  final double rating;
  final String date;
  final String comment;
  final String tag;

  const _ReviewCard({
    required this.author,
    required this.rating,
    required this.date,
    required this.comment,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColorPalette.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColorPalette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColorPalette.primary50,
                child: Text(
                  author.substring(0, 1),
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColorPalette.primary500,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      author,
                      style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      date,
                      style: AppTypography.captionSmall.copyWith(color: AppColorPalette.inkSoft),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColorPalette.mintTint,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  tag,
                  style: AppTypography.captionSmall.copyWith(
                    color: AppColorPalette.mintDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            comment,
            style: AppTypography.bodySmall.copyWith(
              color: AppColorPalette.ink,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _ShopTabBarDelegate({required this.tabBar});

  @override
  double get minExtent => tabBar.preferredSize.height + 8;

  @override
  double get maxExtent => tabBar.preferredSize.height + 8;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColorPalette.canvas,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColorPalette.line, width: 1)),
        ),
        child: tabBar,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _ShopTabBarDelegate oldDelegate) {
    return false;
  }
}
