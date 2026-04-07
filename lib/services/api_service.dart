import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:5001/api';
    return 'http://10.0.2.2:5001/api';
  }

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> _headers() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // AUTH
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> googleLogin(String idToken) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/google'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'idToken': idToken}),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getMe() async {
    final res = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: await _headers(),
    );
    return jsonDecode(res.body);
  }

  // READINGS
  static Future<Map<String, dynamic>> submitReading(Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse('$baseUrl/readings'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getReadings(String patientId, {int page = 1}) async {
    final res = await http.get(
      Uri.parse('$baseUrl/patients/$patientId/readings?page=$page&limit=20'),
      headers: await _headers(),
    );
    return jsonDecode(res.body);
  }

  // PROFILE
  static Future<Map<String, dynamic>> getProfile(String patientId) async {
    final res = await http.get(
      Uri.parse('$baseUrl/patients/$patientId'),
      headers: await _headers(),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> updateProfile(
    String patientId,
    Map<String, dynamic> data,
  ) async {
    final res = await http.put(
      Uri.parse('$baseUrl/patients/$patientId'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    return jsonDecode(res.body);
  }

  // Upload photo — funciona en web y móvil
  static Future<Map<String, dynamic>> uploadPhoto(
    String patientId,
    String filePath,
    Uint8List? fileBytes,
    String fileName,
  ) async {
    final token = await _getToken();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/patients/$patientId/photo'),
    );
    request.headers['Authorization'] = 'Bearer $token!';

    if (kIsWeb && fileBytes != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'photo',
        fileBytes,
        filename: fileName,
      ));
    } else {
      request.files.add(await http.MultipartFile.fromPath('photo', filePath));
    }

    final streamedRes = await request.send();
    final res = await http.Response.fromStream(streamedRes);
    return jsonDecode(res.body);
  }
}
