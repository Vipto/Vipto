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
  });

  factory ShopModel.fromMap(Map<String, dynamic> map, String id) {
  final location = map['location'] as Map<String, dynamic>? ?? {};

  return ShopModel(
    shopId: id,
    shopName: map['shopName']?.toString() ?? '',
    ownerId: map['ownerId']?.toString() ?? '',
    phone: map['phone']?.toString() ?? '',
    address: map['address']?.toString() ?? '',
    category: map['category']?.toString() ?? '',
    isVerified: map['isVerified']?.toString() ?? 'false',

    createdAt: map['createdAt'] is Timestamp
        ? (map['createdAt'] as Timestamp)
            .toDate()
            .toIso8601String()
        : map['createdAt']?.toString() ?? '',

    lat: location['lat']?.toString() ?? '0',
    lng: location['lng']?.toString() ?? '0',
  );
}

  bool get verified => isVerified == 'true';
  double get latDouble => double.tryParse(lat) ?? 0.0;
  double get lngDouble => double.tryParse(lng) ?? 0.0;
}
