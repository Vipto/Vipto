import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class CloudinaryService {
  static const String cloudName = "drs7pgm8v";
  static const String uploadPreset = "vipto_upload";

  static Future<String> uploadImage(File file) async {
    try {
      final url = Uri.parse(
        "https://api.cloudinary.com/v1_1/$cloudName/image/upload",
      );

      final request = http.MultipartRequest("POST", url);

      request.fields['upload_preset'] = uploadPreset;
      request.fields['folder'] = "vipto_products";

      request.files.add(
        await http.MultipartFile.fromPath("file", file.path),
      );

      final response = await request.send().timeout(
        const Duration(seconds: 30),
      );
      final resBody = await response.stream.bytesToString().timeout(
        const Duration(seconds: 30),
      );

      final data = json.decode(resBody);

      if (response.statusCode == 200 && data["secure_url"] != null) {
        return data["secure_url"].toString();
      } else {
        debugPrint("Cloudinary upload failed: $resBody");
        throw Exception(data["error"]?["message"] ?? "Image upload failed with status ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Cloudinary exception: $e");
      rethrow;
    }
  }
}