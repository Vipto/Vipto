enum RequestStatus {
  pending,
  confirmed,
  rejected,
}

class RequestModel {
  final String id;
  final String category;
  final String productName;
  final String brand;
  final String buyerPhone;
  final String timeAgo;
  final RequestStatus status;

  RequestModel({
    required this.id,
    required this.category,
    required this.productName,
    required this.brand,
    required this.buyerPhone,
    required this.timeAgo,
    required this.status,
  });

  RequestModel copyWith({
    RequestStatus? status,
  }) {
    return RequestModel(
      id: id,
      category: category,
      productName: productName,
      brand: brand,
      buyerPhone: buyerPhone,
      timeAgo: timeAgo,
      status: status ?? this.status,
    );
  }

  // ✅ Dummy data (important for your UI)
  static List<RequestModel> sampleRequests = [
    RequestModel(
      id: "1",
      category: "Electronics",
      productName: "iPhone 13",
      brand: "Apple",
      buyerPhone: "9876543210",
      timeAgo: "2h ago",
      status: RequestStatus.pending,
    ),
    RequestModel(
      id: "2",
      category: "Fashion",
      productName: "Sneakers",
      brand: "Nike",
      buyerPhone: "9123456780",
      timeAgo: "5h ago",
      status: RequestStatus.confirmed,
    ),
    RequestModel(
      id: "3",
      category: "Accessories",
      productName: "Watch",
      brand: "Fossil",
      buyerPhone: "9988776655",
      timeAgo: "1d ago",
      status: RequestStatus.rejected,
    ),
  ];
}