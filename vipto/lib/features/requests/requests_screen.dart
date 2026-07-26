import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/vipto_widgets.dart';
import '../../models/request_model.dart';
import '../../services/firestore_service.dart';
import '../../services/session_service.dart';
import '../home/widgets/login_bottom_sheet.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  bool _loggedIn = false;
  String? _userId;
  bool _checkingAuth = true;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final loggedIn = await SessionService.instance.isLoggedIn();
    final userId = await SessionService.instance.getUserId();
    if (mounted) {
      setState(() {
        _loggedIn = loggedIn;
        _userId = userId;
        _checkingAuth = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.vGray,
      body: Column(
        children: [
          // ── Top Bar ────────────────────────────────────────────────────────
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
                  'My Requests',
                  style: TextStyle(
                      color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),

          // ── Body ──────────────────────────────────────────────────────────
          Expanded(
            child: _checkingAuth
                ? const Center(child: CircularProgressIndicator(color: AppColors.vBlue))
                : !_loggedIn
                    ? _NotLoggedIn(onLogin: () async {
                        await showLoginBottomSheet(context, onSuccess: _checkAuth);
                      })
                    : (_userId != null
                        ? _RequestsList(userId: _userId!)
                        : const Center(child: Text('User not found'))),
          ),
        ],
      ),
    );
  }
}

class _NotLoggedIn extends StatelessWidget {
  final VoidCallback onLogin;

  const _NotLoggedIn({required this.onLogin});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.receipt_long_rounded,
      title: 'Sign in to view requests',
      subtitle: 'Your availability requests will appear here once you sign in.',
      buttonLabel: 'Sign In',
      onButton: onLogin,
    );
  }
}

class _RequestsList extends StatelessWidget {
  final String userId;

  const _RequestsList({required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<RequestModel>>(
      stream: FirestoreService.instance.streamUserRequests(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.vBlue));
        }

        if (snapshot.hasError) {
          return EmptyState(
            icon: Icons.wifi_off_rounded,
            title: 'Failed to load',
            subtitle: 'Could not fetch your requests.',
          );
        }

        final requests = snapshot.data ?? [];

        if (requests.isEmpty) {
          return const EmptyState(
            icon: Icons.inbox_rounded,
            title: 'No requests yet',
            subtitle: 'Browse products and check availability to send a request.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
          itemCount: requests.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) => _RequestCard(request: requests[i]),
        );
      },
    );
  }
}

class _RequestCard extends StatelessWidget {
  final RequestModel request;

  const _RequestCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.vBorderLight, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: request.imageUrl.isNotEmpty
                ? ViptoImage(url: request.imageUrl, width: 60, height: 60, borderRadius: 10)
                : Container(
                    width: 60,
                    height: 60,
                    color: AppColors.vSlate,
                    child: const Icon(Icons.inventory_2_rounded,
                        size: 24, color: AppColors.vBorderLight),
                  ),
          ),
          const SizedBox(width: 12),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.productName.isNotEmpty ? request.productName : 'Product',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.vText),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  request.shopName.isNotEmpty ? request.shopName : 'Store',
                  style: const TextStyle(fontSize: 11, color: AppColors.vSub),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    StatusBadge(status: request.status),
                    const Spacer(),
                    Text(
                      _timeAgo(request.createdAt),
                      style: const TextStyle(fontSize: 9, color: AppColors.vSub),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(String iso) {
    try {
      final dt = DateTime.parse(iso);
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (_) {
      return '';
    }
  }
}
