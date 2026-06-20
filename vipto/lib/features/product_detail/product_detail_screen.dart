import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/vipto_widgets.dart';
import '../../models/product_with_shop.dart';
import '../../services/firestore_service.dart';
import '../../services/session_service.dart';
import '../../services/maps_service.dart';
import '../home/widgets/login_bottom_sheet.dart';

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
        ViptoSnackbar.show(context, message: 'Request sent! The store will respond soon.', isSuccess: true);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _requestLoading = false);
        ViptoSnackbar.show(context, message: 'Failed to send request. Try again.', isError: true);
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
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // ── Hero Image AppBar ─────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: AppColors.vBlue,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back_rounded, color: AppColors.vText, size: 18),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: product.imageUrl.isNotEmpty
                  ? ViptoImage(
                      url: product.imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      borderRadius: 0,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: AppColors.vSlate,
                      child: const Icon(
                          Icons.inventory_2_rounded, size: 64, color: AppColors.vBorderLight),
                    ),
            ),
          ),

          // ── Details ───────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category + Price row
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.vBluePale,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          product.category,
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.vBlue),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '₹${product.price}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.vBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Product name
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.vText,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Distance
                  Row(
                    children: [
                      const Icon(Icons.near_me_rounded, size: 13, color: AppColors.vSub),
                      const SizedBox(width: 4),
                      Text(_item.distanceLabel,
                          style: const TextStyle(fontSize: 12, color: AppColors.vSub)),
                    ],
                  ),

                  const SizedBox(height: 20),
                  const Divider(color: AppColors.vBorderLight, height: 1),
                  const SizedBox(height: 20),

                  // ── Store Card ─────────────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.vGray,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.vBorderLight, width: 0.8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Store Details',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.vText),
                            ),
                            const SizedBox(width: 8),
                            if (shop.verified) const VerifiedBadge(),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _StoreInfoRow(
                          icon: Icons.store_rounded,
                          label: shop.shopName,
                        ),
                        const SizedBox(height: 8),
                        _StoreInfoRow(
                          icon: Icons.location_on_rounded,
                          label: shop.address,
                        ),
                        const SizedBox(height: 8),
                        _StoreInfoRow(
                          icon: Icons.phone_rounded,
                          label: shop.phone,
                        ),
                        const SizedBox(height: 8),
                        _StoreInfoRow(
                          icon: Icons.category_rounded,
                          label: shop.category,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Map Placeholder ────────────────────────────────────────
                  GestureDetector(
                    onTap: _visitStore,
                    child: Container(
                      height: 110,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.vSlate,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.vBorderLight, width: 0.8),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.map_rounded, size: 32, color: AppColors.vSub),
                                const SizedBox(height: 6),
                                Text(
                                  shop.address.isNotEmpty ? shop.address : 'Tap to open map',
                                  style: const TextStyle(fontSize: 11, color: AppColors.vSub),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            bottom: 10,
                            right: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.vBlue,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Open Maps',
                                style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Action Buttons ─────────────────────────────────────────
                  ViptoPrimaryButton(
                    label: 'Visit Store',
                    icon: Icons.directions_rounded,
                    onTap: _visitStore,
                  ),
                  const SizedBox(height: 10),

                  if (_requestSent)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.vGreenLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_rounded, color: AppColors.vGreen, size: 16),
                          SizedBox(width: 8),
                          Text(
                            'Request sent — store will respond!',
                            style: TextStyle(
                                color: AppColors.vGreenDark,
                                fontWeight: FontWeight.w600,
                                fontSize: 13),
                          ),
                        ],
                      ),
                    )
                  else
                    ViptoSecondaryButton(
                      label: _requestLoading ? 'Sending...' : 'Check Availability',
                      icon: Icons.help_outline_rounded,
                      borderColor: AppColors.vBlue,
                      onTap: _requestLoading ? null : _checkAvailability,
                    ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StoreInfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.vSub),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.vText),
          ),
        ),
      ],
    );
  }
}
