import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:vipto_seller/core/constants/app_constants.dart';
import 'package:vipto_seller/features/home/domain/product_model.dart';

import 'dart:io';
import 'package:vipto_seller/core/services/pending_upload_service.dart';

class HomeAllProductsCard extends StatelessWidget {
  final String shopId;
  final VoidCallback? onViewAll;
  final VoidCallback? onAddProduct;

  const HomeAllProductsCard({
    super.key,
    required this.shopId,
    this.onViewAll,
    this.onAddProduct,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F3F9)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F12162E),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    'All Products',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0B1B4A),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onViewAll,
                child: Text(
                  'View All',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2A4FD6),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ListenableBuilder(
            listenable: PendingUploadManager.instance,
            builder: (context, _) {
              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('products')
                    .where('shopId', isEqualTo: shopId)
                    .limit(6)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: CircularProgressIndicator(
                          color: Color(0xFF2A4FD6),
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];
                  final List<ProductModel> liveProducts = docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return ProductModel.fromMap(data, doc.id);
                  }).toList();

                  final pendingProducts = PendingUploadManager.instance
                      .getPendingProductsForShop(shopId);

                  final allProducts = [
                    ...pendingProducts,
                    ...liveProducts,
                  ].take(6).toList();

                  if (allProducts.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
                      child: Column(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              color: Color(0xFFF1F5F9),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.inventory_2_outlined,
                              size: 24,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No products uploaded yet',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0B1B4A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Add items to your store shelf so customers can discover and inquire.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: const Color(0xFF6B7290),
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: onAddProduct ??
                                () {
                                  HapticFeedback.lightImpact();
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.uploadStep1,
                                    arguments: shopId,
                                  );
                                },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2A4FD6),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                            ),
                            icon: const Icon(Icons.add_a_photo_rounded, size: 16),
                            label: Text(
                              'Add First Product',
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: [
                      ...allProducts.map((product) {
                        return _HomeProductItem(
                          product: product,
                          shopId: shopId,
                        );
                      }),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: onViewAll,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFF1F5F9)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'View Complete Shelf',
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2A4FD6),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: Color(0xFF2A4FD6),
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
        ],
      ),
    );
  }
}

class _HomeProductItem extends StatelessWidget {
  final ProductModel product;
  final String shopId;

  const _HomeProductItem({
    required this.product,
    required this.shopId,
  });

  @override
  Widget build(BuildContext context) {
    final hasStock = product.inStock && product.stockStatus != 'sold_out' && product.quantity > 0;
    final priceStr = product.price.isNotEmpty
        ? (product.price.startsWith('₹') ? product.price : '₹${product.price}')
        : 'Set Price';

    return GestureDetector(
      onTap: () {
        if (product.isUploading) return;
        HapticFeedback.selectionClick();
        Navigator.pushNamed(
          context,
          AppRoutes.uploadStep2,
          arguments: {
            'docId': product.id,
            'shopId': shopId,
            'imageUrl': product.imageUrl,
            'imageUrls': product.imageUrls,
            'imageCount': product.imageCount,
            'initialName': product.name,
            'initialPrice': product.price,
            'initialCategory': product.category,
            'initialQuantity': product.quantity,
            'initialDescription': product.description,
          },
        );
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 46,
                height: 46,
                color: const Color(0xFFE2E8F0),
                child: product.localImagePath != null &&
                        product.localImagePath!.isNotEmpty &&
                        File(product.localImagePath!).existsSync()
                    ? Image.file(
                        File(product.localImagePath!),
                        fit: BoxFit.cover,
                      )
                    : (product.imageUrl.isNotEmpty
                        ? Image.network(
                            product.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(
                              Icons.inventory_2_outlined,
                              color: Color(0xFF94A3B8),
                              size: 20,
                            ),
                          )
                        : const Icon(
                            Icons.inventory_2_outlined,
                            color: Color(0xFF94A3B8),
                            size: 20,
                          )),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name.isNotEmpty ? product.name : 'AI Processing Products...',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0B1B4A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  if (product.isUploading)
                    Row(
                      children: [
                        const SizedBox(
                          width: 10,
                          height: 10,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.8,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            product.statusText ?? 'AI Detecting Products...',
                            style: GoogleFonts.inter(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF2563EB),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        if (product.category.isNotEmpty) ...[
                          Text(
                            product.category,
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: const Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text('•', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 10)),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          hasStock ? 'In Stock' : 'Sold Out',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: hasStock ? const Color(0xFF059669) : const Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  priceStr,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0B1B4A),
                  ),
                ),
                const SizedBox(height: 2),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 11,
                  color: Color(0xFF94A3B8),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
