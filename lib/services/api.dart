import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

class Api {
  static Uri _u(String path) => Uri.parse('${AppConfig.baseUrl}$path');

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required String deviceId,
    double? lat,
    double? lon,
  }) async {
    final res = await http.post(
      _u('/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'device_id': deviceId,
        if (lat != null) 'lat': lat,
        if (lon != null) 'lon': lon,
      }),
    );

    final body = _decodeJson(res);
    body['_status'] = res.statusCode;
    return body;
  }

  static Future<Map<String, dynamic>> verifyMfa({
    required String challengeId,
    required String otp,
  }) async {
    final res = await http.post(
      _u('/api/auth/mfa/verify'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'challenge_id': challengeId, 'otp': otp}),
    );

    final body = _decodeJson(res);
    body['_status'] = res.statusCode;
    return body;
  }

  static Future<Map<String, dynamic>> me({required String token}) async {
    final res = await http.get(
      _u('/api/auth/me'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final body = _decodeJson(res);
    body['_status'] = res.statusCode;
    return body;
  }

  static Future<Map<String, dynamic>> logout({required String token}) async {
    final res = await http.post(
      _u('/api/auth/logout'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final body = _decodeJson(res);
    body['_status'] = res.statusCode;
    return body;
  }

  static Map<String, dynamic> _decodeJson(http.Response res) {
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) return decoded;
      return {'message': 'Unexpected response format'};
    } catch (_) {
      return {'message': res.body.isEmpty ? 'Empty response' : res.body};
    }
  }

  static Future<Map<String, dynamic>> fetchAdminFmsLogs({
    required String token,
    int page = 1,
    int perPage = 10,
  }) async {
    final uri = _u(
      '/api/auth/admin/fms/logs',
    ).replace(queryParameters: {'page': '$page', 'per_page': '$perPage'});

    final res = await http.get(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final body = _decodeJson(res);
    body['_status'] = res.statusCode;
    return body;
  }

  static Future<Map<String, dynamic>> fetchAdminUserDevices({
    required String token,
    int page = 1,
    int perPage = 10,
    int? userId,
    String? deviceId,
  }) async {
    final qp = <String, String>{'page': '$page', 'per_page': '$perPage'};
    if (userId != null) qp['user_id'] = '$userId';
    if (deviceId != null && deviceId.isNotEmpty) qp['device_id'] = deviceId;

    final uri = _u('/api/auth/admin/fms/devices').replace(queryParameters: qp);

    final res = await http.get(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final body = _decodeJson(res);
    body['_status'] = res.statusCode;
    return body;
  }
}
