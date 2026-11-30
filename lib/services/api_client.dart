import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/models/experience.dart';

/// Exception thrown when an API request returns a non-2xx status code.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// HTTP client for the MyPortfolio Django REST Framework backend.
class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  static const _timeout = Duration(seconds: 15);
  static const _experiencesPath = '/api/v1/experiences/';
  static const _educationsPath = '/api/v1/educations/';

  Uri _uri(String path) {
    final base = baseUrl.replaceFirst(RegExp(r'/+$'), '');
    return Uri.parse('$base$path');
  }

  Future<List<Experience>> getExperiences() =>
      _getEntries(_experiencesPath, Experience.fromJson);

  Future<List<Education>> getEducations() =>
      _getEntries(_educationsPath, Education.fromJson);

  Future<List<T>> _getEntries<T>(
    String path,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final response = await _client
        .get(_uri(path), headers: const {'Accept': 'application/json'})
        .timeout(_timeout);
    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Experience> createExperience(
    Experience experience, {
    required String token,
  }) async {
    final data = await _createEntry(_experiencesPath, {
      ...experience.toJson(),
      if (experience.endedAt.isEmpty) 'ended_at': null,
    }, token: token);
    return Experience.fromJson(data);
  }

  Future<Education> createEducation(
    Education education, {
    required String token,
  }) async {
    final data = await _createEntry(
      _educationsPath,
      education.toJson(),
      token: token,
    );
    return Education.fromJson(data);
  }

  Future<Map<String, dynamic>> _createEntry(
    String path,
    Map<String, dynamic> data, {
    required String token,
  }) async {
    final response = await _client
        .post(
          _uri(path),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json; charset=UTF-8',
            'Authorization': 'Token $token',
          },
          body: jsonEncode(data),
        )
        .timeout(_timeout);
    _ensureSuccess(response);

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<String> obtainToken(String username, String password) async {
    final response = await _client
        .post(
          _uri('/api/v1/auth/token/'),
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode({'username': username, 'password': password}),
        )
        .timeout(_timeout);
    _ensureSuccess(response);

    final decoded = jsonDecode(response.body);
    final token = decoded is Map<String, dynamic> ? decoded['token'] : null;
    if (token is! String || token.isEmpty) {
      throw const FormatException('Missing authentication token');
    }
    return token;
  }

  Future<void> logout({required String token}) async {
    final response = await _client
        .post(
          _uri('/api/v1/auth/logout/'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Token $token',
          },
        )
        .timeout(_timeout);
    _ensureSuccess(response);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw ApiException(response.statusCode, response.body);
  }
}
