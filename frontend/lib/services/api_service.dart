import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:outbreak_dashboard/config/api_config.dart';

/// Centralized HTTP service with auth token injection.
class ApiService {
  static String? _token;

  static void setToken(String token) => _token = token;
  static void clearToken() => _token = null;
  static bool get isAuthenticated => _token != null;

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  static Future<Map<String, dynamic>> get(String path) async {
    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}$path'),
          headers: _headers,
        )
        .timeout(ApiConfig.timeout);
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}$path'),
          headers: _headers,
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(ApiConfig.timeout);
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> patch(String path) async {
    final response = await http
        .patch(
          Uri.parse('${ApiConfig.baseUrl}$path'),
          headers: _headers,
        )
        .timeout(ApiConfig.timeout);
    return _handleResponse(response);
  }

  static Future<List<dynamic>> getList(String path) async {
    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}$path'),
          headers: _headers,
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    throw ApiException(
      response.statusCode,
      _extractMessage(response.body),
    );
  }

  static Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {};
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw ApiException(
      response.statusCode,
      _extractMessage(response.body),
    );
  }

  static String _extractMessage(String body) {
    try {
      final data = jsonDecode(body);
      return data['detail'] ?? 'Unknown error';
    } catch (_) {
      return body;
    }
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}
