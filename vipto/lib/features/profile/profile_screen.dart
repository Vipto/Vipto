import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/session_service.dart';
import '../home/widgets/login_bottom_sheet.dart';

/// Profile & Settings Screen matching Screen 13 in the reference board.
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
        _name = session['name'] ?? 'John Doe';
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
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign out of Vipto?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        content: const Text('You can sign back in anytime to access your orders and saved stores.', style: TextStyle(fontSize: 13.5, color: Color(0xFF64748B))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Signed out successfully.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _name ?? 'John Doe';
    final displayEmail = _phone != null && _phone!.isNotEmpty ? '+91 $_phone' : 'john@example.com';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F4),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF071743)))
          : ListView(
              padding: const EdgeInsets.all(16),
              physics: const BouncingScrollPhysics(),
              children: [
                // 1. User Identity Header Card matching Screen 13
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Avatar circle with border
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFE2E8F0),
                          border: Border.all(color: const Color(0xFF071743), width: 2),
                        ),
                        child: ClipOval(
                          child: Container(
                            color: const Color(0xFF071743),
                            child: Center(
                              child: Text(
                                displayName[0].toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              displayEmail,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Edit Profile Icon Button
                      IconButton(
                        onPressed: () {
                          if (!_loggedIn) {
                            showLoginBottomSheet(context, onSuccess: _load);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Profile edit modal.')),
                            );
                          }
                        },
                        icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF475569)),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 2. Menu Navigation Options Card matching Screen 13
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      _ProfileMenuItem(
                        icon: Icons.receipt_long_outlined,
                        title: 'My Orders',
                        onTap: () {
                          // View active and past reservations
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Switch to Orders tab to track live pickup holds.')),
                          );
                        },
                      ),

                      const Divider(height: 1, indent: 52, color: Color(0xFFF1F5F9)),
                      _ProfileMenuItem(
                        icon: Icons.notifications_outlined,
                        title: 'Price Alerts',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Price drop alerts active for your saved wishlist items.')),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 52, color: Color(0xFFF1F5F9)),
                      _ProfileMenuItem(
                        icon: Icons.location_on_outlined,
                        title: 'Addresses',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Current pickup zone: Koregaon Park, Pune.')),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 52, color: Color(0xFFF1F5F9)),
                      _ProfileMenuItem(
                        icon: Icons.help_outline_rounded,
                        title: 'Help & Support',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Support helpline: +91 98765 43210 (10 AM - 8 PM).')),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 52, color: Color(0xFFF1F5F9)),
                      _ProfileMenuItem(
                        icon: Icons.settings_outlined,
                        title: 'Settings',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Push notifications & location permissions enabled.')),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 3. Auth Actions Card (Sign Out / Sign In)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: _loggedIn
                      ? _ProfileMenuItem(
                          icon: Icons.logout_rounded,
                          title: 'Sign Out',
                          iconColor: const Color(0xFFEF4444),
                          textColor: const Color(0xFFEF4444),
                          showChevron: false,
                          onTap: _logout,
                        )
                      : _ProfileMenuItem(
                          icon: Icons.login_rounded,
                          title: 'Sign In With Phone',
                          iconColor: const Color(0xFF13B981),
                          textColor: const Color(0xFF13B981),
                          showChevron: false,
                          onTap: () => showLoginBottomSheet(context, onSuccess: _load),
                        ),
                ),

                const SizedBox(height: 24),

                // App Version info
                const Center(
                  child: Text(
                    'Vipto v3.2.0 · Local Commerce Discovery',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF94A3B8),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color iconColor;
  final Color textColor;
  final bool showChevron;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor = const Color(0xFF334155),
    this.textColor = const Color(0xFF0F172A),
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      leading: Icon(icon, size: 22, color: iconColor),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
      trailing: showChevron
          ? const Icon(Icons.chevron_right_rounded, size: 20, color: Color(0xFF94A3B8))
          : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }
}
