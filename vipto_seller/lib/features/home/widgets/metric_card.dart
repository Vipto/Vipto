import 'package:flutter/material.dart';
import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/features/home/domain/product_model.dart';

class MetricCard extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;

  const MetricCard({
    super.key,
    required this.value,
    required this.label,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.vBorderLight, width: 0.5),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 9, color: AppColors.vSub),
          ),
        ],
      ),
    );
  }
}
