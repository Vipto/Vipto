enum RequestStatus { pending, confirmed, rejected }

class RequestModel {
  final String id;
  final String productName;
  final String brand;
  final String buyerPhone;
  final String timeAgo;
  final RequestStatus status;
  final String category;

  const RequestModel({
    required this.id,
    required this.productName,
    required this.brand,
    required this.buyerPhone,
    required this.timeAgo,
    required this.status,
    required this.category,
  });

  RequestModel copyWith({RequestStatus? status}) {
    return RequestModel(
      id: id,
      productName: productName,
      brand: brand,
      buyerPhone: buyerPhone,
      timeAgo: timeAgo,
      status: status ?? this.status,
      category: category,
    );
  }

  static List<RequestModel> sampleRequests = [
    const RequestModel(
      id: '1',
      productName: '55" Smart TV',
      brand: 'Samsung',
      buyerPhone: '+91 98xxx xxxx',
      timeAgo: '2 min ago',
      status: RequestStatus.pending,
      category: 'TV',
    ),
    const RequestModel(
      id: '2',
      productName: 'Ceiling fan',
      brand: 'Havells',
      buyerPhone: '+91 87xxx xxxx',
      timeAgo: '18 min ago',
      status: RequestStatus.confirmed,
      category: 'Fan',
    ),
    const RequestModel(
      id: '3',
      productName: 'iPhone 15 Pro',
      brand: '256GB',
      buyerPhone: '+91 77xxx xxxx',
      timeAgo: '1h ago',
      status: RequestStatus.rejected,
      category: 'Phone',
    ),
  ];
}
