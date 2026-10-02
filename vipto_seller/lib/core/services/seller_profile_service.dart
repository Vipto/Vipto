import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum ProfileFieldType {
  phone,
  storeName,
  category,
  location,
}

class SellerProfile {
  final String phone;
  final String storeName;
  final String category;
  final String address;
  final double? lat;
  final double? lng;

  const SellerProfile({
    this.phone = '',
    this.storeName = '',
    this.category = '',
    this.address = '',
    this.lat,
    this.lng,
  });

  bool get hasPhone => phone.trim().isNotEmpty;
  bool get hasStoreName => storeName.trim().isNotEmpty;
  bool get hasCategory => category.trim().isNotEmpty;
  bool get hasLocation => address.trim().isNotEmpty || (lat != null && lng != null);

  bool get isComplete => hasPhone && hasStoreName && hasCategory && hasLocation;

  List<ProfileFieldType> get missingFields {
    final list = <ProfileFieldType>[];
    if (!hasPhone) list.add(ProfileFieldType.phone);
    if (!hasStoreName) list.add(ProfileFieldType.storeName);
    if (!hasCategory) list.add(ProfileFieldType.category);
    if (!hasLocation) list.add(ProfileFieldType.location);
    return list;
  }

  SellerProfile copyWith({
    String? phone,
    String? storeName,
    String? category,
    String? address,
    double? lat,
    double? lng,
  }) {
    return SellerProfile(
      phone: phone ?? this.phone,
      storeName: storeName ?? this.storeName,
      category: category ?? this.category,
      address: address ?? this.address,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }
}

class SellerProfileService {
  static const String _keyLoggedIn = 'isLoggedIn';
  static const String _keyLoggedInAlt = 'logged_in';
  static const String _keyPhone = 'phone';
  static const String _keyStoreName = 'store_name';
  static const String _keyCategory = 'store_category';
  static const String _keyAddress = 'store_address';
  static const String _keyLat = 'store_lat';
  static const String _keyLng = 'store_lng';

  static SellerProfile _cachedProfile = const SellerProfile();
  static bool _isLoaded = false;

  static SellerProfile get currentProfile => _cachedProfile;

  static void clearCache() {
    _cachedProfile = const SellerProfile();
    _isLoaded = false;
  }

  /// Loads current seller profile from local storage and checks cloud sync if available
  static Future<SellerProfile> getProfile({bool forceRefresh = false}) async {
    if (_isLoaded && !forceRefresh) {
      return _cachedProfile;
    }

    final prefs = await SharedPreferences.getInstance();
    String phone = prefs.getString(_keyPhone) ?? '';
    if (phone.isEmpty || phone == 'guest' || phone == '+91') {
      phone = '';
    }
    String storeName = prefs.getString(_keyStoreName) ?? '';
    String category = prefs.getString(_keyCategory) ?? '';
    String address = prefs.getString(_keyAddress) ?? '';
    double? lat = prefs.getDouble(_keyLat);
    double? lng = prefs.getDouble(_keyLng);

    // If local phone exists, try to fetch missing details from Firestore
    if (phone.isNotEmpty && (storeName.isEmpty || category.isEmpty || address.isEmpty)) {
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(phone).get();
        if (doc.exists) {
          final data = doc.data() ?? {};
          if (storeName.isEmpty && data['name'] != null) {
            storeName = data['name'].toString();
            await prefs.setString(_keyStoreName, storeName);
          }
          if (category.isEmpty && data['category'] != null) {
            category = data['category'].toString();
            await prefs.setString(_keyCategory, category);
          }
          if (address.isEmpty && data['address'] != null) {
            address = data['address'].toString();
            await prefs.setString(_keyAddress, address);
          }
          if (lat == null && data['location'] is Map) {
            final loc = data['location'] as Map;
            lat = double.tryParse(loc['lat']?.toString() ?? '');
            lng = double.tryParse(loc['lng']?.toString() ?? '');
            if (lat != null) await prefs.setDouble(_keyLat, lat);
            if (lng != null) await prefs.setDouble(_keyLng, lng);
          }
        }
      } catch (e) {
        debugPrint('Error syncing profile from Firestore: $e');
      }
    }

    _cachedProfile = SellerProfile(
      phone: phone,
      storeName: storeName,
      category: category,
      address: address,
      lat: lat,
      lng: lng,
    );
    _isLoaded = true;
    return _cachedProfile;
  }

  /// Saves updated profile fields to local storage & Firestore
  static Future<SellerProfile> saveProfile({
    String? phone,
    String? storeName,
    String? category,
    String? address,
    double? lat,
    double? lng,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final newPhone = (phone != null && phone.trim().isNotEmpty)
        ? phone.trim()
        : _cachedProfile.phone;

    final newStoreName = (storeName != null && storeName.trim().isNotEmpty)
        ? storeName.trim()
        : _cachedProfile.storeName;

    final newCategory = (category != null && category.trim().isNotEmpty)
        ? category.trim()
        : _cachedProfile.category;

    final newAddress = (address != null && address.trim().isNotEmpty)
        ? address.trim()
        : _cachedProfile.address;

    final newLat = lat ?? _cachedProfile.lat;
    final newLng = lng ?? _cachedProfile.lng;

    // Save locally
    if (newPhone.isNotEmpty && newPhone != 'guest' && newPhone != '+91') {
      await prefs.setBool(_keyLoggedIn, true);
      await prefs.setBool(_keyLoggedInAlt, true);
      await prefs.setString(_keyPhone, newPhone);
    }
    if (newStoreName.isNotEmpty) {
      await prefs.setString(_keyStoreName, newStoreName);
    }
    if (newCategory.isNotEmpty) {
      await prefs.setString(_keyCategory, newCategory);
    }
    if (newAddress.isNotEmpty) {
      await prefs.setString(_keyAddress, newAddress);
    }
    if (newLat != null) {
      await prefs.setDouble(_keyLat, newLat);
    }
    if (newLng != null) {
      await prefs.setDouble(_keyLng, newLng);
    }

    _cachedProfile = SellerProfile(
      phone: newPhone,
      storeName: newStoreName,
      category: newCategory,
      address: newAddress,
      lat: newLat,
      lng: newLng,
    );
    _isLoaded = true;

    // Sync to Firestore in background
    if (newPhone.isNotEmpty && newPhone != 'guest' && newPhone != '+91') {
      try {
        final data = <String, dynamic>{
          'phone': newPhone,
          'updatedAt': DateTime.now().toIso8601String(),
        };
        if (newStoreName.isNotEmpty) data['name'] = newStoreName;
        if (newCategory.isNotEmpty) data['category'] = newCategory;
        if (newAddress.isNotEmpty) data['address'] = newAddress;
        if (newLat != null && newLng != null) {
          data['location'] = {
            'lat': newLat.toString(),
            'lng': newLng.toString(),
          };
        }

        await FirebaseFirestore.instance
            .collection('users')
            .doc(newPhone)
            .set(data, SetOptions(merge: true));
      } catch (e) {
        debugPrint('Firestore profile sync error: $e');
      }
    }

    return _cachedProfile;
  }
}
