import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/vipto_widgets.dart';
import '../../services/session_service.dart';
import '../home/widgets/login_bottom_sheet.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loggedIn = false;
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
    if (mounted) {
      setState(() {
        _loggedIn = loggedIn;
        _name = session['name'];
        _phone = session['phone'];
        _loading = false;
      });
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign out?'),
        content: const Text('You can sign in again anytime.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await SessionService.instance.clearSession();
      if (mounted) {
        setState(() {
          _loggedIn = false;
          _name = null;
          _phone = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.vGray,
      body: Column(
        children: [
          Container(
            color: AppColors.vBlue,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 6,
              left: 16,
              right: 16,
              bottom: 14,
            ),
            child: const Row(
              children: [
                Text(
                  'Profile',
                  style: TextStyle(
                      color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.vBlue))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _loggedIn
                        ? _LoggedInProfile(
                            name: _name ?? 'User',
                            phone: _phone ?? '',
                            onLogout: _logout,
                          )
                        : _GuestProfile(onLogin: () async {
                            await showLoginBottomSheet(context, onSuccess: _load);
                          }),
                  ),
          ),
        ],
      ),
    );
  }
}

class _LoggedInProfile extends StatelessWidget {
  final String name;
  final String phone;
  final VoidCallback onLogout;

  const _LoggedInProfile({
    required this.name,
    required this.phone,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final initials = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return Column(
      children: [
        const SizedBox(height: 16),
        // Avatar
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.vBlue,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Center(
            child: Text(
              initials,
              style: const TextStyle(
                  fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(name,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.vText)),
        const SizedBox(height: 4),
        Text('+91 $phone',
            style: const TextStyle(fontSize: 13, color: AppColors.vSub)),

        const SizedBox(height: 24),

        // Info card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.vBorderLight, width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Account Info',
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.vText)),
              const SizedBox(height: 12),
              _InfoRow(icon: Icons.person_rounded, label: 'Name', value: name),
              const Divider(color: AppColors.vBorderLight, height: 20),
              _InfoRow(icon: Icons.phone_rounded, label: 'Phone', value: '+91 $phone'),
              const Divider(color: AppColors.vBorderLight, height: 20),
              _InfoRow(icon: Icons.shield_rounded, label: 'Role', value: 'Buyer'),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // App info card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.vBorderLight, width: 0.5),
          ),
              child: Column(
                children: [
                _InfoRow(icon: Icons.info_rounded, label: 'Version', value: '1.0.0'),
                const Divider(color: AppColors.vBorderLight, height: 20),
                _InfoRow(icon: Icons.store_rounded, label: 'App', value: 'Vipto Customer'),
                const Divider(color: AppColors.vBorderLight, height: 20),
                // Privacy Policy link
                InkWell(
                  onTap: () => Navigator.pushNamed(context, AppRoutes.privacyPolicy),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: const [
                        Icon(Icons.privacy_tip_rounded, size: 14, color: AppColors.vSub),
                        SizedBox(width: 10),
                        Text('Privacy Policy', style: TextStyle(fontSize: 13, color: AppColors.vSub)),
                        Spacer(),
                        Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.vSub),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ),

        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded, size: 16, color: AppColors.vRed),
            label: const Text('Sign Out',
                style: TextStyle(color: AppColors.vRed, fontWeight: FontWeight.w600)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.vRed, width: 1),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.vSub),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.vSub)),
        const Spacer(),
        Text(value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.vText)),
      ],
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
        const SizedBox(height: 40),
        EmptyState(
          icon: Icons.person_outline_rounded,
          title: 'You\'re browsing as guest',
          subtitle: 'Sign in to track requests and see your activity.',
          buttonLabel: 'Sign In',
          onButton: onLogin,
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.vBorderLight, width: 0.5),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('About Vipto',
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.vText)),
              SizedBox(height: 8),
              Text(
                'Vipto helps you discover products at nearby local stores. Browse without logging in, and sign in only when you want to check availability.',
                style: TextStyle(fontSize: 12, color: AppColors.vSub, height: 1.6),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
