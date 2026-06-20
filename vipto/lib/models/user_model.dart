import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String userId;
  final String name;
  final String phone;
  final String role;
  final String createdAt;
  final String lat;
  final String lng;

  const UserModel({
    required this.userId,
    required this.name,
    required this.phone,
    required this.role,
    required this.createdAt,
    required this.lat,
    required this.lng,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    final location = map['location'] as Map<String, dynamic>? ?? {};

    return UserModel(
      userId: id,
      name: map['name']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      role: map['role']?.toString() ?? 'buyer',

      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp)
              .toDate()
              .toIso8601String()
          : map['createdAt']?.toString() ?? '',

      lat: location['lat']?.toString() ?? '0',
      lng: location['lng']?.toString() ?? '0',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'role': role,
      'createdAt': createdAt,
      'location': {
        'lat': lat,
        'lng': lng,
      },
    };
  }
}