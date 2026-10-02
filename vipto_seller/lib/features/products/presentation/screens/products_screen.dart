import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:vipto_seller/core/constants/app_constants.dart';
import 'package:vipto_seller/core/services/pending_upload_service.dart';
import 'package:vipto_seller/core/services/seller_profile_service.dart';
import 'package:vipto_seller/features/onboarding/presentation/widgets/onboarding_bottom_sheet.dart';
import 'package:vipto_seller/features/home/domain/product_model.dart';
import 'package:vipto_seller/features/products/presentation/widgets/shelf_header.dart';
import 'package:vipto_seller/features/products/presentation/widgets/shelf_search_bar.dart';
import 'package:vipto_seller/features/products/presentation/widgets/category_filter_pills.dart';
import 'package:vipto_seller/features/products/presentation/widgets/product_card.dart';
import 'package:vipto_seller/features/products/presentation/widgets/bottom_nav_dock.dart';

enum ShelfSortOption {
  newest('Newest'),
  priceLowToHigh('Price: Low to High'),
  priceHighToLow('Price: High to Low'),
  nameAZ('Name: A to Z');

  final String label;
  const ShelfSortOption(this.label);
}

class ProductsScreen extends StatefulWidget {
  final String phone;
  final bool showBottomNav;

  const ProductsScreen({
    super.key,
    required this.phone,
    this.showBottomNav = false,
  });

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  ShelfSortOption _currentSort = ShelfSortOption.newest;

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

  bool get _isLoggedIn => _effectivePhone.isNotEmpty;

