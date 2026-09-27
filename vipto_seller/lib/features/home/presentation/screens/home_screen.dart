import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:vipto_seller/features/home/presentation/widgets/home_header.dart';
import 'package:vipto_seller/features/home/presentation/widgets/summary_metrics_grid.dart';
import 'package:vipto_seller/features/home/presentation/widgets/store_demand_card.dart';
import 'package:vipto_seller/features/home/presentation/widgets/recent_inquiries_card.dart';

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
  String _reachCount = '10+';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final userSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.phone)
          .get();

      if (!userSnapshot.exists) {
        setState(() => _isLoading = false);
        return;
      }

      final userData = userSnapshot.data() ?? {};

      final products = await FirebaseFirestore.instance
          .collection('products')
          .where('shopId', isEqualTo: widget.phone)
          .get();

      final requests = await FirebaseFirestore.instance
          .collection('requests')
          .where('shopId', isEqualTo: widget.phone)
          .get();

      setState(() {
        _storeName = userData['name'] ?? 'Your Store';
        _productCount = products.docs.length.toString();
        _requestCount = requests.docs.length.toString();
        _reachCount = '10+';
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F6FA),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF2A4FD6), strokeWidth: 2.5),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: const Color(0xFF2A4FD6),
          onRefresh: _loadUser,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('products')
                .where('shopId', isEqualTo: widget.phone)
                .snapshots(),
            builder: (context, productSnap) {
              final productCount = (productSnap.hasData
                      ? productSnap.data!.docs.length
                      : int.tryParse(_productCount) ?? 0)
                  .toString();

              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('requests')
                    .where('shopId', isEqualTo: widget.phone)
                    .snapshots(),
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
                          shopId: widget.phone,
                          onViewAll: widget.onNavigateToInquiries,
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 32)),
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