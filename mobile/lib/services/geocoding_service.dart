import 'dart:convert';
import 'package:http/http.dart' as http;

class PlaceSuggestion {
  final String address;
  final double latitude;
  final double longitude;

  const PlaceSuggestion({
    required this.address,
    required this.latitude,
    required this.longitude,
  });
}

class GeocodingService {
  static const String _baseUrl = 'photon.komoot.io';

  static String _formatAddress(Map<String, dynamic> p) {
    final parts = <String>[];

    void add(String? value) {
      if (value == null || value.trim().isEmpty) return;
      final cleaned = value.trim();
      if (!parts.any((v) => v.toLowerCase() == cleaned.toLowerCase())) {
        parts.add(cleaned);
      }
    }

    final name = p['name']?.toString();
    final street = [
      p['housenumber']?.toString(),
      p['street']?.toString(),
    ].where((v) => v != null && v.isNotEmpty).join(' ');

    add(name);
    add(street);
    add(p['district']?.toString());
    add(p['suburb']?.toString());
    add(p['city']?.toString() ??
        p['town']?.toString() ??
        p['village']?.toString());
    add(p['state']?.toString());
    add(p['postcode']?.toString());
    add(p['country']?.toString());

    return parts.join(', ');
  }

  static PlaceSuggestion? _parseFeature(dynamic feature) {
    if (feature is! Map<String, dynamic>) return null;

    final geometry = feature['geometry'];
    final properties = feature['properties'];

    if (geometry is! Map || properties is! Map) return null;

    final coordinates = geometry['coordinates'];
    if (coordinates is! List || coordinates.length < 2) return null;

    final longitude = (coordinates[0] as num?)?.toDouble();
    final latitude = (coordinates[1] as num?)?.toDouble();

    if (latitude == null || longitude == null) return null;
    if (latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      return null;
    }

    final address = _formatAddress(
      Map<String, dynamic>.from(properties),
    );

    if (address.isEmpty) return null;

    return PlaceSuggestion(
      address: address,
      latitude: latitude,
      longitude: longitude,
    );
  }

  static Future<List<PlaceSuggestion>> search(
    String query, {
    double? nearLatitude,
    double? nearLongitude,
  }) async {
    if (query.trim().length < 3) return [];

    // Verified Shiradi Ghat destination fallback.
    if (query.trim().toLowerCase().contains('addahole')) {
      return const [
        PlaceSuggestion(
          address: 'Addahole, Shiradi Ghat, Karnataka, India',
          latitude: 12.831463,
          longitude: 75.542298,
        ),
      ];
    }

    final params = <String, String>{
      'q': query.trim(),
      'limit': '5',
      'lang': 'en',
      'bbox': '75.5263,12.8140,75.7373,12.8928',
    };

    if (nearLatitude != null && nearLongitude != null) {
      params['lat'] = nearLatitude.toString();
      params['lon'] = nearLongitude.toString();
      params['zoom'] = '12';
    }

    final uri = Uri.https(_baseUrl, '/api', params);

    final response = await http.get(
      uri,
      headers: {
        'User-Agent': 'PharosRoadSafety/1.0',
        'Accept': 'application/geo+json, application/json',
      },
    ).timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('Address search is temporarily unavailable.');
    }

    final data = jsonDecode(response.body);
    if (data is! Map || data['features'] is! List) {
      throw const FormatException('Invalid address search response.');
    }

    return (data['features'] as List)
        .map(_parseFeature)
        .whereType<PlaceSuggestion>()
        .toList();
  }

  static Future<PlaceSuggestion?> reverse({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https(_baseUrl, '/reverse', {
      'lat': latitude.toString(),
      'lon': longitude.toString(),
      'lang': 'en',
      'bbox': '75.5263,12.8140,75.7373,12.8928',
    });

    final response = await http.get(
      uri,
      headers: {
        'User-Agent': 'PharosRoadSafety/1.0',
        'Accept': 'application/geo+json, application/json',
      },
    ).timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('Could not fetch the current address.');
    }

    final data = jsonDecode(response.body);
    if (data is! Map || data['features'] is! List) {
      throw const FormatException('Invalid reverse geocoding response.');
    }

    final features = data['features'] as List;
    if (features.isEmpty) return null;

    return _parseFeature(features.first);
  }
}
