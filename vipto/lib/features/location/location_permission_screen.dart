import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/vipto_widgets.dart';
import '../../services/location_service.dart';

class LocationPermissionScreen extends StatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  State<LocationPermissionScreen> createState() => _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen> {
  bool _loading = false;
  String? _error;

  Future<void> _requestPermission() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final serviceEnabled = await LocationService.instance.isServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _loading = false;
        _error = 'Location services are disabled. Please enable them in Settings.';
      });
      return;
    }

    LocationPermission permission = await LocationService.instance.checkPermission();

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _loading = false;
        _error = 'Location permission is permanently denied. Please enable it in app settings.';
      });
      await Geolocator.openAppSettings();
      return;
    }

    if (permission == LocationPermission.denied) {
      permission = await LocationService.instance.requestPermission();
    }

    if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
      await LocationService.instance.getCurrentPosition();
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    } else {
      setState(() {
        _loading = false;
        _error = 'Location permission denied. We need it to show nearby products.';
      });
    }
  }

  void _skipForNow() {
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.vBluePale,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  size: 48,
                  color: AppColors.vBlue,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Find stores near you',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.vText,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Vipto uses your location to show products from nearby stores. Your location is never shared with anyone.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.vSub,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: AppColors.vRed, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              const Spacer(),
              ViptoPrimaryButton(
                label: 'Allow Location Access',
                icon: Icons.location_on_rounded,
                isLoading: _loading,
                onTap: _requestPermission,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _skipForNow,
                child: const Text(
                  'Skip for now',
                  style: TextStyle(color: AppColors.vSub, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
