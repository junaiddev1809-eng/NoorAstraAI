import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'auth_service.dart';

String resolveApiBaseUrl() {
  const fromEnv = String.fromEnvironment('API_BASE');
  if (fromEnv.isNotEmpty) return fromEnv;
  // Live AWS EC2 (Nginx → Node on :3000)
  const production = 'http://47.128.253.83';
  if (kIsWeb) return production;
  if (defaultTargetPlatform == TargetPlatform.android) {
    // Pass --dart-define=API_BASE=http://10.0.2.2:3000 for local emulator backend
    return production;
  }
  return production;
}

class ApiClient {
  ApiClient({
    String? baseUrl,
    this.timeout = const Duration(seconds: 90),
  }) : baseUrl = baseUrl ?? resolveApiBaseUrl();

  /// Android emulator → host machine. Chrome/desktop → localhost.
  final String baseUrl;
  final Duration timeout;

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: query);

  Future<Map<String, String>> _headers({bool json = false}) async {
    final headers = <String, String>{};
    if (json) headers['Content-Type'] = 'application/json';
    final token = await AuthService.instance.getIdToken(forceRefresh: false);
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? query}) async {
    try {
      final res = await http
          .get(
            _uri(path, query),
            headers: await _headers(),
          )
          .timeout(timeout);
      return _decode(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(0, 'Network error: $e');
    }
  }

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await http
          .post(
            _uri(path),
            headers: await _headers(json: true),
            body: jsonEncode(body),
          )
          .timeout(timeout);
      return _decode(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(0, 'Network error: $e');
    }
  }

  Future<Map<String, dynamic>> postMultipart({
    required String path,
    required List<int> bytes,
    required String filename,
    Map<String, String> fields = const {},
  }) async {
    try {
      final req = http.MultipartRequest('POST', _uri(path));
      req.headers.addAll(await _headers());
      req.fields.addAll(fields);
      req.files.add(
        http.MultipartFile.fromBytes('image', bytes, filename: filename),
      );
      final streamed = await req.send().timeout(timeout);
      final res = await http.Response.fromStream(streamed).timeout(timeout);
      return _decode(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(0, 'Network error: $e');
    }
  }

  Map<String, dynamic> _decode(http.Response res) {
    final map = jsonDecode(res.body.isEmpty ? '{}' : res.body);
    if (res.statusCode >= 400) {
      final message = map is Map && map['error'] != null
          ? map['error'].toString()
          : 'Request failed (${res.statusCode})';
      throw ApiException(res.statusCode, message);
    }
    if (map is Map<String, dynamic>) return map;
    return {'data': map};
  }
}

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);
  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Shared app API (platform-aware base URL).
final apiClient = ApiClient();
