import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/secrets.dart';
import '../models/prediction.dart';

class HuggingFaceService {
  static const String _url =
      'https://api-inference.huggingface.co/models/wambugu71/crop_leaf_diseases_vit';

  Future<List<Prediction>> analyzeImage(File image) async {
    debugPrint('[HuggingFaceService] Starting image analysis...');
    debugPrint('[HuggingFaceService] URL: $_url');
    debugPrint('[HuggingFaceService] Image path: ${image.path}');

    final headers = {
      'Authorization': 'Bearer $hfToken',
      'Content-Type': 'image/jpeg',
    };
    debugPrint('[HuggingFaceService] Headers: $headers');

    final request = http.Request('POST', Uri.parse(_url));
    request.headers.addAll(headers);

    debugPrint('[HuggingFaceService] Reading image bytes...');
    final imageBytes = await image.readAsBytes();
    request.bodyBytes = imageBytes;
    debugPrint('[HuggingFaceService] Image size: ${imageBytes.length} bytes');

    debugPrint('[HuggingFaceService] Sending request to Hugging Face API...');
    final response = await request.send();
    debugPrint(
        '[HuggingFaceService] Response status code: ${response.statusCode}');

    if (response.statusCode == 200) {
      final responseBody = await response.stream.bytesToString();
      final List<dynamic> jsonResponse = jsonDecode(responseBody);
      debugPrint('[HuggingFaceService] Analysis successful.');
      return jsonResponse.map((json) => Prediction.fromJson(json)).toList();
    } else {
      final error = await response.stream.bytesToString();
      debugPrint(
          '[HuggingFaceService] Request failed with status ${response.statusCode}: $error');
      throw Exception('Failed to analyze image: ${response.statusCode} $error');
    }
  }
}
