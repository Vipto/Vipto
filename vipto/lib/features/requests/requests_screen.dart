import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/tokens.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/vipto_widgets.dart';
import '../../models/request_model.dart';
import '../../services/firestore_service.dart';
import '../../services/session_service.dart';
import '../../services/maps_service.dart';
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
  String _selectedFilter = 'All'; // All, Confirmed, Pending, Rejected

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
      backgroundColor: AppColorPalette.neutral50,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Header ────────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              color: AppColorPalette.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'My Requests',
                        style: AppTypography.h2.copyWith(
                          color: AppColorPalette.textPrimary,
                          fontWeight: FontWeight.w900,
                          fontSize: 22,
                        ),
                      ),
                      const Spacer(),
                      if (_loggedIn)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColorPalette.primary50,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.bolt_rounded,
                                size: 14,
                                color: AppColorPalette.primary500,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Live Stock Tracking',
                                style: AppTypography.caption.copyWith(
                                  color: AppColorPalette.primary500,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Real-time availability responses from nearby store owners.',
                    style: AppTypography.caption.copyWith(
                      color: AppColorPalette.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  if (_loggedIn) ...[
                    const SizedBox(height: AppSpacing.md),
                    // Filter Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          _FilterChip(
                            label: 'All',
                            isSelected: _selectedFilter == 'All',
                            onTap: () => setState(() => _selectedFilter = 'All'),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          _FilterChip(
                            label: 'Available (Confirmed)',
                            icon: Icons.check_circle_rounded,
                            isSelected: _selectedFilter == 'Confirmed',
                            onTap: () => setState(() => _selectedFilter = 'Confirmed'),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          _FilterChip(
                            label: 'Pending',
                            icon: Icons.access_time_rounded,
                            isSelected: _selectedFilter == 'Pending',
                            onTap: () => setState(() => _selectedFilter = 'Pending'),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          _FilterChip(
                            label: 'Not Available',
                            icon: Icons.cancel_outlined,
                            isSelected: _selectedFilter == 'Rejected',
                            onTap: () => setState(() => _selectedFilter = 'Rejected'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Divider(height: 1, color: AppColorPalette.neutral200),

            // ── Body ──────────────────────────────────────────────────────────
            Expanded(
              child: _checkingAuth
                  ? const _RequestsLoadingShimmer()
                  : !_loggedIn
                      ? _NotLoggedIn(onLogin: () async {
                          await showLoginBottomSheet(context, onSuccess: _checkAuth);
                        })
                      : (_userId != null
                          ? _RequestsList(
                              userId: _userId!,
                              filter: _selectedFilter,
                            )
                          : const Center(child: Text('User session not found'))),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: AppAnimations.fast,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColorPalette.primary500 : AppColorPalette.neutral100,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: isSelected ? AppColorPalette.primary500 : AppColorPalette.neutral200,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13,
                color: isSelected ? Colors.white : AppColorPalette.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? Colors.white : AppColorPalette.textSecondary,
              ),
            ),
          ],
        ),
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
      title: 'Sign In to View Requests',
      subtitle:
          'When you check availability at nearby stores, you can track merchant confirmations and get directions right here.',
      buttonLabel: 'Sign In with Phone',
      onButton: onLogin,
    );
  }
}

class _RequestsList extends StatelessWidget {
  final String userId;
  final String filter;

  const _RequestsList({
    required this.userId,
    required this.filter,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<RequestModel>>(
      stream: FirestoreService.instance.streamUserRequests(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _RequestsLoadingShimmer();
        }

        if (snapshot.hasError) {
          return const EmptyState(
            icon: Icons.wifi_off_rounded,
            title: 'Unable to Load Requests',
            subtitle: 'Could not fetch your active requests. Please check internet connection.',
          );
        }

        final allRequests = snapshot.data ?? [];

        final filtered = allRequests.where((r) {
          if (filter == 'All') return true;
          if (filter == 'Confirmed') return r.status.toLowerCase() == 'confirmed';
          if (filter == 'Pending') return r.status.toLowerCase() == 'pending';
          if (filter == 'Rejected') return r.status.toLowerCase() == 'rejected';
          return true;
        }).toList();

        if (filtered.isEmpty) {
          return EmptyState(
            icon: filter == 'All'
                ? Icons.inbox_rounded
                : (filter == 'Confirmed' ? Icons.check_circle_outline : Icons.pending_actions_rounded),
            title: filter == 'All' ? 'No Requests Yet' : 'No $filter Requests',
            subtitle: filter == 'All'
                ? 'Discover products on the home feed and tap "Check Availability" to send a request.'
                : 'You have no requests matching this status right now.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.mega,
          ),
          physics: const BouncingScrollPhysics(),
          itemCount: filtered.length,
          separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) => _ActionableRequestCard(request: filtered[index]),
        );
      },
    );
  }
}

