import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/theme/tokens.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/vipto_widgets.dart';
import '../../services/location_service.dart';

class LocationPermissionScreen extends StatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  State<LocationPermissionScreen> createState() => _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen>
    with SingleTickerProviderStateMixin {
  bool _loading = false;
  String? _error;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _requestPermission() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final serviceEnabled = await LocationService.instance.isServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _loading = false;
        _error = 'Location services are disabled. Please enable GPS in device settings.';
      });
      return;
    }

    LocationPermission permission = await LocationService.instance.checkPermission();

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _loading = false;
        _error = 'Location permission is permanently denied. Please enable it in Settings.';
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
        _error = 'Location permission denied. You can select your area manually below.';
      });
    }
  }

  void _showManualLocationSheet() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColorPalette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      builder: (context) => const _ManualCityPickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorPalette.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(flex: 2),
              // Radar Pulsing Illustration
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer Radar Ring
                      Transform.scale(
                        scale: _pulseAnimation.value * 1.25,
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColorPalette.primary50.withValues(
                              alpha: (1.2 - _pulseController.value * 0.5).clamp(0.1, 0.6),
                            ),
                          ),
                        ),
                      ),
                      // Middle Radar Ring
                      Transform.scale(
                        scale: _pulseAnimation.value,
                        child: Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColorPalette.primary100.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                      // Core Pin Container
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColorPalette.primary500,
                              Color(0xFF1E3BB8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          boxShadow: [
                            BoxShadow(
                              color: AppColorPalette.primary500.withValues(alpha: 0.35),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.location_on_rounded,
                          size: 42,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xxxl),

              // Title
              Text(
                'Discover In-Stock Products Around You',
                style: AppTypography.h2.copyWith(
                  color: AppColorPalette.textPrimary,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),

              // Subtitle
              Text(
                'Vipto connects digital search with physical neighborhood stores so you can verify live shelf stock and buy offline without waiting for delivery.',
                style: AppTypography.body.copyWith(
                  color: AppColorPalette.textSecondary,
                  fontSize: 14,
                  height: 1.55,
                ),
                textAlign: TextAlign.center,
              ),

              if (_error != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorPalette.error50,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: AppColorPalette.error200),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColorPalette.error600,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          _error!,
                          style: AppTypography.caption.copyWith(
                            color: AppColorPalette.error700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const Spacer(flex: 3),

              // Primary CTA
              ViptoPrimaryButton(
                label: 'Allow GPS Location',
                icon: Icons.my_location_rounded,
                isLoading: _loading,
                onTap: _requestPermission,
              ),
              const SizedBox(height: AppSpacing.md),

              // Secondary Action (Manual area picker fallback)
              ViptoSecondaryButton(
                label: 'Choose Area / City Manually',
                icon: Icons.map_outlined,
                onTap: _showManualLocationSheet,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ManualCityPickerSheet extends StatelessWidget {
  const _ManualCityPickerSheet();

  static const List<Map<String, dynamic>> _popularAreas = [
    {
      'city': 'Pune',
      'area': 'Kothrud / Deccan',
      'lat': 18.5074,
      'lng': 73.8077,
      'popular': true,
    },
    {
      'city': 'Pune',
      'area': 'Baner / Aundh',
      'lat': 18.5590,
      'lng': 73.7868,
      'popular': true,
    },
    {
      'city': 'Pune',
      'area': 'Viman Nagar / Kharadi',
      'lat': 18.5679,
      'lng': 73.9143,
      'popular': true,
    },
    {
      'city': 'Pune',
      'area': 'Hinjewadi IT Park',
      'lat': 18.5913,
      'lng': 73.7389,
      'popular': false,
    },
    {
      'city': 'Mumbai',
      'area': 'Andheri / Bandra West',
      'lat': 19.1136,
      'lng': 72.8697,
      'popular': true,
    },
    {
      'city': 'Bengaluru',
      'area': 'Koramangala / Indiranagar',
      'lat': 12.9352,
      'lng': 77.6245,
      'popular': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColorPalette.neutral300,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Select Your Neighborhood',
              style: AppTypography.h3.copyWith(
                color: AppColorPalette.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Pick an area to explore verified local stores and live inventory.',
              style: AppTypography.caption.copyWith(
                color: AppColorPalette.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _popularAreas.length,
              separatorBuilder: (context, index) => const Divider(height: 1, color: AppColorPalette.neutral200),
              itemBuilder: (context, index) {
                final item = _popularAreas[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColorPalette.primary50,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(
                      Icons.location_city_rounded,
                      color: AppColorPalette.primary500,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    '${item['area']}, ${item['city']}',
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColorPalette.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppColorPalette.textTertiary,
                  ),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    Navigator.pop(context);
                    Navigator.pushReplacementNamed(context, AppRoutes.home);
                  },
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
