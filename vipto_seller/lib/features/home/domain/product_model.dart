class ProductModel {
  final String id;
  final String name;
  final String category;
  final String imageUrl;
  final String price;
  final int imageCount;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.imageUrl,
    required this.price,
    required this.imageCount,
  });

  factory ProductModel.fromMap(
    Map<String, dynamic> map,
    String docId,
  ) {
    return ProductModel(
      id: docId,
      name: map['name']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      imageUrl: map['imageUrl']?.toString() ?? '',
      price: map['price']?.toString() ?? '',
      imageCount: int.tryParse(
            map['imageCount']?.toString() ?? '1',
          ) ??
          1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'imageUrl': imageUrl,
      'price': price,
      'imageCount': imageCount.toString(),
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