import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:vipto_seller/core/constants/app_constants.dart';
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

  // Mock products matching the master design spec
  static final List<ProductModel> _mockProducts = [
    const ProductModel(
      id: 'mock_1',
      name: 'Olipop Cherry Vanilla',
      category: 'Beverages',
      imageUrl:
          'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?w=300&auto=format&fit=crop&q=80',
      price: '180',
      description: '12 fl oz (355ml)',
      quantity: 42,
      inStock: true,
      stockStatus: 'in_stock',
      imageCount: 1,
    ),
    const ProductModel(
      id: 'mock_2',
      name: 'Wool Overcoat (Charcoal)',
      category: 'Apparel',
      imageUrl:
          'https://images.unsplash.com/photo-1544923246-77307dd654cb?w=300&auto=format&fit=crop&q=80',
      price: '2,499',
      description: 'Size: L • Tailored',
      quantity: 2,
      inStock: true,
      stockStatus: 'low',
      imageCount: 1,
    ),
    const ProductModel(
      id: 'mock_3',
      name: 'NAVI Processor Board',
      category: 'Electronics',
      imageUrl:
          'https://images.unsplash.com/photo-1518770660439-4636190af475?w=300&auto=format&fit=crop&q=80',
      price: '899',
      description: 'Hardware Interface',
      quantity: 15,
      inStock: true,
      stockStatus: 'in_stock',
      imageCount: 1,
    ),
    const ProductModel(
      id: 'mock_4',
      name: 'Magnetic Tile Cup Set',
      category: 'Snacks',
      imageUrl:
          'https://images.unsplash.com/photo-1606167668584-78701c57f13d?w=300&auto=format&fit=crop&q=80',
      price: '1,299',
      description: 'Tabletop Games',
      quantity: 8,
      inStock: true,
      stockStatus: 'in_stock',
      imageCount: 1,
    ),
    const ProductModel(
      id: 'mock_5',
      name: 'Artisan Cold Brew Coffee',
      category: 'Beverages',
      imageUrl:
          'https://images.unsplash.com/photo-1517701550927-30cf4ba1dba5?w=300&auto=format&fit=crop&q=80',
      price: '220',
      description: 'Single Origin 250ml',
      quantity: 18,
      inStock: true,
      stockStatus: 'in_stock',
      imageCount: 1,
    ),
    const ProductModel(
      id: 'mock_6',
      name: 'Organic Almond Granola',
      category: 'Snacks',
      imageUrl:
          'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=300&auto=format&fit=crop&q=80',
      price: '340',
      description: 'Honey Toasted 250g',
      quantity: 25,
      inStock: true,
      stockStatus: 'in_stock',
      imageCount: 1,
    ),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onAddItem() {
    HapticFeedback.mediumImpact();
    Navigator.pushNamed(
      context,
      AppRoutes.uploadStep1,
      arguments: widget.phone,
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

  @override
  Widget build(BuildContext context) {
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
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('products')
              .where('shopId', isEqualTo: widget.phone)
              .snapshots(),
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? [];
            List<ProductModel> allProducts = docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return ProductModel.fromMap(data, doc.id);
            }).toList();

            // When no products exist in Firestore yet, provide canonical mockup items
            final bool isDemoFallback = allProducts.isEmpty;
            if (isDemoFallback) {
              allProducts = _mockProducts;
            }

            final Map<String, int> categoryCounts;
            final List<String> categories;
            final int totalCount;
            final int inStockCount;

            if (isDemoFallback) {
              totalCount = 14;
              inStockCount = 14;
              categoryCounts = {
                'All': 14,
                'Beverages': 5,
                'Apparel': 3,
                'Snacks': 4,
                'Electronics': 2,
              };
              categories = ['All', 'Beverages', 'Apparel', 'Snacks', 'Electronics'];
            } else {
              totalCount = allProducts.length;
              inStockCount = allProducts.where((p) => p.inStock).length;
              categoryCounts = {'All': allProducts.length};
              final categorySet = <String>{};

              for (final p in allProducts) {
                final cat = p.category.trim();
                if (cat.isNotEmpty) {
                  categorySet.add(cat);
                  categoryCounts[cat] = (categoryCounts[cat] ?? 0) + 1;
                }
              }
              categories = ['All', ...categorySet.toList()..sort()];
            }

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
                        if (displayedProducts.isEmpty)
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
                                childAspectRatio: 0.63,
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