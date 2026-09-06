import 'package:cloud_firestore/cloud_firestore.dart';
class ProductModel {
  final String productId;
  final String shopId;
  final String imageUrl;
  final String name;
  final String category;
  final String price;
  final String createdAt;
  final String description;

  const ProductModel({
    required this.productId,
    required this.shopId,
    required this.imageUrl,
    required this.name,
    required this.category,
    required this.price,
    required this.createdAt,
    this.description = '',
  });

 factory ProductModel.fromMap(Map<String, dynamic> map, String id) {
  return ProductModel(
    productId: id,
    shopId: map['shopId']?.toString() ?? '',
    imageUrl: map['imageUrl']?.toString() ?? '',
    name: map['name']?.toString() ?? '',
    category: map['category']?.toString() ?? '',
    price: map['price']?.toString() ?? '0',
    description: map['description']?.toString() ?? '',

    createdAt: map['createdAt'] is Timestamp
        ? (map['createdAt'] as Timestamp)
            .toDate()
            .toIso8601String()
        : map['createdAt']?.toString() ?? '',
  );
}
}
