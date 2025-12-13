import 'dart:convert';
import 'package:http/http.dart' as http;

import '../storage/token_store.dart';

class ApiClient {
  ApiClient({String? baseUrl}) : _baseUrl = baseUrl ?? 'http://localhost:3000/api/v1';

  final String _baseUrl;

  Future<http.Response> get(String path) async {
    final headers = await _headers();
    return http.get(Uri.parse('$_baseUrl$path'), headers: headers);
  }

  Future<http.Response> post(String path, {Object? body}) async {
    final headers = await _headers();
    return http.post(Uri.parse('$_baseUrl$path'),
        headers: headers, body: jsonEncode(body ?? {}));
  }

  Future<http.Response> patch(String path, {Object? body}) async {
    final headers = await _headers();
    return http.patch(Uri.parse('$_baseUrl$path'),
        headers: headers, body: jsonEncode(body ?? {}));
  }

  Future<Map<String, String>> _headers() async {
    final token = await TokenStore.read();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}

