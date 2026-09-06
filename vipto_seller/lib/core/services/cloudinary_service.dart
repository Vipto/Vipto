import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

class CloudinaryService {
  static const String cloudName = "drs7pgm8v";
  static const String uploadPreset = "vipto_upload";

  static Future<String> uploadImage(File file) async {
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
      const Duration(seconds: 10),
    );
    final resBody = await response.stream.bytesToString().timeout(
      const Duration(seconds: 10),
    );

    final data = json.decode(resBody);

    if (response.statusCode == 200) {
      return data["secure_url"];
    } else {
      throw Exception(data);
    }
  }
}