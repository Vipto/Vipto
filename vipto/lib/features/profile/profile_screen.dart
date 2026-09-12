import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/tokens.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/vipto_widgets.dart';
import '../../models/request_model.dart';
import '../../services/firestore_service.dart';
import '../../services/session_service.dart';
import '../home/widgets/login_bottom_sheet.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loggedIn = false;
  String? _userId;
  String? _name;
  String? _phone;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loggedIn = await SessionService.instance.isLoggedIn();
    final session = await SessionService.instance.getSessionData();
    final userId = await SessionService.instance.getUserId();

    if (mounted) {
      setState(() {
        _loggedIn = loggedIn;
        _userId = userId;
        _name = session['name'];
        _phone = session['phone'];
        _loading = false;
      });
    }
  }

  Future<void> _logout() async {
    HapticFeedback.lightImpact();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColorPalette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        title: Text(
          'Sign out of Vipto?',
          style: AppTypography.title.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          'You can sign back in anytime with your phone number to view past requests.',
          style: AppTypography.body.copyWith(
            color: AppColorPalette.textSecondary,
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: AppTypography.labelLarge.copyWith(
                color: AppColorPalette.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColorPalette.error500,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await SessionService.instance.clearSession();
      if (mounted) {
        setState(() {
          _loggedIn = false;
          _userId = null;
          _name = null;
          _phone = null;
        });
        ViptoSnackbar.show(
          context,
          message: 'Signed out successfully.',
          isSuccess: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorPalette.neutral50,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              color: AppColorPalette.surface,
              child: Row(
                children: [
                  Text(
                    'Profile & Account',
                    style: AppTypography.h2.copyWith(
                      color: AppColorPalette.textPrimary,
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColorPalette.neutral200),

            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColorPalette.primary500,
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      physics: const BouncingScrollPhysics(),
                      child: _loggedIn
                          ? _LoggedInProfile(
                              userId: _userId,
                              name: _name ?? 'Vipto User',
                              phone: _phone ?? '',
                              onLogout: _logout,
                            )
                          : _GuestProfile(onLogin: () async {
                              await showLoginBottomSheet(
                                context,
                                onSuccess: _load,
                              );
                            }),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoggedInProfile extends StatelessWidget {
  final String? userId;
  final String name;
  final String phone;
  final VoidCallback onLogout;

  const _LoggedInProfile({
    required this.userId,
    required this.name,
    required this.phone,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final initials = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return Column(
      children: [
        // User Identity Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColorPalette.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColorPalette.neutral200),
            boxShadow: AppShadows.level1,
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColorPalette.primary500,
                      Color(0xFF162D91),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: AppTypography.displayLarge.copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: AppTypography.title.copyWith(
                        color: AppColorPalette.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      phone.isNotEmpty ? '+91 $phone' : 'Phone verified',
                      style: AppTypography.caption.copyWith(
                        color: AppColorPalette.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColorPalette.success50,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 12,
                            color: AppColorPalette.successDark,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Active Customer',
                            style: AppTypography.caption.copyWith(
                              color: AppColorPalette.successDark,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Live stats card
        if (userId != null)
          StreamBuilder<List<RequestModel>>(
            stream: FirestoreService.instance.streamUserRequests(userId!),
            builder: (context, snapshot) {
              final requests = snapshot.data ?? [];
              final confirmed = requests
                  .where((r) => r.status.toLowerCase() == 'confirmed')
                  .length;

              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColorPalette.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColorPalette.neutral200),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            '${requests.length}',
                            style: AppTypography.displayLarge.copyWith(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColorPalette.primary500,
                            ),
                          ),
                          Text(
                            'Total Inquiries',
                            style: AppTypography.caption.copyWith(
                              color: AppColorPalette.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 32,
                      color: AppColorPalette.neutral200,
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            '$confirmed',
                            style: AppTypography.displayLarge.copyWith(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColorPalette.successDark,
                            ),
                          ),
                          Text(
                            'Confirmed In-Stock',
                            style: AppTypography.caption.copyWith(
                              color: AppColorPalette.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        const SizedBox(height: AppSpacing.md),

        // Settings / App Info Container
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColorPalette.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColorPalette.neutral200),
            boxShadow: AppShadows.level1,
          ),
          child: Column(
            children: [
              _SettingTile(
                icon: Icons.shield_outlined,
                title: 'Privacy Policy',
                subtitle: 'Data usage & location policies',
                onTap: () => Navigator.pushNamed(context, AppRoutes.privacyPolicy),
              ),
              const Divider(height: 1, color: AppColorPalette.neutral200),
              const _SettingTile(
                icon: Icons.info_outline_rounded,
                title: 'Vipto Customer App',
                subtitle: 'Version 1.0.0 (Production Build)',
                onTap: null,
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.xxl),

        // Sign Out Button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(
              Icons.logout_rounded,
              size: 18,
              color: AppColorPalette.error500,
            ),
            label: Text(
              'Sign Out',
              style: AppTypography.labelLarge.copyWith(
                color: AppColorPalette.error500,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(
                color: AppColorPalette.error200,
                width: 1.2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.mega),
      ],
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColorPalette.neutral100,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: AppColorPalette.primary500,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColorPalette.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: AppTypography.caption.copyWith(
                        color: AppColorPalette.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColorPalette.textTertiary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuestProfile extends StatelessWidget {
  final VoidCallback onLogin;

  const _GuestProfile({required this.onLogin});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: AppSpacing.xl),
        EmptyState(
          icon: Icons.person_outline_rounded,
          title: 'Guest Browsing Mode',
          subtitle:
              'Sign in to track real-time stock confirmations from stores, manage inquiries, and access full customer features.',
          buttonLabel: 'Sign In / Register',
          onButton: onLogin,
        ),
        const SizedBox(height: AppSpacing.xl),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColorPalette.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColorPalette.neutral200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'About Vipto Concept',
                style: AppTypography.title.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Search online, confirm real-time stock availability with physical neighborhood stores, and purchase directly offline without waiting for delivery.',
                style: AppTypography.body.copyWith(
                  color: AppColorPalette.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
