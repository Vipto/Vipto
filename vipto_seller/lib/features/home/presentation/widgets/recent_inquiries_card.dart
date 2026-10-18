import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vipto_seller/features/requests/domain/request_model.dart';
import 'package:vipto_seller/core/widgets/vipto_widgets.dart';
import 'package:vipto_seller/features/requests/domain/mock_inquiries.dart';

class RecentInquiriesCard extends StatefulWidget {
  final String shopId;
  final VoidCallback? onViewAll;

  const RecentInquiriesCard({
    super.key,
    required this.shopId,
    this.onViewAll,
  });

  @override
  State<RecentInquiriesCard> createState() => _RecentInquiriesCardState();
}

class _RecentInquiriesCardState extends State<RecentInquiriesCard> {
  final Set<String> _updatingRequestIds = <String>{};

  Future<void> _respondToRequest(RequestModel request, RequestStatus status) async {
    if (_updatingRequestIds.contains(request.id)) return;

    setState(() => _updatingRequestIds.add(request.id));

    try {
      await FirebaseFirestore.instance
          .collection('requests')
          .doc(request.id)
          .update({
        'status': status == RequestStatus.confirmed ? 'confirmed' : 'rejected',
        'respondedAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      ViptoSnackbar.show(
        context,
        message: status == RequestStatus.confirmed
            ? 'Availability confirmed. The buyer has been notified.'
            : 'Marked as unavailable. The buyer has been notified.',
        isSuccess: status == RequestStatus.confirmed,
        isError: status == RequestStatus.rejected,
      );
    } catch (e) {
      if (mounted) {
        ViptoSnackbar.show(
          context,
          message: 'Couldn\'t update this request. Please try again.',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _updatingRequestIds.remove(request.id));
    }
  }

  void _respondToDemoRequest(String id) {
    if (_updatingRequestIds.contains(id)) return;
    setState(() => _updatingRequestIds.add(id));

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() => _updatingRequestIds.remove(id));
      ViptoSnackbar.show(
        context,
        message: 'Demo action only: Request updated locally.',
        isSuccess: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F3F9)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F12162E),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Inquiries',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0B1B4A),
                ),
              ),
              GestureDetector(
                onTap: widget.onViewAll,
                child: Text(
                  'View All',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2A4FD6),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (useDemoInquiries)
            Column(
              children: sharedMockInquiries.take(3).map((record) {
                return _DemoInquiryItem(
                  record: record,
                  isUpdating: _updatingRequestIds.contains(record.id),
                  onConfirm: () => _respondToDemoRequest(record.id),
                );
              }).toList(),
            )
          else
            StreamBuilder<QuerySnapshot>(
              stream: widget.shopId.isNotEmpty && widget.shopId != 'guest' && widget.shopId != '+91'
                  ? FirebaseFirestore.instance
                      .collection('requests')
                      .where('shopId', isEqualTo: widget.shopId)
                      .limit(5)
                      .snapshots()
                  : const Stream.empty(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: CircularProgressIndicator(
                        color: Color(0xFF2A4FD6),
                        strokeWidth: 2,
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
                    child: Column(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF1F5F9),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 24,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No customer inquiries yet',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0B1B4A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'When nearby buyers request availability on your products, they\'ll appear here.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: const Color(0xFF6B7290),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final docs = snapshot.data!.docs;

                return Column(
                  children: docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final request = RequestModel.fromMap(data, doc.id);
                    return _InquiryItem(
                      request: request,
                      isUpdating: _updatingRequestIds.contains(request.id),
                      onConfirm: () => _respondToRequest(request, RequestStatus.confirmed),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _DemoInquiryItem extends StatelessWidget {
  final MockInquiry record;
  final bool isUpdating;
  final VoidCallback onConfirm;

  const _DemoInquiryItem({
    required this.record,
    required this.isUpdating,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    Color statusBgColor;
    Color statusTextColor;
    String statusText;

    if (record.status == MockInquiryStatus.pending) {
      statusBgColor = const Color(0xFFFEF3C7);
      statusTextColor = const Color(0xFFB45309);
      statusText = 'Pending';
    } else if (record.status == MockInquiryStatus.confirmed) {
      statusBgColor = const Color(0xFFEAFBF5);
      statusTextColor = const Color(0xFF065F46);
      statusText = 'Confirmed';
    } else {
      statusBgColor = const Color(0xFFE0E7FF);
      statusTextColor = const Color(0xFF3730A3);
      statusText = 'Completed';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: record.avatarColor,
              ),
              alignment: Alignment.center,
              child: Text(
                record.initials,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '#${record.id}',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          record.customerName,
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0B1B4A),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    record.productName,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6B7290),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  record.price,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0B1B4A),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusText,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: statusTextColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InquiryItem extends StatelessWidget {
  final RequestModel request;
  final bool isUpdating;
  final VoidCallback onConfirm;

  const _InquiryItem({
    required this.request,
    required this.isUpdating,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    Color statusBgColor;
    Color statusTextColor;
    String statusText;

    switch (request.status) {
      case RequestStatus.confirmed:
        statusBgColor = const Color(0xFFEAFBF5);
        statusTextColor = const Color(0xFF065F46);
        statusText = 'Confirmed';
        break;
      case RequestStatus.rejected:
        statusBgColor = const Color(0xFFFEE2E2);
        statusTextColor = const Color(0xFF991B1B);
        statusText = 'Unavailable';
        break;
      case RequestStatus.pending:
        statusBgColor = const Color(0xFFFEF3C7);
        statusTextColor = const Color(0xFFB45309);
        statusText = 'Pending';
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F6FA),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFE2E8F0),
                image: request.imageUrl.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(request.imageUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: request.imageUrl.isEmpty
                  ? const Icon(Icons.person, color: Color(0xFF94A3B8))
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '#${request.id.length > 5 ? request.id.substring(0, 5).toUpperCase() : request.id.toUpperCase()}',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          request.buyerPhone.isEmpty ? 'Buyer' : request.buyerPhone,
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0B1B4A),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    request.productName.isEmpty ? 'Requested item' : request.productName,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6B7290),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (request.status == RequestStatus.pending)
                  GestureDetector(
                    onTap: isUpdating ? null : onConfirm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A4FD6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: isUpdating 
                        ? const SizedBox(
                            width: 10, 
                            height: 10, 
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 1.5)
                          )
                        : Text(
                            'Confirm',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusBgColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusText,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: statusTextColor,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
