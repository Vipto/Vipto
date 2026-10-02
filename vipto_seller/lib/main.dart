import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';

import 'features/splash/presentation/splash_screen.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/onboarding/presentation/store_setup_screen.dart';

import 'features/home/presentation/screens/main_scaffold.dart';

import 'features/upload/presentation/screens/upload_screens.dart';
import 'features/upload/presentation/screens/product_details_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const ViptoSellerApp());
}

class ViptoSellerApp extends StatelessWidget {
  const ViptoSellerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,

      // Entry point launches the modern Splash Screen
      home: const SplashScreen(),

      onGenerateRoute: (settings) {
        switch (settings.name) {
          // SPLASH
          case AppRoutes.splash:
            return _buildRoute(
              const SplashScreen(),
              settings,
            );

          // LOGIN
          case AppRoutes.login:
            return _buildRoute(
              const LoginScreen(),
              settings,
            );

          // STORE SETUP
          case AppRoutes.storeSetup:
            return _buildRoute(
              const StoreSetupScreen(),
              settings,
            );

          // STORE LOCATION
          case AppRoutes.storeLocation:
            return _buildRoute(
              const StoreLocationScreen(),
              settings,
            );

          // MAIN HOME
          case AppRoutes.main:
            String phone = '';
            int initialIndex = 0;
            if (settings.arguments is String) {
              phone = settings.arguments as String;
            } else if (settings.arguments is Map<String, dynamic>) {
              final map = settings.arguments as Map<String, dynamic>;
              phone = map['phone'] as String? ?? '';
              initialIndex = map['initialIndex'] as int? ?? 0;
            }

            return _buildRoute(
              MainScaffold(phone: phone, initialIndex: initialIndex),
              settings,
            );

          // PRODUCT UPLOAD STEP 1 / CAMERA QUICK CAPTURE
          case AppRoutes.cameraCapture:
          case AppRoutes.uploadStep1:
            final phone =
                settings.arguments as String? ?? '';

            return _buildRoute(
              UploadProductScreen(phone: phone),
              settings,
            );

          // PRODUCT UPLOAD STEP 2 (DETAILS)
          case AppRoutes.uploadStep2:
            final args = settings.arguments as Map<String, dynamic>? ?? {};
            final shopId = args['shopId'] as String? ?? '';
            final imageUrl = args['imageUrl'] as String? ?? '';
            final rawUrls = args['imageUrls'];
            List<String> imageUrls = [];
            if (rawUrls is List) {
              imageUrls = rawUrls
                  .map((e) => e.toString())
                  .where((e) => e.isNotEmpty)
                  .toList();
            }
            if (imageUrls.isEmpty && imageUrl.isNotEmpty) {
              imageUrls = [imageUrl];
            }
            final imageCount = args['imageCount'] as int? ??
                (imageUrls.isNotEmpty ? imageUrls.length : 1);
            final docId = args['docId'] as String?;
            final initialName = args['initialName'] as String?;
            final initialPrice = args['initialPrice'] as String?;
            final initialCategory = args['initialCategory'] as String?;
            final initialDescription = args['initialDescription'] as String?;
            final initialQuantity = args['initialQuantity'] as int? ??
                (int.tryParse(args['quantity']?.toString() ??
                        args['qty']?.toString() ??
                        '') ??
                    1);

            return _buildRoute(
              ProductDetailsScreen(
                shopId: shopId,
                imageUrl: imageUrl,
                imageUrls: imageUrls,
                imageCount: imageCount,
                docId: docId,
                initialName: initialName,
                initialPrice: initialPrice,
                initialCategory: initialCategory,
                initialDescription: initialDescription,
                initialQuantity: initialQuantity,
              ),
              settings,
            );

          default:
            return _buildRoute(
              const LoginScreen(),
              settings,
            );
        }
      },
    );
  }

  PageRouteBuilder _buildRoute(
    Widget screen,
    RouteSettings settings,
  ) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, _, _) => screen,
      transitionsBuilder: (_, animation, _, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeIn,
          ),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 250),
    );
  }
}