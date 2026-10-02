import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vipto_seller/core/constants/app_constants.dart';
import 'package:vipto_seller/core/widgets/vipto_widgets.dart';
import 'package:vipto_seller/core/services/seller_profile_service.dart';
import 'package:vipto_seller/features/onboarding/presentation/widgets/onboarding_bottom_sheet.dart';
import 'package:vipto_seller/features/home/presentation/widgets/home_header.dart';
import 'package:vipto_seller/features/home/presentation/widgets/summary_metrics_grid.dart';
import 'package:vipto_seller/features/home/presentation/widgets/store_demand_card.dart';
import 'package:vipto_seller/features/home/presentation/widgets/recent_inquiries_card.dart';
import 'package:vipto_seller/features/home/presentation/widgets/home_all_products_card.dart';
import 'package:vipto_seller/features/upload/presentation/screens/product_details_screen.dart';

class HomeScreen extends StatefulWidget {
  final String phone;
  final VoidCallback? onNavigateToProducts;
  final VoidCallback? onNavigateToInquiries;

  const HomeScreen({
    super.key,
    required this.phone,
    this.onNavigateToProducts,
    this.onNavigateToInquiries,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  String _storeName = 'Your Store';
  String _productCount = '0';
  String _requestCount = '0';
  String _reachCount = '0';

  String get _effectivePhone {
    if (widget.phone.trim().isNotEmpty &&
        widget.phone.trim() != 'guest' &&
        widget.phone.trim() != '+91') {
      return widget.phone.trim();
    }
    final cached = SellerProfileService.currentProfile.phone.trim();
    if (cached.isNotEmpty && cached != 'guest' && cached != '+91') {
      return cached;
    }
    return '';
  }

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.phone != widget.phone) {
      _loadUser();
    }
  }

  Future<void> _loadUser() async {
    try {
      final profile = await SellerProfileService.getProfile();
      final effectivePhone = _effectivePhone.isNotEmpty ? _effectivePhone : profile.phone;

      if (profile.storeName.isNotEmpty) {
        _storeName = profile.storeName;
      }

      if (effectivePhone.isEmpty) {
        setState(() => _isLoading = false);
        return;
      }

      Map<String, dynamic> userData = {};
      final userSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(effectivePhone)
          .get();

      if (userSnapshot.exists) {
        userData = userSnapshot.data() ?? {};
        if (userData['name'] != null && userData['name'].toString().isNotEmpty) {
          _storeName = userData['name'].toString();
        }
      }

      final products = await FirebaseFirestore.instance
          .collection('products')
          .where('shopId', isEqualTo: effectivePhone)
          .get();

      final requests = await FirebaseFirestore.instance
          .collection('requests')
          .where('shopId', isEqualTo: effectivePhone)
          .get();

      // Reach Calculation: show 0 at start or if seller just logged in, after 12 hours show 10+
      final prefs = await SharedPreferences.getInstance();
      final loginKey = 'first_login_timestamp_$effectivePhone';
      int? firstLoginEpoch = prefs.getInt(loginKey);

      if (firstLoginEpoch == null) {
        if (userData['createdAt'] != null) {
          final raw = userData['createdAt'];
          DateTime? parsed;
          if (raw is Timestamp) {
            parsed = raw.toDate();
          } else if (raw is String) {
            parsed = DateTime.tryParse(raw);
          }
          if (parsed != null) {
            firstLoginEpoch = parsed.millisecondsSinceEpoch;
          }
        }
        firstLoginEpoch ??= DateTime.now().millisecondsSinceEpoch;
        await prefs.setInt(loginKey, firstLoginEpoch);
      }

      final firstLoginTime = DateTime.fromMillisecondsSinceEpoch(firstLoginEpoch);
      final elapsedHours = DateTime.now().difference(firstLoginTime).inHours;
      final calculatedReach = elapsedHours >= 12 ? '10+' : '0';

      if (mounted) {
        setState(() {
          _productCount = products.docs.length.toString();
          _requestCount = requests.docs.length.toString();
          _reachCount = calculatedReach;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F6FA),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF2A4FD6),
            strokeWidth: 2.5,
          ),
        ),
      );
    }

    final activeShopPhone = _effectivePhone;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: const Color(0xFF2A4FD6),
          onRefresh: _loadUser,
          child: StreamBuilder<QuerySnapshot>(
            stream: activeShopPhone.isNotEmpty
                ? FirebaseFirestore.instance
                    .collection('products')
                    .where('shopId', isEqualTo: activeShopPhone)
                    .snapshots()
                : const Stream.empty(),
            builder: (context, productSnap) {
              final productCount = (productSnap.hasData
                      ? productSnap.data!.docs.length
                      : int.tryParse(_productCount) ?? 0)
                  .toString();

              return StreamBuilder<QuerySnapshot>(
                stream: activeShopPhone.isNotEmpty
                    ? FirebaseFirestore.instance
                        .collection('requests')
                        .where('shopId', isEqualTo: activeShopPhone)
                        .snapshots()
                    : const Stream.empty(),
            builder: (context, requestSnap) {
              final requestCount = (requestSnap.hasData
                      ? requestSnap.data!.docs.length
                      : int.tryParse(_requestCount) ?? 0)
                  .toString();

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: HomeHeader(storeName: _storeName),
                  ),
                  // AI Enhancer Active Section on Dashboard
                  SliverToBoxAdapter(
                    child: _AiEnhancingSection(
                      shopId: activeShopPhone,
                      products: productSnap.hasData
                          ? productSnap.data!.docs
                          : const [],
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SummaryMetricsGrid(
                      inquiriesCount: requestCount,
                      activeShelfCount: productCount,
                      reachCount: _reachCount,
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: StoreDemandCard(),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  SliverToBoxAdapter(
                    child: RecentInquiriesCard(
                      shopId: activeShopPhone,
                      onViewAll: widget.onNavigateToInquiries,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  SliverToBoxAdapter(
                    child: HomeAllProductsCard(
                      shopId: activeShopPhone,
                      onViewAll: widget.onNavigateToProducts,
                      onAddProduct: () async {
                        HapticFeedback.lightImpact();
                        final profile = await SellerProfileService.getProfile();
                        final phone = activeShopPhone.isNotEmpty ? activeShopPhone : profile.phone;
                        if (phone.isEmpty || phone == 'guest' || phone == '+91') {
                          if (!context.mounted) return;
                          await OnboardingBottomSheet.show(
                            context,
                            profile: profile,
                            onComplete: (updatedProfile) {
                              if (!context.mounted) return;
                              _loadUser();
                              Navigator.pushNamed(
                                context,
                                AppRoutes.uploadStep1,
                                arguments: updatedProfile.phone,
                              );
                            },
                          );
                          return;
                        }
                        if (!context.mounted) return;
                        Navigator.pushNamed(
                          context,
                          AppRoutes.uploadStep1,
                          arguments: phone,
                        );
                      },
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              );
            },
          );
        },
      ),
    ),
  ),
);
  }
}