class _ActionableRequestCard extends StatelessWidget {
  final RequestModel request;

  const _ActionableRequestCard({required this.request});

  bool get _isConfirmed => request.status.toLowerCase() == 'confirmed';
  bool get _isPending => request.status.toLowerCase() == 'pending';
  bool get _isRejected => request.status.toLowerCase() == 'rejected';

  Future<void> _openDirections() async {
    HapticFeedback.lightImpact();
    // Use store address/name query
    await MapsService.openMaps(
      lat: '0',
      lng: '0',
      label: request.shopName.isNotEmpty ? request.shopName : 'Store',
    );
  }

  Future<void> _callStore() async {
    HapticFeedback.lightImpact();
    final phone = request.buyerPhone.trim();
    if (phone.isEmpty) return;
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = _isConfirmed
        ? AppColorPalette.success500.withValues(alpha: 0.5)
        : (_isPending ? AppColorPalette.warning500.withValues(alpha: 0.3) : AppColorPalette.neutral200);

    return Container(
      decoration: BoxDecoration(
        color: AppColorPalette.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: borderColor, width: _isConfirmed ? 1.5 : 1),
        boxShadow: _isConfirmed ? AppShadows.level2 : AppShadows.level1,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: request.imageUrl.isNotEmpty
                    ? ViptoImage(
                        url: request.imageUrl,
                        width: 68,
                        height: 68,
                        borderRadius: AppRadius.sm,
                      )
                    : Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: AppColorPalette.neutral100,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: const Icon(
                          Icons.inventory_2_rounded,
                          size: 28,
                          color: AppColorPalette.neutral400,
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.md),

              // Info Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusBadge(status: request.status),
                        const Spacer(),
                        Text(
                          _timeAgo(request.createdAt),
                          style: AppTypography.caption.copyWith(
                            color: AppColorPalette.textTertiary,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      request.productName.isNotEmpty ? request.productName : 'Product',
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColorPalette.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.storefront_rounded,
                          size: 13,
                          color: AppColorPalette.textTertiary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            request.shopName.isNotEmpty ? request.shopName : 'Nearby Store',
                            style: AppTypography.caption.copyWith(
                              color: AppColorPalette.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Contextual action / status strip
          if (_isConfirmed) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColorPalette.success50,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: AppColorPalette.success200),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: AppColorPalette.successDark,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Store confirmed item is in stock! Ready for pickup.',
                      style: AppTypography.caption.copyWith(
                        color: AppColorPalette.successDark,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _openDirections,
                    icon: const Icon(Icons.directions_rounded, size: 16),
                    label: const Text('Get Directions'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColorPalette.primary500,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      elevation: 0,
                    ),
                  ),
                ),
                if (request.buyerPhone.isNotEmpty) ...[
                  const SizedBox(width: AppSpacing.sm),
                  IconButton(
                    onPressed: _callStore,
                    icon: const Icon(Icons.phone_in_talk_rounded),
                    color: AppColorPalette.primary500,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColorPalette.primary50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ] else if (_isPending) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColorPalette.warning50,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.hourglass_top_rounded,
                    size: 14,
                    color: AppColorPalette.warning700,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Store is checking physical shelf inventory...',
                      style: AppTypography.caption.copyWith(
                        color: AppColorPalette.warning700,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (_isRejected) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Merchant marked this item as currently out of stock.',
                    style: AppTypography.caption.copyWith(
                      color: AppColorPalette.textTertiary,
                      fontSize: 11,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    Navigator.pushNamed(context, AppRoutes.home);
                  },
                  child: Text(
                    'Find Similar',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColorPalette.primary500,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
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

class _RequestsLoadingShimmer extends StatelessWidget {
  const _RequestsLoadingShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 4,
      separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) => Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColorPalette.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColorPalette.neutral200),
        ),
        child: const Row(
          children: [
            ShimmerBox(
              width: 64,
              height: 64,
              borderRadius: AppRadius.sm,
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 80, height: 14, borderRadius: AppRadius.xs),
                  SizedBox(height: AppSpacing.sm),
                  ShimmerBox(width: 160, height: 16, borderRadius: AppRadius.xs),
                  SizedBox(height: AppSpacing.xs),
                  ShimmerBox(width: 100, height: 12, borderRadius: AppRadius.xs),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
