import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:vipto_seller/core/widgets/vipto_widgets.dart';
import 'package:vipto_seller/features/inquiries/domain/inquiry_model.dart';
import 'package:vipto_seller/features/inquiries/presentation/widgets/inquiry_card.dart';
import 'package:vipto_seller/features/inquiries/presentation/widgets/inquiry_filter_pills.dart';
import 'package:vipto_seller/features/inquiries/presentation/widgets/inquiry_header.dart';
import 'package:vipto_seller/features/inquiries/presentation/widgets/inquiry_search_bar.dart';

class InquiriesScreen extends StatefulWidget {
  final String shopId;

  const InquiriesScreen({super.key, required this.shopId});

  @override
  State<InquiriesScreen> createState() => _InquiriesScreenState();
}

class _InquiriesScreenState extends State<InquiriesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _activeFilter = 'All';
  String _searchQuery = '';
  final Set<String> _updatingIds = <String>{};

  final List<InquiryModel> _localInquiries = [];

  late Stream<QuerySnapshot<Map<String, dynamic>>> _requestStream;

  @override
  void initState() {
    super.initState();
    _initStream();
    _seedInitialLocalInquiry();
  }

  void _initStream() {
    _requestStream = FirebaseFirestore.instance
        .collection('requests')
        .where('shopId', isEqualTo: widget.shopId)
        .snapshots();
  }

  void _seedInitialLocalInquiry() {
    // Add Lain Iwakura locally right on device so the user can test immediately!
    _localInquiries.add(
      InquiryModel(
        id: 'local_inquiry_lain',
        shopId: widget.shopId,
        productId: 'demo_navi_1',
        productName: 'NAVI Processor Board & Cable',
        brand: 'Tachibana General Labs',
        category: 'Electronics',
        price: '899',
        buyerName: 'Lain Iwakura',
        buyerPhone: '+91 98765 43210',
        note: '"Is this in stock for pickup today?"',
        distance: '0.4 km away',
        timeAgo: '2 mins ago',
        status: InquiryStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
    );

    _seedToFirestoreIfEmpty();
  }

  Future<void> _seedToFirestoreIfEmpty() async {
    if (widget.shopId.isEmpty) return;
    try {
      final snap = await FirebaseFirestore.instance
          .collection('requests')
          .where('shopId', isEqualTo: widget.shopId)
          .limit(1)
          .get();

      if (snap.docs.isEmpty) {
        await FirebaseFirestore.instance.collection('requests').add({
          'shopId': widget.shopId,
          'buyerName': 'Lain Iwakura',
          'buyerPhone': '+91 98765 43210',
          'productName': 'NAVI Processor Board & Cable',
          'brand': 'Tachibana General Labs',
          'category': 'Electronics',
          'price': '899',
          'note': '"Is this in stock for pickup today?"',
          'distance': '0.4 km away',
          'timeAgo': '2 mins ago',
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refreshRequests() async {
    await FirebaseFirestore.instance
        .collection('requests')
        .where('shopId', isEqualTo: widget.shopId)
        .get();
    if (mounted) {
      setState(_initStream);
    }
  }

  Future<void> _confirmInStock(InquiryModel inquiry) async {
    if (_updatingIds.contains(inquiry.id)) return;

    setState(() => _updatingIds.add(inquiry.id));
    HapticFeedback.lightImpact();

    // Update local state if present
    final localIdx = _localInquiries.indexWhere((i) => i.id == inquiry.id);
    if (localIdx != -1) {
      setState(() {
        _localInquiries[localIdx] =
            inquiry.copyWith(status: InquiryStatus.confirmed);
      });
    }

    try {
      if (!inquiry.id.startsWith('local_')) {
        await FirebaseFirestore.instance
            .collection('requests')
            .doc(inquiry.id)
            .update({
          'status': 'confirmed',
          'respondedAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;
      ViptoSnackbar.show(
        context,
        message: 'Stock confirmed! Customer notified via push message.',
        isSuccess: true,
      );
    } on FirebaseException catch (error) {
      if (mounted) {
        ViptoSnackbar.show(
          context,
          message: error.message ?? 'Failed to update request. Please try again.',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _updatingIds.remove(inquiry.id));
      }
    }
  }

  Future<void> _declineRequest(InquiryModel inquiry) async {
    if (_updatingIds.contains(inquiry.id)) return;

    final shouldDecline = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Decline Request?',
          style: GoogleFonts.spaceGrotesk(
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: const Color(0xFF0B1B4A),
          ),
        ),
        content: Text(
          'The customer will be notified that "${inquiry.productName}" is not currently in stock.',
          style: GoogleFonts.inter(
            fontSize: 13.5,
            color: const Color(0xFF6B7290),
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(
                color: const Color(0xFF6B7290),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Decline',
              style: GoogleFonts.spaceGrotesk(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldDecline != true || !mounted) return;

    setState(() => _updatingIds.add(inquiry.id));
    HapticFeedback.lightImpact();

    // Update local state if present
    final localIdx = _localInquiries.indexWhere((i) => i.id == inquiry.id);
    if (localIdx != -1) {
      setState(() {
        _localInquiries[localIdx] =
            inquiry.copyWith(status: InquiryStatus.rejected);
      });
    }

    try {
      if (!inquiry.id.startsWith('local_')) {
        await FirebaseFirestore.instance
            .collection('requests')
            .doc(inquiry.id)
            .update({
          'status': 'rejected',
          'respondedAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;
      ViptoSnackbar.show(
        context,
        message: 'Request declined. Customer notified.',
        isError: false,
      );
    } on FirebaseException catch (error) {
      if (mounted) {
        ViptoSnackbar.show(
          context,
          message: error.message ?? 'Failed to decline request.',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _updatingIds.remove(inquiry.id));
      }
    }
  }

  Future<void> _markCompleted(InquiryModel inquiry) async {
    if (_updatingIds.contains(inquiry.id)) return;

    setState(() => _updatingIds.add(inquiry.id));
    HapticFeedback.lightImpact();

    // Update local state if present
    final localIdx = _localInquiries.indexWhere((i) => i.id == inquiry.id);
    if (localIdx != -1) {
      setState(() {
        _localInquiries[localIdx] =
            inquiry.copyWith(status: InquiryStatus.completed);
      });
    }

    try {
      if (!inquiry.id.startsWith('local_')) {
        await FirebaseFirestore.instance
            .collection('requests')
            .doc(inquiry.id)
            .update({
          'status': 'completed',
          'completedAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;
      ViptoSnackbar.show(
        context,
        message: 'Inquiry marked as completed!',
        isSuccess: true,
      );
    } catch (e) {
      if (mounted) {
        ViptoSnackbar.show(
          context,
          message: 'Failed to complete inquiry.',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _updatingIds.remove(inquiry.id));
      }
    }
  }

  List<InquiryModel> _filterInquiries(List<InquiryModel> all) {
    return all.where((item) {
      // Status filter
      final statusMatch = switch (_activeFilter) {
        'Pending' => item.status == InquiryStatus.pending,
        'Confirmed' => item.status == InquiryStatus.confirmed,
        'Completed' => item.status == InquiryStatus.completed,
        _ => true,
      };

      if (!statusMatch) return false;

      // Query filter
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return item.buyerName.toLowerCase().contains(q) ||
          item.productName.toLowerCase().contains(q) ||
          item.note.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        bottom: false,
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _requestStream,
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? const [];
            final firestoreInquiries = docs
                .map((d) => InquiryModel.fromMap(d.data(), d.id))
                .toList();

            // Merge firestore and local inquiries seamlessly
            final List<InquiryModel> allInquiries = [];
            allInquiries.addAll(firestoreInquiries);
            for (final local in _localInquiries) {
              final alreadyExists = allInquiries.any((i) =>
                  (i.id == local.id) ||
                  (i.buyerName == local.buyerName &&
                      i.productName == local.productName));
              if (!alreadyExists) {
                allInquiries.add(local);
              }
            }

            final totalCount = allInquiries.length;
            final pendingCount = allInquiries
                .where((i) => i.status == InquiryStatus.pending)
                .length;
            final confirmedCount = allInquiries
                .where((i) => i.status == InquiryStatus.confirmed)
                .length;
            final completedCount = allInquiries
                .where((i) => i.status == InquiryStatus.completed)
                .length;

            final filteredInquiries = _filterInquiries(allInquiries);

            return Column(
              children: [
                // ─── STICKY HEADER & CONTROLS ───
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InquiryHeader(
                        totalCount: totalCount,
                        pendingCount: pendingCount,
                      ),
                      const SizedBox(height: 12),
                      InquirySearchBar(
                        controller: _searchCtrl,
                        onChanged: (val) {
                          setState(() => _searchQuery = val.trim());
                        },
                        onClear: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
                      const SizedBox(height: 12),
                      InquiryFilterPills(
                        activeFilter: _activeFilter,
                        allCount: totalCount,
                        pendingCount: pendingCount,
                        confirmedCount: confirmedCount,
                        completedCount: completedCount,
                        onFilterSelected: (filter) {
                          setState(() => _activeFilter = filter);
                        },
                      ),
                    ],
                  ),
                ),

                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFF1F5F9),
                ),

                // ─── SCROLLABLE INQUIRIES LIST ───
                Expanded(
                  child: _buildListBody(
                    snapshot: snapshot,
                    filtered: filteredInquiries,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildListBody({
    required AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
    required List<InquiryModel> filtered,
  }) {
    if (snapshot.hasError && _localInquiries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 44,
                color: Color(0xFFEF4444),
              ),
              const SizedBox(height: 12),
              Text(
                'Couldn\'t load inquiries',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0B1B4A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Please check your internet connection and try again.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: const Color(0xFF6B7290),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => setState(_initStream),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2A4FD6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Retry',
                  style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (snapshot.connectionState == ConnectionState.waiting &&
        !snapshot.hasData &&
        _localInquiries.isEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _buildSkeletonCard(),
      );
    }

    if (filtered.isEmpty) {
      return RefreshIndicator(
        color: const Color(0xFF2A4FD6),
        onRefresh: _refreshRequests,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.45,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 30,
                          color: Color(0xFF6B7290),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _searchQuery.isNotEmpty
                            ? 'No matches for "$_searchQuery"'
                            : (_activeFilter == 'All'
                                ? 'No customer inquiries yet'
                                : 'No $_activeFilter inquiries'),
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0B1B4A),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _searchQuery.isNotEmpty
                            ? 'Try searching with a different customer name or item.'
                            : 'When nearby buyers request item availability, they\'ll appear here in real-time.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          color: const Color(0xFF6B7290),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF2A4FD6),
      onRefresh: _refreshRequests,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        itemCount: filtered.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final inquiry = filtered[index];
          return InquiryCard(
            inquiry: inquiry,
            isUpdating: _updatingIds.contains(inquiry.id),
            onConfirmInStock: () => _confirmInStock(inquiry),
            onDecline: () => _declineRequest(inquiry),
            onMarkCompleted: inquiry.status == InquiryStatus.confirmed
                ? () => _markCompleted(inquiry)
                : null,
          );
        },
      ),
    );
  }

  Widget _buildSkeletonCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F3F9)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 100,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 60,
                    height: 9,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ],
      ),
    );
  }
}
