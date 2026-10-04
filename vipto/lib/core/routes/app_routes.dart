import 'package:flutter/material.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/location/location_permission_screen.dart';
import '../../features/home/main_scaffold.dart';
import '../../features/product_detail/product_detail_screen.dart';
import '../../features/profile/privacy_policy_screen.dart';
import '../../models/product_with_shop.dart';

import '../../features/cart/cart_reservation_screen.dart';
import '../../features/product_listing/product_listing_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/shop_detail/shop_detail_screen.dart';
import '../../models/shop_model.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String locationPermission = '/location';
  static const String home = '/home';
  static const String productDetail = '/product-detail';
  static const String shopDetail = '/shop-detail';
  static const String search = '/search';
  static const String productListing = '/product-listing';
  static const String cartReservation = '/cart-reservation';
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
      case shopDetail:
        if (settings.arguments is ShopDetailArgs) {
          final args = settings.arguments as ShopDetailArgs;
          return _slide(
            ShopDetailScreen(
              shop: args.shop,
              distanceLabel: args.distanceLabel ?? 'Nearby',
              distanceKm: args.distanceKm ?? 1.2,
              highlightedProduct: args.highlightedProduct,
            ),
          );
        } else if (settings.arguments is ProductWithShop) {
          final pws = settings.arguments as ProductWithShop;
          return _slide(
            ShopDetailScreen(
              shop: pws.shop,
              distanceLabel: pws.distanceLabel,
              distanceKm: pws.distanceKm,
              highlightedProduct: pws.product,
            ),
          );
        } else if (settings.arguments is ShopModel) {
          final shop = settings.arguments as ShopModel;
          return _slide(ShopDetailScreen(shop: shop));
        }
        return _fade(const SplashScreen());
      case search:
        final query = settings.arguments as String?;
        return _slide(SearchScreen(initialQuery: query));
      case productListing:
        if (settings.arguments is Map<String, dynamic>) {
          final map = settings.arguments as Map<String, dynamic>;
          return _slide(
            ProductListingScreen(
              title: map['title'] ?? 'Products',
              initialCategory: map['category'],
              initialQuery: map['query'],
            ),
          );
        } else if (settings.arguments is String) {
          final title = settings.arguments as String;
          return _slide(ProductListingScreen(title: title, initialCategory: title));
        }
        return _slide(const ProductListingScreen(title: 'Products'));
      case cartReservation:
        final product = settings.arguments as ProductWithShop;
        return _slide(CartReservationScreen(product: product));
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
