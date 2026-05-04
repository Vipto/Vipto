import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'features/splash/presentation/splash_screen.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/onboarding/presentation/store_setup_screen.dart';
import 'features/home/presentation/screens/main_scaffold.dart';
import 'features/upload/presentation/screens/upload_screens.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
      initialRoute: AppRoutes.splash,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppRoutes.splash:
            return _buildRoute(const SplashScreen(), settings);
          case AppRoutes.login:
            return _buildRoute(const LoginScreen(), settings);
          case AppRoutes.otpVerify:
            final phone = settings.arguments as String? ?? '';
            return _buildRoute(OtpVerifyScreen(phone: phone), settings);
          case AppRoutes.storeSetup:
            return _buildRoute(const StoreSetupScreen(), settings);
          case AppRoutes.storeLocation:
            return _buildRoute(const StoreLocationScreen(), settings);
          case AppRoutes.main:
            return _buildRoute(const MainScaffold(), settings);
          case AppRoutes.uploadStep1:
            return _buildRoute(const UploadStep1Screen(), settings);
          case AppRoutes.uploadStep2:
            return _buildRoute(const UploadStep2Screen(), settings);
          case AppRoutes.uploadStep3:
            return _buildRoute(const UploadStep3Screen(), settings);
          default:
            return _buildRoute(const MainScaffold(), settings);
        }
      },
    );
  }

  PageRouteBuilder _buildRoute(Widget screen, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => screen,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 250),
    );
  }
}
