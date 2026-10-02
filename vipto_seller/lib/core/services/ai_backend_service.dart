import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AiBackendService {
  static const String _prefBackendUrlKey = 'vipto_backend_api_url';

  // Candidate URLs in priority order based on environment
  static const List<String> _candidateUrls = [
    'https://vipto-backend-api.onrender.com', // Production Cloud Backend on Render
    'http://10.0.2.2:8000',                  // Android Emulator Localhost
    'http://192.168.1.6:8000',               // Local Wi-Fi Network
    'http://127.0.0.1:8000',                 // Desktop / Web Localhost
    'http://localhost:8000',                 // Localhost fallback
  ];

  static String? _resolvedBaseUrl;

  /// Discovers the active working backend base URL with parallel health check pings
  static Future<String?> getActiveBaseUrl() async {
    if (_resolvedBaseUrl != null) {
      return _resolvedBaseUrl;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final customUrl = prefs.getString(_prefBackendUrlKey);
      if (customUrl != null && customUrl.trim().isNotEmpty) {
        if (await _pingHealth(customUrl.trim())) {
          _resolvedBaseUrl = customUrl.trim();
          return _resolvedBaseUrl;
        }
      }
    } catch (_) {}

    // Test all candidate URLs in parallel for ultra-fast discovery (< 1s)
    final results = await Future.wait(_candidateUrls.map((url) async {
      final isAlive = await _pingHealth(url);
      return MapEntry(url, isAlive);
    }));

    for (final entry in results) {
      if (entry.value) {
        _resolvedBaseUrl = entry.key;
        debugPrint('[AiBackendService] Connected to backend at: ${entry.key}');
        return _resolvedBaseUrl;
      }
    }

    debugPrint('[AiBackendService] No active local backend reachable on default candidates.');
    return null;
  }

  static Future<bool> _pingHealth(String baseUrl) async {
    try {
      final uri = Uri.parse('$baseUrl/health');
      final resp = await http.get(uri).timeout(const Duration(milliseconds: 3000));
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Manually override backend base URL (for custom server or deployment)
  static Future<void> setCustomBaseUrl(String url) async {
    _resolvedBaseUrl = url.trim();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefBackendUrlKey, url.trim());
    } catch (_) {}
  }

  /// Sends a single image containing 1, 2, 5, 10+ products to the backend.
  /// Backend automatically:
  /// 1. Detects all products
  /// 2. Separates them into individual images
  /// 3. Removes background + adds pure white background & contact shadow
  /// 4. Generates 5-key structured catalog metadata (Gemini Flash Vision)
  /// 5. Uploads each image to Cloudinary
  /// 6. Creates individual product documents in Firestore ('products' collection)
  static Future<Map<String, dynamic>?> processMultiProductImage({
    required File imageFile,
    required String shopPhone,
    String price = '0',
    int quantity = 1,
    Function(String statusMessage)? onProgress,
  }) async {
    final baseUrl = await getActiveBaseUrl();
    if (baseUrl == null) {
      debugPrint('[AiBackendService] Backend is offline, skipping AI pipeline.');
      return null;
    }

    try {
      onProgress?.call('AI Detecting & Separating Products...');
      debugPrint('[AiBackendService] Uploading image to $baseUrl/upload-multi for shop $shopPhone...');

      final uri = Uri.parse('$baseUrl/upload-multi');
      final request = http.MultipartRequest('POST', uri);

      request.fields['shop_id'] = shopPhone;
      request.fields['shop_phone'] = shopPhone;
      request.fields['seller_id'] = shopPhone;
      request.fields['price'] = price;
      request.fields['quantity'] = quantity.toString();
      request.fields['save_to_firestore'] = 'true';
      request.fields['include_shadow'] = 'true';

      final multipartFile = await http.MultipartFile.fromPath('file', imageFile.path);
      request.files.add(multipartFile);

      onProgress?.call('AI Processing Studio Backgrounds...');

      // High timeout since multi-product vision processing + Cloudinary + Firestore takes time
      final streamedResp = await request.send().timeout(const Duration(seconds: 180));
      final resp = await http.Response.fromStream(streamedResp);

      if (resp.statusCode == 200) {
        onProgress?.call('Cataloging Products to Shelf...');
        final Map<String, dynamic> data = jsonDecode(resp.body);
        final count = data['product_count'] ?? 0;
        debugPrint('[AiBackendService] Successfully processed $count products via backend API.');
        return data;
      } else {
        debugPrint('[AiBackendService] Backend returned error ${resp.statusCode}: ${resp.body}');
        return null;
      }
    } catch (e) {
      debugPrint('[AiBackendService] Error calling backend API: $e');
      return null;
    }
  }
}
