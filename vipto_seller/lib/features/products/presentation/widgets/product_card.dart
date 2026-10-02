import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:vipto_seller/core/constants/app_constants.dart';
import 'package:vipto_seller/core/widgets/vipto_widgets.dart';
import 'package:vipto_seller/features/home/domain/product_model.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final String shopId;

  const ProductCard({
    super.key,
    required this.product,
    required this.shopId,
  });

  void _showManagementMenu(BuildContext context) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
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
            const SizedBox(height: 16),

            // Product Header preview
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 44,
                    height: 44,
                    color: const Color(0xFFF1F5F9),
                    child: product.imageUrl.isNotEmpty
                        ? Image.network(
                            product.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(
                              Icons.inventory_2_outlined,
                              color: Color(0xFF94A3B8),
                            ),
                          )
                        : const Icon(
                            Icons.inventory_2_outlined,
                            color: Color(0xFF94A3B8),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name.isNotEmpty
                            ? product.name
                            : 'Unnamed Product',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0B1B4A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        product.category.isNotEmpty
                            ? product.category
                            : 'Uncategorized',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF6B7290),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Divider(color: Color(0xFFF1F5F9), height: 1),
            const SizedBox(height: 8),

            // 1. Edit Details
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E7FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.edit_note_rounded,
                  color: Color(0xFF2A4FD6),
                  size: 20,
                ),
              ),
              title: Text(
                'Edit Product Details',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0B1B4A),
                ),
              ),
              subtitle: Text(
                'Update name, price, or category',
                style: GoogleFonts.inter(
                  fontSize: 11.5,
                  color: const Color(0xFF6B7290),
                ),
              ),
              onTap: () {
                Navigator.pop(ctx);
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
            ),

            // 2. Toggle Stock Status
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: product.inStock
                      ? const Color(0xFFFEF3C7)
                      : const Color(0xFFEAFBF5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  product.inStock
                      ? Icons.remove_circle_outline_rounded
                      : Icons.check_circle_outline_rounded,
                  color: product.inStock
                      ? const Color(0xFFD97706)
                      : const Color(0xFF065F46),
                  size: 20,
                ),
              ),
              title: Text(
                product.inStock ? 'Mark as Out of Stock' : 'Mark as In Stock',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0B1B4A),
                ),
              ),
              subtitle: Text(
                product.inStock
                    ? 'Hide product from active buyers'
                    : 'Make product visible to nearby shoppers',
                style: GoogleFonts.inter(
                  fontSize: 11.5,
                  color: const Color(0xFF6B7290),
                ),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                final newInStock = !product.inStock;
                try {
                  await FirebaseFirestore.instance
                      .collection('products')
                      .doc(product.id)
                      .update({
                    'inStock': newInStock,
                    'stockStatus': newInStock ? 'in_stock' : 'sold_out',
                    'updatedAt': DateTime.now().toIso8601String(),
                  });
                  if (context.mounted) {
                    ViptoSnackbar.show(
                      context,
                      message: newInStock
                          ? 'Product marked In Stock!'
                          : 'Product marked Out of Stock',
                      isSuccess: true,
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ViptoSnackbar.show(
                      context,
                      message: 'Failed to update stock: $e',
                      isError: true,
                    );
                  }
                }
              },
            ),

            // 3. Delete Product
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFEF4444),
                  size: 20,
                ),
              ),
              title: Text(
                'Delete Product',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFEF4444),
                ),
              ),
              subtitle: Text(
                'Permanently remove from your shelf',
                style: GoogleFonts.inter(
                  fontSize: 11.5,
                  color: const Color(0xFF6B7290),
                ),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (dCtx) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: Text(
                      'Remove Product?',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    content: Text(
                      'Are you sure you want to remove this item from your shelf?',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: const Color(0xFF6B7290),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dCtx, false),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6B7290),
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(dCtx, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEF4444),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  try {
                    await FirebaseFirestore.instance
                        .collection('products')
                        .doc(product.id)
                        .delete();
                    if (context.mounted) {
                      ViptoSnackbar.show(
                        context,
                        message: 'Product removed from shelf',
                        isSuccess: true,
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ViptoSnackbar.show(
                        context,
                        message: 'Failed to delete: $e',
                        isError: true,
                      );
                    }
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Color _getImageBgColor(String category) {
    final cat = category.toLowerCase();
    if (cat.contains('bev') || cat.contains('drink') || cat.contains('soda')) {
      return const Color(0xFFFFF4F7);
    } else if (cat.contains('apparel') || cat.contains('cloth') || cat.contains('wear') || cat.contains('coat')) {
      return const Color(0xFFF8FAFC);
    } else if (cat.contains('elec') || cat.contains('tech') || cat.contains('board') || cat.contains('proc')) {
      return const Color(0xFFF0FDF4);
    } else if (cat.contains('snack') || cat.contains('collect') || cat.contains('game') || cat.contains('toy')) {
      return const Color(0xFFFAF5FF);
    }
    return const Color(0xFFF8FAFC);
  }

  @override
  Widget build(BuildContext context) {
    final hasStock = product.inStock && product.stockStatus != 'sold_out' && product.quantity > 0;
    final isLowStock =
        hasStock && product.quantity > 1 && (product.stockStatus == 'low' || product.quantity <= 3);

    final Color statusBg;
    final Color statusBorder;
    final Color statusText;
    final String statusLabel;

    if (!hasStock) {
      statusBg = const Color(0xFFFEE2E2);
      statusBorder = const Color(0xFFEF4444).withValues(alpha: 0.4);
      statusText = const Color(0xFF991B1B);
      statusLabel = '• Sold Out';
    } else if (isLowStock) {
      statusBg = const Color(0xFFFEF3C7);
      statusBorder = const Color(0xFFFFB020).withValues(alpha: 0.4);
      statusText = const Color(0xFF92400E);
      statusLabel = '• Low: ${product.quantity}';
    } else {
      statusBg = const Color(0xFFEAFBF5);
      statusBorder = const Color(0xFF2FD9A0).withValues(alpha: 0.4);
      statusText = const Color(0xFF065F46);
      statusLabel = '• In Stock';
    }

    final priceStr = product.price.isNotEmpty
        ? (product.price.startsWith('₹') ? product.price : '₹${product.price}')
        : 'Set Price';

    final bool hasLocalImage = product.localImagePath != null &&
        product.localImagePath!.isNotEmpty &&
        File(product.localImagePath!).existsSync();

    return GestureDetector(
      onTap: () {
        if (product.isUploading) {
          ViptoSnackbar.show(
            context,
            message: 'This product is currently uploading in the background.',
          );
          return;
        }
        if (product.uploadError != null && product.onRetryUpload != null) {
          product.onRetryUpload!();
          return;
        }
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
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: product.uploadError != null
                ? const Color(0xFFFCA5A5)
                : (product.isUploading
                    ? const Color(0xFFBFDBFE)
                    : const Color(0xFFF1F3F9)),
            width: 1.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F12162E),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── PADDED IMAGE CONTAINER ───
                Container(
                  width: double.infinity,
                  height: 126,
                  decoration: BoxDecoration(
                    color: _getImageBgColor(product.category),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Product Image (Local or Network)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: hasLocalImage
                            ? Image.file(
                                File(product.localImagePath!),
                                fit: BoxFit.contain,
                                width: double.infinity,
                                height: double.infinity,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                  Icons.image_outlined,
                                  color: Color(0xFFCBD5E1),
                                  size: 40,
                                ),
                              )
                            : (product.imageUrl.isNotEmpty
                                ? Image.network(
                                    product.imageUrl,
                                    fit: BoxFit.contain,
                                    width: double.infinity,
                                    height: double.infinity,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const Icon(
                                      Icons.image_outlined,
                                      color: Color(0xFFCBD5E1),
                                      size: 40,
                                    ),
                                  )
                                : const Icon(
                                    Icons.image_outlined,
                                    color: Color(0xFFCBD5E1),
                                    size: 40,
                                  )),
                      ),

                      // Dynamic Stock Status / Uploading / Error Pill (Top Left)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: product.isUploading
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3.5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFF93C5FD),
                                    width: 1.0,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(
                                      width: 10,
                                      height: 10,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.8,
                                        color: Color(0xFF2563EB),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      product.statusText ?? 'AI Processing...',
                                      style: const TextStyle(
                                        fontFamily: 'SpaceGrotesk',
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1D4ED8),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : (product.uploadError != null
                                ? GestureDetector(
                                    onTap: () {
                                      if (product.onRetryUpload != null) {
                                        HapticFeedback.lightImpact();
                                        product.onRetryUpload!();
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 3.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEF2F2),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: const Color(0xFFFCA5A5),
                                          width: 1.0,
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.refresh_rounded,
                                            size: 11,
                                            color: Color(0xFFDC2626),
                                          ),
                                          SizedBox(width: 3),
                                          Text(
                                            'Retry Upload',
                                            style: TextStyle(
                                              fontFamily: 'SpaceGrotesk',
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFFDC2626),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: product.isAiEnhancing
                                          ? const Color(0xFF1E1B4B)
                                          : statusBg,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: product.isAiEnhancing
                                            ? const Color(0xFF38BDF8)
                                            : statusBorder,
                                        width: 1.0,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (product.isAiEnhancing) ...[
                                          const Icon(
                                            Icons.auto_awesome,
                                            size: 10,
                                            color: Color(0xFF38BDF8),
                                          ),
                                          const SizedBox(width: 3),
                                        ],
                                        Text(
                                          product.isAiEnhancing
                                              ? 'AI Enhancing'
                                              : statusLabel,
                                          style: GoogleFonts.spaceGrotesk(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            color: product.isAiEnhancing
                                                ? const Color(0xFF38BDF8)
                                                : statusText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                      ),

                      // 3-Dot Management Button or Cancel Button (Top Right)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: product.uploadError != null
                            ? GestureDetector(
                                onTap: () {
                                  if (product.onCancelUpload != null) {
                                    product.onCancelUpload!();
                                  }
                                },
                                child: Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEE2E2),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFFFCA5A5),
                                      width: 1.0,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    size: 14,
                                    color: Color(0xFFDC2626),
                                  ),
                                ),
                              )
                            : (product.isUploading
                                ? const SizedBox.shrink()
                                : GestureDetector(
                                    onTap: () => _showManagementMenu(context),
                                    child: Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: Colors.white
                                            .withValues(alpha: 0.92),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: const Color(0xFFE2E8F0),
                                          width: 1.0,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0x08000000),
                                            blurRadius: 4,
                                            offset: Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.more_vert_rounded,
                                        size: 15,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  )),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // ─── CATEGORY TAG (COBALT BLUE) ───
                Text(
                  product.category.isNotEmpty
                      ? product.category.toUpperCase()
                      : 'GENERAL',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2A4FD6),
                    letterSpacing: 0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 3),

                // ─── PRODUCT NAME (SPACE GROTESK BOLD) ───
                Text(
                  product.name.isNotEmpty
                      ? product.name
                      : 'New Item (Tap to edit)',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: product.name.isNotEmpty
                        ? const Color(0xFF0B1B4A)
                        : const Color(0xFF2563EB),
                    letterSpacing: -0.2,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 3),

                // ─── SUBTITLE / DESCRIPTION ───
                Text(
                  product.description.isNotEmpty
                      ? product.description
                      : (product.imageCount > 1
                          ? '${product.imageCount} angles uploaded'
                          : 'Active listing'),
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF6B7290),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),

            // ─── BOTTOM ROW: PRICE & QUANTITY BADGE ───
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                padding: const EdgeInsets.only(top: 8),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Color(0xFFF1F3F9),
                      width: 1.0,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      priceStr,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0B1B4A),
                      ),
                    ),
                    Text(
                      'Qty: ${product.quantity}',
                      style: GoogleFonts.inter(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: isLowStock
                            ? const Color(0xFFD97706)
                            : const Color(0xFF6B7290),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
