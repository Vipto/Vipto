import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../models/shop_model.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../models/request_model.dart';
import '../models/product_with_shop.dart';
import 'location_service.dart';


class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final _db = FirebaseFirestore.instance;

  // ─── Users ──────────────────────────────────────────────────────────────────

  Future<String?> findUserByPhone(String phone) async {
    final q = await _db
        .collection(AppConstants.usersCollection)
        .where('phone', isEqualTo: phone)
        .limit(1)
        .get();
    if (q.docs.isEmpty) return null;
    return q.docs.first.id;
  }

  Future<String> createOrFetchUser({
    required String name,
    required String phone,
    required String lat,
    required String lng,
  }) async {
    final existing = await findUserByPhone(phone);
    if (existing != null) return existing;

    final now = DateTime.now().toIso8601String();
    final ref = _db.collection(AppConstants.usersCollection).doc();
    final user = UserModel(
      userId: ref.id,
      name: name,
      phone: phone,
      role: AppConstants.roleBuyer,
      createdAt: now,
      lat: lat,
      lng: lng,
    );
    await ref.set(user.toMap());
    return ref.id;
  }

  Future<UserModel?> getUser(String userId) async {
    final doc = await _db.collection(AppConstants.usersCollection).doc(userId).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!, doc.id);
  }

  // ─── Products + Shops ──────────────────────────────────────────────────────
  Future<List<ProductWithShop>> fetchNearbyProducts({
    required double userLat,
    required double userLng,
    double radiusKm = AppConstants.nearbyRadiusKm,
  }) async {
    try {
      final productsSnap = await _db
          .collection(AppConstants.productsCollection)
          .get();
      final List<ProductWithShop> results = [];

      for (final doc in productsSnap.docs) {
        final product = ProductModel.fromMap(doc.data(), doc.id);

        // Skip incomplete products or products whose shop no longer exists.
        if (product.name.isEmpty || product.shopId.isEmpty) continue;

        final shopDoc = await _db
            .collection(AppConstants.shopsCollection)
            .doc(product.shopId)
            .get();
        if (!shopDoc.exists || shopDoc.data() == null) continue;

        final shop = ShopModel.fromMap(shopDoc.data()!, shopDoc.id);
        final shopLat = double.tryParse(shop.lat);
        final shopLng = double.tryParse(shop.lng);

        // A shop without valid coordinates cannot be considered nearby.
        if (shopLat == null ||
            shopLng == null ||
            shopLat < -90 ||
            shopLat > 90 ||
            shopLng < -180 ||
            shopLng > 180) {
          continue;
        }

        final distanceKm = LocationService.instance.distanceBetween(
          userLat,
          userLng,
          shopLat,
          shopLng,
        );
        if (distanceKm > radiusKm) continue;

        results.add(
          ProductWithShop(
            product: product,
            shop: shop,
            distanceKm: distanceKm,
          ),
        );
      }

      results.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      return results;
    } catch (e) {
      print('FIRESTORE ERROR: $e');
      return [];
    }
  }

  // ─── Requests ────────────────────────────────────────────────────────────────

  Future<void> createRequest({
    required String productId,
    required String shopId,
    required String userId,
    required String buyerPhone,
    required String productName,
    required String shopName,
    required String imageUrl,
  }) async {
    final now = DateTime.now().toIso8601String();
    final ref = _db.collection(AppConstants.requestsCollection).doc();
    await ref.set({
      'productId': productId,
      'shopId': shopId,
      'userId': userId,
      'buyerPhone': buyerPhone,
      'status': AppConstants.statusPending,
      'createdAt': now,
      'respondedAt': '',
      'productName': productName,
      'shopName': shopName,
      'imageUrl': imageUrl,


    });
  }

  Future<List<RequestModel>> fetchUserRequests(String userId) async {
    final snap = await _db
        .collection(AppConstants.requestsCollection)
        .where('userId', isEqualTo: userId)
        
        .get();

    return snap.docs.map((d) => RequestModel.fromMap(d.data(), d.id)).toList();
  }

  Stream<List<RequestModel>> streamUserRequests(String userId) {
    return _db
        .collection(AppConstants.requestsCollection)
        .where('userId', isEqualTo: userId)
        
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => RequestModel.fromMap(d.data(), d.id)).toList());
  }
}
