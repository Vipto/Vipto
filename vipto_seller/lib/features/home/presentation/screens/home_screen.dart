import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:vipto_seller/core/constants/app_constants.dart';
import 'package:vipto_seller/core/widgets/vipto_widgets.dart';
import 'package:vipto_seller/features/upload/presentation/screens/product_details_screen.dart';

class HomeScreen extends StatefulWidget {
  final String phone;
  final VoidCallback? onNavigateToProducts;
  final VoidCallback? onNavigateToInquiries;

  const HomeScreen({
    super.key,
    required this.phone,
    this.onNavigateToProducts,
    this.onNavigateToInquiries,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  bool _isLoading = true;

  String _storeName = 'Your Store';
  String _storeCategory = '';
  String _storeAddress = '';

  String _productCount = '0';
  String _requestCount = '0';
  String _reachCount = '0';

  int _pendingRequests = 0;

  late AnimationController _fabController;
  late AnimationController _dotController;
  late Animation<double> _fabAnim;
  late Animation<double> _dotPulse;

  @override
  void initState() {
    super.initState();

    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fabAnim = CurvedAnimation(
      parent: _fabController,
      curve: Curves.elasticOut,
    );

    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _dotPulse = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _dotController, curve: Curves.easeInOut),
    );

    _loadUser();
  }

