import 'package:flutter/material.dart';
import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/core/widgets/vipto_widgets.dart';
import 'package:vipto_seller/features/home/domain/request_model.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  late List<RequestModel> _requests;

  @override
  void initState() {
    super.initState();
    _requests = List.from(RequestModel.sampleRequests);
  }

  void _confirm(int index) {
    setState(() {
      _requests[index] = _requests[index].copyWith(status: RequestStatus.confirmed);
    });
    ViptoSnackbar.show(context, message: 'Buyer notified — they\'re on the way!', isSuccess: true);
  }

  void _reject(int index) {
    setState(() {
      _requests[index] = _requests[index].copyWith(status: RequestStatus.rejected);
    });
    ViptoSnackbar.show(context, message: 'Request rejected', isError: false);
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _requests.where((r) => r.status == RequestStatus.pending).length;

    return Scaffold(
      backgroundColor: AppColors.vGray,
      body: Column(
        children: [
          Container(
            color: AppColors.vBlue,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 4,
              left: 16,
              right: 16,
              bottom: 12,
            ),
            child: Row(
              children: [
                const Text(
                  'Buyer requests',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                if (pendingCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      '$pendingCount new',
                      style: const TextStyle(color: AppColors.white, fontSize: 11),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _requests.isEmpty
                ? const Center(
                    child: Text(
                      'No requests yet',
                      style: TextStyle(color: AppColors.vSub, fontSize: 14),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.only(top: 0),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                        child: Row(
                          children: const [
                            Icon(Icons.arrow_forward, size: 11, color: Color(0xFF94A3B8)),
                            SizedBox(width: 4),
                            Text(
                              'Swipe right to confirm, left to reject',
                              style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                            ),
                          ],
                        ),
                      ),
                      ...List.generate(_requests.length, (i) {
                        return _RequestCard(
                          request: _requests[i],
                          onConfirm: _requests[i].status == RequestStatus.pending
                              ? () => _confirm(i)
                              : null,
                          onReject: _requests[i].status == RequestStatus.pending
                              ? () => _reject(i)
                              : null,
                        );
                      }),
                      const SizedBox(height: 16),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final RequestModel request;
  final VoidCallback? onConfirm;
  final VoidCallback? onReject;

  const _RequestCard({
    required this.request,
    this.onConfirm,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final isPending = request.status == RequestStatus.pending;
    final isConfirmed = request.status == RequestStatus.confirmed;
    final isRejected = request.status == RequestStatus.rejected;

    return Opacity(
      opacity: isRejected ? 0.7 : (isConfirmed ? 0.9 : 1.0),
      child: Container(
        margin: const EdgeInsets.fromLTRB(10, 8, 10, 0),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.vBorderLight, width: 0.5),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isConfirmed ? AppColors.vGreenLight : AppColors.vSlate,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _iconForCategory(request.category),
                    color: isConfirmed ? const Color(0xFF10B981) : const Color(0xFF94A3B8),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${request.productName} — ${request.brand}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.vText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Buyer: ${request.buyerPhone} · ${request.timeAgo}',
                        style: const TextStyle(fontSize: 10, color: AppColors.vSub),
                      ),
                      const SizedBox(height: 6),
                      _StatusBadge(status: request.status),
                    ],
                  ),
                ),
              ],
            ),
            if (isPending) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: onConfirm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: AppColors.vBlue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('✓  Available',
                                style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: onReject,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: AppColors.vGray,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.vBorderLight, width: 0.5),
                        ),
                        child: const Text(
                          '✕  Not in stock',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.vSub,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (isConfirmed) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_rounded, color: AppColors.vGreen, size: 13),
                    SizedBox(width: 6),
                    Text(
                      "Buyer notified — they're on the way",
                      style: TextStyle(fontSize: 10, color: AppColors.vGreenDark),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _iconForCategory(String cat) {
    switch (cat.toLowerCase()) {
      case 'tv':
        return Icons.tv_rounded;
      case 'fan':
        return Icons.air_rounded;
      case 'phone':
        return Icons.smartphone_rounded;
      default:
        return Icons.inventory_2_rounded;
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final RequestStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color textColor;
    String label;

    switch (status) {
      case RequestStatus.pending:
        bg = const Color(0xFFDBEAFE);
        textColor = const Color(0xFF1D4ED8);
        label = 'Pending';
        break;
      case RequestStatus.confirmed:
        bg = AppColors.vGreenLight;
        textColor = AppColors.vGreenDark;
        label = 'Confirmed';
        break;
      case RequestStatus.rejected:
        bg = AppColors.vGray;
        textColor = AppColors.vSub;
        label = 'Rejected';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: textColor),
      ),
    );
  }
}
