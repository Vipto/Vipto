class AppConstants {
  AppConstants._();

  static const String appName = 'Vipto';
  static const String cloudName = 'drs7pgm8v';
  static const String uploadPreset = 'vipto_upload';
  static const String productFolder = 'vipto_products';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String shopsCollection = 'shops';
  static const String productsCollection = 'products';
  static const String requestsCollection = 'requests';

  // SharedPreferences keys
  static const String keyIsLoggedIn = 'isLoggedIn';
  static const String keyUserId = 'userId';
  static const String keyUserName = 'userName';
  static const String keyUserPhone = 'userPhone';
  static const String keyRecentSearches = 'recentSearches';

  // Request statuses
  static const String statusPending = 'pending';
  static const String statusConfirmed = 'confirmed';
  static const String statusRejected = 'rejected';

  // Roles
  static const String roleBuyer = 'buyer';

  // Nearby distance threshold in km
  static const double nearbyRadiusKm = 10.0;
}
