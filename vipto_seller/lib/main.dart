import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';

import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';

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

  // CHECK LOGIN STATUS
  final prefs = await SharedPreferences.getInstance();

  final bool isLoggedIn =
      prefs.getBool('isLoggedIn') ?? false;

  final String savedPhone =
      prefs.getString('phone') ?? '';

  runApp(
    ViptoSellerApp(
      isLoggedIn: isLoggedIn,
      savedPhone: savedPhone,
    ),
  );
}

class ViptoSellerApp extends StatelessWidget {
  final bool isLoggedIn;
  final String savedPhone;

  const ViptoSellerApp({
    super.key,
    required this.isLoggedIn,
    required this.savedPhone,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,

      // AUTO LOGIN
      home: isLoggedIn
          ? MainScaffold(phone: savedPhone)
          : const LoginScreen(),

      onGenerateRoute: (settings) {
        switch (settings.name) {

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
            final phone =
                settings.arguments as String? ?? '';

            return _buildRoute(
              MainScaffold(phone: phone),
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