  @override
  void dispose() {
    _fabController.dispose();
    _dotController.dispose();
    super.dispose();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> _loadUser() async {
    try {
      final userSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.phone)
          .get();

      if (!userSnapshot.exists) {
        setState(() => _isLoading = false);
        return;
      }

      final userData = userSnapshot.data() ?? {};

      final products = await FirebaseFirestore.instance
          .collection('products')
          .where('shopId', isEqualTo: widget.phone)
          .get();

      final requests = await FirebaseFirestore.instance
          .collection('requests')
          .where('shopId', isEqualTo: widget.phone)
          .get();

      final pending = requests.docs
          .where((d) => (d['status'] ?? '') == 'pending')
          .length;

      setState(() {
        _storeName = userData['name'] ?? 'Your Store';
        _storeCategory = userData['category'] ?? '';
        _storeAddress = userData['address'] ?? '';
        _productCount = products.docs.length.toString();
        _requestCount = requests.docs.length.toString();
        _reachCount = '10+';
        _pendingRequests = pending;
        _isLoading = false;
      });

      _fabController.forward();
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF4F6FB),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF1E3A8A),
            strokeWidth: 2.5,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: ScaleTransition(
        scale: _fabAnim,
        child: _UploadFAB(phone: widget.phone),
      ),
      body: RefreshIndicator(
        color: const Color(0xFF1E3A8A),
        onRefresh: _loadUser,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('products')
              .where('shopId', isEqualTo: widget.phone)
              .snapshots(),
          builder: (context, productSnap) {
            final productCount = (productSnap.hasData
                    ? productSnap.data!.docs.length
                    : int.tryParse(_productCount) ?? 0)
                .toString();

            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('requests')
                  .where('shopId', isEqualTo: widget.phone)
                  .snapshots(),
              builder: (context, requestSnap) {
                final requestCount = (requestSnap.hasData
                        ? requestSnap.data!.docs.length
                        : int.tryParse(_requestCount) ?? 0)
                    .toString();

                final pendingRequests = requestSnap.hasData
                    ? requestSnap.data!.docs
                        .where((d) =>
                            ((d.data() as Map<String, dynamic>?)?['status'] ??
                                '') ==
                            'pending')
                        .length
                    : _pendingRequests;

                return CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // ─── HERO BANNER ───
                    SliverToBoxAdapter(
                      child: _HeroBanner(
                        storeName: _storeName,
                        category: _storeCategory,
                        greeting: _getGreeting(),
                        pendingRequests: pendingRequests,
                        onRequestsTap: widget.onNavigateToInquiries,
                      ),
                    ),

                    // ─── METRICS ───
                    SliverToBoxAdapter(
                      child: _MetricsRow(
                        productCount: productCount,
                        requestCount: requestCount,
                        reachCount: _reachCount,
                        pendingRequests: pendingRequests,
                        onProductsTap: widget.onNavigateToProducts,
                        onRequestsTap: widget.onNavigateToInquiries,
                      ),
                    ),

                    // ─── AI ENHANCING SECTION ───
                    SliverToBoxAdapter(
                      child: _AiEnhancingSection(
                        shopId: widget.phone,
                        products: productSnap.hasData
                            ? productSnap.data!.docs
                            : const [],
                      ),
                    ),

                    // ─── RECENT UPLOADS ───
                    SliverToBoxAdapter(
                      child: _RecentUploads(shopId: widget.phone),
                    ),

                    const SliverToBoxAdapter(
                      child: SizedBox(height: 100),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// TOP BAR
// ─────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  final String storeName;
  final Animation<double> dotPulse;

  const _TopBar({required this.storeName, required this.dotPulse});

  @override
  Widget build(BuildContext context) {
    return Container(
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
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // Store info
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Store',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                        fontFamily: 'DM Sans',
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      storeName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                // Online dot
                AnimatedBuilder(
                  animation: dotPulse,
                  builder: (context, _) {
                    return Container(
                      margin: const EdgeInsets.only(right: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: const Color(0xFF22C55E),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF22C55E)
                                      .withOpacity(0.3 * dotPulse.value),
                                  blurRadius: 6,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Text(
                            'Live',
                            style: TextStyle(
                              color: Color(0xFF22C55E),
                              fontSize: 10,
                              fontFamily: 'DM Sans',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                // Avatar
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.2),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.4),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      storeName.isNotEmpty
                          ? storeName.substring(0, 1).toUpperCase()
                          : 'S',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// HERO BANNER
// ─────────────────────────────────────────────
class _HeroBanner extends StatelessWidget {
  final String storeName;
  final String category;
  final String greeting;
  final int pendingRequests;
  final VoidCallback? onRequestsTap;

  const _HeroBanner({
    required this.storeName,
    required this.category,
    required this.greeting,
    required this.pendingRequests,
    this.onRequestsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x451E3A8A),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$greeting,',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontFamily: 'DM Sans',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        storeName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          category.isEmpty ? 'General Store' : category,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontFamily: 'DM Sans',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Store illustration SVG-style icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: Colors.white60,
                    size: 30,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Pending requests alert strip
        if (pendingRequests > 0)
          GestureDetector(
            onTap: onRequestsTap != null
                ? () {
                    HapticFeedback.lightImpact();
                    onRequestsTap!();
                  }
                : null,
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: const Color(0xFFF59E0B).withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Text('⚡', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$pendingRequests buyer${pendingRequests > 1 ? 's' : ''} waiting · Respond now',
                      style: const TextStyle(
                        color: Color(0xFF78350F),
                        fontSize: 13,
                        fontFamily: 'DM Sans',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 12,
                    color: Color(0xFF78350F),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// METRICS ROW
// ─────────────────────────────────────────────
class _MetricsRow extends StatelessWidget {
  final String productCount;
  final String requestCount;
  final String reachCount;
  final int pendingRequests;
  final VoidCallback? onProductsTap;
  final VoidCallback? onRequestsTap;

  const _MetricsRow({
    required this.productCount,
    required this.requestCount,
    required this.reachCount,
    required this.pendingRequests,
    this.onProductsTap,
    this.onRequestsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: onProductsTap != null
                  ? () {
                      HapticFeedback.lightImpact();
                      onProductsTap!();
                    }
                  : null,
              behavior: HitTestBehavior.opaque,
              child: _MetricCard(
                title: 'Products',
                value: productCount,
                accentColor: const Color(0xFF1E3A8A),
                icon: Icons.inventory_2_rounded,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: onRequestsTap != null
                  ? () {
                      HapticFeedback.lightImpact();
                      onRequestsTap!();
                    }
                  : null,
              behavior: HitTestBehavior.opaque,
              child: _MetricCard(
                title: 'Requests',
                value: requestCount,
                accentColor: pendingRequests > 0
                    ? const Color(0xFFF59E0B)
                    : const Color(0xFF1E3A8A),
                icon: Icons.inbox_rounded,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _MetricCard(
              title: 'Est. Reach',
              value: reachCount,
              accentColor: const Color(0xFF10B981),
              icon: Icons.people_alt_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final Color accentColor;
  final IconData icon;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.accentColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            // Accent top line
            Container(
              height: 3,
              color: accentColor,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
              child: Column(
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 26,
                      fontFamily: 'DM Mono',
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 11,
                      fontFamily: 'DM Sans',
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// RECENT UPLOADS
// ─────────────────────────────────────────────
class _RecentUploads extends StatelessWidget {
  final String shopId;

  const _RecentUploads({required this.shopId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('products')
          .where('shopId', isEqualTo: shopId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const _ProductGridSkeleton();
        }

        final docs = snapshot.data!.docs;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
              child: Row(
                children: [
                  const Text(
                    'Recent Uploads',
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                      letterSpacing: -0.3,
                    ),
                  ),
                  const Spacer(),
                  if (docs.isNotEmpty)
                    Text(
                      ' ',
                      style: TextStyle(
                        fontSize: 13,
                        fontFamily: 'DM Sans',
                        color: const Color(0xFF2563EB),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (docs.isEmpty)
              _EmptyProductsState()
            else
              GridView.builder(
                itemCount: docs.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.82,
                ),
                itemBuilder: (context, i) {
                  final data =
                      docs[i].data() as Map<String, dynamic>;
                  return _ProductGridTile(
                    data: data,
                    docId: docs[i].id,
                    shopId: shopId,
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

class _ProductGridTile extends StatefulWidget {
  final Map<String, dynamic> data;
  final String docId;
  final String shopId;

  const _ProductGridTile({
    required this.data,
    required this.docId,
    required this.shopId,
  });

  @override
  State<_ProductGridTile> createState() => _ProductGridTileState();
}

class _ProductGridTileState extends State<_ProductGridTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _tapController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0.97,
      upperBound: 1.0,
      value: 1.0,
    );
    _scaleAnim = _tapController;
  }

  @override
  void dispose() {
    _tapController.dispose();
    super.dispose();
  }

  void _showDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        final rawName = widget.data['name']?.toString() ?? '';
        final price = widget.data['price']?.toString() ?? '';
        final category = widget.data['category']?.toString() ?? '';
        final imageUrl = widget.data['imageUrl']?.toString() ?? '';
        final rawUrls = widget.data['imageUrls'];
        List<String> imageUrls = [];
        if (rawUrls is List) {
          imageUrls = rawUrls
              .map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList();
        }
        if (imageUrls.isEmpty && imageUrl.isNotEmpty) {
          imageUrls = [imageUrl];
        }
        final hasDetails =
            rawName.isNotEmpty || price.isNotEmpty || category.isNotEmpty;
        final name = rawName.isEmpty ? 'Unnamed Product' : rawName;

        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _HomeScreenProductCarousel(
                imageUrls: imageUrls,
                fallbackUrl: imageUrl,
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Nunito',
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (category.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E3A8A).withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              category,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF1E3A8A),
                                fontWeight: FontWeight.w600,
                                fontFamily: 'DM Sans',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (price.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '₹$price',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF065F46),
                          fontFamily: 'DM Mono',
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              // ─── ACTIONS ROW (EDIT & DELETE) ───
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailsScreen(
                              shopId: widget.shopId,
                              imageUrl: imageUrl,
                              imageUrls: imageUrls,
                              docId: widget.docId,
                              initialName: rawName,
                              initialPrice: price,
                              initialCategory: category,
                              initialDescription:
                                  widget.data['description']?.toString() ?? '',
                              initialQuantity: int.tryParse(
                                      widget.data['quantity']?.toString() ??
                                          widget.data['qty']?.toString() ??
                                          '') ??
                                  1,
                              imageCount: imageUrls.isNotEmpty
                                  ? imageUrls.length
                                  : (int.tryParse(
                                          widget.data['imageCount']
                                                  ?.toString() ??
                                              '1') ??
                                      1),
                            ),
                          ),
                        );
                      },
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E3A8A),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x331E3A8A),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              hasDetails
                                  ? Icons.edit_rounded
                                  : Icons.add_circle_outline_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              hasDetails
                                  ? 'Edit Details'
                                  : 'Add Details',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Nunito',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          title: const Text(
                            'Remove Product?',
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                          content: const Text(
                            'Are you sure you want to remove this product from your store? This action cannot be undone.',
                            style: TextStyle(
                              fontFamily: 'DM Sans',
                              fontSize: 14,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  fontFamily: 'DM Sans',
                                  color: Color(0xFF64748B),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFEF4444),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'Remove',
                                style: TextStyle(
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        try {
                          await FirebaseFirestore.instance
                              .collection('products')
                              .doc(widget.docId)
                              .delete();
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Product removed successfully'),
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to remove: $e')),
                          );
                        }
                      }
                    },
                    child: Container(
                      height: 48,
                      width: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFEF4444).withOpacity(0.3),
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: Color(0xFFEF4444),
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.data['name']?.toString() ?? '';
    final price = widget.data['price']?.toString() ?? '';

    return GestureDetector(
      onTapDown: (_) => _tapController.reverse(),
      onTapUp: (_) {
        _tapController.forward();
        _showDetails(context);
      },
      onTapCancel: () => _tapController.forward(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: const Color(0xFFE2E8F0),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.network(
                    widget.data['imageUrl'] ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFFE2E8F0),
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported_rounded,
                            color: Color(0xFF94A3B8),
                            size: 22,
                          ),
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return _ShimmerBox();
                    },
                  ),
                ),
                // Bottom gradient label
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Color(0xCC000000), Colors.transparent],
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(6, 12, 6, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (name.isNotEmpty)
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontFamily: 'Nunito',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        if (price.isNotEmpty)
                          Text(
                            '₹$price',
                            style: const TextStyle(
                              color: Color(0xFF86EFAC),
                              fontSize: 10,
                              fontFamily: 'DM Mono',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        if (name.isEmpty && price.isEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.edit_outlined,
                                  color: Colors.white70,
                                  size: 9,
                                ),
                                SizedBox(width: 3),
                                Text(
                                  'Add details',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontFamily: 'DM Sans',
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyProductsState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: Color(0xFF1E3A8A),
              size: 28,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No products yet',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Upload your first product — it takes 30 seconds',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'DM Sans',
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SKELETON LOADING
// ─────────────────────────────────────────────
class _ProductGridSkeleton extends StatelessWidget {
  const _ProductGridSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 36, 16, 0),
      child: GridView.builder(
        itemCount: 6,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 0.82,
        ),
        itemBuilder: (context, i) => ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: _ShimmerBox(),
        ),
      ),
    );
  }
}

class _ShimmerBox extends StatefulWidget {
  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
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
    _anim = Tween<double>(begin: -1, end: 2).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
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
}

// ─────────────────────────────────────────────
// UPLOAD FAB
// ─────────────────────────────────────────────
class _UploadFAB extends StatefulWidget {
  final String phone;

  const _UploadFAB({required this.phone});

  @override
  State<_UploadFAB> createState() => _UploadFABState();
}

class _UploadFABState extends State<_UploadFAB>
    with SingleTickerProviderStateMixin {
  late AnimationController _tapCtrl;

  @override
  void initState() {
    super.initState();
    _tapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0.95,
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
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        _tapCtrl.reverse();
      },
      onTapUp: (_) {
        _tapCtrl.forward();
        Navigator.pushNamed(
          context,
          AppRoutes.uploadStep1,
          arguments: widget.phone,
        );
      },
      onTapCancel: () => _tapCtrl.forward(),
      child: ScaleTransition(
        scale: _tapCtrl,
        child: Container(
          width: 160,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFF1E3A8A),
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Color(0x4D1E3A8A),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
              BoxShadow(
                color: Color(0x261E3A8A),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_rounded, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                'Add Product',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// HOME SCREEN PRODUCT MODAL CAROUSEL
// ─────────────────────────────────────────────
class _HomeScreenProductCarousel extends StatefulWidget {
  final List<String> imageUrls;
  final String fallbackUrl;

  const _HomeScreenProductCarousel({
    required this.imageUrls,
    required this.fallbackUrl,
  });

  @override
  State<_HomeScreenProductCarousel> createState() =>
      _HomeScreenProductCarouselState();
}

class _HomeScreenProductCarouselState
    extends State<_HomeScreenProductCarousel> {
  late final PageController _pageController;
  int _currentIndex = 0;

  List<String> get _images {
    if (widget.imageUrls.isNotEmpty) return widget.imageUrls;
    if (widget.fallbackUrl.isNotEmpty) return [widget.fallbackUrl];
    return [];
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = _images;
    if (images.isEmpty) return const SizedBox.shrink();

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 220,
        width: double.infinity,
        color: const Color(0xFF0F172A),
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: images.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) {
                return Image.network(
                  images[index],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(
                      Icons.image_not_supported_rounded,
                      color: Colors.white54,
                      size: 36,
                    ),
                  ),
                );
              },
            ),
            if (images.length > 1) ...[
              // Counter Badge
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_currentIndex + 1}/${images.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'DM Mono',
                    ),
                  ),
                ),
              ),
              // Dots Indicator
              Positioned(
                bottom: 10,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    images.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 2.5),
                      width: _currentIndex == i ? 14 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _currentIndex == i
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// AI ENHANCING SECTION (DASHBOARD BANNER)
// ─────────────────────────────────────────────
class _AiEnhancingSection extends StatelessWidget {
  final String shopId;
  final List<QueryDocumentSnapshot> products;

  const _AiEnhancingSection({
    required this.shopId,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    final enhancingDocs = products.where((d) {
      final data = d.data() as Map<String, dynamic>? ?? {};
      final isEnhancing = data['isAiEnhancing'] == true ||
          data['status'] == 'ai_enhancing';
      return isEnhancing;
    }).toList();

    if (enhancingDocs.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 15,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'AI ENHANCER ACTIVE',
                style: TextStyle(
                  fontFamily: 'DM Mono',
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E3A8A),
                  letterSpacing: 0.8,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF7C3AED),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${enhancingDocs.length} ${enhancingDocs.length == 1 ? 'item' : 'items'} processing',
                      style: const TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7C3AED),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...enhancingDocs.map((doc) {
            final data = doc.data() as Map<String, dynamic>? ?? {};
            final docId = doc.id;
            final rawName = data['name']?.toString() ?? '';
            final name = rawName.isNotEmpty ? rawName : 'Direct Upload Item';
            final price = data['price']?.toString() ?? '';
            final category = data['category']?.toString() ?? '';
            final rawUrls = data['imageUrls'];
            List<String> imageUrls = [];
            if (rawUrls is List) {
              imageUrls = rawUrls
                  .map((e) => e.toString())
                  .where((e) => e.isNotEmpty)
                  .toList();
            }
            final imageUrl = (imageUrls.isNotEmpty
                    ? imageUrls.first
                    : data['imageUrl']?.toString()) ??
                '';

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0F172A),
                    Color(0xFF1E1B4B),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.35),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1E1B4B).withValues(alpha: 0.4),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Thumbnail
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 54,
                          height: 54,
                          color: const Color(0xFF1E293B),
                          child: imageUrl.isNotEmpty
                              ? Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                    Icons.image_outlined,
                                    color: Colors.white54,
                                  ),
                                )
                              : const Icon(
                                  Icons.image_outlined,
                                  color: Colors.white54,
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Nunito',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'AI is analyzing photo & enhancing tags in background...',
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 11.5,
                                fontFamily: 'DM Sans',
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Shimmer progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: const LinearProgressIndicator(
                      minHeight: 3,
                      color: Color(0xFF38BDF8),
                      backgroundColor: Colors.white12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      // Add Details & Price button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProductDetailsScreen(
                                  shopId: shopId,
                                  docId: docId,
                                  imageUrl: imageUrl,
                                  imageUrls: imageUrls,
                                  initialName: rawName,
                                  initialPrice: price,
                                  initialCategory: category,
                                  initialDescription:
                                      data['description']?.toString() ?? '',
                                  initialQuantity: int.tryParse(
                                          data['quantity']?.toString() ??
                                              data['qty']?.toString() ??
                                              '') ??
                                      1,
                                  imageCount: imageUrls.isNotEmpty
                                      ? imageUrls.length
                                      : 1,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.edit_note_rounded,
                            size: 17,
                            color: Color(0xFF0F172A),
                          ),
                          label: const Text(
                            'Add Details & Price',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontFamily: 'Nunito',
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF38BDF8),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Mark Ready quick action
                      GestureDetector(
                        onTap: () async {
                          HapticFeedback.lightImpact();
                          try {
                            await FirebaseFirestore.instance
                                .collection('products')
                                .doc(docId)
                                .update({
                              'isAiEnhancing': false,
                              'status': 'active',
                            });
                            if (context.mounted) {
                              ViptoSnackbar.show(
                                context,
                                message: 'Product marked as ready!',
                                isSuccess: true,
                              );
                            }
                          } catch (e) {
                            debugPrint('Failed to mark product ready: $e');
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 15,
                                color: Color(0xFF34D399),
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Mark Ready',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}