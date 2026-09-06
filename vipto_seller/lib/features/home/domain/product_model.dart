class ProductModel {
  final String id;
  final String name;
  final String category;
  final String imageUrl;
  final List<String> imageUrls;
  final String price;
  final int imageCount;
  final String description;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.imageUrl,
    this.imageUrls = const [],
    required this.price,
    required this.imageCount,
    this.description = '',
  });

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

    return ProductModel(
      id: docId,
      name: map['name']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      imageUrl: primaryUrl,
      imageUrls: urls,
      price: map['price']?.toString() ?? '',
      imageCount: count,
      description: map['description']?.toString() ?? '',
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