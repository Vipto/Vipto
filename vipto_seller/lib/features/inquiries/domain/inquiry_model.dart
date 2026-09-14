enum InquiryStatus {
  pending,
  confirmed,
  completed,
  rejected,
}

class InquiryModel {
  final String id;
  final String shopId;
  final String productId;
  final String productName;
  final String brand;
  final String category;
  final String price;
  final String buyerName;
  final String buyerPhone;
  final String note;
  final String distance;
  final String timeAgo;
  final String imageUrl;
  final InquiryStatus status;
  final DateTime? createdAt;
  final DateTime? respondedAt;
  final DateTime? sellerArchivedAt;

  const InquiryModel({
    required this.id,
    required this.shopId,
    required this.productId,
    required this.productName,
    this.brand = '',
    this.category = '',
    this.price = '',
    this.buyerName = 'Customer',
    this.buyerPhone = '',
    this.note = '',
    this.distance = '',
    this.timeAgo = 'Just now',
    this.imageUrl = '',
    this.status = InquiryStatus.pending,
    this.createdAt,
    this.respondedAt,
    this.sellerArchivedAt,
  });

  /// Factory constructor to parse from Firestore requests collection.
  factory InquiryModel.fromMap(Map<String, dynamic> map, String docId) {
    // 1. Status parsing
    final rawStatus = map['status']?.toString().toLowerCase().trim() ?? 'pending';
    final status = _parseStatus(rawStatus);

    // 2. Buyer Name & fallback
    String name = (map['buyerName'] ?? map['customerName'] ?? map['userName'] ?? map['name'])?.toString().trim() ?? '';
    final phone = (map['buyerPhone'] ?? map['phone'] ?? map['customerPhone'])?.toString().trim() ?? '';
    if (name.isEmpty) {
      if (phone.isNotEmpty) {
        final masked = phone.length > 4 ? '...${phone.substring(phone.length - 4)}' : phone;
        name = 'Customer ($masked)';
      } else {
        name = 'Customer';
      }
    }

    // 3. Product details & Price
    final prodName = (map['productName'] ?? map['itemName'] ?? map['title'])?.toString().trim() ?? 'Requested Item';
    final rawPrice = (map['price'] ?? map['itemPrice'] ?? map['productPrice'])?.toString().trim() ?? '';

    // 4. Note / Question
    String note = (map['note'] ?? map['question'] ?? map['message'] ?? map['notes'])?.toString().trim() ?? '';
    if (note.isEmpty) {
      if (status == InquiryStatus.pending) {
        note = '"Is this in stock for pickup today?"';
      } else if (status == InquiryStatus.confirmed) {
        note = 'Customer arriving today';
      } else if (status == InquiryStatus.completed) {
        note = 'Picked up and completed';
      }
    } else if (!note.startsWith('"') && !note.endsWith('"') && status == InquiryStatus.pending) {
      note = '"$note"';
    }

    // 5. Timestamps & TimeAgo
    DateTime? created;
    final rawCreated = map['createdAt'] ?? map['timestamp'];
    if (rawCreated != null) {
      if (rawCreated is DateTime) {
        created = rawCreated;
      } else {
        try {
          created = (rawCreated as dynamic).toDate();
        } catch (_) {
          if (rawCreated is String) {
            created = DateTime.tryParse(rawCreated);
          }
        }
      }
    }

    DateTime? responded;
    final rawResponded = map['respondedAt'];
    if (rawResponded != null) {
      try {
        responded = (rawResponded as dynamic).toDate();
      } catch (_) {
        if (rawResponded is String) {
          responded = DateTime.tryParse(rawResponded);
        }
      }
    }

    DateTime? archived;
    final rawArchived = map['sellerArchivedAt'];
    if (rawArchived != null) {
      try {
        archived = (rawArchived as dynamic).toDate();
      } catch (_) {
        if (rawArchived is String) {
          archived = DateTime.tryParse(rawArchived);
        }
      }
    }

    // Compute relative time string
    String timeAgo = (map['timeAgo'])?.toString().trim() ?? '';
    if (timeAgo.isEmpty && created != null) {
      timeAgo = _formatRelativeTime(created);
    }
    if (timeAgo.isEmpty) {
      timeAgo = 'Just now';
    }

    // Distance
    String distance = (map['distance'] ?? map['distanceKm'] ?? map['location'])?.toString().trim() ?? '';
    if (distance.isEmpty) {
      if (status == InquiryStatus.pending) {
        distance = '0.4 km away';
      } else if (status == InquiryStatus.confirmed) {
        distance = 'Pickup ready';
      } else if (status == InquiryStatus.completed) {
        distance = 'Picked up';
      }
    }

    return InquiryModel(
      id: docId,
      shopId: map['shopId']?.toString() ?? '',
      productId: map['productId']?.toString() ?? '',
      productName: prodName,
      brand: map['brand']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      price: rawPrice,
      buyerName: name,
      buyerPhone: phone,
      note: note,
      distance: distance,
      timeAgo: timeAgo,
      imageUrl: (map['imageUrl'] ?? map['productImageUrl'] ?? map['image'])?.toString() ?? '',
      status: status,
      createdAt: created,
      respondedAt: responded,
      sellerArchivedAt: archived,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'shopId': shopId,
      'productId': productId,
      'productName': productName,
      'brand': brand,
      'category': category,
      'price': price,
      'buyerName': buyerName,
      'buyerPhone': buyerPhone,
      'note': note,
      'distance': distance,
      'timeAgo': timeAgo,
      'imageUrl': imageUrl,
      'status': firestoreStatus,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (respondedAt != null) 'respondedAt': respondedAt!.toIso8601String(),
    };
  }

