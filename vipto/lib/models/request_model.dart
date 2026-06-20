class RequestModel {
  final String requestId;
  final String productId;
  final String shopId;
  final String userId;
  final String status;
  final String buyerPhone;
  final String createdAt;
  final String respondedAt;
  final String productName;
  final String shopName;
  final String imageUrl;

  const RequestModel({
    required this.requestId,
    required this.productId,
    required this.shopId,
    required this.userId,
    required this.status,
    required this.buyerPhone,
    required this.createdAt,
    required this.respondedAt,
    required this.productName,
    required this.shopName,
    required this.imageUrl,
  });

  factory RequestModel.fromMap(Map<String, dynamic> map, String id) {
    return RequestModel(
      requestId: id,
      productId: map['productId'] ?? '',
      shopId: map['shopId'] ?? '',
      userId: map['userId'] ?? '',
      status: map['status'] ?? 'pending',
      buyerPhone: map['buyerPhone'] ?? '',
      createdAt: map['createdAt'] ?? '',
      respondedAt: map['respondedAt'] ?? '',
      productName: map['productName'] ?? '',
      shopName: map['shopName'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
    );
  }
}
