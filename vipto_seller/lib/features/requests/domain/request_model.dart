enum RequestStatus {
  pending,
  confirmed,
  rejected,
}

class RequestModel {
  final String id;

  final String productId;
  final String shopId;

  final String productName;
  final String brand;

  final String buyerPhone;
  final String timeAgo;

  final RequestStatus status;

  final String category;
  final String imageUrl;

  const RequestModel({
    required this.id,
    required this.productId,
    required this.shopId,
    required this.productName,
    required this.brand,
    required this.buyerPhone,
    required this.timeAgo,
    required this.status,
    required this.category,
    this.imageUrl = '',
  });

  //
  // FIRESTORE MAP
  //
  factory RequestModel.fromMap(
    Map<String, dynamic> map,
    String docId,
  ) {
    return RequestModel(
      id: docId,

      productId: map['productId'] ?? '',
      shopId: map['shopId'] ?? '',

      productName: map['productName'] ?? '',
      brand: map['brand'] ?? '',
      category: map['category'] ?? '',

      buyerPhone: map['buyerPhone'] ?? '',
      timeAgo: map['timeAgo'] ?? 'just now',

      status: _parseStatus(map['status'] ?? 'pending'),
      imageUrl: map['imageUrl'] ?? map['productImageUrl'] ?? '',
    );
  }

  //
  // TO MAP
  //
  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'shopId': shopId,
      'productName': productName,
      'brand': brand,
      'buyerPhone': buyerPhone,
      'timeAgo': timeAgo,
      'category': category,
      'imageUrl': imageUrl,
      'status': firestoreStatus,
    };
  }

  //
  // STATUS PARSER
  //
  static RequestStatus _parseStatus(
    String s,
  ) {
    switch (s) {
      case 'confirmed':
        return RequestStatus.confirmed;

      case 'rejected':
        return RequestStatus.rejected;

      default:
        return RequestStatus.pending;
    }
  }

  //
  // FIRESTORE STATUS
  //
  String get firestoreStatus {
    switch (status) {
      case RequestStatus.confirmed:
        return 'confirmed';

      case RequestStatus.rejected:
        return 'rejected';

      default:
        return 'pending';
    }
  }

  //
  // COPY WITH
  //
  RequestModel copyWith({
    RequestStatus? status,
    String? imageUrl,
  }) {
    return RequestModel(
      id: id,

      productId: productId,
      shopId: shopId,

      productName: productName,
      brand: brand,

      buyerPhone: buyerPhone,
      timeAgo: timeAgo,

      status: status ?? this.status,

      category: category,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}