  InquiryModel copyWith({
    String? id,
    String? shopId,
    String? productId,
    String? productName,
    String? brand,
    String? category,
    String? price,
    String? buyerName,
    String? buyerPhone,
    String? note,
    String? distance,
    String? timeAgo,
    String? imageUrl,
    InquiryStatus? status,
    DateTime? createdAt,
    DateTime? respondedAt,
    DateTime? sellerArchivedAt,
  }) {
    return InquiryModel(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      price: price ?? this.price,
      buyerName: buyerName ?? this.buyerName,
      buyerPhone: buyerPhone ?? this.buyerPhone,
      note: note ?? this.note,
      distance: distance ?? this.distance,
      timeAgo: timeAgo ?? this.timeAgo,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      respondedAt: respondedAt ?? this.respondedAt,
      sellerArchivedAt: sellerArchivedAt ?? this.sellerArchivedAt,
    );
  }

  static InquiryStatus _parseStatus(String s) {
    switch (s.toLowerCase()) {
      case 'confirmed':
        return InquiryStatus.confirmed;
      case 'completed':
        return InquiryStatus.completed;
      case 'rejected':
      case 'unavailable':
        return InquiryStatus.rejected;
      case 'pending':
      default:
        return InquiryStatus.pending;
    }
  }

  String get firestoreStatus {
    switch (status) {
      case InquiryStatus.confirmed:
        return 'confirmed';
      case InquiryStatus.completed:
        return 'completed';
      case InquiryStatus.rejected:
        return 'rejected';
      case InquiryStatus.pending:
        return 'pending';
    }
  }

  String get statusLabel {
    switch (status) {
      case InquiryStatus.pending:
        return 'Requires Action';
      case InquiryStatus.confirmed:
        return 'Confirmed';
      case InquiryStatus.completed:
        return 'Completed';
      case InquiryStatus.rejected:
        return 'Unavailable';
    }
  }

  String get initials {
    final clean = buyerName.trim();
    if (clean.isEmpty) return 'CU';
    final parts = clean.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      final first = parts[0].isNotEmpty ? parts[0][0] : '';
      final second = parts[1].isNotEmpty ? parts[1][0] : '';
      final res = '$first$second'.toUpperCase();
      if (res.isNotEmpty) return res;
    }
    if (clean.length >= 2) {
      return clean.substring(0, 2).toUpperCase();
    }
    return clean[0].toUpperCase();
  }

  String get formattedPrice {
    final trimmed = price.trim();
    if (trimmed.isEmpty) return '₹--';
    if (trimmed.startsWith('₹')) return trimmed;
    return '₹$trimmed';
  }

  String get metaSubtitle {
    if (distance.isNotEmpty) {
      return '$timeAgo • $distance';
    }
    return timeAgo;
  }

  static String _formatRelativeTime(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      final mins = difference.inMinutes;
      return '$mins min${mins > 1 ? 's' : ''} ago';
    } else if (difference.inHours < 24) {
      final hrs = difference.inHours;
      return '$hrs hour${hrs > 1 ? 's' : ''} ago';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return '$days day${days > 1 ? 's' : ''} ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
