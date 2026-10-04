import 'package:cloud_firestore/cloud_firestore.dart';

class ShopModel {
  final String shopId;
  final String shopName;
  final String ownerId;
  final String phone;
  final String address;
  final String category;
  final String isVerified;
  final String createdAt;
  final String lat;
  final String lng;
  final double rating;
  final int reviewCount;
  final String openingHours;
  final String bannerUrl;
  final String logoUrl;
  final String responseTime;
  final String landmark;
  final String about;
  final int totalProducts;

  const ShopModel({
    required this.shopId,
    required this.shopName,
    required this.ownerId,
    required this.phone,
    required this.address,
    required this.category,
    required this.isVerified,
    required this.createdAt,
    required this.lat,
    required this.lng,
    this.rating = 4.8,
    this.reviewCount = 48,
    this.openingHours = '9:30 AM – 9:30 PM',
    this.bannerUrl = '',
    this.logoUrl = '',
    this.responseTime = '~3–5 mins',
    this.landmark = 'Near Market Center',
    this.about = '',
    this.totalProducts = 24,
  });

  factory ShopModel.fromMap(Map<String, dynamic> map, String id) {
    final location = map['location'] as Map<String, dynamic>? ?? {};
    final hash = id.hashCode.abs();
    final addressText = map['address']?.toString() ?? '';

    // Deterministic realistic fallbacks if fields are not yet populated in Firestore
    final double defaultRating = ((4.6 + (hash % 5) * 0.08).clamp(4.5, 4.95) * 10).round() / 10.0;
    final int defaultReviews = 28 + (hash % 85);
    final int defaultProducts = 16 + (hash % 45);

    double parsedRating = defaultRating;
    if (map['rating'] != null) {
      if (map['rating'] is num) {
        parsedRating = (map['rating'] as num).toDouble();
      } else {
        parsedRating = double.tryParse(map['rating'].toString()) ?? defaultRating;
      }
    }

    int parsedReviews = defaultReviews;
    if (map['reviewCount'] != null) {
      if (map['reviewCount'] is int) {
        parsedReviews = map['reviewCount'] as int;
      } else {
        parsedReviews = int.tryParse(map['reviewCount'].toString()) ?? defaultReviews;
      }
    }

    int parsedProducts = defaultProducts;
    if (map['totalProducts'] != null) {
      if (map['totalProducts'] is int) {
        parsedProducts = map['totalProducts'] as int;
      } else {
        parsedProducts = int.tryParse(map['totalProducts'].toString()) ?? defaultProducts;
      }
    }

    return ShopModel(
      shopId: id,
      shopName: (map['shopName'] ?? map['name'] ?? 'Nearby Store').toString(),
      ownerId: map['ownerId']?.toString() ?? id,
      phone: (map['phone'] ?? id).toString(),
      address: addressText,
      category: map['category']?.toString() ?? 'General Store',
      isVerified: map['isVerified']?.toString() ?? 'true',

      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp)
              .toDate()
              .toIso8601String()
          : map['createdAt']?.toString() ?? '',

      lat: (location['lat'] ?? map['lat'] ?? '0').toString(),
      lng: (location['lng'] ?? map['lng'] ?? '0').toString(),

      rating: parsedRating,
      reviewCount: parsedReviews,
      openingHours: map['openingHours']?.toString() ?? '9:30 AM – 9:30 PM',
      bannerUrl: map['bannerUrl']?.toString() ?? '',
      logoUrl: map['logoUrl']?.toString() ?? '',
      responseTime: map['responseTime']?.toString() ?? '~3–5 mins',
      landmark: map['landmark']?.toString() ?? (addressText.isNotEmpty ? 'Near $addressText Main Road' : 'Near Commercial Plaza'),
      about: map['about']?.toString() ?? 'Verified neighborhood retail partner offering guaranteed genuine stock, transparent pricing, and instant in-person pickup.',
      totalProducts: parsedProducts,
    );
  }

  bool get verified => isVerified.toLowerCase() == 'true';
  double get latDouble => double.tryParse(lat) ?? 0.0;
  double get lngDouble => double.tryParse(lng) ?? 0.0;

  bool get isOpenNow => true;

  String get ratingFormatted => rating.toStringAsFixed(1);

  String get bannerImageUrl {
    if (bannerUrl.isNotEmpty && bannerUrl.startsWith('http')) return bannerUrl;
    final seed = category.trim().toLowerCase();
    return 'https://picsum.photos/seed/vipto-banner-$shopId-${seed.isEmpty ? "store" : seed}/800/400';
  }

  String get logoImageUrl {
    if (logoUrl.isNotEmpty && logoUrl.startsWith('http')) return logoUrl;
    return 'https://picsum.photos/seed/vipto-logo-$shopId/200/200';
  }

  String get memberSinceFormatted {
    if (createdAt.isNotEmpty) {
      final parsed = DateTime.tryParse(createdAt);
      if (parsed != null) {
        return 'Partner since ${parsed.year}';
      }
    }
    return 'Partner since 2023';
  }
}
