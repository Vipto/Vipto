import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/core/constants/app_constants.dart';
import 'package:vipto_seller/core/services/seller_profile_service.dart';
import 'package:vipto_seller/core/services/auth_storage.dart';
import 'package:vipto_seller/features/onboarding/presentation/widgets/onboarding_bottom_sheet.dart';

import 'package:vipto_seller/features/home/presentation/screens/home_screen.dart';
import 'package:vipto_seller/features/products/presentation/screens/products_screen.dart';
import 'package:vipto_seller/features/inquiries/presentation/screens/inquiries_screen.dart';
import 'package:vipto_seller/features/profile/presentation/screens/profile_screen.dart';
import 'package:vipto_seller/features/products/presentation/widgets/bottom_nav_dock.dart';
import 'package:vipto_seller/features/requests/domain/mock_inquiries.dart';

class MainScaffold extends StatefulWidget {
  final String phone;
  final int initialIndex;

  const MainScaffold({
    super.key,
    required this.phone,
    this.initialIndex = 0, // Opens directly to Home Page by default
  });

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  late int _currentIndex;
  late String _currentPhone;
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _currentPhone = widget.phone.trim();
    _buildScreens();
    _resolveStoredPhone();
  }

  Future<void> _resolveStoredPhone() async {
    if (_currentPhone.isEmpty || _currentPhone == 'guest' || _currentPhone == '+91') {
      final profile = await SellerProfileService.getProfile();
      if (profile.hasPhone && profile.phone != 'guest' && profile.phone != '+91') {
        if (mounted) {
          setState(() {
            _currentPhone = profile.phone;
            _buildScreens();
          });
        }
        return;
      }

      final storedPhone = await AuthStorage.getPhone();
      if (storedPhone != null &&
          storedPhone.isNotEmpty &&
          storedPhone != 'guest' &&
          storedPhone != '+91') {
        if (mounted) {
          setState(() {
            _currentPhone = storedPhone;
            _buildScreens();
          });
        }
      }
    }
  }

  void _buildScreens() {
    _screens = [
      HomeScreen(
        phone: _currentPhone,
        onNavigateToProducts: () async {
          if (await _isUserLoggedIn()) {
            setState(() => _currentIndex = 1);
          } else {
            _promptLoginOrOnboarding(targetIndex: 1);
          }
        },
        onNavigateToInquiries: () async {
          if (await _isUserLoggedIn()) {
            setState(() => _currentIndex = 2);
          } else {
            _promptLoginOrOnboarding(targetIndex: 2);
          }
        },
      ),
      ProductsScreen(
        phone: _currentPhone,
      ),
      InquiriesScreen(shopId: _currentPhone),
      ProfileScreen(
        phone: _currentPhone,
      ),
    ];
  }

  Future<bool> _isUserLoggedIn() async {
    if (_currentPhone.isNotEmpty &&
        _currentPhone != 'guest' &&
        _currentPhone != '+91') {
      return true;
    }
    final profile = await SellerProfileService.getProfile();
    if (profile.hasPhone && profile.phone != 'guest' && profile.phone != '+91') {
      _currentPhone = profile.phone;
      return true;
    }
    final storedPhone = await AuthStorage.getPhone();
    if (storedPhone != null &&
        storedPhone.isNotEmpty &&
        storedPhone != 'guest' &&
        storedPhone != '+91') {
      _currentPhone = storedPhone;
      return true;
    }
    return false;
  }

  Future<void> _promptLoginOrOnboarding({
    int? targetIndex,
    VoidCallback? onCompleteAction,
  }) async {
    HapticFeedback.lightImpact();
    final profile = await SellerProfileService.getProfile();
    if (!mounted) return;

    final completed = await OnboardingBottomSheet.show(
      context,
      profile: profile,
      onComplete: (updatedProfile) {
        if (!mounted) return;
        setState(() {
          _currentPhone = updatedProfile.phone;
          _buildScreens();
          if (targetIndex != null) {
            _currentIndex = targetIndex;
          }
        });
        if (onCompleteAction != null) {
          onCompleteAction();
        }
      },
    );

    if (completed && mounted) {
      final updatedProfile =
          await SellerProfileService.getProfile(forceRefresh: true);
      setState(() {
        _currentPhone = updatedProfile.phone;
        _buildScreens();
        if (targetIndex != null) {
          _currentIndex = targetIndex;
        }
      });
    }
  }

  void _handleTabTap(int dockIndex) async {
    final targetScreenIndex = _fromNavDockIndex(dockIndex);

    // Home is always public
    if (targetScreenIndex == 0) {
      setState(() => _currentIndex = 0);
      return;
    }

    // Require login for other sections (Inquiries, Products, Store)
    final loggedIn = await _isUserLoggedIn();
    if (!loggedIn) {
      _promptLoginOrOnboarding(targetIndex: targetScreenIndex);
      return;
    }

    setState(() {
      _currentIndex = targetScreenIndex;
    });
  }

  void _handleCameraTap() async {
    HapticFeedback.mediumImpact();
    final loggedIn = await _isUserLoggedIn();
    if (!loggedIn) {
      _promptLoginOrOnboarding(
        onCompleteAction: () {
          Navigator.pushNamed(
            context,
            AppRoutes.uploadStep1,
            arguments: _currentPhone,
          );
        },
      );
      return;
    }

    final profile = await SellerProfileService.getProfile();
    final effectivePhone =
        _currentPhone.isNotEmpty ? _currentPhone : profile.phone;

    if (!mounted) return;
    Navigator.pushNamed(
      context,
      AppRoutes.uploadStep1,
      arguments: effectivePhone,
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.vGray,
      appBar: null,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: StreamBuilder<QuerySnapshot>(
        stream: _currentPhone.isNotEmpty && _currentPhone != 'guest' && _currentPhone != '+91'
            ? FirebaseFirestore.instance
                .collection('requests')
                .where('shopId', isEqualTo: _currentPhone)
                .snapshots()
            : const Stream.empty(),
        builder: (context, snapshot) {
          bool hasPending = false;
          if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
            hasPending = snapshot.data!.docs.any((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return data['status'] == 'pending';
            });
          } else if (useDemoInquiries) {
            hasPending = sharedMockInquiries.any((i) => i.status == MockInquiryStatus.pending);
          }

          return SellerBottomNavDock(
            activeIndex: _toNavDockIndex(_currentIndex),
            hasPendingInquiries: hasPending,
            onTabTap: _handleTabTap,
            onCameraTap: _handleCameraTap,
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
}