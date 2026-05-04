import 'package:flutter/material.dart';
import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/features/home/domain/product_model.dart';

class ProductTile extends StatelessWidget {
  final ProductModel product;

  const ProductTile({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.vSlate,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        children: [
          Center(
            child: Icon(
              _iconForCategory(product.category),
              color: const Color(0xFF94A3B8),
              size: 22,
            ),
          ),
          Positioned(
            bottom: 6,
            left: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.vBlue,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                product.category,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForCategory(String cat) {
    switch (cat.toLowerCase()) {
      case 'tv':
        return Icons.tv_rounded;
      case 'fan':
        return Icons.air_rounded;
      case 'phone':
        return Icons.smartphone_rounded;
      case 'ac':
        return Icons.ac_unit_rounded;
      case 'audio':
        return Icons.headphones_rounded;
      case 'laptop':
        return Icons.laptop_rounded;
      default:
        return Icons.inventory_2_rounded;
    }
  }
}
