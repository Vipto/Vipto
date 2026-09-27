import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:vipto_seller/core/theme/app_theme.dart';
import 'package:vipto_seller/core/widgets/vipto_widgets.dart';
import 'package:vipto_seller/features/requests/domain/request_model.dart';
import 'package:vipto_seller/features/requests/domain/mock_inquiries.dart';

/// Lets a seller respond to buyer availability requests for their shop.
class RequestsScreen extends StatefulWidget {
  final String shopId;

  const RequestsScreen({super.key, required this.shopId});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late Stream<QuerySnapshot<Map<String, dynamic>>> _requestStream;
  final Set<String> _updatingRequestIds = <String>{};
  bool _showArchivedConfirmed = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(_onTabChanged);
    _loadRequests();
  }

  void _loadRequests() {
    _requestStream = FirebaseFirestore.instance
        .collection('requests')
        .where('shopId', isEqualTo: widget.shopId)
        .snapshots();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging && mounted) setState(() {});
  }

  Future<void> _refreshRequests() async {
    await FirebaseFirestore.instance
        .collection('requests')
        .where('shopId', isEqualTo: widget.shopId)
        .get();
    if (mounted) setState(_loadRequests);
  }

  Future<void> _clearConfirmedRequests(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> confirmedDocs,
  ) async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear confirmed requests?'),
        content: const Text(
          'These requests will be removed from your active list but will remain available in Request History.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.vBlue),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (shouldClear != true || !mounted) return;

    try {
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in confirmedDocs) {
        batch.update(doc.reference, {'sellerArchivedAt': FieldValue.serverTimestamp()});
      }
      await batch.commit();
      if (mounted) {
        ViptoSnackbar.show(
          context,
          message: 'Confirmed requests moved to Request History.',
          isSuccess: true,
        );
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        ViptoSnackbar.show(
          context,
          message: error.message ?? 'Couldn\'t clear confirmed requests. Please try again.',
          isError: true,
        );
      }
    }
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    super.dispose();
  }

  Future<void> _respondToRequest(
    RequestModel request,
    RequestStatus status,
  ) async {
    if (_updatingRequestIds.contains(request.id)) return;

    setState(() => _updatingRequestIds.add(request.id));
    HapticFeedback.lightImpact();
    try {
      await FirebaseFirestore.instance
          .collection('requests')
          .doc(request.id)
          .update({
            'status': status == RequestStatus.confirmed
                ? 'confirmed'
                : 'rejected',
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
    } on FirebaseException catch (error) {
      if (mounted) {
        ViptoSnackbar.show(
          context,
          message:
              error.message ??
              'Couldn\'t update this request. Please try again.',
          isError: true,
        );
      }
    } catch (_) {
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

  Future<void> _rejectRequest(RequestModel request) async {
    final shouldReject = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as unavailable?'),
        content: Text(
          'The buyer will be told that ${request.productName} is not currently in stock.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(foregroundColor: AppColors.vRed),
            child: const Text('Mark unavailable'),
          ),
        ],
      ),
    );
    if (shouldReject == true && mounted) {
      await _respondToRequest(request, RequestStatus.rejected);
    }
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _filteredDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    String? requiredStatus;
    switch (_tabController.index) {
      case 0:
        requiredStatus = 'pending';
        break;
      case 1:
        requiredStatus = 'confirmed';
        break;
      case 2:
        requiredStatus = 'rejected';
        break;
    }
    if (requiredStatus == null) return docs;
    return docs
        .where((doc) => (doc.data()['status'] ?? 'pending') == requiredStatus)
        .where((doc) =>
            requiredStatus != 'confirmed' ||
            _showArchivedConfirmed ||
            doc.data()['sellerArchivedAt'] == null)
        .toList();
  }

  void _respondToDemoRequest(String id, RequestStatus status) {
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
    if (useDemoInquiries) {
      final pendingCount = sharedMockInquiries.where((i) => i.status == MockInquiryStatus.pending).length;
      final confirmedCount = sharedMockInquiries.where((i) => i.status == MockInquiryStatus.confirmed).length;
      final unavailableCount = sharedMockInquiries.where((i) => i.status == MockInquiryStatus.unavailable).length;
      final counts = _RequestCounts(pending: pendingCount, confirmed: confirmedCount, unavailable: unavailableCount);
      
      return Scaffold(
        backgroundColor: AppColors.vGray,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _RequestsHeader(pendingCount: counts.pending),
              _RequestTabs(controller: _tabController, counts: counts),
              Expanded(child: _buildDemoBody()),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.vGray,
      body: SafeArea(
        bottom: false,
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _requestStream,
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? const [];
            final counts = _RequestCounts.from(docs);
            return Column(
              children: [
                _RequestsHeader(pendingCount: counts.pending),
                _RequestTabs(controller: _tabController, counts: counts),
                Expanded(child: _buildBody(snapshot, docs)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDemoBody() {
    MockInquiryStatus requiredStatus;
    switch (_tabController.index) {
      case 0:
        requiredStatus = MockInquiryStatus.pending;
        break;
      case 1:
        requiredStatus = MockInquiryStatus.confirmed;
        break;
      default:
        requiredStatus = MockInquiryStatus.unavailable;
        break;
    }
    
    final filtered = sharedMockInquiries.where((inq) => inq.status == requiredStatus).toList();

    if (filtered.isEmpty) {
      return _EmptyRequestsState(tabIndex: _tabController.index);
    }

    return LayoutBuilder(
      builder: (context, constraints) => RefreshIndicator(
        color: AppColors.vBlue,
        onRefresh: () async {},
        child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: constraints.maxWidth > 680 ? 640 : double.infinity,
            ),
            child: Column(
              children: [
                if (_tabController.index == 0)
                  const _ResponseHint(),
                ...filtered.map((inq) {
                  final request = RequestModel(
                    id: inq.id,
                    productId: '',
                    shopId: widget.shopId,
                    productName: inq.productName,
                    brand: '',
                    buyerPhone: inq.customerName,
                    timeAgo: inq.date,
                    status: inq.status == MockInquiryStatus.pending 
                        ? RequestStatus.pending 
                        : (inq.status == MockInquiryStatus.confirmed ? RequestStatus.confirmed : RequestStatus.rejected),
                    category: '',
                  );
                  return _RequestCard(
                    request: request,
                    isUpdating: _updatingRequestIds.contains(request.id),
                    onConfirm: () => _respondToDemoRequest(inq.id, RequestStatus.confirmed),
                    onReject: () => _respondToDemoRequest(inq.id, RequestStatus.rejected),
                  );
                }),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildBody(
    AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    if (snapshot.hasError) {
      return _RequestErrorState(onRetry: () => setState(_loadRequests));
    }
    if (snapshot.connectionState == ConnectionState.waiting &&
        !snapshot.hasData) {
      return const _RequestsSkeletonList();
    }
    final filtered = _filteredDocs(docs);
    if (filtered.isEmpty) {
      return _EmptyRequestsState(tabIndex: _tabController.index);
    }

    final activeConfirmed = docs
        .where((doc) => doc.data()['status'] == 'confirmed')
        .where((doc) => doc.data()['sellerArchivedAt'] == null)
        .toList();
    final archivedConfirmed = docs
        .where((doc) => doc.data()['status'] == 'confirmed')
        .where((doc) => doc.data()['sellerArchivedAt'] != null)
        .length;
    return LayoutBuilder(
      builder: (context, constraints) => RefreshIndicator(
        color: AppColors.vBlue,
        onRefresh: _refreshRequests,
        child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: constraints.maxWidth > 680 ? 640 : double.infinity,
            ),
            child: Column(
              children: [
                if (_tabController.index == 0)
                  const _ResponseHint(),
                if (_tabController.index == 1)
                  _HistoryToolbar(
                    activeCount: activeConfirmed.length,
                    archivedCount: archivedConfirmed,
                    showingArchived: _showArchivedConfirmed,
                    onToggleArchive: () => setState(
                      () => _showArchivedConfirmed = !_showArchivedConfirmed,
                    ),
                    onClear: activeConfirmed.isEmpty
                        ? null
                        : () => _clearConfirmedRequests(activeConfirmed),
                  ),
                ...filtered.map((doc) {
                  final request = RequestModel.fromMap(doc.data(), doc.id);
                  return _RequestCard(
                    request: request,
                    isUpdating: _updatingRequestIds.contains(request.id),
                    onConfirm: () =>
                        _respondToRequest(request, RequestStatus.confirmed),
                    onReject: () => _rejectRequest(request),
                  );
                }),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _RequestsHeader extends StatelessWidget {
  final int pendingCount;
  const _RequestsHeader({required this.pendingCount});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
    decoration: const BoxDecoration(
      gradient: LinearGradient(colors: [AppColors.vBlue, Color(0xFF1D4ED8)]),
    ),
    child: Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Buyer requests',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Confirm availability so buyers can plan their visit.',
                style: TextStyle(
                  color: Color(0xFFDCE8FF),
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        if (pendingCount > 0)
          Semantics(
            label: '$pendingCount pending requests',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .18),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$pendingCount pending',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _RequestTabs extends StatelessWidget {
  final TabController controller;
  final _RequestCounts counts;
  const _RequestTabs({required this.controller, required this.counts});

  @override
  Widget build(BuildContext context) => Container(
    color: Colors.white,
    child: TabBar(
      controller: controller,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      labelColor: AppColors.vBlue,
      unselectedLabelColor: AppColors.vSub,
      indicatorColor: AppColors.vBlue,
      indicatorWeight: 3,
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          tabs: [
            Tab(text: 'Pending (${counts.pending})'),
            Tab(text: 'Confirmed (${counts.confirmed})'),
            Tab(text: 'Unavailable (${counts.unavailable})'),
          ],
        ),
      );
}

class _RequestCounts {
  final int pending;
  final int confirmed;
  final int unavailable;

  const _RequestCounts({
    required this.pending,
    required this.confirmed,
    required this.unavailable,
  });

  factory _RequestCounts.from(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    return _RequestCounts(
      pending: docs.where((doc) => doc.data()['status'] == 'pending').length,
      confirmed: docs
          .where((doc) => doc.data()['status'] == 'confirmed')
          .where((doc) => doc.data()['sellerArchivedAt'] == null)
          .length,
      unavailable: docs.where((doc) => doc.data()['status'] == 'rejected').length,
    );
  }
}

class _HistoryToolbar extends StatelessWidget {
  final int activeCount;
  final int archivedCount;
  final bool showingArchived;
  final VoidCallback onToggleArchive;
  final VoidCallback? onClear;

  const _HistoryToolbar({
    required this.activeCount,
    required this.archivedCount,
    required this.showingArchived,
    required this.onToggleArchive,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              showingArchived ? 'Request History' : 'Recent confirmations',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.vSub,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (archivedCount > 0)
            TextButton(
              onPressed: onToggleArchive,
              child: Text(showingArchived ? 'Show recent' : 'History ($archivedCount)'),
            ),
          if (!showingArchived && activeCount > 0)
            TextButton(
              onPressed: onClear,
              child: const Text('Clear all'),
            ),
        ],
      ),
    );
  }
}

class _ResponseHint extends StatelessWidget {
  const _ResponseHint();
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.vLight,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.vBorder),
    ),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, color: AppColors.vBlue, size: 19),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            'Review each request and choose whether the item is available. Buyers are notified after you respond.',
            style: TextStyle(color: AppColors.vText, fontSize: 12, height: 1.4),
          ),
        ),
      ],
    ),
  );
}

class _RequestCard extends StatelessWidget {
  final RequestModel request;
  final bool isUpdating;
  final VoidCallback onConfirm;
  final VoidCallback onReject;
  const _RequestCard({
    required this.request,
    required this.isUpdating,
    required this.onConfirm,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final isPending = request.status == RequestStatus.pending;
    final isConfirmed = request.status == RequestStatus.confirmed;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isConfirmed ? const Color(0xFFF0FDF4) : Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isPending
              ? AppColors.vAmber.withValues(alpha: .55)
              : AppColors.vBorderLight,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RequestProductImage(
                  request: request,
                  confirmed: isConfirmed,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.productName.isEmpty
                            ? 'Requested item'
                            : request.productName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.vText,
                        ),
                      ),
                      if (request.brand.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          request.brand,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.vSub,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                _StatusBadge(status: request.status),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                _RequestDetail(
                  icon: Icons.person_outline_rounded,
                  text: request.buyerPhone.isEmpty
                      ? 'Buyer details unavailable'
                      : request.buyerPhone,
                ),
                if (request.timeAgo.isNotEmpty)
                  _RequestDetail(
                    icon: Icons.schedule_rounded,
                    text: request.timeAgo,
                  ),
              ],
            ),
            if (isPending) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(height: 1),
              ),
              const Text(
                'Is this item available?',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.vText,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: isUpdating ? null : onConfirm,
                      icon: isUpdating
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_rounded, size: 18),
                      label: Text(isUpdating ? 'Updating…' : 'Available'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        backgroundColor: AppColors.vBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isUpdating ? null : onReject,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: const Text('Unavailable'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        foregroundColor: AppColors.vRed,
                        side: const BorderSide(color: AppColors.vBorderLight),
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 12),
              _OutcomeMessage(confirmed: isConfirmed),
            ],
          ],
        ),
      ),
    );
  }
}

class _RequestProductImage extends StatefulWidget {
  final RequestModel request;
  final bool confirmed;

  const _RequestProductImage({
    required this.request,
    required this.confirmed,
  });

  static final Map<String, String> _productImageCache = {};

  @override
  State<_RequestProductImage> createState() => _RequestProductImageState();
}

class _RequestProductImageState extends State<_RequestProductImage> {
  Future<String?>? _imageFuture;

  @override
  void initState() {
    super.initState();
    _initImageFuture();
  }

  @override
  void didUpdateWidget(covariant _RequestProductImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.request.id != widget.request.id ||
        oldWidget.request.imageUrl != widget.request.imageUrl ||
        oldWidget.request.productId != widget.request.productId) {
      _initImageFuture();
    }
  }

  void _initImageFuture() {
    final directUrl = widget.request.imageUrl.trim();
    if (directUrl.isNotEmpty) {
      _imageFuture = Future.value(directUrl);
      return;
    }

    final pId = widget.request.productId.trim();
    if (pId.isEmpty) {
      _imageFuture = Future.value(null);
      return;
    }

    if (_RequestProductImage._productImageCache.containsKey(pId)) {
      _imageFuture =
          Future.value(_RequestProductImage._productImageCache[pId]);
      return;
    }

    _imageFuture = FirebaseFirestore.instance
        .collection('products')
        .doc(pId)
        .get()
        .then((doc) {
      if (doc.exists) {
        final data = doc.data();
        final url =
            (data?['imageUrl'] ?? data?['productImageUrl'] ?? '') as String;
        if (url.isNotEmpty) {
          _RequestProductImage._productImageCache[pId] = url;
          return url;
        }
      }
      return null;
    }).catchError((_) => null);
  }

  void _showImagePreview(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Container(
                  padding: const EdgeInsets.all(20),
                  color: Colors.white,
                  child: const Text('Failed to load image'),
                ),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _imageFuture,
      builder: (context, snapshot) {
        final imageUrl = snapshot.data;
        if (imageUrl != null && imageUrl.isNotEmpty) {
          return GestureDetector(
            onTap: () => _showImagePreview(context, imageUrl),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.vBorderLight),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: AppColors.vGray,
                      child: const Center(
                        child: SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.vBlue,
                          ),
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => _CategoryIcon(
                    category: widget.request.category,
                    confirmed: widget.confirmed,
                  ),
                ),
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.vGray,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.vBlue,
                ),
              ),
            ),
          );
        }

        return _CategoryIcon(
          category: widget.request.category,
          confirmed: widget.confirmed,
        );
      },
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  final String category;
  final bool confirmed;
  const _CategoryIcon({required this.category, required this.confirmed});
  @override
  Widget build(BuildContext context) {
    final icon = switch (category.toLowerCase()) {
      'tv' => Icons.tv_rounded,
      'fan' => Icons.air_rounded,
      'phone' => Icons.smartphone_rounded,
      'ac' => Icons.ac_unit_rounded,
      'laptop' => Icons.laptop_mac_rounded,
      _ => Icons.inventory_2_rounded,
    };
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: confirmed ? AppColors.vGreenLight : AppColors.vGray,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: confirmed ? AppColors.vGreen : AppColors.vSub),
    );
  }
}

