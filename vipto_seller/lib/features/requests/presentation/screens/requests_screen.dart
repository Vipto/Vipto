import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/core/widgets/vipto_widgets.dart';
import 'package:vipto_seller/features/requests/domain/request_model.dart';

class RequestsScreen extends StatefulWidget {
  final String shopId;

  const RequestsScreen({
    super.key,
    required this.shopId,
  });

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen>
    with SingleTickerProviderStateMixin {

  late Stream<QuerySnapshot> _requestStream;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 4, vsync: this);

    // ✅ FIX: widget.shopId used safely here
    _requestStream = FirebaseFirestore.instance
        .collection('requests')
        .where('shopId', isEqualTo: widget.shopId)
       // .orderBy('createdAt', descending: true)
        .snapshots();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _updateStatus(String requestId, String status) async {
    await FirebaseFirestore.instance
        .collection('requests')
        .doc(requestId)
        .update({
      'status': status,
      'respondedAt': DateTime.now().toIso8601String(),
    });
  }

  void _confirm(String id) async {
    HapticFeedback.lightImpact();
    await _updateStatus(id, 'confirmed');
    ViptoSnackbar.show(
      context,
      message: "✓ Buyer notified — they're on the way!",
      isSuccess: true,
    );
  }

  void _reject(String id) async {
    HapticFeedback.lightImpact();
    await _updateStatus(id, 'rejected');
    ViptoSnackbar.show(
      context,
      message: "Request rejected",
      isError: true,
    );
  }

