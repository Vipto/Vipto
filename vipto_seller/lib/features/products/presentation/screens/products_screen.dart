import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/core/constants/app_constants.dart';
import 'package:vipto_seller/features/home/domain/product_model.dart';
import 'package:vipto_seller/features/home/presentation/widgets/product_tile.dart';

class ProductsScreen extends StatelessWidget {
  final String phone;

  const ProductsScreen({
    super.key,
    required this.phone,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.vGray,
      body: Column(
        children: [
          Container(
            color: AppColors.vBlue,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 4,
              left: 16,
              right: 16,
              bottom: 12,
            ),
            child: Row(
              children: [
                const Text(
                  'Products',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),

                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.uploadStep1,
                      arguments: phone, // ✅ NOW FIXED
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.add_rounded,
                            color: AppColors.white, size: 13),
                        SizedBox(width: 4),
                        Text(
                          'Add',
                          style: TextStyle(
                              color: AppColors.white, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('products')
                  .where('shopId', isEqualTo: phone) // ⚠️ same ID system
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return const Center(child: Text("No products yet"));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemBuilder: (context, i) {
                    final data =
                        docs[i].data() as Map<String, dynamic>;

                    final product = ProductModel.fromMap(
                      data,
                      docs[i].id,
                    );

                    return ProductTile(
                      product: product,
                      shopId: phone,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}