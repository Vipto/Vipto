import 'package:shared_preferences/shared_preferences.dart';
import 'package:vipto_seller/core/services/seller_profile_service.dart';

class AuthStorage {
  static const _keyLoggedIn = 'logged_in';
  static const _keyIsLoggedInAlt = 'isLoggedIn';
  static const _keyPhone = 'phone';

  // SAVE LOGIN
  static Future<void> saveLogin(
    String phone,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_keyLoggedIn, true);
    await prefs.setBool(_keyIsLoggedInAlt, true);
    await prefs.setString(_keyPhone, phone.trim());
  }

  // GET LOGIN STATUS
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();

    final bool1 = prefs.getBool(_keyLoggedIn) ?? false;
    final bool2 = prefs.getBool(_keyIsLoggedInAlt) ?? false;
    final phone = prefs.getString(_keyPhone);

    final hasValidPhone = phone != null &&
        phone.trim().isNotEmpty &&
        phone.trim() != 'guest' &&
        phone.trim() != '+91';

    return bool1 || bool2 || hasValidPhone;
  }

  // GET PHONE
  static Future<String?> getPhone() async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString(_keyPhone);
    if (phone != null &&
        phone.trim().isNotEmpty &&
        phone.trim() != 'guest' &&
        phone.trim() != '+91') {
      return phone.trim();
    }
    return null;
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    SellerProfileService.clearCache();
  }
}