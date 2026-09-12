import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/tokens.dart';
import '../../services/location_service.dart';

/// Premium brand splash screen using exact vipto_logo.png asset with ambient brand aura.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  late Animation<double> _glowAnim;
  late Animation<double> _taglineFade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );

    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.85, curve: Curves.easeOutBack),
      ),
    );

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.easeIn),
      ),
    );

    _glowAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.30, 1.0, curve: Curves.easeOut),
      ),
    );

    _taglineFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.45, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.forward();
    _checkAndNavigate();
  }

  Future<void> _checkAndNavigate() async {
    // Run entrance animation and permission checks concurrently
    final results = await Future.wait([
      Future.delayed(const Duration(milliseconds: 750)),
      LocationService.instance.checkPermission(),
      LocationService.instance.isServiceEnabled(),
    ]);

    if (!mounted) return;

    final permission = results[1] as LocationPermission;
    final serviceEnabled = results[2] as bool;

    if (!serviceEnabled ||
        permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      Navigator.pushReplacementNamed(context, AppRoutes.locationPermission);
      return;
    }

    // Pre-fetch position in background
    LocationService.instance.getCurrentPosition();
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorPalette.navy900,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-0.6, -1.0),
            end: Alignment(0.6, 1.0),
            colors: [
              AppColorPalette.navy900,
              AppColorPalette.navy800,
              Color(0xFF0F1B4C),
            ],
            stops: [0.0, 0.65, 1.0],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => FadeTransition(
              opacity: _fadeAnim,
              child: ScaleTransition(
                scale: _scaleAnim,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Brand Logo with Ambient Mint Glow
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Ambient Mint Glow Orb
                        Opacity(
                          opacity: (_glowAnim.value * 0.22).clamp(0.0, 1.0),
                          child: Container(
                            width: 150 * (0.9 + (_glowAnim.value * 0.15)),
                            height: 150 * (0.9 + (_glowAnim.value * 0.15)),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  AppColorPalette.mint,
                                  AppColorPalette.mint.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Exact Vipto Logo Asset Container
                        Container(
                          width: 104,
                          height: 104,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.45),
                                blurRadius: 36,
                                offset: const Offset(0, 16),
                                spreadRadius: -4,
                              ),
                              BoxShadow(
                                color: AppColorPalette.mint.withValues(
                                  alpha: (_glowAnim.value * 0.25).clamp(0.0, 1.0),
                                ),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/images/vipto_logo.png',
                            width: 104,
                            height: 104,
                            fit: BoxFit.cover,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.xxl),

                    // Tagline with smooth fade
                    FadeTransition(
                      opacity: _taglineFade,
                      child: Text(
                        'Search Online · Confirm · Buy Offline',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.75),
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
