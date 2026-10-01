class ProductModel {
  final String id;
  final String name;
  final String category;
  final String imageUrl;
  final List<String> imageUrls;
  final String price;
  final int imageCount;
  final String description;
  final int quantity;
  final bool inStock;
  final String stockStatus; // 'in_stock', 'low', 'sold_out'
  final bool isAiEnhancing;
  final DateTime? createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.imageUrl,
    this.imageUrls = const [],
    required this.price,
    required this.imageCount,
    this.description = '',
    this.quantity = 1,
    this.inStock = true,
    this.stockStatus = 'in_stock',
    this.isAiEnhancing = false,
    this.createdAt,
  });

  double get numericPrice {
    final clean = price.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(clean) ?? 0.0;
  }

  factory ProductModel.fromMap(
    Map<String, dynamic> map,
    String docId,
  ) {
    final rawList = map['imageUrls'];
    List<String> urls = [];
    if (rawList is List) {
      urls = rawList
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    final fallbackUrl = map['imageUrl']?.toString() ?? '';
    if (urls.isEmpty && fallbackUrl.isNotEmpty) {
      urls = [fallbackUrl];
    }
    final primaryUrl = urls.isNotEmpty ? urls.first : fallbackUrl;
    final count = int.tryParse(
          map['imageCount']?.toString() ?? '',
        ) ??
        (urls.isNotEmpty ? urls.length : 1);

    final rawQty = map['quantity'] ?? map['qty'];
    final int qty = rawQty is int
        ? rawQty
        : (int.tryParse(rawQty?.toString() ?? '') ?? 1);
    final inStockVal = map['inStock'];
    final bool isStock = inStockVal is bool ? inStockVal : (qty > 0);
    final String status = map['stockStatus']?.toString() ??
        (!isStock || qty == 0
            ? 'sold_out'
            : (qty <= 3 ? 'low' : 'in_stock'));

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

    final bool aiEnhancing = map['isAiEnhancing'] == true ||
        map['status'] == 'ai_enhancing';

    return ProductModel(
      id: docId,
      name: map['name']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      imageUrl: primaryUrl,
      imageUrls: urls,
      price: map['price']?.toString() ?? '',
      imageCount: count,
      description: map['description']?.toString() ?? '',
      quantity: qty,
      inStock: isStock,
      stockStatus: status,
      isAiEnhancing: aiEnhancing,
      createdAt: created,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'imageUrl': imageUrl,
      'imageUrls': imageUrls,
      'price': price,
      'imageCount': imageCount.toString(),
      'description': description,
      'quantity': quantity,
      'inStock': inStock,
      'stockStatus': stockStatus,
      'isAiEnhancing': isAiEnhancing,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  static List<ProductModel> sampleProducts = const [
    ProductModel(
      id: '1',
      name: 'Samsung Smart TV 55"',
      category: 'TV',
      imageUrl: 'https://dummyimage.com/400',
      price: '54999',
      imageCount: 3,
    ),

    ProductModel(
      id: '2',
      name: 'Havells Ceiling Fan',
      category: 'Fan',
      imageUrl: 'https://dummyimage.com/400',
      price: '2499',
      imageCount: 2,
    ),

    ProductModel(
      id: '3',
      name: 'iPhone 15 Pro',
      category: 'Phone',
      imageUrl: 'https://dummyimage.com/400',
      price: '134999',
      imageCount: 5,
    ),

    ProductModel(
      id: '4',
      name: 'LG AC 1.5 Ton',
      category: 'AC',
      imageUrl: 'https://dummyimage.com/400',
      price: '42999',
      imageCount: 2,
    ),

    ProductModel(
      id: '5',
      name: 'Sony Headphones',
      category: 'Audio',
      imageUrl: 'https://dummyimage.com/400',
      price: '7999',
      imageCount: 4,
    ),

    ProductModel(
      id: '6',
      name: 'Dell Laptop',
      category: 'Laptop',
      imageUrl: 'https://dummyimage.com/400',
      price: '68999',
      imageCount: 3,
    ),
  ];
}