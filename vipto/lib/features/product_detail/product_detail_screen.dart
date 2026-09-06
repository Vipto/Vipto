import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/vipto_widgets.dart';
import '../../models/product_with_shop.dart';
import '../../services/firestore_service.dart';
import '../../services/session_service.dart';
import '../../services/maps_service.dart';
import '../home/widgets/login_bottom_sheet.dart';
import 'widgets/product_detail_bottom_bar.dart';
import 'widgets/product_detail_hero.dart';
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

  ProductWithShop get _item => widget.product;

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
        setState(() {
          _requestSent = true;
          _requestLoading = false;
        });
        ViptoSnackbar.show(
          context,
          message: 'Request sent! The store will respond soon.',
          isSuccess: true,
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _requestLoading = false);
        ViptoSnackbar.show(
          context,
          message: 'Failed to send request. Try again.',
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

  @override
  Widget build(BuildContext context) {
    final shop = _item.shop;
    final product = _item.product;

    return Scaffold(
      backgroundColor: AppColorPalette.neutral50,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              ProductDetailHero(item: _item),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProductDetailSummary(
                        price: product.price,
                        description: product.description,
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      ProductStoreCard(shop: shop),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Store location',
                        style: AppTypography.title.copyWith(
                          color: AppColorPalette.textPrimary,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Tap the map to navigate to the store.',
                        style: AppTypography.caption.copyWith(
                          color: AppColorPalette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ProductMapPreview(
                        shop: shop,
                        distanceLabel: _item.distanceLabel,
                        onTap: _visitStore,
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: 120),
              ),
            ],
          ),
          const ProductDetailBackButton(),
        ],
      ),
      bottomNavigationBar: ProductDetailBottomBar(
        requestSent: _requestSent,
        requestLoading: _requestLoading,
        onCheckAvailability: _checkAvailability,
        onVisitStore: _visitStore,
      ),
    );
  }
}
