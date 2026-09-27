import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/core/constants/app_constants.dart';

import 'package:vipto_seller/features/home/presentation/screens/home_screen.dart';
import 'package:vipto_seller/features/products/presentation/screens/products_screen.dart';
import 'package:vipto_seller/features/requests/presentation/screens/requests_screen.dart';
import 'package:vipto_seller/features/profile/presentation/screens/profile_screen.dart';
import 'package:vipto_seller/features/products/presentation/widgets/bottom_nav_dock.dart';
import 'package:vipto_seller/features/home/presentation/widgets/recent_inquiries_card.dart';
import 'package:vipto_seller/features/requests/domain/mock_inquiries.dart';

class MainScaffold extends StatefulWidget {
  final String phone;

  final int initialIndex;

  const MainScaffold({
    super.key,
    required this.phone,
    this.initialIndex = 1, // Opens directly to Products (Active Shelf) matching the mockup!
  });

  @override
  State<MainScaffold> createState() =>
      _MainScaffoldState();
}

class _MainScaffoldState
    extends State<MainScaffold> {
  late int _currentIndex;

  late final List<Widget> _screens;

  String _storeName = 'For Business';

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;

    _loadStoreName();

    _screens = [
      HomeScreen(
        phone: widget.phone,
        onNavigateToProducts: () => setState(() => _currentIndex = 1),
        onNavigateToInquiries: () => setState(() => _currentIndex = 2),
      ),

      ProductsScreen(
        phone: widget.phone,
      ),

     RequestsScreen(shopId: widget.phone),

      ProfileScreen(
        phone: widget.phone,
      ),
    ];
  }

  Future<void> _loadStoreName() async {
    try {
      final doc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(widget.phone)
              .get();

      if (!doc.exists) return;

      final data = doc.data() ?? {};

      setState(() {
        _storeName =
            data['name'] ??
                'Your Store';
      });
    } catch (e) {
      debugPrint(
        'Store name load error: $e',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome
        .setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor:
            AppColors.vBlue,
        statusBarIconBrightness:
            Brightness.light,
      ),
    );

    return Scaffold(
      backgroundColor:
          AppColors.vGray,

      appBar:
          _currentIndex == 0
              ? _buildHomeAppBar()
              : null,

      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),

      bottomNavigationBar: useDemoInquiries
          ? SellerBottomNavDock(
              activeIndex: _toNavDockIndex(_currentIndex),
              hasPendingInquiries: true, // Demo data has one pending inquiry
              onTabTap: (dockIndex) {
                setState(() {
                  _currentIndex = _fromNavDockIndex(dockIndex);
                });
              },
              onCameraTap: () {
                HapticFeedback.mediumImpact();
                Navigator.pushNamed(
                  context,
                  AppRoutes.uploadStep1,
                  arguments: widget.phone,
                );
              },
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('requests')
                  .where('shopId', isEqualTo: widget.phone)
                  .snapshots(),
              builder: (context, snapshot) {
                bool hasPending = false;
                if (snapshot.hasData) {
                  hasPending = snapshot.data!.docs.any((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return data['status'] == 'pending';
                  });
                }

                return SellerBottomNavDock(
                  activeIndex: _toNavDockIndex(_currentIndex),
                  hasPendingInquiries: hasPending,
                  onTabTap: (dockIndex) {
                    setState(() {
                      _currentIndex = _fromNavDockIndex(dockIndex);
                    });
                  },
                  onCameraTap: () {
                    HapticFeedback.mediumImpact();
                    Navigator.pushNamed(
                      context,
                      AppRoutes.uploadStep1,
                      arguments: widget.phone,
                    );
                  },
                );
              },
            ),
    );
  }

  int _toNavDockIndex(int screenIndex) {
    switch (screenIndex) {
      case 0:
        return 0; // Home
      case 1:
        return 3; // Products
      case 2:
        return 1; // Inquiries
      case 3:
        return 4; // Store / Profile
      default:
        return 0;
    }
  }

  int _fromNavDockIndex(int dockIndex) {
    switch (dockIndex) {
      case 0:
        return 0; // Home
      case 1:
        return 2; // Inquiries
      case 3:
        return 1; // Products
      case 4:
        return 3; // Store / Profile
      default:
        return 0;
    }
  }

  PreferredSizeWidget _buildHomeAppBar() {
    return PreferredSize(
      preferredSize: Size.fromHeight(
        MediaQuery.of(context).padding.top + 56,
      ),
      child: Container(
        color: AppColors.vBlue,
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 20,
          left: 16,
          right: 16,
          bottom: 12,
        ),
        child: Row(
          children: [
            // LEFT SIDE → VIPTO BRAND / STORE NAME
            const SizedBox(height: 6),
            Text(
              _storeName.isNotEmpty && _storeName != 'Your Store'
                  ? _storeName
                  : 'Vipto for Business',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 6),
            const Spacer(),

            // RIGHT SIDE → LIVE INDICATOR
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: const Color(0xFF22C55E),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF22C55E).withValues(alpha: 0.4),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'LIVE',
                  style: TextStyle(
                    color: Color(0xFF22C55E),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}