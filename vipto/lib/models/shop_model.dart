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
    final rawLocation = map['location'];
    final location = rawLocation is Map
        ? Map<String, dynamic>.from(rawLocation)
        : const <String, dynamic>{};
    final geoPoint = rawLocation is GeoPoint ? rawLocation : null;

    return ShopModel(
      shopId: id,
      // Seller profiles created before the shops collection use `name`.
      shopName: map['shopName']?.toString() ?? map['name']?.toString() ?? '',
      ownerId: map['ownerId']?.toString() ?? id,
      phone: map['phone']?.toString() ?? id,
      address: map['address']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      isVerified: map['isVerified']?.toString() ?? 'false',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate().toIso8601String()
          : map['createdAt']?.toString() ?? '',
      lat:
          location['lat']?.toString() ??
          map['lat']?.toString() ??
          geoPoint?.latitude.toString() ??
          '',
      lng:
          location['lng']?.toString() ??
          map['lng']?.toString() ??
          geoPoint?.longitude.toString() ??
          '',
    );
  }

  bool get verified => isVerified == 'true';
  double get latDouble => double.tryParse(lat) ?? 0.0;
  double get lngDouble => double.tryParse(lng) ?? 0.0;
}
