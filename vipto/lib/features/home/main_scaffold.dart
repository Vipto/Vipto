import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/tokens.dart';
import '../../models/request_model.dart';
import '../../services/firestore_service.dart';
import '../../services/session_service.dart';
import '../home/home_screen.dart';
import '../requests/requests_screen.dart';
import '../profile/profile_screen.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;
  String? _userId;

  final List<Widget> _screens = const [
    HomeScreen(),
    RequestsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final userId = await SessionService.instance.getUserId();
    if (mounted && userId != _userId) {
      setState(() => _userId = userId);
    }
  }

  void _onTabSelected(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
    _loadUser();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorPalette.neutral50,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColorPalette.surface,
          border: const Border(
            top: BorderSide(
              color: AppColorPalette.neutral200,
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColorPalette.primaryDark.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavDockItem(
                  index: 0,
                  currentIndex: _currentIndex,
                  icon: Icons.home_rounded,
                  activeIcon: Icons.home_filled,
                  label: 'Home',
                  onTap: () => _onTabSelected(0),
                ),
                _NavDockRequestsItem(
                  index: 1,
                  currentIndex: _currentIndex,
                  icon: Icons.receipt_long_outlined,
                  activeIcon: Icons.receipt_long_rounded,
                  label: 'Requests',
                  userId: _userId,
                  onTap: () => _onTabSelected(1),
                ),
                _NavDockItem(
                  index: 2,
                  currentIndex: _currentIndex,
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Profile',
                  onTap: () => _onTabSelected(2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavDockItem extends StatelessWidget {
  final int index;
  final int currentIndex;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final VoidCallback onTap;

  const _NavDockItem({
    required this.index,
    required this.currentIndex,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.onTap,
  });

  bool get isActive => index == currentIndex;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: AppAnimations.fast,
        curve: AppAnimations.curveStandard,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: isActive ? AppColorPalette.primary50 : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: AnimatedScale(
          scale: isActive ? 1.05 : 1.0,
          duration: AppAnimations.fast,
          curve: Curves.easeOutBack,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isActive ? activeIcon : icon,
                size: 24,
                color: isActive
                    ? AppColorPalette.primary500
                    : AppColorPalette.textTertiary,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: AppTypography.labelSmall.copyWith(
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                  color: isActive
                      ? AppColorPalette.primary500
                      : AppColorPalette.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavDockRequestsItem extends StatelessWidget {
  final int index;
  final int currentIndex;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String? userId;
  final VoidCallback onTap;

  const _NavDockRequestsItem({
    required this.index,
    required this.currentIndex,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.userId,
    required this.onTap,
  });

  bool get isActive => index == currentIndex;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: AppAnimations.fast,
        curve: AppAnimations.curveStandard,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: isActive ? AppColorPalette.primary50 : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: AnimatedScale(
          scale: isActive ? 1.05 : 1.0,
          duration: AppAnimations.fast,
          curve: Curves.easeOutBack,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    isActive ? activeIcon : icon,
                    size: 24,
                    color: isActive
                        ? AppColorPalette.primary500
                        : AppColorPalette.textTertiary,
                  ),
                  if (userId != null)
                    Positioned(
                      top: -3,
                      right: -8,
                      child: StreamBuilder<List<RequestModel>>(
                        stream: FirestoreService.instance.streamUserRequests(userId!),
                        builder: (context, snapshot) {
                          final list = snapshot.data ?? [];
                          final activeCount = list
                              .where((r) => r.status.toLowerCase() == 'confirmed')
                              .length;

                          if (activeCount == 0) return const SizedBox.shrink();

                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColorPalette.success500,
                              borderRadius: BorderRadius.circular(AppRadius.full),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColorPalette.success500.withValues(alpha: 0.4),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '$activeCount',
                              style: AppTypography.caption.copyWith(
                                color: AppColorPalette.primaryDark,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                height: 1,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: AppTypography.labelSmall.copyWith(
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                  color: isActive
                      ? AppColorPalette.primary500
                      : AppColorPalette.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
