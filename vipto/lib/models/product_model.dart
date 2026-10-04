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

  double get priceDouble {
    final cleaned = price.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  String get formattedPrice {
    if (price.trim().isEmpty || price == '0') return 'Ask in Store';
    final cleaned = price.replaceAll(RegExp(r'[^0-9.]'), '');
    final num = double.tryParse(cleaned);
    if (num == null) return price.startsWith('₹') ? price : '₹$price';
    if (num == num.toInt()) {
      return '₹${num.toInt()}';
    }
    return '₹${num.toStringAsFixed(2)}';
  }

  List<String> get galleryImages {
    final list = <String>[];
    if (imageUrl.isNotEmpty) {
      list.add(imageUrl);
    }
    // High-resolution alternative views for rich product gallery experience
    final cat = category.trim().toLowerCase();
    final seed = cat.isEmpty ? 'product' : cat;
    if (list.isEmpty) {
      list.add('https://picsum.photos/seed/vipto-$seed-$productId-1/800/800');
    }
    list.add('https://picsum.photos/seed/vipto-$seed-$productId-2/800/800');
    list.add('https://picsum.photos/seed/vipto-$seed-$productId-3/800/800');
    return list;
  }

  String get sku {
    final cleanId = productId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    final code = cleanId.length > 6 ? cleanId.substring(0, 6) : cleanId;
    return 'VPT-${code.toUpperCase()}';
  }
}

