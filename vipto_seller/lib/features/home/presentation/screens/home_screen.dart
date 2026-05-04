import 'package:flutter/material.dart';
import 'package:vipto_seller/features/home/domain/product_model.dart';
import 'package:vipto_seller/features/home/presentation/widgets/metric_card.dart';
import 'package:vipto_seller/features/home/presentation/widgets/product_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: const [
          _HeroBanner(),
          _MetricsRow(),
          _RecentUploads(),
          SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.blue,
      padding: const EdgeInsets.all(16),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good morning!',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              SizedBox(height: 4),
              Text(
                'Store is live',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Icon(Icons.store, color: Colors.white, size: 30),
        ],
      ),
    );
  }
}

class _MetricsRow extends StatelessWidget {
  const _MetricsRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: const [
          Expanded(
            child: MetricCard(
              title: 'Products',
              value: '47',
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: MetricCard(
              title: 'Requests',
              value: '5',
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: MetricCard(
              title: 'Reach',
              value: '12k',
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentUploads extends StatelessWidget {
  const _RecentUploads();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent uploads',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('See all'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: ProductModel.sampleProducts
                .map<Widget>((p) => ProductTile(product: p))
                .toList(),
          ),
        ),
      ],
    );
  }
}