  @override
  void didUpdateWidget(covariant ProductsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.phone != widget.phone) {
      setState(() {});
    }
  }



  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onAddItem() {
    HapticFeedback.mediumImpact();
    final phone = _effectivePhone;
    if (phone.isEmpty) {
      _promptLogin();
      return;
    }
    Navigator.pushNamed(
      context,
      AppRoutes.uploadStep1,
      arguments: phone,
    );
  }

  Future<void> _promptLogin() async {
    final profile = await SellerProfileService.getProfile();
    if (!mounted) return;
    await OnboardingBottomSheet.show(
      context,
      profile: profile,
      onComplete: (updated) {
        if (!mounted) return;
        setState(() {});
      },
    );
  }

  void _openSortBottomSheet() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Sort Shelf Products',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0B1B4A),
              ),
            ),
            const SizedBox(height: 14),
            ...ShelfSortOption.values.map((opt) {
              final isSelected = opt == _currentSort;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: isSelected
                      ? const Color(0xFF2A4FD6)
                      : const Color(0xFF94A3B8),
                ),
                title: Text(
                  opt.label,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? const Color(0xFF0B1B4A)
                        : const Color(0xFF475569),
                  ),
                ),
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _currentSort = opt);
                  Navigator.pop(ctx);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  List<ProductModel> _filterAndSortProducts(List<ProductModel> rawList) {
    var list = rawList.where((p) {
      final matchesCategory = _selectedCategory == 'All' ||
          p.category.trim().toLowerCase() ==
              _selectedCategory.trim().toLowerCase();

      final matchesQuery = _searchQuery.isEmpty ||
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.category.toLowerCase().contains(_searchQuery.toLowerCase());

      return matchesCategory && matchesQuery;
    }).toList();

    switch (_currentSort) {
      case ShelfSortOption.newest:
        list.sort((a, b) {
          // Uploading/pending items stay prominently at the top
          if (a.isUploading && !b.isUploading) return -1;
          if (!a.isUploading && b.isUploading) return 1;
          if (a.createdAt != null && b.createdAt != null) {
            return b.createdAt!.compareTo(a.createdAt!);
          }
          return 0;
        });
        break;
      case ShelfSortOption.priceLowToHigh:
        list.sort((a, b) => a.numericPrice.compareTo(b.numericPrice));
        break;
      case ShelfSortOption.priceHighToLow:
        list.sort((a, b) => b.numericPrice.compareTo(a.numericPrice));
        break;
      case ShelfSortOption.nameAZ:
        list.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
    }

    return list;
  }

  Widget _buildLoginRequiredState() {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2A4FD6), Color(0xFF0B1B4A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2A4FD6).withValues(alpha: 0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: Colors.white,
                    size: 42,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Store Products Locked',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Please sign in to your seller account to view your listed products, manage inventory stock, and add new items.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: const Color(0xFF64748B),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _promptLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2A4FD6),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.login_rounded, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Log In to Continue',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoggedIn) {
      return _buildLoginRequiredState();
    }

    final activeShopPhone = _effectivePhone;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        bottomNavigationBar: widget.showBottomNav
            ? SellerBottomNavDock(
                activeIndex: 3,
                onCameraTap: _onAddItem,
              )
            : null,
        body: ListenableBuilder(
          listenable: PendingUploadManager.instance,
          builder: (context, _) {
            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('products')
                  .where('shopId', isEqualTo: activeShopPhone)
                  .snapshots(),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? [];
                final List<ProductModel> liveProducts = docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return ProductModel.fromMap(data, doc.id);
                }).toList();

                // Retrieve local optimistic products currently uploading or queued
                final pendingProducts = PendingUploadManager.instance
                    .getPendingProductsForShop(activeShopPhone);

                // Merge pending uploads at the top with live Firestore products
                final List<ProductModel> allProducts = [
                  ...pendingProducts,
                  ...liveProducts,
                ];

                final totalCount = allProducts.length;
                final inStockCount =
                    allProducts.where((p) => p.inStock && p.quantity > 0).length;
                final categoryCounts = <String, int>{'All': allProducts.length};
                final categorySet = <String>{};

                for (final p in allProducts) {
                  final cat = p.category.trim();
                  if (cat.isNotEmpty) {
                    categorySet.add(cat);
                    categoryCounts[cat] = (categoryCounts[cat] ?? 0) + 1;
                  }
                }
                final categories = ['All', ...categorySet.toList()..sort()];

                final displayedProducts = _filterAndSortProducts(allProducts);

            return Column(
              children: [
                // ─── PINNED TOP WHITE HEADER BAR ───
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(
                        color: Color(0xFFF1F5F9),
                        width: 1.0,
                      ),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShelfHeader(
                            totalCount: totalCount,
                            inStockCount: inStockCount,
                            onAddItem: _onAddItem,
                          ),
                          const SizedBox(height: 8),
                          ShelfSearchBar(
                            controller: _searchCtrl,
                            onChanged: (val) =>
                                setState(() => _searchQuery = val.trim()),
                            onFilterTap: _openSortBottomSheet,
                            onClear: () => setState(() => _searchQuery = ''),
                          ),
                          const SizedBox(height: 12),
                          CategoryFilterPills(
                            categories: categories,
                            categoryCounts: categoryCounts,
                            selectedCategory: _selectedCategory,
                            onCategorySelected: (cat) =>
                                setState(() => _selectedCategory = cat),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ─── SCROLLABLE CATALOG GRID ───
                Expanded(
                  child: RefreshIndicator(
                    color: const Color(0xFF2A4FD6),
                    backgroundColor: Colors.white,
                    onRefresh: () async {
                      HapticFeedback.lightImpact();
                      await Future.delayed(const Duration(milliseconds: 350));
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      slivers: [
                        // ─── CATALOG STATS & SORT ROW ───
                        SliverToBoxAdapter(
                          child: Padding(
                            padding:
                                const EdgeInsets.fromLTRB(20, 14, 20, 10),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'SHOWING ${displayedProducts.length} PRODUCTS',
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF6B7290),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: _openSortBottomSheet,
                                  behavior: HitTestBehavior.opaque,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.swap_vert_rounded,
                                        size: 16,
                                        color: Color(0xFF2A4FD6),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Sort: ${_currentSort.label}',
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF2A4FD6),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // ─── 2-COLUMN PRODUCT GRID OR EMPTY STATE ───
                        if (allProducts.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: _EmptyShelfView(
                              onAddProduct: _onAddItem,
                            ),
                          )
                        else if (displayedProducts.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: _NoResultsView(
                              searchQuery: _searchQuery,
                              selectedCategory: _selectedCategory,
                              onReset: () {
                                HapticFeedback.lightImpact();
                                _searchCtrl.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _selectedCategory = 'All';
                                });
                              },
                            ),
                          )
                        else
                          SliverPadding(
                            padding:
                                const EdgeInsets.fromLTRB(16, 0, 16, 28),
                            sliver: SliverGrid(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.58,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final product = displayedProducts[index];
                                  return ProductCard(
                                    product: product,
                                    shopId: widget.phone,
                                  );
                                },
                                childCount: displayedProducts.length,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    ),
  ),
);
}
}

// ─── EMPTY STATE: NO PRODUCTS IN STORE YET ───
class _EmptyShelfView extends StatelessWidget {
  final VoidCallback onAddProduct;

  const _EmptyShelfView({required this.onAddProduct});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFDBEAFE), width: 1.5),
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                size: 38,
                color: Color(0xFF2563EB),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No products available yet',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0B1B4A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Snap photos of items in your shop to start receiving customer inquiries and orders.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: const Color(0xFF6B7290),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onAddProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A8A),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.camera_alt_rounded, size: 18),
              label: Text(
                'Add Your First Product',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── EMPTY STATE: NO MATCHING FILTERS ───
class _NoResultsView extends StatelessWidget {
  final String searchQuery;
  final String selectedCategory;
  final VoidCallback onReset;

  const _NoResultsView({
    required this.searchQuery,
    required this.selectedCategory,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 34,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'No Products Found',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0B1B4A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              searchQuery.isNotEmpty
                  ? 'No products matched "$searchQuery".'
                  : 'No items under "$selectedCategory".',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: const Color(0xFF6B7290),
              ),
            ),
            const SizedBox(height: 18),
            TextButton.icon(
              onPressed: onReset,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF2A4FD6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(
                'Reset Filters',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}