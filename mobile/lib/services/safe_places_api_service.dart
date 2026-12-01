import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/safe_place.dart';

class SafePlacesApiService {
  static Future<List<SafePlace>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    int radiusM = 5000,
    List<String>? categories,
  }) async {
    final query = <String, String>{
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'radius_m': radiusM.toString(),
    };

    if (categories != null && categories.isNotEmpty) {
      query['categories'] = categories.join(',');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/safe-places/nearby')
        .replace(queryParameters: query);

    final response = await http.get(uri).timeout(
          const Duration(seconds: 20),
        );

    if (response.statusCode != 200) {
      var message =
          'Unable to load nearby Safe Places (${response.statusCode})';
      try {
        final data = jsonDecode(response.body);
        if (data is Map && data['detail'] is String) {
          message = data['detail'];
        }
      } catch (_) {}
      throw Exception(message);
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic> || decoded['places'] is! List) {
      throw Exception('Invalid Safe Places response from server.');
    }

    return (decoded['places'] as List)
        .map((item) => SafePlace.fromJson(
              Map<String, dynamic>.from(item as Map),
            ))
        .toList();
  }
}
