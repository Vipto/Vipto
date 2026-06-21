import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';

/// Persists recent search queries locally for the home feed.
class SearchHistoryStore {
  SearchHistoryStore._();

  static const int _maxItems = 5;

  static Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.keyRecentSearches);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<String>()
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .take(_maxItems)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> add(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final current = await load();
    final updated = [
      trimmed,
      ...current.where((item) => item.toLowerCase() != trimmed.toLowerCase()),
    ].take(_maxItems).toList();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.keyRecentSearches,
      jsonEncode(updated),
    );
  }

  static Future<void> remove(String query) async {
    final current = await load();
    final updated = current
        .where((item) => item.toLowerCase() != query.trim().toLowerCase())
        .toList();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.keyRecentSearches,
      jsonEncode(updated),
    );
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyRecentSearches);
  }
}
