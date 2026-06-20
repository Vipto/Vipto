import 'package:shared_preferences/shared_preferences.dart';

class AuthStorage {
  static const _keyLoggedIn = 'logged_in';
  static const _keyPhone = 'phone';

  // SAVE LOGIN
  static Future<void> saveLogin(
    String phone,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setBool(
      _keyLoggedIn,
      true,
    );

    await prefs.setString(
      _keyPhone,
      phone,
    );
  }

  // GET LOGIN STATUS
  static Future<bool> isLoggedIn() async {
    final prefs =
        await SharedPreferences.getInstance();

    return prefs.getBool(
          _keyLoggedIn,
        ) ??
        false;
  }

  // GET PHONE
  static Future<String?> getPhone() async {
    final prefs =
        await SharedPreferences.getInstance();

    return prefs.getString(_keyPhone);
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.clear();
  }
}