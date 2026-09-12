import 'package:flutter/material.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/location/location_permission_screen.dart';
import '../../features/home/main_scaffold.dart';
import '../../features/product_detail/product_detail_screen.dart';
import '../../features/profile/privacy_policy_screen.dart';
import '../../models/product_with_shop.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String locationPermission = '/location';
  static const String home = '/home';
  static const String productDetail = '/product-detail';
  static const String privacyPolicy = '/privacy';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _fade(const SplashScreen());
      case locationPermission:
        return _fade(const LocationPermissionScreen());
      case home:
        return _fade(const MainScaffold());
      case productDetail:
        final product = settings.arguments as ProductWithShop;
        return _slide(ProductDetailScreen(product: product));
      case privacyPolicy:
        return _slide(const PrivacyPolicyScreen());
      default:
        return _fade(const SplashScreen());
    }
  }

  static PageRoute _fade(Widget page) => PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, anim, secondaryAnim, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      );

  static PageRoute _slide(Widget page) => PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, anim, secondaryAnim, child) => SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 280),
      );
}
