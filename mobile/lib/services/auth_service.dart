import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../core/localization/locale_controller.dart';

class AuthService {
  AuthService._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _tokenKey = 'pharos_access_token';

  static String? _accessToken;

  // Cached profile from the last successful getProfile() call.
  static Map<String, dynamic>? _profile;

  // Updates all app bars when login status changes.
  static final ValueNotifier<bool> authState = ValueNotifier<bool>(false);
  static final ValueNotifier<Map<String, dynamic>?> profileState =
      ValueNotifier<Map<String, dynamic>?>(null);

  static String? get accessToken => _accessToken;

  static bool get isLoggedIn =>
      _accessToken != null && _accessToken!.isNotEmpty;

  static Map<String, String> get authenticatedHeaders => {
        'Content-Type': 'application/json',
        if (isLoggedIn) 'Authorization': 'Bearer $_accessToken',
      };

  static Future<void> restoreSession() async {
    _accessToken = await _storage.read(key: _tokenKey);
    authState.value = isLoggedIn;

    if (isLoggedIn) {
      try {
        final profile = await getProfile(refresh: true);
        await _applyPreferredLanguage(profile);
      } catch (_) {
        // Keep the session if the backend is temporarily unavailable.
      }
    }
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String preferredLanguage = 'en',
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/auth/register');

    try {
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name.trim(),
              'email': email.trim(),
              'password': password,
              'preferred_language': preferredLanguage,
            }),
          )
          .timeout(const Duration(seconds: 30));

      final data = _decodeResponse(response);

      if (response.statusCode == 201) {
        return data;
      }

      throw Exception(_errorMessage(data, response.statusCode));
    } on TimeoutException {
      throw Exception('Registration timed out. Please try again.');
    } on http.ClientException {
      throw Exception(
          'Cannot connect to the server. Check that the backend is running.');
    }
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    String? expectedRole,
  }) async {
    if (expectedRole != null &&
        expectedRole != 'driver' &&
        expectedRole != 'admin') {
      throw ArgumentError.value(expectedRole, 'expectedRole');
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/auth/login');

    try {
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 30));

      final data = _decodeResponse(response);

      if (response.statusCode != 200) {
        throw Exception(_errorMessage(data, response.statusCode));
      }

      final token = data['access_token'];

      if (token is! String || token.isEmpty) {
        throw Exception('The server did not return a valid access token.');
      }

      await _storage.write(key: _tokenKey, value: token);
      _accessToken = token;
      _profile = null;
      profileState.value = null;
      authState.value = true;

      // A login is not complete until the backend confirms the account profile.
      final profile = await getProfile(refresh: true);
      await _applyPreferredLanguage(profile);
      final actualRole = profile['role'];

      if (actualRole != 'driver' && actualRole != 'admin') {
        await logout();
        throw Exception('The server returned an unrecognized account role.');
      }

      if (expectedRole != null && actualRole != expectedRole) {
        await logout();
        if (expectedRole == 'admin') {
          throw Exception(
            'This account does not have administrator access. '
            'Please use a registered admin account.',
          );
        }
        throw Exception(
          'This is an administrator account. Please select Admin Login.',
        );
      }

      return data;
    } on TimeoutException {
      if (_accessToken != null && _profile == null) {
        await logout();
      }
      throw Exception('Login timed out. Please try again.');
    } on http.ClientException {
      if (_accessToken != null && _profile == null) {
        await logout();
      }
      throw Exception(
        'Cannot connect to the server. Check that the backend is running.',
      );
    } catch (_) {
      // Do not leave an unverified token active after a failed profile check.
      if (_accessToken != null && _profile == null) {
        await logout();
      }
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getProfile({
    bool refresh = false,
  }) async {
    if (!isLoggedIn) {
      throw Exception('Please log in first.');
    }

    if (!refresh && _profile != null) {
      return Map<String, dynamic>.from(_profile!);
    }

    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}/user/profile'),
          headers: authenticatedHeaders,
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 401) {
      await handleUnauthorized();
      throw Exception('Your session expired. Please log in again.');
    }

    if (response.statusCode != 200) {
      throw Exception(
        'Unable to load profile (${response.statusCode}).',
      );
    }

    final data = _decodeResponse(response);
    _profile = data;
    profileState.value = Map<String, dynamic>.from(data);

    return Map<String, dynamic>.from(data);
  }


  static Future<void> updatePreferredLanguage(String languageCode) async {
    const supportedLanguages = {'en', 'hi', 'kn'};

    if (!supportedLanguages.contains(languageCode)) {
      throw ArgumentError('Unsupported language: $languageCode');
    }

    if (!isLoggedIn) return;

    final profile = await getProfile();
    final name = profile['name']?.toString().trim() ?? '';

    if (name.isEmpty) {
      throw Exception('Unable to update language: profile name is missing.');
    }

    final response = await http
        .put(
          Uri.parse('${ApiConfig.baseUrl}/user/profile'),
          headers: authenticatedHeaders,
          body: jsonEncode({
            'name': name,
            'preferred_language': languageCode,
          }),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 401) {
      await handleUnauthorized();
      throw Exception('Your session expired. Please log in again.');
    }

    if (response.statusCode != 200) {
      throw Exception(
        'Unable to update language (${response.statusCode}).',
      );
    }

    await getProfile(refresh: true);
  }

  static Future<void> _applyPreferredLanguage(
    Map<String, dynamic> profile,
  ) async {
    const supportedLanguages = {'en', 'hi', 'kn'};

    final languageCode = profile['preferred_language']?.toString();

    if (languageCode == null ||
        !supportedLanguages.contains(languageCode)) {
      return;
    }

    await LocaleController.setLanguageCode(languageCode);
  }
  static bool get isAdmin => _profile?['role'] == 'admin';

  static Map<String, dynamic>? get cachedProfile =>
      _profile == null ? null : Map<String, dynamic>.from(_profile!);
  static Future<void> logout() async {
    _profile = null;
    profileState.value = null;
    await _storage.delete(key: _tokenKey);
    _accessToken = null;
    authState.value = false;
  }

  static Future<void> handleUnauthorized() async {
    await logout();
  }

  static Map<String, dynamic> _decodeResponse(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      throw const FormatException('Unexpected server response.');
    } on FormatException {
      throw Exception('The server returned an invalid response.');
    }
  }

  static String _errorMessage(
    Map<String, dynamic> data,
    int statusCode,
  ) {
    final detail = data['detail'];

    if (detail is String) {
      return detail;
    }

    if (detail is List) {
      return detail
          .map((item) => item is Map ? item['msg'] ?? item : item)
          .join(', ');
    }

    return 'Authentication failed (HTTP $statusCode).';
  }
}