  List<QueryDocumentSnapshot> _filterDocs(
      List<QueryDocumentSnapshot> docs, int tabIndex) {
    switch (tabIndex) {
      case 1:
        return docs.where((d) => (d['status'] ?? '') == 'pending').toList();
      case 2:
        return docs.where((d) => (d['status'] ?? '') == 'confirmed').toList();
      case 3:
        return docs.where((d) => (d['status'] ?? '') == 'rejected').toList();
      default:
        return docs;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: Column(
        children: [
          // ─── TOP BAR ───
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E3A8A), Color(0xFF1A3380)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x451E3A8A),
                  blurRadius: 16,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  SizedBox(
                    height: 56,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: StreamBuilder<QuerySnapshot>(
                        stream: _requestStream,
                        builder: (context, snapshot) {
                          final docs = snapshot.data?.docs ?? [];
                          final pendingCount = docs
                              .where((d) => (d['status'] ?? '') == 'pending')
                              .length;

                          return Row(
                            children: [
                              const Text(
                                'Buyer Requests',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const Spacer(),
                              if (pendingCount > 0)
                                _PendingBadge(count: pendingCount),
                            ],
                          );
                        },
                      ),
                    ),
                  ),

                  // Filter Tabs
                  StreamBuilder<QuerySnapshot>(
                    stream: _requestStream,
                    builder: (context, snapshot) {
                      final docs = snapshot.data?.docs ?? [];
                      final pendingCount = docs
                          .where((d) => (d['status'] ?? '') == 'pending')
                          .length;

                      return _FilterTabs(
                        controller: _tabController,
                        pendingCount: pendingCount,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // ─── BODY ───
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _requestStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const _RequestsSkeletonList();
                }

                return AnimatedBuilder(
                  animation: _tabController,
                  builder: (context, _) {
                    final allDocs = snapshot.data!.docs;
                    final filtered =
                        _filterDocs(allDocs, _tabController.index);

                    if (filtered.isEmpty) {
                      return _EmptyRequestsState(
                          tabIndex: _tabController.index);
                    }

                    return ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(top: 8, bottom: 80),
                      children: [
                        // Swipe hint
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.swipe_rounded,
                                size: 13,
                                color: Color(0xFF94A3B8),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Swipe right to confirm  •  left to reject',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontFamily: 'DM Sans',
                                  color: const Color(0xFF94A3B8),
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),

                        ...filtered.map((doc) {
                          final data =
                              doc.data() as Map<String, dynamic>;
                          final request =
                              RequestModel.fromMap(data, doc.id);
                          final isPending =
                              request.status == RequestStatus.pending;

                          return Dismissible(
                            key: ValueKey(request.id),
                            direction: isPending
                                ? DismissDirection.horizontal
                                : DismissDirection.none,
                            confirmDismiss: (direction) async {
                              if (direction ==
                                  DismissDirection.startToEnd) {
                                _confirm(request.id);
                              } else {
                                _reject(request.id);
                              }
                              return false;
                            },
                            background:
                                _SwipeBackground(isConfirm: true),
                            secondaryBackground:
                                _SwipeBackground(isConfirm: false),
                            child: _RequestCard(
                              request: request,
                              onConfirm: isPending
                                  ? () => _confirm(request.id)
                                  : null,
                              onReject: isPending
                                  ? () => _reject(request.id)
                                  : null,
                            ),
                          );
                        }).toList(),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// PENDING BADGE
// ─────────────────────────────────────────────
class _PendingBadge extends StatefulWidget {
  final int count;

  const _PendingBadge({required this.count});

  @override
  State<_PendingBadge> createState() => _PendingBadgeState();
}

class _PendingBadgeState extends State<_PendingBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.8, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        return Opacity(
          opacity: _pulse.value,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              '${widget.count} new',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontFamily: 'DM Sans',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
// FILTER TABS
// ─────────────────────────────────────────────
class _FilterTabs extends StatelessWidget {
  final TabController controller;
  final int pendingCount;

  const _FilterTabs({
    required this.controller,
    required this.pendingCount,
  });

  @override
  Widget build(BuildContext context) {
    final labels = [
      'All',
      pendingCount > 0 ? 'Pending ($pendingCount)' : 'Pending',
      'Confirmed',
      'Rejected',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
      child: Row(
        children: List.generate(labels.length, (i) {
          return AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              final isActive = controller.index == i;
              return GestureDetector(
                onTap: () => controller.animateTo(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: isActive
                        ? Colors.white
                        : Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      color: isActive
                          ? const Color(0xFF1E3A8A)
                          : Colors.white,
                      fontSize: 12,
                      fontFamily: 'DM Sans',
                      fontWeight: isActive
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SWIPE BACKGROUND
// ─────────────────────────────────────────────
class _SwipeBackground extends StatelessWidget {
  final bool isConfirm;

  const _SwipeBackground({required this.isConfirm});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isConfirm
            ? const Color(0xFF10B981)
            : const Color(0xFFEF4444),
        borderRadius: BorderRadius.circular(14),
      ),
      alignment:
          isConfirm ? Alignment.centerLeft : Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isConfirm
                ? Icons.check_circle_rounded
                : Icons.cancel_rounded,
            color: Colors.white,
            size: 28,
          ),
          const SizedBox(height: 4),
          Text(
            isConfirm ? 'AVAILABLE' : 'NOT IN STOCK',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontFamily: 'DM Sans',
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// REQUEST CARD
// ─────────────────────────────────────────────
class _RequestCard extends StatefulWidget {
  final RequestModel request;
  final VoidCallback? onConfirm;
  final VoidCallback? onReject;

  const _RequestCard({
    required this.request,
    this.onConfirm,
    this.onReject,
  });

  @override
  State<_RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<_RequestCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _tapCtrl;

  @override
  void initState() {
    super.initState();
    _tapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0.98,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _tapCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPending = widget.request.status == RequestStatus.pending;
    final isConfirmed = widget.request.status == RequestStatus.confirmed;
    final isRejected = widget.request.status == RequestStatus.rejected;

    return ScaleTransition(
      scale: _tapCtrl,
      child: Opacity(
        opacity: isRejected ? 0.65 : 1.0,
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          decoration: BoxDecoration(
            color: isConfirmed
                ? const Color(0xFFF0FDF4)
                : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border(
              left: BorderSide(
                color: isPending
                    ? const Color(0xFFF59E0B)
                    : isConfirmed
                        ? const Color(0xFF10B981)
                        : const Color(0xFFE2E8F0),
                width: 3,
              ),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0C000000),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
              BoxShadow(
                color: Color(0x06000000),
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon box
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: isConfirmed
                            ? const Color(0xFFD1FAE5)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _iconForCategory(widget.request.category),
                        size: 22,
                        color: isConfirmed
                            ? const Color(0xFF10B981)
                            : const Color(0xFF94A3B8),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.request.productName,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontFamily: 'Nunito',
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              _StatusBadge(status: widget.request.status),
                            ],
                          ),

                          const SizedBox(height: 5),

                          Row(
                            children: [
                              const Icon(
                                Icons.person_rounded,
                                size: 12,
                                color: Color(0xFF94A3B8),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Buyer: ${widget.request.buyerPhone}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontFamily: 'DM Sans',
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Action buttons (pending only)
                if (isPending) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          label: '✓  Available',
                          isPrimary: true,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            widget.onConfirm?.call();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ActionButton(
                          label: '✕  Not in stock',
                          isPrimary: false,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            widget.onReject?.call();
                          },
                        ),
                      ),
                    ],
                  ),
                ],

                // Confirmed message
                if (isConfirmed) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1FAE5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.directions_walk_rounded,
                          size: 14,
                          color: Color(0xFF059669),
                        ),
                        SizedBox(width: 6),
                        Text(
                          "Buyer notified — they're on the way!",
                          style: TextStyle(
                            color: Color(0xFF064E3B),
                            fontSize: 12,
                            fontFamily: 'DM Sans',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'tv':
        return Icons.tv;
      case 'fan':
        return Icons.air;
      case 'phone':
        return Icons.smartphone;
      case 'ac':
        return Icons.ac_unit;
      case 'laptop':
        return Icons.laptop;
      default:
        return Icons.inventory_2_rounded;
    }
  }
}

// ─────────────────────────────────────────────
// ACTION BUTTON
// ─────────────────────────────────────────────
class _ActionButton extends StatefulWidget {
  final String label;
  final bool isPrimary;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0.96,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.reverse(),
      onTapUp: (_) {
        _ctrl.forward();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.forward(),
      child: ScaleTransition(
        scale: _ctrl,
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: widget.isPrimary
                ? const Color(0xFF1E3A8A)
                : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
            border: widget.isPrimary
                ? null
                : Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: widget.isPrimary
                ? const [
                    BoxShadow(
                      color: Color(0x3D1E3A8A),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              widget.label,
              style: TextStyle(
                color: widget.isPrimary
                    ? Colors.white
                    : const Color(0xFF64748B),
                fontSize: 13,
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// STATUS BADGE
// ─────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final RequestStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color text;
    String label;

    switch (status) {
      case RequestStatus.pending:
        bg = const Color(0xFFFEF3C7);
        text = const Color(0xFF92400E);
        label = 'PENDING';
        break;
      case RequestStatus.confirmed:
        bg = const Color(0xFFD1FAE5);
        text = const Color(0xFF064E3B);
        label = 'CONFIRMED';
        break;
      case RequestStatus.rejected:
        bg = const Color(0xFFF1F5F9);
        text = const Color(0xFF64748B);
        label = 'REJECTED';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontFamily: 'DM Sans',
          fontWeight: FontWeight.w700,
          color: text,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// EMPTY STATE
// ─────────────────────────────────────────────
class _EmptyRequestsState extends StatelessWidget {
  final int tabIndex;

  const _EmptyRequestsState({required this.tabIndex});

  @override
  Widget build(BuildContext context) {
    final messages = [
      ['📭', 'No requests yet', 'Buyers will appear here when they check availability'],
      ['🎉', 'All caught up!', 'No pending requests right now'],
      ['✅', 'No confirmations yet', 'Confirmed requests will appear here'],
      ['🗑️', 'No rejections', 'Rejected requests will appear here'],
    ];

    final m = messages[tabIndex.clamp(0, 3)];

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(m[0], style: const TextStyle(fontSize: 30)),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              m[1],
              style: const TextStyle(
                fontSize: 17,
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              m[2],
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontFamily: 'DM Sans',
                color: Color(0xFF64748B),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SKELETON
// ─────────────────────────────────────────────
class _RequestsSkeletonList extends StatelessWidget {
  const _RequestsSkeletonList();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8),
      itemCount: 4,
      itemBuilder: (context, i) => _SkeletonCard(),
    );
  }
}

class _SkeletonCard extends StatefulWidget {
  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _anim = Tween<double>(begin: -1, end: 2)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _shimmer({double height = 14, double? width, double radius = 6}) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              colors: const [
                Color(0xFFE2E8F0),
                Color(0xFFF1F5F9),
                Color(0xFFE2E8F0),
              ],
              stops: [
                (_anim.value - 1).clamp(0.0, 1.0),
                _anim.value.clamp(0.0, 1.0),
                (_anim.value + 1).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _shimmer(height: 52, width: 52, radius: 12),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _shimmer(height: 14, width: 140),
                const SizedBox(height: 8),
                _shimmer(height: 10, width: 100),
                const SizedBox(height: 8),
                _shimmer(height: 10, width: 60),
              ],
            ),
          ),
        ],
      ),
    );
  }
}