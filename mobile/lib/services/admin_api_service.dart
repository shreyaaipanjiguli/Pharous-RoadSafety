import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'auth_service.dart';

class AdminApiService {
  static const Duration _timeout = Duration(seconds: 30);

  static Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    if (!AuthService.isLoggedIn) {
      throw Exception('Please log in to access admin features.');
    }

    var uri = Uri.parse('${ApiConfig.baseUrl}$path');

    if (queryParameters != null && queryParameters.isNotEmpty) {
      uri = uri.replace(queryParameters: queryParameters);
    }

    final headers = AuthService.authenticatedHeaders;
    late http.Response response;

    try {
      switch (method) {
        case 'GET':
          response = await http.get(uri, headers: headers).timeout(_timeout);
          break;
        case 'PUT':
          response = await http
              .put(uri, headers: headers, body: jsonEncode(body))
              .timeout(_timeout);
          break;
        case 'POST':
          response = await http
              .post(uri, headers: headers, body: jsonEncode(body))
              .timeout(_timeout);
          break;
        case 'DELETE':
          response = await http.delete(uri, headers: headers).timeout(_timeout);
          break;
        default:
          throw Exception('Unsupported admin API request.');
      }
    } on http.ClientException {
      throw Exception('Cannot connect to the Pharos backend.');
    }

    if (response.statusCode == 401) {
      await AuthService.handleUnauthorized();
      throw Exception('Your session expired. Please log in again.');
    }

    if (response.statusCode == 403) {
      throw Exception(
        'Admin access required. Your account is not authorized.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      var message = 'Admin request failed (${response.statusCode}).';

      try {
        final data = jsonDecode(response.body);
        if (data is Map && data['detail'] is String) {
          message = data['detail'];
        }
      } catch (_) {}

      throw Exception(message);
    }

    if (response.body.isEmpty) return null;
    return jsonDecode(response.body);
  }

  static List<Map<String, dynamic>> _asMapList(dynamic data) {
    return List<Map<String, dynamic>>.from(
      (data as List).map((item) => Map<String, dynamic>.from(item as Map)),
    );
  }

  static Future<Map<String, dynamic>> getStats() async {
    final data = await _request('GET', '/admin/stats');
    return Map<String, dynamic>.from(data as Map);
  }

  static Future<List<Map<String, dynamic>>> getActiveHazards() async {
    final data = await _request('GET', '/admin/hazards');
    return _asMapList(data);
  }

  static Future<List<Map<String, dynamic>>> getSuspiciousReports() async {
    final data = await _request('GET', '/admin/reports/suspicious');
    return _asMapList(data);
  }

  static Future<List<Map<String, dynamic>>> getUsers({
    String? search,
    String? role,
    bool? isBlocked,
    int limit = 100,
    int offset = 0,
  }) async {
    final params = <String, String>{
      'limit': '$limit',
      'offset': '$offset',
    };

    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (role != null && role.isNotEmpty) {
      params['role'] = role;
    }
    if (isBlocked != null) {
      params['is_blocked'] = '$isBlocked';
    }

    final data = await _request(
      'GET',
      '/admin/users',
      queryParameters: params,
    );
    return _asMapList(data);
  }

  static Future<List<Map<String, dynamic>>> getReports({
    String? search,
    String? status,
    String? type,
    int limit = 100,
    int offset = 0,
  }) async {
    final params = <String, String>{
      'limit': '$limit',
      'offset': '$offset',
    };

    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (status != null && status.isNotEmpty) {
      params['status'] = status;
    }
    if (type != null && type.isNotEmpty) {
      params['type'] = type;
    }

    final data = await _request(
      'GET',
      '/admin/reports',
      queryParameters: params,
    );
    return _asMapList(data);
  }

  static Future<Map<String, dynamic>> rejectReport(int reportId) async {
    final data = await _request('DELETE', '/admin/reports/$reportId');
    return Map<String, dynamic>.from(data as Map);
  }

  static Future<Map<String, dynamic>> clearReport(int reportId) async {
    final data = await _request(
      'PUT',
      '/admin/reports/$reportId/clear',
      body: {},
    );
    return Map<String, dynamic>.from(data as Map);
  }

  static Future<Map<String, dynamic>> setUserBlockStatus({
    required int userId,
    required bool isBlocked,
  }) async {
    final data = await _request(
      'PUT',
      '/admin/users/$userId/block',
      body: {'is_blocked': isBlocked},
    );
    return Map<String, dynamic>.from(data as Map);
  }

  static Future<Map<String, dynamic>> createAdmin({
    required String name,
    required String email,
    required String password,
    String preferredLanguage = 'en',
  }) async {
    final data = await _request(
      'POST',
      '/admin/users',
      body: {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'preferred_language': preferredLanguage,
      },
    );
    return Map<String, dynamic>.from(data as Map);
  }
}