// ─────────────────────────────────────────────
// AI ENHANCING SECTION (DASHBOARD BANNER)
// ─────────────────────────────────────────────
class _AiEnhancingSection extends StatelessWidget {
  final String shopId;
  final List<QueryDocumentSnapshot> products;

  const _AiEnhancingSection({
    required this.shopId,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    final enhancingDocs = products.where((d) {
      final data = d.data() as Map<String, dynamic>? ?? {};
      final isEnhancing = data['isAiEnhancing'] == true ||
          data['status'] == 'ai_enhancing';
      return isEnhancing;
    }).toList();

    if (enhancingDocs.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 15,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'AI ENHANCER ACTIVE',
                style: TextStyle(
                  fontFamily: 'DM Mono',
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E3A8A),
                  letterSpacing: 0.8,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF7C3AED),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${enhancingDocs.length} ${enhancingDocs.length == 1 ? 'item' : 'items'} processing',
                      style: const TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7C3AED),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...enhancingDocs.map((doc) {
            final data = doc.data() as Map<String, dynamic>? ?? {};
            final docId = doc.id;
            final rawName = data['name']?.toString() ?? '';
            final name = rawName.isNotEmpty ? rawName : 'Direct Upload Item';
            final price = data['price']?.toString() ?? '';
            final category = data['category']?.toString() ?? '';
            final rawUrls = data['imageUrls'];
            List<String> imageUrls = [];
            if (rawUrls is List) {
              imageUrls = rawUrls
                  .map((e) => e.toString())
                  .where((e) => e.isNotEmpty)
                  .toList();
            }
            final imageUrl = (imageUrls.isNotEmpty
                    ? imageUrls.first
                    : data['imageUrl']?.toString()) ??
                '';

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0F172A),
                    Color(0xFF1E1B4B),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.35),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1E1B4B).withValues(alpha: 0.4),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Thumbnail
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 54,
                          height: 54,
                          color: const Color(0xFF1E293B),
                          child: imageUrl.isNotEmpty
                              ? Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                    Icons.image_outlined,
                                    color: Colors.white54,
                                  ),
                                )
                              : const Icon(
                                  Icons.image_outlined,
                                  color: Colors.white54,
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Nunito',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'AI is analyzing photo & enhancing tags in background...',
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 11.5,
                                fontFamily: 'DM Sans',
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Shimmer progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: const LinearProgressIndicator(
                      minHeight: 3,
                      color: Color(0xFF38BDF8),
                      backgroundColor: Colors.white12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      // Add Details & Price button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProductDetailsScreen(
                                  shopId: shopId,
                                  docId: docId,
                                  imageUrl: imageUrl,
                                  imageUrls: imageUrls,
                                  initialName: rawName,
                                  initialPrice: price,
                                  initialCategory: category,
                                  initialDescription:
                                      data['description']?.toString() ?? '',
                                  initialQuantity: int.tryParse(
                                          data['quantity']?.toString() ??
                                              data['qty']?.toString() ??
                                              '') ??
                                      1,
                                  imageCount: imageUrls.isNotEmpty
                                      ? imageUrls.length
                                      : 1,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.edit_note_rounded,
                            size: 17,
                            color: Color(0xFF0F172A),
                          ),
                          label: const Text(
                            'Add Details & Price',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontFamily: 'Nunito',
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF38BDF8),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Mark Ready quick action
                      GestureDetector(
                        onTap: () async {
                          HapticFeedback.lightImpact();
                          try {
                            await FirebaseFirestore.instance
                                .collection('products')
                                .doc(docId)
                                .update({
                              'isAiEnhancing': false,
                              'status': 'active',
                            });
                            if (context.mounted) {
                              ViptoSnackbar.show(
                                context,
                                message: 'Product marked as ready!',
                                isSuccess: true,
                              );
                            }
                          } catch (e) {
                            debugPrint('Failed to mark product ready: $e');
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 15,
                                color: Color(0xFF34D399),
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Mark Ready',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}