class _RequestDetail extends StatelessWidget {
  final IconData icon;
  final String text;
  const _RequestDetail({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: AppColors.vSub),
      const SizedBox(width: 5),
      Text(text, style: const TextStyle(fontSize: 12, color: AppColors.vSub)),
    ],
  );
}

class _OutcomeMessage extends StatelessWidget {
  final bool confirmed;
  const _OutcomeMessage({required this.confirmed});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: confirmed ? AppColors.vGreenLight : AppColors.vGray,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        Icon(
          confirmed
              ? Icons.check_circle_outline_rounded
              : Icons.info_outline_rounded,
          size: 17,
          color: confirmed ? AppColors.vGreenDark : AppColors.vSub,
        ),
        const SizedBox(width: 7),
        Text(
          confirmed
              ? 'Buyer notified that this is available.'
              : 'Buyer notified that this is unavailable.',
          style: TextStyle(
            fontSize: 12,
            color: confirmed ? AppColors.vGreenDark : AppColors.vSub,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class _StatusBadge extends StatelessWidget {
  final RequestStatus status;
  const _StatusBadge({required this.status});
  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = switch (status) {
      RequestStatus.pending => (
        'Pending',
        const Color(0xFFFEF3C7),
        const Color(0xFF92400E),
      ),
      RequestStatus.confirmed => (
        'Confirmed',
        AppColors.vGreenLight,
        AppColors.vGreenDark,
      ),
      RequestStatus.rejected => (
        'Unavailable',
        AppColors.vGray,
        AppColors.vSub,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyRequestsState extends StatelessWidget {
  final int tabIndex;
  const _EmptyRequestsState({required this.tabIndex});
  @override
  Widget build(BuildContext context) {
    final content = switch (tabIndex) {
      1 => (
        Icons.done_all_rounded,
        'All caught up',
        'There are no buyer requests waiting for a response.',
      ),
      2 => (
        Icons.check_circle_outline_rounded,
        'No confirmed requests',
        'Requests you mark available will appear here.',
      ),
      3 => (
        Icons.inventory_2_outlined,
        'No unavailable requests',
        'Requests marked unavailable will appear here.',
      ),
      _ => (
        Icons.inbox_outlined,
        'No buyer requests yet',
        'New availability requests from buyers will appear here.',
      ),
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.vLight,
                shape: BoxShape.circle,
              ),
              child: Icon(content.$1, size: 34, color: AppColors.vBlue),
            ),
            const SizedBox(height: 18),
            Text(
              content.$2,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.vText,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              content.$3,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.vSub,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _RequestErrorState({required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 44, color: AppColors.vSub),
          const SizedBox(height: 16),
          const Text(
            'Couldn\'t load requests',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 7),
          const Text(
            'Check your connection and try again.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.vSub),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

class _RequestsSkeletonList extends StatelessWidget {
  const _RequestsSkeletonList();
  @override
  Widget build(BuildContext context) => ListView.builder(
    padding: const EdgeInsets.all(16),
    itemCount: 4,
    itemBuilder: (_, index) => Container(
      height: 168,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  );
}