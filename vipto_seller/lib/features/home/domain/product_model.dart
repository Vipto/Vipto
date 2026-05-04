class ProductModel {
  final String id;
  final String name;
  final String category;
  final int imageCount;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.imageCount,
  });

  static List<ProductModel> sampleProducts = const [
    ProductModel(id: '1', name: 'Samsung Smart TV 55"', category: 'TV', imageCount: 3),
    ProductModel(id: '2', name: 'Havells Ceiling Fan', category: 'Fan', imageCount: 2),
    ProductModel(id: '3', name: 'iPhone 15 Pro', category: 'Phone', imageCount: 5),
    ProductModel(id: '4', name: 'LG AC 1.5 Ton', category: 'AC', imageCount: 2),
    ProductModel(id: '5', name: 'Sony Headphones', category: 'Audio', imageCount: 4),
    ProductModel(id: '6', name: 'Dell Laptop', category: 'Laptop', imageCount: 3),
  ];
}
