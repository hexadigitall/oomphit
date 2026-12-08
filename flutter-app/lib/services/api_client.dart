import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.errors});

  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  String get firstFieldError {
    final fields = errors?['errors'];
    if (fields is Map && fields.isNotEmpty) {
      final first = fields.values.first;
      if (first is List && first.isNotEmpty) {
        return first.first.toString();
      }
    }
    return message;
  }

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = normalizeBaseUrl(baseUrl ?? defaultBaseUrl());

  final http.Client _client;
  String _baseUrl;
  String? _token;

  String get baseUrl => _baseUrl;

  static String defaultBaseUrl() {
    if (kIsWeb) {
      return 'http://localhost:8000/api';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  static String normalizeBaseUrl(String value) {
    var url = value.trim();
    if (url.isEmpty) {
      url = defaultBaseUrl();
    }
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    if (!url.endsWith('/api')) {
      url = '$url/api';
    }
    return url;
  }

  void updateBaseUrl(String url) {
    _baseUrl = normalizeBaseUrl(url);
  }

  void setToken(String? token) {
    _token = token;
  }

  Future<Map<String, dynamic>> health() {
    return _getJson('/health');
  }

  Future<Map<String, dynamic>> fetchCatalog() {
    return _getJson('/exercises');
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _postJson('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'device_name': 'oomph-mobile',
    });
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) {
    return _postJson('/auth/login', {
      'email': email,
      'password': password,
      'device_name': 'oomph-mobile',
    });
  }

  Future<void> logout() async {
    await _postJson('/auth/logout', {});
  }

  Future<Map<String, dynamic>> bootstrap() {
    return _getJson('/bootstrap');
  }

  Future<Map<String, dynamic>> fetchProgress() {
    return _getJson('/progress');
  }

  Future<Map<String, dynamic>> syncAll(Map<String, dynamic> payload) {
    return _postJson('/sync', payload);
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> profile) {
    return _putJson('/profile', {'profile': profile});
  }

  Future<Map<String, dynamic>> updateLocations(
    List<Map<String, dynamic>> locations,
  ) {
    return _putJson('/locations', {'locations': locations});
  }

  Future<Map<String, dynamic>> saveProgram(Map<String, dynamic> program) {
    return _postJson('/program', {'program': program});
  }

  Future<Map<String, dynamic>> saveSessions(
    List<Map<String, dynamic>> sessions,
  ) {
    return _postJson('/sessions', {'sessions': sessions});
  }

  Future<Map<String, dynamic>> _getJson(String path) async {
    return _send(() => _client.get(_uri(path), headers: _headers()));
  }

  Future<Map<String, dynamic>> _postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    return _send(() => _client.post(
          _uri(path),
          headers: _headers(),
          body: jsonEncode(body),
        ));
  }

  Future<Map<String, dynamic>> _putJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    return _send(() => _client.put(
          _uri(path),
          headers: _headers(),
          body: jsonEncode(body),
        ));
  }

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  Map<String, String> _headers() {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (_token != null && _token!.isNotEmpty)
        'Authorization': 'Bearer $_token',
    };
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    try {
      final response = await request().timeout(const Duration(seconds: 20));
      final decoded = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      throw ApiException(
        decoded['message']?.toString() ?? 'Something went wrong. Try again.',
        statusCode: response.statusCode,
        errors: decoded['errors'] is Map
            ? {'errors': decoded['errors']}
            : null,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('The server took too long to respond.');
    } catch (error) {
      throw ApiException('You appear to be offline. Your data is safe here.');
    }
  }
}
