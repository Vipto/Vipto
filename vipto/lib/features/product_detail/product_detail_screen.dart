import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/vipto_widgets.dart';
import '../../models/product_with_shop.dart';
import '../../services/firestore_service.dart';
import '../../services/session_service.dart';
import '../../services/maps_service.dart';
import '../home/widgets/login_bottom_sheet.dart';
import 'widgets/product_detail_bottom_bar.dart';
import 'widgets/product_detail_hero.dart';
import 'widgets/product_detail_metadata.dart';
import 'widgets/product_map_preview.dart';
import 'widgets/product_store_card.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductWithShop product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _requestSent = false;
  bool _requestLoading = false;
  bool _isFavorite = false;
  List<ProductWithShop> _relatedProducts = [];

  ProductWithShop get _item => widget.product;

  @override
  void initState() {
    super.initState();
    _loadRelatedProducts();
  }

  Future<void> _loadRelatedProducts() async {
    try {
      final list = await FirestoreService.instance.fetchProductsByShop(_item.shop.shopId);
      final filtered = list.where((p) => p.productId != _item.product.productId).toList();

      if (mounted) {
        setState(() {
          _relatedProducts = filtered
              .map(
                (p) => ProductWithShop(
                  product: p,
                  shop: _item.shop,
                  distanceKm: _item.distanceKm,
                ),
              )
              .toList();
        });
      }
    } catch (_) {
      // Non-critical, ignore
    }
  }

  Future<void> _checkAvailability() async {
    final isLoggedIn = await SessionService.instance.isLoggedIn();

    if (!isLoggedIn) {
      if (!mounted) return;
      await showLoginBottomSheet(context, onSuccess: _sendRequest);
    } else {
      await _sendRequest();
    }
  }

  Future<void> _sendRequest() async {
    final session = await SessionService.instance.getSessionData();
    final userId = session['userId'];
    final phone = session['phone'] ?? '';

    if (userId == null) return;

    setState(() => _requestLoading = true);

    try {
      await FirestoreService.instance.createRequest(
        productId: _item.product.productId,
        shopId: _item.shop.shopId,
        userId: userId,
        buyerPhone: '+91$phone',
        productName: _item.product.name,
        shopName: _item.shop.shopName,
        imageUrl: _item.product.imageUrl,
      );

      if (mounted) {
        HapticFeedback.heavyImpact();
        setState(() {
          _requestSent = true;
          _requestLoading = false;
        });
        ViptoSnackbar.show(
          context,
          message: 'Request sent to ${_item.shop.shopName}! Check My Requests for live updates.',
          isSuccess: true,
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _requestLoading = false);
        ViptoSnackbar.show(
          context,
          message: 'Failed to send request. Try again or call store directly.',
          isError: true,
        );
      }
    }
  }

  Future<void> _visitStore() async {
    await MapsService.openMaps(
      lat: _item.shop.lat,
      lng: _item.shop.lng,
      label: _item.shop.shopName,
    );
  }

  void _onRelatedProductTap(ProductWithShop newItem) {
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.productDetail,
      arguments: newItem,
    );
  }

  @override
  Widget build(BuildContext context) {
    final shop = _item.shop;
    final product = _item.product;

    return Scaffold(
      backgroundColor: AppColorPalette.canvas,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          ProductDetailHero(
            item: _item,
            isFavorite: _isFavorite,
            onFavoriteToggle: () {
              HapticFeedback.mediumImpact();
              setState(() => _isFavorite = !_isFavorite);
              ViptoSnackbar.show(
                context,
                message: _isFavorite
                    ? 'Saved ${product.name} to your favorites'
                    : 'Removed from favorites',
                isSuccess: _isFavorite,
              );
            },
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Rich product metadata & pricing
                  ProductDetailMetadata(
                    product: product,
                    distanceLabel: _item.distanceLabel,
                  ),

                  const SizedBox(height: AppSpacing.xxl),

                  // Prominent Shop Summary Card with Link to Full Shop Detail
                  Text(
                    'Sold By Verified Merchant',
                    style: AppTypography.title.copyWith(
                      color: AppColorPalette.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ProductStoreCard(
                    shop: shop,
                    distanceLabel: _item.distanceLabel,
                    product: product,
                  ),

                  const SizedBox(height: AppSpacing.xxl),

                  // Related products from this shop or category
                  if (_relatedProducts.isNotEmpty) ...[
                    ProductRelatedCarousel(
                      relatedItems: _relatedProducts,
                      onItemTap: _onRelatedProductTap,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                  ],

                  // Ratings and Customer In-Store Experience
                  ProductReviewsSection(
                    rating: shop.rating,
                    reviewCount: shop.reviewCount,
                  ),

                  const SizedBox(height: AppSpacing.xxl),

                  // Store Location & Navigation Card
                  Text(
                    'Store Location & Directions',
                    style: AppTypography.title.copyWith(
                      color: AppColorPalette.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Tap the map to launch live GPS turn-by-turn navigation.',
                    style: AppTypography.caption.copyWith(
                      color: AppColorPalette.inkSoft,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ProductMapPreview(
                    shop: shop,
                    distanceLabel: _item.distanceLabel,
                    onTap: _visitStore,
                  ),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ProductDetailBottomBar(
        requestSent: _requestSent,
        requestLoading: _requestLoading,
        onCheckAvailability: _checkAvailability,
        onVisitStore: _visitStore,
        onReserveForPickup: () {
          HapticFeedback.lightImpact();
          Navigator.pushNamed(
            context,
            AppRoutes.cartReservation,
            arguments: _item,
          );
        },
      ),
    );
  }
}
