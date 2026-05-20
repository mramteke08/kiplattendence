import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:kiplpunch/utils/app_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  Future<String?> get token async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<Map<String, String>> _headers() async {
    final authToken = await token;
    return {
      'Content-Type': 'application/json',
      if (authToken != null) 'Authorization': 'Bearer $authToken',
    };
  }

  Future<dynamic> get(String path) async {
    final response = await http.get(Uri.parse('${AppConfig.apiBaseUrl}$path'), headers: await _headers());
    return _decode(response);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse('${AppConfig.apiBaseUrl}$path'),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  dynamic _decode(http.Response response) {
    final body = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body);
    if (response.statusCode >= 400) {
      throw Exception(body['message'] ?? 'Request failed');
    }
    return body;
  }
}
