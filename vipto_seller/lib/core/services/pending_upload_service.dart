import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vipto_seller/core/services/ai_backend_service.dart';
import 'package:vipto_seller/core/services/cloudinary_service.dart';
import 'package:vipto_seller/core/services/seller_profile_service.dart';
import 'package:vipto_seller/core/services/auth_storage.dart';
import 'package:vipto_seller/features/home/domain/product_model.dart';

enum UploadStatus { uploading, completed, failed }

class PendingProductItem {
  final String localId;
  final String shopId;
  final String localImagePath;
  final String name;
  final String category;
  final String price;
  final String description;
  final int quantity;
  UploadStatus status;
  String statusText;
  String? errorMessage;
  final DateTime createdAt;

  PendingProductItem({
    required this.localId,
    required this.shopId,
    required this.localImagePath,
    this.name = '',
    this.category = 'General Store',
    this.price = '',
    this.description = '',
    this.quantity = 1,
    this.status = UploadStatus.uploading,
    this.statusText = 'AI Detecting Products...',
    this.errorMessage,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  ProductModel toProductModel({
    VoidCallback? onRetry,
    VoidCallback? onCancel,
  }) {
    return ProductModel(
      id: localId,
      name: name.isNotEmpty ? name : 'AI Processing Products...',
      category: category.isNotEmpty ? category : 'General Store',
      imageUrl: '',
      imageUrls: const [],
      localImagePath: localImagePath,
      price: price,
      imageCount: 1,
      description: description,
      quantity: quantity,
      inStock: true,
      stockStatus: 'in_stock',
      isUploading: status == UploadStatus.uploading,
      statusText: statusText,
      uploadError: status == UploadStatus.failed ? (errorMessage ?? 'Upload failed') : null,
      onRetryUpload: onRetry,
      onCancelUpload: onCancel,
      createdAt: createdAt,
    );
  }
}

class PendingUploadManager with ChangeNotifier {
  static final PendingUploadManager _instance = PendingUploadManager._internal();
  static PendingUploadManager get instance => _instance;
  PendingUploadManager._internal();

  final List<PendingProductItem> _pendingItems = [];

  List<PendingProductItem> get pendingItems => List.unmodifiable(_pendingItems);

  List<ProductModel> getPendingProductsForShop(String shopId) {
    return _pendingItems
        .where((item) => item.shopId == shopId && item.status != UploadStatus.completed)
        .map((item) => item.toProductModel(
              onRetry: () => retryUpload(item.localId),
              onCancel: () => removePendingItem(item.localId),
            ))
        .toList();
  }

  /// Enqueue multiple image uploads and start processing asynchronously
  void enqueueUploads({
    required String shopId,
    required List<String> localImagePaths,
    String initialName = '',
    String initialCategory = 'General Store',
    String initialPrice = '',
    String initialDescription = '',
    int initialQuantity = 1,
  }) {
    final now = DateTime.now();
    for (int i = 0; i < localImagePaths.length; i++) {
      final path = localImagePaths[i];
      final localId = 'pending_${now.millisecondsSinceEpoch}_${i}_${path.hashCode.abs()}';

      final isFirst = i == 0;
      final item = PendingProductItem(
        localId: localId,
        shopId: shopId,
        localImagePath: path,
        name: isFirst ? initialName : '',
        category: initialCategory.isNotEmpty ? initialCategory : 'General Store',
        price: isFirst ? initialPrice : '',
        description: isFirst ? initialDescription : '',
        quantity: isFirst ? initialQuantity : 1,
        createdAt: now.add(Duration(milliseconds: i * 10)),
      );

      _pendingItems.insert(0, item);
      _startUploadTask(item);
    }
    notifyListeners();
  }

  Future<void> _startUploadTask(PendingProductItem item) async {
    try {
      item.status = UploadStatus.uploading;
      item.statusText = 'AI Detecting Products...';
      item.errorMessage = null;
      notifyListeners();

      final file = File(item.localImagePath);
      if (!await file.exists()) {
        throw Exception('Image file not found on device');
      }

      // Resolve effective shop phone
      String effectiveShopId = item.shopId.trim();
      if (effectiveShopId.isEmpty) {
        final profile = await SellerProfileService.getProfile();
        effectiveShopId = profile.phone.trim();
        if (effectiveShopId.isEmpty) {
          effectiveShopId = (await AuthStorage.getPhone() ?? '').trim();
        }
      }

      if (effectiveShopId.isEmpty) {
        throw Exception('Seller phone is missing. Please log in first.');
      }

      // 1. ATTEMPT AI MULTI-PRODUCT SEPARATION & AUTO-CATALOGING BACKEND
      item.statusText = 'AI Separating Products & Matting...';
      notifyListeners();

      final backendResult = await AiBackendService.processMultiProductImage(
        imageFile: file,
        shopPhone: effectiveShopId,
        price: item.price.isNotEmpty ? item.price : '0',
        quantity: item.quantity,
        onProgress: (statusMsg) {
          item.statusText = statusMsg;
          notifyListeners();
        },
      );

      if (backendResult != null && backendResult['status'] == 'SUCCESS') {
        final count = backendResult['product_count'] ?? 1;
        debugPrint('[PendingUploadManager] Successfully processed $count products via AI Backend!');
        item.status = UploadStatus.completed;
        _pendingItems.removeWhere((p) => p.localId == item.localId);
        notifyListeners();
        return;
      }

      // 2. FALLBACK: DIRECT CLOUDINARY + FIRESTORE WRITE (if backend is unreachable)
      item.statusText = 'Uploading directly...';
      notifyListeners();

      final uploadedUrl = await CloudinaryService.uploadImage(file);
      if (uploadedUrl.isEmpty) {
        throw Exception('Photo upload failed. Check connection.');
      }

      final cleanName = item.name.trim().isNotEmpty ? item.name.trim() : 'New Product';
      final cleanCategory = item.category.trim().isNotEmpty ? item.category.trim() : 'General Store';
      final cleanPrice = item.price.replaceAll('₹', '').trim();
      final now = DateTime.now();

      // Create permanent document in Firestore
      final docRef = await FirebaseFirestore.instance.collection('products').add({
        "shopId": effectiveShopId,
        "shopPhone": effectiveShopId,
        "sellerId": effectiveShopId,
        "imageUrl": uploadedUrl,
        "imageUrls": [uploadedUrl],
        "name": cleanName,
        "category": cleanCategory,
        "price": cleanPrice.isNotEmpty ? cleanPrice : '0',
        "description": item.description.trim(),
        "quantity": item.quantity,
        "qty": item.quantity,
        "inStock": true,
        "stockStatus": 'in_stock',
        "imageCount": "1",
        "isAiEnhancing": false,
        "status": "active",
        "createdAt": item.createdAt.toIso8601String(),
        "updatedAt": now.toIso8601String(),
      });

      debugPrint('Product successfully written to Firestore: ${docRef.id} for shop $effectiveShopId');

      // Remove from pending queue once Firestore has received the document
      item.status = UploadStatus.completed;
      _pendingItems.removeWhere((p) => p.localId == item.localId);
      notifyListeners();
    } catch (e) {
      debugPrint('Background upload error for ${item.localId}: $e');
      item.status = UploadStatus.failed;
      item.errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  void retryUpload(String localId) {
    try {
      final item = _pendingItems.firstWhere((p) => p.localId == localId);
      _startUploadTask(item);
    } catch (_) {}
  }

  void removePendingItem(String localId) {
    _pendingItems.removeWhere((p) => p.localId == localId);
    notifyListeners();
  }
}
