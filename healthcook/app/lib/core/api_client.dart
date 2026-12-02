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

  /// A file the backend sends as it is (the profile photo). null when there is none (404).
  static Future<Uint8List?> getBytes(String path) async {
    final request = http.Request('GET', Uri.parse('$baseUrl$path'));
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    final res = await _receive(request);
    if (res.statusCode == 404) return null;
    if (res.statusCode < 200 || res.statusCode >= 300) _check(res); // throws with the backend's message
    return res.bodyBytes;
  }

  /// Sends a file as form data (the profile photo) and returns the JSON answer.
  static Future<dynamic> putFile(String path, String field, Uint8List bytes, String filename) async {
    final request = http.MultipartRequest('PUT', Uri.parse('$baseUrl$path'))
      ..files.add(http.MultipartFile.fromBytes(field, bytes, filename: filename));
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    return _check(await _receive(request));
  }

  static Future<dynamic> _send(String method, String path, [Object? body]) async {
    final request = http.Request(method, Uri.parse('$baseUrl$path'))..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);
    return _check(await _receive(request));
  }

  static Future<http.Response> _receive(http.BaseRequest request) async {
    final http.Response res;
    try {
      res = await http.Response.fromStream(await request.send().timeout(_timeout));
    } on TimeoutException {
      throw const ApiException('The server took too long to answer. Please try again.');
    } on http.ClientException {
      // No connection: wrong address, backend not started, or no network.
      throw const ApiException('Cannot reach the HealthCook server. Is the backend running (npm run dev)?');
    }
    return res;
  }

  /// The JSON of a good answer, or an [ApiException] with the backend's message.
  static dynamic _check(http.Response res) {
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
