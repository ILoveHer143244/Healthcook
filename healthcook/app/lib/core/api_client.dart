import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Talks to the Node.js backend (backend/). All screens go through services/healthcook_api.dart, not this file.
///
/// Where the backend is:
///   Android emulator -> http://10.0.2.2:3000/api   (the default; 10.0.2.2 is your PC seen from the emulator)
///   Browser (Chrome) -> http://localhost:3000/api  (the default when running with -d chrome)
///   Real phone       -> flutter run --dart-define=API_URL=http://<your PC's IP>:3000/api
///                       (phone and PC on the same Wi-Fi; allow Node.js through the Windows firewall)
class ApiClient {
  static const _apiUrl = String.fromEnvironment('API_URL');
  static final baseUrl =
      _apiUrl.isNotEmpty ? _apiUrl : (kIsWeb ? 'http://localhost:3000/api' : 'http://10.0.2.2:3000/api');
  static const _timeout = Duration(seconds: 15);

  /// Set after login / register, cleared on log out.
  static String? token;

  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  static Future<dynamic> get(String path) => _send('GET', path);
  static Future<dynamic> post(String path, [Object? body]) => _send('POST', path, body);
  static Future<dynamic> put(String path, [Object? body]) => _send('PUT', path, body);
  static Future<dynamic> delete(String path) => _send('DELETE', path);

  static Future<dynamic> _send(String method, String path, [Object? body]) async {
    final request = http.Request(method, Uri.parse('$baseUrl$path'))..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);

    final http.Response res;
    try {
      res = await http.Response.fromStream(await request.send().timeout(_timeout));
    } on TimeoutException {
      throw const ApiException('The server took too long to answer. Please try again.');
    } on http.ClientException {
      // No connection: wrong address, backend not started, or no network.
      throw const ApiException('Cannot reach the HealthCook server. Is the backend running (npm run dev)?');
    }

    final data = res.body.isEmpty ? null : _decode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) return data;
    final message = data is Map && data['error'] is String ? data['error'] as String : 'Something went wrong (${res.statusCode}).';
    throw ApiException(message, statusCode: res.statusCode);
  }

  static dynamic _decode(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }
}

/// An error answer from the backend, with a message that can be shown to the user.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// 401: not logged in or the login expired.
  bool get needsLogin => statusCode == 401;

  /// 403 on health data: the user has not agreed to the health data consent yet.
  bool get needsConsent => statusCode == 403;

  @override
  String toString() => message;
}
