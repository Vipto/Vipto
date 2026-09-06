import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/core/constants/app_constants.dart';

import 'package:vipto_seller/features/home/presentation/screens/home_screen.dart';
import 'package:vipto_seller/features/products/presentation/screens/products_screen.dart';
import 'package:vipto_seller/features/requests/presentation/screens/requests_screen.dart';
import 'package:vipto_seller/features/profile/presentation/screens/profile_screen.dart';

class MainScaffold extends StatefulWidget {
  final String phone;

  const MainScaffold({
    super.key,
    required this.phone,
  });

  @override
  State<MainScaffold> createState() =>
      _MainScaffoldState();
}

class _MainScaffoldState
    extends State<MainScaffold> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  String _storeName = 'For Business';

  @override
  void initState() {
    super.initState();

    _loadStoreName();

    _screens = [
      HomeScreen(
        phone: widget.phone,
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

      bottomNavigationBar:
          _BottomNav(
        currentIndex:
            _currentIndex,
        onTap:
            (i) => setState(
          () =>
              _currentIndex = i,
        ),
        onCameraTap: () {
          HapticFeedback.mediumImpact();
          Navigator.pushNamed(
            context,
            AppRoutes.uploadStep1,
            arguments: widget.phone,
          );
        },
      ),
    );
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
          // LEFT SIDE → VIPTO BRAND
         const SizedBox(height: 6),

const Text(
  'Vipto for Business',
  style: TextStyle(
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

class _BottomNav
    extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onCameraTap;

  const _BottomNav({
    required this.currentIndex,
    required this.onTap,
    required this.onCameraTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration:
          const BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(
            color:
                AppColors.vBorderLight,
            width: 0.5,
          ),
        ),
      ),
      padding: EdgeInsets.only(
        top: 6,
        bottom:
            MediaQuery.of(context)
                    .padding
                    .bottom +
                6,
      ),
      child: Row(
        children: [
          _NavItem(
            icon:
                Icons.home_rounded,
            label: 'Home',
            isActive:
                currentIndex == 0,
            onTap: () => onTap(0),
          ),
          _NavItem(
            icon:
                Icons.inventory_2_rounded,
            label: 'Products',
            isActive:
                currentIndex == 1,
            onTap: () => onTap(1),
          ),
          _CenterCameraButton(onTap: onCameraTap),
          _NavItem(
            icon:
                Icons.chat_bubble_rounded,
            label: 'Requests',
            isActive:
                currentIndex == 2,
            onTap: () => onTap(2),
          ),
          _NavItem(
            icon:
                Icons.person_rounded,
            label: 'Profile',
            isActive:
                currentIndex == 3,
            onTap: () => onTap(3),
          ),
        ],
      ),
    );
  }
}

class _CenterCameraButton extends StatefulWidget {
  final VoidCallback onTap;

  const _CenterCameraButton({required this.onTap});

  @override
  State<_CenterCameraButton> createState() => _CenterCameraButtonState();
}

class _CenterCameraButtonState extends State<_CenterCameraButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0.92,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.reverse(),
      onTapUp: (_) {
        _ctrl.forward();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.forward(),
      behavior: HitTestBehavior.opaque,
      child: ScaleTransition(
        scale: _ctrl,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2563EB), Color(0xFF1E3A8A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1E3A8A).withValues(alpha: 0.38),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(
            Icons.camera_alt_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }
}

class _NavItem
    extends StatelessWidget {
  final IconData icon;

  final String label;

  final bool isActive;

  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,

        behavior:
            HitTestBehavior.opaque,

        child: Column(
          mainAxisSize:
              MainAxisSize.min,

          children: [
            AnimatedContainer(
              duration:
                  const Duration(
                milliseconds: 200,
              ),

              padding:
                  const EdgeInsets.all(
                8,
              ),

              decoration:
                  BoxDecoration(
                color:
                    isActive
                        ? AppColors
                            .vBlue
                            .withValues(
                            alpha: 0.08,
                          )
                        : Colors
                            .transparent,

                borderRadius:
                    BorderRadius
                        .circular(
                  10,
                ),
              ),

              child: Icon(
                icon,

                size: 20,

                color:
                    isActive
                        ? AppColors
                            .vBlue
                        : const Color(
                            0xFF94A3B8,
                          ),
              ),
            ),

            const SizedBox(
              height: 2,
            ),

            Text(
              label,

              style: TextStyle(
                fontSize: 9,

                fontWeight:
                    isActive
                        ? FontWeight
                            .w600
                        : FontWeight
                            .w400,

                color:
                    isActive
                        ? AppColors
                            .vBlue
                        : const Color(
                            0xFF94A3B8,
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}