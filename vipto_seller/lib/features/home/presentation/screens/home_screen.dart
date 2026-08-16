class _BuyerRequestCard extends StatelessWidget {
  final String requestId;
  final Map<String, dynamic> data;

  const _BuyerRequestCard({required this.requestId, required this.data});

  @override
  Widget build(BuildContext context) {
    final productName = data['productName']?.toString().trim();
    final buyerPhone = data['buyerPhone']?.toString().trim();
    final createdAt = data['createdAt']?.toString() ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _showRequestDecision(
            context,
            requestId: requestId,
            data: data,
          ),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                _HomeRequestProductImage(data: data),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        productName == null || productName.isEmpty ? 'Product request' : productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        buyerPhone == null || buyerPhone.isEmpty ? 'Buyer details unavailable' : 'Buyer: $buyerPhone',
                        style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                      if (createdAt.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(_timeAgo(createdAt), style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _timeAgo(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return '';
    final difference = DateTime.now().difference(date);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    return '${difference.inDays}d ago';
  }
}

class _HomeRequestProductImage extends StatefulWidget {
  final Map<String, dynamic> data;
  const _HomeRequestProductImage({required this.data});

  static final Map<String, String> _imageCache = {};

  @override
  State<_HomeRequestProductImage> createState() => _HomeRequestProductImageState();
}

class _HomeRequestProductImageState extends State<_HomeRequestProductImage> {
  Future<String?>? _future;

  @override
  void initState() {
    super.initState();
    _initFuture();
  }

  @override
  void didUpdateWidget(covariant _HomeRequestProductImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data['imageUrl'] != widget.data['imageUrl'] ||
        oldWidget.data['productId'] != widget.data['productId']) {
      _initFuture();
    }
  }

  void _initFuture() {
    final directUrl = (widget.data['imageUrl'] ?? widget.data['productImageUrl'] ?? '').toString().trim();
    if (directUrl.isNotEmpty) {
      _future = Future.value(directUrl);
      return;
    }

    final pId = (widget.data['productId'] ?? '').toString().trim();
    if (pId.isEmpty) {
      _future = Future.value(null);
      return;
    }

    if (_HomeRequestProductImage._imageCache.containsKey(pId)) {
      _future = Future.value(_HomeRequestProductImage._imageCache[pId]);
      return;
    }

    _future = FirebaseFirestore.instance
        .collection('products')
        .doc(pId)
        .get()
        .then((doc) {
      if (doc.exists) {
        final d = doc.data();
        final url = (d?['imageUrl'] ?? d?['productImageUrl'] ?? '') as String;
        if (url.isNotEmpty) {
          _HomeRequestProductImage._imageCache[pId] = url;
          return url;
        }
      }
      return null;
    }).catchError((_) => null);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _future,
      builder: (context, snapshot) {
        final url = snapshot.data;
        if (url != null && url.isNotEmpty) {
          return Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _fallbackIcon(),
              ),
            ),
          );
        }

        return _fallbackIcon();
      },
    );
  }

  Widget _fallbackIcon() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.inventory_2_rounded, color: Color(0xFFD97706)),
    );
  }
}